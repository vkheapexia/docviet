namespace DocViet.Domain.Identity;

public interface IRefreshTokenRepository
{
    Task<RefreshToken?> GetByTokenHashAsync(
        string tokenHash,
        CancellationToken cancellationToken = default);

    Task AddAsync(RefreshToken refreshToken, CancellationToken cancellationToken = default);

    Task<int> RevokeFamilyAsync(
        Guid tokenFamilyId,
        string reason,
        DateTimeOffset revokedAtUtc,
        CancellationToken cancellationToken = default);

    Task<int> RevokeAllForUserAsync(
        Guid userId,
        string reason,
        DateTimeOffset revokedAtUtc,
        CancellationToken cancellationToken = default);
}
