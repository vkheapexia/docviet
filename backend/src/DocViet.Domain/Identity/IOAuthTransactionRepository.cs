namespace DocViet.Domain.Identity;

public interface IOAuthTransactionRepository
{
    Task<OAuthTransaction?> GetByStateHashAsync(
        string stateHash,
        CancellationToken cancellationToken = default);

    Task AddAsync(OAuthTransaction transaction, CancellationToken cancellationToken = default);

    Task<int> DeleteExpiredAsync(
        DateTimeOffset olderThanUtc,
        CancellationToken cancellationToken = default);
}
