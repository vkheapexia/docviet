using DocViet.SharedKernel;

namespace DocViet.Domain.Identity;

public sealed class ExternalLogin : Entity<Guid>
{
    private ExternalLogin()
    {
        Provider = string.Empty;
        ProviderKey = string.Empty;
    }

    internal ExternalLogin(
        Guid id,
        Guid userId,
        string provider,
        string providerKey,
        string? providerEmail,
        DateTimeOffset createdAtUtc)
        : base(id)
    {
        if (id == Guid.Empty)
        {
            throw new ArgumentException("ExternalLogin id must not be empty.", nameof(id));
        }

        if (userId == Guid.Empty)
        {
            throw new ArgumentException("UserId must not be empty.", nameof(userId));
        }

        ArgumentException.ThrowIfNullOrWhiteSpace(providerKey);

        UserId = userId;
        Provider = OAuthProviders.Normalize(provider);
        ProviderKey = providerKey.Trim();
        ProviderEmail = string.IsNullOrWhiteSpace(providerEmail) ? null : providerEmail.Trim();
        CreatedAtUtc = createdAtUtc;
    }

    public Guid UserId { get; private set; }

    public string Provider { get; private set; }

    public string ProviderKey { get; private set; }

    public string? ProviderEmail { get; private set; }

    public DateTimeOffset CreatedAtUtc { get; private set; }
}
