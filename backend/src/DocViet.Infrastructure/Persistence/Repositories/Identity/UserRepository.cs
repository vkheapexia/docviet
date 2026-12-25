using DocViet.Domain.Identity;
using Microsoft.EntityFrameworkCore;

namespace DocViet.Infrastructure.Persistence.Repositories.Identity;

internal sealed class UserRepository : IUserRepository
{
    private readonly AppDbContext _dbContext;

    public UserRepository(AppDbContext dbContext)
    {
        ArgumentNullException.ThrowIfNull(dbContext);
        _dbContext = dbContext;
    }

    public Task<User?> GetByIdAsync(Guid userId, CancellationToken cancellationToken = default) =>
        _dbContext.Users
            .Include(u => u.Roles)
            .Include(u => u.ExternalLogins)
            .SingleOrDefaultAsync(u => u.Id == userId, cancellationToken);

    public Task<User?> GetByExternalLoginAsync(
        string provider,
        string providerKey,
        CancellationToken cancellationToken = default)
    {
        string normalizedProvider = OAuthProviders.Normalize(provider);
        string trimmedKey = providerKey.Trim();

        return _dbContext.Users
            .Include(u => u.Roles)
            .Include(u => u.ExternalLogins)
            .SingleOrDefaultAsync(
                u => u.ExternalLogins.Any(e =>
                    e.Provider == normalizedProvider && e.ProviderKey == trimmedKey),
                cancellationToken);
    }

    public Task<User?> GetByNormalizedEmailAsync(
        string normalizedEmail,
        CancellationToken cancellationToken = default) =>
        _dbContext.Users
            .Include(u => u.Roles)
            .Include(u => u.ExternalLogins)
            .SingleOrDefaultAsync(u => u.NormalizedEmail == normalizedEmail, cancellationToken);

    public Task AddAsync(User user, CancellationToken cancellationToken = default)
    {
        ArgumentNullException.ThrowIfNull(user);
        return _dbContext.Users.AddAsync(user, cancellationToken).AsTask();
    }
}
