using DocViet.Domain.Identity;
using Microsoft.EntityFrameworkCore;

namespace DocViet.Infrastructure.Persistence.Repositories.Identity;

internal sealed class RefreshTokenRepository : IRefreshTokenRepository
{
    private readonly AppDbContext _dbContext;

    public RefreshTokenRepository(AppDbContext dbContext)
    {
        ArgumentNullException.ThrowIfNull(dbContext);
        _dbContext = dbContext;
    }

    public Task<RefreshToken?> GetByTokenHashAsync(
        string tokenHash,
        CancellationToken cancellationToken = default) =>
        _dbContext.RefreshTokens
            .SingleOrDefaultAsync(t => t.TokenHash == tokenHash, cancellationToken);

    public Task AddAsync(RefreshToken refreshToken, CancellationToken cancellationToken = default)
    {
        ArgumentNullException.ThrowIfNull(refreshToken);
        return _dbContext.RefreshTokens.AddAsync(refreshToken, cancellationToken).AsTask();
    }

    public Task<int> RevokeFamilyAsync(
        Guid tokenFamilyId,
        string reason,
        DateTimeOffset revokedAtUtc,
        CancellationToken cancellationToken = default) =>
        _dbContext.RefreshTokens
            .Where(t => t.TokenFamilyId == tokenFamilyId && t.RevokedAtUtc == null)
            .ExecuteUpdateAsync(
                setters => setters
                    .SetProperty(t => t.RevokedAtUtc, revokedAtUtc)
                    .SetProperty(t => t.RevocationReason, reason),
                cancellationToken);

    public Task<int> RevokeAllForUserAsync(
        Guid userId,
        string reason,
        DateTimeOffset revokedAtUtc,
        CancellationToken cancellationToken = default) =>
        _dbContext.RefreshTokens
            .Where(t => t.UserId == userId && t.RevokedAtUtc == null)
            .ExecuteUpdateAsync(
                setters => setters
                    .SetProperty(t => t.RevokedAtUtc, revokedAtUtc)
                    .SetProperty(t => t.RevocationReason, reason),
                cancellationToken);
}
