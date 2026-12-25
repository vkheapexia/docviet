using DocViet.Application.Abstractions;
using DocViet.Application.Abstractions.Messaging;
using DocViet.Domain.Identity;
using DocViet.SharedKernel;
using Microsoft.Extensions.Logging;

namespace DocViet.Application.Identity.Commands.RefreshSession;

/// <summary>
/// Explicitly manages transaction boundaries so token family revocation on
/// reuse detection or banned user rejection is ALWAYS committed even when
/// returning a failure Result.
/// </summary>
public sealed record RefreshSessionCommand(
    string? RawRefreshToken,
    string? UserAgent,
    string? RemoteIpAddress) : IRequest<Result<AuthSessionDto>>;

public sealed class RefreshSessionHandler
    : IRequestHandler<RefreshSessionCommand, Result<AuthSessionDto>>
{
    private readonly IRefreshTokenRepository _refreshTokenRepository;
    private readonly IUserRepository _userRepository;
    private readonly ITokenService _tokenService;
    private readonly IUnitOfWork _unitOfWork;
    private readonly IClock _clock;
    private readonly ILogger<RefreshSessionHandler> _logger;

    public RefreshSessionHandler(
        IRefreshTokenRepository refreshTokenRepository,
        IUserRepository userRepository,
        ITokenService tokenService,
        IUnitOfWork unitOfWork,
        IClock clock,
        ILogger<RefreshSessionHandler> logger)
    {
        ArgumentNullException.ThrowIfNull(refreshTokenRepository);
        ArgumentNullException.ThrowIfNull(userRepository);
        ArgumentNullException.ThrowIfNull(tokenService);
        ArgumentNullException.ThrowIfNull(unitOfWork);
        ArgumentNullException.ThrowIfNull(clock);
        ArgumentNullException.ThrowIfNull(logger);

        _refreshTokenRepository = refreshTokenRepository;
        _userRepository = userRepository;
        _tokenService = tokenService;
        _unitOfWork = unitOfWork;
        _clock = clock;
        _logger = logger;
    }

    public async Task<Result<AuthSessionDto>> Handle(
        RefreshSessionCommand request,
        CancellationToken cancellationToken)
    {
        ArgumentNullException.ThrowIfNull(request);

        if (string.IsNullOrWhiteSpace(request.RawRefreshToken))
        {
            return Result.Failure<AuthSessionDto>(IdentityErrors.AuthRequired);
        }

        DateTimeOffset now = _clock.UtcNow;
        string tokenHash = _tokenService.ComputeSha256Hex(request.RawRefreshToken.Trim());
        Guid? detectedFamilyId = null;
        Guid? detectedUserId = null;
        Guid? detectedTokenId = null;

        await _unitOfWork.BeginTransactionAsync(cancellationToken).ConfigureAwait(false);
        try
        {
            RefreshToken? existingToken = await _refreshTokenRepository
                .GetByTokenHashAsync(tokenHash, cancellationToken)
                .ConfigureAwait(false);

            if (existingToken is null)
            {
                await _unitOfWork.RollbackTransactionAsync(cancellationToken).ConfigureAwait(false);
                return Result.Failure<AuthSessionDto>(IdentityErrors.AuthRequired);
            }

            detectedFamilyId = existingToken.TokenFamilyId;
            detectedUserId = existingToken.UserId;
            detectedTokenId = existingToken.Id;

            if (existingToken.IsReused())
            {
                int revokedCount = await _refreshTokenRepository
                    .RevokeFamilyAsync(existingToken.TokenFamilyId, "ReuseDetected", now, cancellationToken)
                    .ConfigureAwait(false);

                await _unitOfWork.SaveChangesAsync(cancellationToken).ConfigureAwait(false);
                await _unitOfWork.CommitTransactionAsync(cancellationToken).ConfigureAwait(false);

                IdentityLogMessages.RefreshTokenReuseDetected(
                    _logger,
                    existingToken.UserId,
                    existingToken.TokenFamilyId,
                    existingToken.Id,
                    revokedCount);

                return Result.Failure<AuthSessionDto>(IdentityErrors.TokenReused);
            }

            if (existingToken.IsExpired(now))
            {
                await _unitOfWork.RollbackTransactionAsync(cancellationToken).ConfigureAwait(false);
                return Result.Failure<AuthSessionDto>(IdentityErrors.TokenExpired);
            }

            User? user = await _userRepository
                .GetByIdAsync(existingToken.UserId, cancellationToken)
                .ConfigureAwait(false);

            if (user is null)
            {
                await _unitOfWork.RollbackTransactionAsync(cancellationToken).ConfigureAwait(false);
                return Result.Failure<AuthSessionDto>(IdentityErrors.AuthRequired);
            }

            Result authCheck = user.EnsureCanAuthenticate();
            if (authCheck.IsFailure)
            {
                await _refreshTokenRepository
                    .RevokeFamilyAsync(existingToken.TokenFamilyId, "UserBanned", now, cancellationToken)
                    .ConfigureAwait(false);

                await _unitOfWork.SaveChangesAsync(cancellationToken).ConfigureAwait(false);
                await _unitOfWork.CommitTransactionAsync(cancellationToken).ConfigureAwait(false);

                IdentityLogMessages.BannedUserAuthenticationRejected(_logger, user.Id);
                return Result.Failure<AuthSessionDto>(authCheck.Error);
            }

            RefreshTokenPair nextPair = _tokenService.GenerateRefreshToken(now);
            string deviceHash = _tokenService.ComputeDeviceFingerprintHash(
                request.UserAgent,
                request.RemoteIpAddress);

            RefreshToken rotatedToken = RefreshToken.CreateRotated(
                existingToken,
                nextPair.TokenHash,
                deviceHash,
                now,
                nextPair.ExpiresAtUtc);

            await _refreshTokenRepository.AddAsync(rotatedToken, cancellationToken).ConfigureAwait(false);
            await _unitOfWork.SaveChangesAsync(cancellationToken).ConfigureAwait(false);
            await _unitOfWork.CommitTransactionAsync(cancellationToken).ConfigureAwait(false);

            AccessTokenResult accessToken = _tokenService.GenerateAccessToken(user, now);

            return Result.Success(new AuthSessionDto(
                accessToken.Token,
                accessToken.ExpiresAtUtc,
                nextPair.RawToken,
                nextPair.ExpiresAtUtc,
                AuthUserDto.FromDomain(user)));
        }
        catch (ConcurrencyException)
        {
            await _unitOfWork.RollbackTransactionAsync(CancellationToken.None).ConfigureAwait(false);

            if (detectedFamilyId.HasValue && detectedUserId.HasValue && detectedTokenId.HasValue)
            {
                await RevokeFamilyInNewTransactionAsync(
                    detectedUserId.Value,
                    detectedFamilyId.Value,
                    detectedTokenId.Value,
                    now,
                    cancellationToken).ConfigureAwait(false);
            }

            return Result.Failure<AuthSessionDto>(IdentityErrors.TokenReused);
        }
        catch
        {
            await _unitOfWork.RollbackTransactionAsync(CancellationToken.None).ConfigureAwait(false);
            throw;
        }
    }

    private async Task RevokeFamilyInNewTransactionAsync(
        Guid userId,
        Guid tokenFamilyId,
        Guid reusedTokenId,
        DateTimeOffset now,
        CancellationToken cancellationToken)
    {
        await _unitOfWork.BeginTransactionAsync(cancellationToken).ConfigureAwait(false);
        try
        {
            int revokedCount = await _refreshTokenRepository
                .RevokeFamilyAsync(tokenFamilyId, "ConcurrentReuseDetected", now, cancellationToken)
                .ConfigureAwait(false);

            await _unitOfWork.CommitTransactionAsync(cancellationToken).ConfigureAwait(false);

            IdentityLogMessages.RefreshTokenReuseDetected(
                _logger,
                userId,
                tokenFamilyId,
                reusedTokenId,
                revokedCount);
        }
        catch
        {
            await _unitOfWork.RollbackTransactionAsync(CancellationToken.None).ConfigureAwait(false);
            throw;
        }
    }
}
