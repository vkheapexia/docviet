using DocViet.Application.Abstractions;
using DocViet.Application.Abstractions.Messaging;
using DocViet.Domain.Identity;
using DocViet.SharedKernel;
using Microsoft.Extensions.Logging;

namespace DocViet.Application.Identity.Commands.Logout;

public sealed record LogoutCommand(string? RawRefreshToken) : ICommand;

public sealed class LogoutHandler : IRequestHandler<LogoutCommand, Result>
{
    private readonly IRefreshTokenRepository _refreshTokenRepository;
    private readonly ITokenService _tokenService;
    private readonly IClock _clock;
    private readonly ILogger<LogoutHandler> _logger;

    public LogoutHandler(
        IRefreshTokenRepository refreshTokenRepository,
        ITokenService tokenService,
        IClock clock,
        ILogger<LogoutHandler> logger)
    {
        ArgumentNullException.ThrowIfNull(refreshTokenRepository);
        ArgumentNullException.ThrowIfNull(tokenService);
        ArgumentNullException.ThrowIfNull(clock);
        ArgumentNullException.ThrowIfNull(logger);

        _refreshTokenRepository = refreshTokenRepository;
        _tokenService = tokenService;
        _clock = clock;
        _logger = logger;
    }

    public async Task<Result> Handle(LogoutCommand request, CancellationToken cancellationToken)
    {
        ArgumentNullException.ThrowIfNull(request);

        if (string.IsNullOrWhiteSpace(request.RawRefreshToken))
        {
            return Result.Success();
        }

        string tokenHash = _tokenService.ComputeSha256Hex(request.RawRefreshToken.Trim());
        RefreshToken? existingToken = await _refreshTokenRepository
            .GetByTokenHashAsync(tokenHash, cancellationToken)
            .ConfigureAwait(false);

        if (existingToken is null)
        {
            return Result.Success();
        }

        int revokedCount = await _refreshTokenRepository
            .RevokeFamilyAsync(existingToken.TokenFamilyId, "Logout", _clock.UtcNow, cancellationToken)
            .ConfigureAwait(false);

        IdentityLogMessages.UserLoggedOut(
            _logger,
            existingToken.UserId,
            existingToken.TokenFamilyId,
            revokedCount);

        return Result.Success();
    }
}
