using DocViet.Domain.Identity;
using Microsoft.EntityFrameworkCore;

namespace DocViet.Infrastructure.Persistence.Repositories.Identity;

internal sealed class OAuthTransactionRepository : IOAuthTransactionRepository
{
    private readonly AppDbContext _dbContext;

    public OAuthTransactionRepository(AppDbContext dbContext)
    {
        ArgumentNullException.ThrowIfNull(dbContext);
        _dbContext = dbContext;
    }

    public Task<OAuthTransaction?> GetByStateHashAsync(
        string stateHash,
        CancellationToken cancellationToken = default) =>
        _dbContext.OAuthTransactions
            .SingleOrDefaultAsync(t => t.StateHash == stateHash, cancellationToken);

    public Task AddAsync(OAuthTransaction transaction, CancellationToken cancellationToken = default)
    {
        ArgumentNullException.ThrowIfNull(transaction);
        return _dbContext.OAuthTransactions.AddAsync(transaction, cancellationToken).AsTask();
    }

    public Task<int> DeleteExpiredAsync(
        DateTimeOffset olderThanUtc,
        CancellationToken cancellationToken = default) =>
        _dbContext.OAuthTransactions
            .Where(t => t.ExpiresAtUtc <= olderThanUtc)
            .ExecuteDeleteAsync(cancellationToken);
}
