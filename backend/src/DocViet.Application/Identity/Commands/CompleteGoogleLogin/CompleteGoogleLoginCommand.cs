using System.Security.Cryptography;
using System.Text;
using DocViet.Application.Abstractions;
using DocViet.Application.Abstractions.Messaging;
using DocViet.Domain.Identity;
using DocViet.SharedKernel;
using FluentValidation;
using Microsoft.Extensions.Logging;

namespace DocViet.Application.Identity.Commands.CompleteGoogleLogin;

/// <summary>
/// Explicitly manages DB transactions so single-use OAuth state consumption is
/// committed BEFORE the external HTTPS call to Google, and no DB transaction is
/// ever held open during outbound network I/O.
/// </summary>
public sealed record CompleteGoogleLoginCommand(
    string Code,
    string State,
    string CookieBindingToken,
    string? UserAgent,
    string? RemoteIpAddress) : IRequest<Result<CompleteGoogleLoginResult>>;

public sealed record CompleteGoogleLoginResult(
    string RawRefreshToken,
    DateTimeOffset RefreshTokenExpiresAtUtc,
    string? ReturnTo,
    Guid UserId);

public sealed class CompleteGoogleLoginValidator : AbstractValidator<CompleteGoogleLoginCommand>
{
    public CompleteGoogleLoginValidator()
    {
        RuleFor(x => x.Code)
            .NotEmpty()
            .MaximumLength(2048)
            .WithErrorCode("OAUTH_CODE_REQUIRED");

        RuleFor(x => x.State)
            .NotEmpty()
            .MaximumLength(256)
            .WithErrorCode("OAUTH_STATE_REQUIRED");

        RuleFor(x => x.CookieBindingToken)
            .NotEmpty()
            .MaximumLength(256)
            .WithErrorCode("OAUTH_COOKIE_REQUIRED");
    }
}

