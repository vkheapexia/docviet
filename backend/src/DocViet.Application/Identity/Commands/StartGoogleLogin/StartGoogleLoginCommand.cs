using DocViet.Application.Abstractions;
using DocViet.Application.Abstractions.Messaging;
using DocViet.Domain.Identity;
using DocViet.SharedKernel;
using FluentValidation;

namespace DocViet.Application.Identity.Commands.StartGoogleLogin;

public sealed record StartGoogleLoginCommand(string? ReturnTo) : ICommand<StartGoogleLoginResult>;

public sealed record StartGoogleLoginResult(
    Uri AuthorizationUri,
    string CookieBindingToken,
    DateTimeOffset ExpiresAtUtc);

public sealed class StartGoogleLoginValidator : AbstractValidator<StartGoogleLoginCommand>
{
    public StartGoogleLoginValidator()
    {
        RuleFor(x => x.ReturnTo)
            .MaximumLength(OAuthTransaction.MaxReturnToLength)
            .When(x => x.ReturnTo is not null)
            .WithErrorCode("RETURN_TO_TOO_LONG");
    }
}

public sealed class StartGoogleLoginHandler
    : IRequestHandler<StartGoogleLoginCommand, Result<StartGoogleLoginResult>>
{
    private static readonly TimeSpan _transactionLifetime = TimeSpan.FromMinutes(10);

    private readonly IOAuthTransactionRepository _transactionRepository;
    private readonly IGoogleOAuthService _googleOAuthService;
    private readonly ITokenService _tokenService;
    private readonly IOAuthSecretProtector _secretProtector;
    private readonly IClock _clock;

    public StartGoogleLoginHandler(
        IOAuthTransactionRepository transactionRepository,
        IGoogleOAuthService googleOAuthService,
        ITokenService tokenService,
        IOAuthSecretProtector secretProtector,
        IClock clock)
    {
        ArgumentNullException.ThrowIfNull(transactionRepository);
        ArgumentNullException.ThrowIfNull(googleOAuthService);
        ArgumentNullException.ThrowIfNull(tokenService);
        ArgumentNullException.ThrowIfNull(secretProtector);
        ArgumentNullException.ThrowIfNull(clock);

        _transactionRepository = transactionRepository;
        _googleOAuthService = googleOAuthService;
        _tokenService = tokenService;
        _secretProtector = secretProtector;
        _clock = clock;
    }

    public async Task<Result<StartGoogleLoginResult>> Handle(
        StartGoogleLoginCommand request,
        CancellationToken cancellationToken)
    {
        ArgumentNullException.ThrowIfNull(request);

        DateTimeOffset now = _clock.UtcNow;
        DateTimeOffset expiresAtUtc = now.Add(_transactionLifetime);

        string state = _tokenService.GenerateOpaqueSecret(32);
        string cookieBindingToken = _tokenService.GenerateOpaqueSecret(32);
        string codeVerifier = _tokenService.GenerateOpaqueSecret(48);
        string nonce = _tokenService.GenerateOpaqueSecret(32);

        string stateHash = _tokenService.ComputeSha256Hex(state);
        string cookieBindingHash = _tokenService.ComputeSha256Hex(cookieBindingToken);
        string codeChallenge = _tokenService.ComputePkceCodeChallenge(codeVerifier);
        string protectedVerifier = _secretProtector.Protect(codeVerifier);
        string? safeReturnTo = InternalReturnPath.Sanitize(request.ReturnTo);

        OAuthTransaction transaction = OAuthTransaction.Create(
            OAuthProviders.Google,
            stateHash,
            cookieBindingHash,
            protectedVerifier,
            nonce,
            safeReturnTo,
            now,
            expiresAtUtc);

        await _transactionRepository.AddAsync(transaction, cancellationToken).ConfigureAwait(false);

        Uri authorizeUri = _googleOAuthService.BuildAuthorizationUri(state, codeChallenge, nonce);
        return Result.Success(new StartGoogleLoginResult(authorizeUri, cookieBindingToken, expiresAtUtc));
    }
}
