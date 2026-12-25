using DocViet.SharedKernel;

namespace DocViet.Domain.Identity;

public sealed class OAuthTransaction : Entity<Guid>
{
    public const int MaxReturnToLength = 512;

    private OAuthTransaction()
    {
        Provider = string.Empty;
        StateHash = string.Empty;
        CookieBindingHash = string.Empty;
        CodeVerifierProtected = string.Empty;
        Nonce = string.Empty;
    }

    private OAuthTransaction(
        Guid id,
        string provider,
        string stateHash,
        string cookieBindingHash,
        string codeVerifierProtected,
        string nonce,
        string? returnTo,
        DateTimeOffset createdAtUtc,
        DateTimeOffset expiresAtUtc)
        : base(id)
    {
        ArgumentException.ThrowIfNullOrWhiteSpace(stateHash);
        ArgumentException.ThrowIfNullOrWhiteSpace(cookieBindingHash);
        ArgumentException.ThrowIfNullOrWhiteSpace(codeVerifierProtected);
        ArgumentException.ThrowIfNullOrWhiteSpace(nonce);

        if (expiresAtUtc <= createdAtUtc)
        {
            throw new ArgumentException("OAuth transaction expiry must be in the future.", nameof(expiresAtUtc));
        }

        Provider = OAuthProviders.Normalize(provider);
        StateHash = stateHash;
        CookieBindingHash = cookieBindingHash;
        CodeVerifierProtected = codeVerifierProtected;
        Nonce = nonce;
        ReturnTo = string.IsNullOrWhiteSpace(returnTo) ? null : returnTo.Trim();
        CreatedAtUtc = createdAtUtc;
        ExpiresAtUtc = expiresAtUtc;
    }

    public string Provider { get; private set; }

    public string StateHash { get; private set; }

    public string CookieBindingHash { get; private set; }

    public string CodeVerifierProtected { get; private set; }

    public string Nonce { get; private set; }

    public string? ReturnTo { get; private set; }

    public DateTimeOffset CreatedAtUtc { get; private set; }

    public DateTimeOffset ExpiresAtUtc { get; private set; }

    public DateTimeOffset? ConsumedAtUtc { get; private set; }

    public bool IsConsumed => ConsumedAtUtc.HasValue;

    public bool IsExpired(DateTimeOffset utcNow) => utcNow >= ExpiresAtUtc;

    public bool CanConsume(DateTimeOffset utcNow) => !IsConsumed && !IsExpired(utcNow);

    public static OAuthTransaction Create(
        string provider,
        string stateHash,
        string cookieBindingHash,
        string codeVerifierProtected,
        string nonce,
        string? returnTo,
        DateTimeOffset createdAtUtc,
        DateTimeOffset expiresAtUtc) =>
        new(
            Guid.CreateVersion7(),
            provider,
            stateHash,
            cookieBindingHash,
            codeVerifierProtected,
            nonce,
            returnTo,
            createdAtUtc,
            expiresAtUtc);

    public void MarkConsumed(DateTimeOffset utcNow)
    {
        if (!CanConsume(utcNow))
        {
            throw new DomainException(IdentityErrors.OAuthStateInvalid);
        }

        ConsumedAtUtc = utcNow;
    }
}