public sealed class CompleteGoogleLoginHandler
    : IRequestHandler<CompleteGoogleLoginCommand, Result<CompleteGoogleLoginResult>>
{
    private readonly IOAuthTransactionRepository _transactionRepository;
    private readonly IUserRepository _userRepository;
    private readonly IRefreshTokenRepository _refreshTokenRepository;
    private readonly IGoogleOAuthService _googleOAuthService;
    private readonly ITokenService _tokenService;
    private readonly IOAuthSecretProtector _secretProtector;
    private readonly IUnitOfWork _unitOfWork;
    private readonly IClock _clock;
    private readonly ILogger<CompleteGoogleLoginHandler> _logger;

    public CompleteGoogleLoginHandler(
        IOAuthTransactionRepository transactionRepository,
        IUserRepository userRepository,
        IRefreshTokenRepository refreshTokenRepository,
        IGoogleOAuthService googleOAuthService,
        ITokenService tokenService,
        IOAuthSecretProtector secretProtector,
        IUnitOfWork unitOfWork,
        IClock clock,
        ILogger<CompleteGoogleLoginHandler> logger)
    {
        ArgumentNullException.ThrowIfNull(transactionRepository);
        ArgumentNullException.ThrowIfNull(userRepository);
        ArgumentNullException.ThrowIfNull(refreshTokenRepository);
        ArgumentNullException.ThrowIfNull(googleOAuthService);
        ArgumentNullException.ThrowIfNull(tokenService);
        ArgumentNullException.ThrowIfNull(secretProtector);
        ArgumentNullException.ThrowIfNull(unitOfWork);
        ArgumentNullException.ThrowIfNull(clock);
        ArgumentNullException.ThrowIfNull(logger);

        _transactionRepository = transactionRepository;
        _userRepository = userRepository;
        _refreshTokenRepository = refreshTokenRepository;
        _googleOAuthService = googleOAuthService;
        _tokenService = tokenService;
        _secretProtector = secretProtector;
        _unitOfWork = unitOfWork;
        _clock = clock;
        _logger = logger;
    }

    public async Task<Result<CompleteGoogleLoginResult>> Handle(
        CompleteGoogleLoginCommand request,
        CancellationToken cancellationToken)
    {
        ArgumentNullException.ThrowIfNull(request);

        DateTimeOffset now = _clock.UtcNow;
        string stateHash = _tokenService.ComputeSha256Hex(request.State.Trim());
        string cookieBindingHash = _tokenService.ComputeSha256Hex(request.CookieBindingToken.Trim());

        // Phase 1: Validate & consume single-use OAuth state atomically before calling Google.
        string codeVerifier;
        string expectedNonce;
        string? safeReturnTo;

        await _unitOfWork.BeginTransactionAsync(cancellationToken).ConfigureAwait(false);
        try
        {
            OAuthTransaction? transaction = await _transactionRepository
                .GetByStateHashAsync(stateHash, cancellationToken)
                .ConfigureAwait(false);

            if (transaction is null ||
                !string.Equals(transaction.Provider, OAuthProviders.Google, StringComparison.Ordinal) ||
                !transaction.CanConsume(now) ||
                !FixedTimeEqualsAscii(transaction.CookieBindingHash, cookieBindingHash))
            {
                await _unitOfWork.RollbackTransactionAsync(cancellationToken).ConfigureAwait(false);
                IdentityLogMessages.OAuthStateValidationFailed(_logger);
                return Result.Failure<CompleteGoogleLoginResult>(IdentityErrors.OAuthStateInvalid);
            }

            string? unprotected = _secretProtector.TryUnprotect(transaction.CodeVerifierProtected);
            if (string.IsNullOrWhiteSpace(unprotected))
            {
                await _unitOfWork.RollbackTransactionAsync(cancellationToken).ConfigureAwait(false);
                IdentityLogMessages.OAuthStateValidationFailed(_logger);
                return Result.Failure<CompleteGoogleLoginResult>(IdentityErrors.OAuthStateInvalid);
            }

            transaction.MarkConsumed(now);
            codeVerifier = unprotected;
            expectedNonce = transaction.Nonce;
            safeReturnTo = InternalReturnPath.Sanitize(transaction.ReturnTo);

            await _unitOfWork.SaveChangesAsync(cancellationToken).ConfigureAwait(false);
            await _unitOfWork.CommitTransactionAsync(cancellationToken).ConfigureAwait(false);
        }
        catch (ConcurrencyException)
        {
            await _unitOfWork.RollbackTransactionAsync(CancellationToken.None).ConfigureAwait(false);
            IdentityLogMessages.OAuthStateValidationFailed(_logger);
            return Result.Failure<CompleteGoogleLoginResult>(IdentityErrors.OAuthStateInvalid);
        }
        catch
        {
            await _unitOfWork.RollbackTransactionAsync(CancellationToken.None).ConfigureAwait(false);
            throw;
        }

        // Phase 2: Exchange code + PKCE verifier with Google & validate OIDC id_token (outside DB tx).
        Result<GoogleUserInfo> exchangeResult = await _googleOAuthService
            .ExchangeCodeAndValidateIdTokenAsync(
                request.Code.Trim(),
                codeVerifier,
                expectedNonce,
                cancellationToken)
            .ConfigureAwait(false);

        if (exchangeResult.IsFailure)
        {
            return Result.Failure<CompleteGoogleLoginResult>(exchangeResult.Error);
        }

        GoogleUserInfo googleUser = exchangeResult.Value;
        if (!googleUser.EmailVerified)
        {
            return Result.Failure<CompleteGoogleLoginResult>(IdentityErrors.EmailNotVerified);
        }

        // Phase 3: Upsert User + ExternalLogin and issue initial RefreshToken in a dedicated transaction.
        await _unitOfWork.BeginTransactionAsync(cancellationToken).ConfigureAwait(false);
        try
        {
            DateTimeOffset issueNow = _clock.UtcNow;
            bool isNewUser = false;

            User? user = await _userRepository
                .GetByExternalLoginAsync(OAuthProviders.Google, googleUser.Subject, cancellationToken)
                .ConfigureAwait(false);

            if (user is null)
            {
                string normalizedEmail = User.NormalizeEmail(googleUser.Email);
                user = await _userRepository
                    .GetByNormalizedEmailAsync(normalizedEmail, cancellationToken)
                    .ConfigureAwait(false);

                if (user is null)
                {
                    user = User.CreateFromExternalLogin(
                        googleUser.Email,
                        googleUser.DisplayName ?? string.Empty,
                        googleUser.AvatarUrl,
                        OAuthProviders.Google,
                        googleUser.Subject,
                        issueNow);

                    await _userRepository.AddAsync(user, cancellationToken).ConfigureAwait(false);
                    isNewUser = true;
                }
                else
                {
                    user.LinkExternalLogin(OAuthProviders.Google, googleUser.Subject, googleUser.Email, issueNow);
                    user.SyncExternalProfile(googleUser.DisplayName, googleUser.AvatarUrl, issueNow);
                }
            }
            else
            {
                user.SyncExternalProfile(googleUser.DisplayName, googleUser.AvatarUrl, issueNow);
            }

            Result authCheck = user.EnsureCanAuthenticate();
            if (authCheck.IsFailure)
            {
                await _unitOfWork.RollbackTransactionAsync(cancellationToken).ConfigureAwait(false);
                IdentityLogMessages.BannedUserAuthenticationRejected(_logger, user.Id);
                return Result.Failure<CompleteGoogleLoginResult>(authCheck.Error);
            }

            RefreshTokenPair refreshPair = _tokenService.GenerateRefreshToken(issueNow);
            string deviceHash = _tokenService.ComputeDeviceFingerprintHash(
                request.UserAgent,
                request.RemoteIpAddress);

            RefreshToken refreshToken = RefreshToken.CreateNewFamily(
                user.Id,
                refreshPair.TokenHash,
                deviceHash,
                issueNow,
                refreshPair.ExpiresAtUtc);

            await _refreshTokenRepository.AddAsync(refreshToken, cancellationToken).ConfigureAwait(false);
            await _unitOfWork.SaveChangesAsync(cancellationToken).ConfigureAwait(false);
            await _unitOfWork.CommitTransactionAsync(cancellationToken).ConfigureAwait(false);

            IdentityLogMessages.UserAuthenticated(_logger, user.Id, OAuthProviders.Google, isNewUser);

            return Result.Success(new CompleteGoogleLoginResult(
                refreshPair.RawToken,
                refreshPair.ExpiresAtUtc,
                safeReturnTo,
                user.Id));
        }
        catch
        {
            await _unitOfWork.RollbackTransactionAsync(CancellationToken.None).ConfigureAwait(false);
            throw;
        }
    }

    private static bool FixedTimeEqualsAscii(string left, string right)
    {
        byte[] leftBytes = Encoding.ASCII.GetBytes(left);
        byte[] rightBytes = Encoding.ASCII.GetBytes(right);
        return leftBytes.Length == rightBytes.Length &&
               CryptographicOperations.FixedTimeEquals(leftBytes, rightBytes);
    }
}
