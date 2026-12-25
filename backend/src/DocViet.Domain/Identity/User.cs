using System.Text;
using DocViet.Domain.Events;
using DocViet.SharedKernel;

namespace DocViet.Domain.Identity;

public sealed class User : AggregateRoot<Guid>
{
    public const int MaxEmailLength = 256;
    public const int MaxDisplayNameLength = 100;

    private readonly List<UserRole> _roles = [];
    private readonly List<ExternalLogin> _externalLogins = [];

    private User()
    {
        Email = string.Empty;
        NormalizedEmail = string.Empty;
        DisplayName = string.Empty;
    }

    private User(
        Guid id,
        string email,
        string displayName,
        Uri? avatarUrl,
        DateTimeOffset createdAtUtc)
        : base(id, createdAtUtc)
    {
        Email = email;
        NormalizedEmail = NormalizeEmail(email);
        DisplayName = displayName;
        AvatarUrl = avatarUrl;
        Status = UserStatus.Active;
        SecurityStamp = Guid.CreateVersion7();
    }

    public string Email { get; private set; }

    public string NormalizedEmail { get; private set; }

    public string DisplayName { get; private set; }

    public Uri? AvatarUrl { get; private set; }

    public UserStatus Status { get; private set; }

    public Guid SecurityStamp { get; private set; }

    public DateTimeOffset? AgeConfirmedAtUtc { get; private set; }

    public IReadOnlyCollection<UserRole> Roles => _roles.AsReadOnly();

    public IReadOnlyCollection<ExternalLogin> ExternalLogins => _externalLogins.AsReadOnly();

    public static User CreateFromExternalLogin(
        string email,
        string displayName,
        Uri? avatarUrl,
        string provider,
        string providerKey,
        DateTimeOffset utcNow)
    {
        string sanitizedEmail = ValidateEmail(email);
        string sanitizedName = SanitizeDisplayName(displayName, sanitizedEmail);
        Uri? sanitizedAvatar = SanitizeAvatarUrl(avatarUrl);
        string normalizedProvider = OAuthProviders.Normalize(provider);

        var user = new User(
            Guid.CreateVersion7(),
            sanitizedEmail,
            sanitizedName,
            sanitizedAvatar,
            utcNow);

        user._roles.Add(new UserRole(user.Id, AppRoles.Reader, utcNow));
        user._externalLogins.Add(new ExternalLogin(
            Guid.CreateVersion7(),
            user.Id,
            normalizedProvider,
            providerKey,
            sanitizedEmail,
            utcNow));

        user.RaiseDomainEvent(new UserRegisteredEvent(
            Guid.CreateVersion7(),
            user.Id,
            normalizedProvider,
            utcNow));

        return user;
    }

    public static string NormalizeEmail(string email)
    {
        ArgumentException.ThrowIfNullOrWhiteSpace(email);
        return email.Trim().Normalize(NormalizationForm.FormC).ToUpperInvariant();
    }

    public Result EnsureCanAuthenticate() =>
        Status == UserStatus.Active
            ? Result.Success()
            : Result.Failure(IdentityErrors.UserBanned);

    public bool HasRole(string role) =>
        !string.IsNullOrWhiteSpace(role) &&
        _roles.Any(r => string.Equals(r.Role, role.Trim(), StringComparison.OrdinalIgnoreCase));

    public bool HasPrivilegedRole() =>
        _roles.Any(r => AppRoles.IsPrivileged(r.Role));

    public IReadOnlyList<string> GetRoleNames() =>
        _roles.Select(r => r.Role).ToArray();

    public void AddRole(string role, DateTimeOffset utcNow)
    {
        string normalized = AppRoles.Normalize(role);
        if (HasRole(normalized))
        {
            return;
        }

        _roles.Add(new UserRole(Id, normalized, utcNow));
        MarkUpdated(utcNow);
    }

    public void LinkExternalLogin(
        string provider,
        string providerKey,
        string? providerEmail,
        DateTimeOffset utcNow)
    {
        string normalizedProvider = OAuthProviders.Normalize(provider);
        ArgumentException.ThrowIfNullOrWhiteSpace(providerKey);
        string trimmedKey = providerKey.Trim();

        bool alreadyLinked = _externalLogins.Any(login =>
            string.Equals(login.Provider, normalizedProvider, StringComparison.OrdinalIgnoreCase) &&
            string.Equals(login.ProviderKey, trimmedKey, StringComparison.Ordinal));

        if (alreadyLinked)
        {
            return;
        }

        _externalLogins.Add(new ExternalLogin(
            Guid.CreateVersion7(),
            Id,
            normalizedProvider,
            trimmedKey,
            providerEmail,
            utcNow));
        MarkUpdated(utcNow);
    }

    public void SyncExternalProfile(string? displayName, Uri? avatarUrl, DateTimeOffset utcNow)
    {
        bool changed = false;

        if (string.IsNullOrWhiteSpace(DisplayName) && !string.IsNullOrWhiteSpace(displayName))
        {
            DisplayName = SanitizeDisplayName(displayName, Email);
            changed = true;
        }

        Uri? sanitizedAvatar = SanitizeAvatarUrl(avatarUrl);
        if (AvatarUrl is null && sanitizedAvatar is not null)
        {
            AvatarUrl = sanitizedAvatar;
            changed = true;
        }

        if (changed)
        {
            MarkUpdated(utcNow);
        }
    }

    public void RotateSecurityStamp(DateTimeOffset utcNow)
    {
        SecurityStamp = Guid.CreateVersion7();
        MarkUpdated(utcNow);
    }

    public void Ban(DateTimeOffset utcNow)
    {
        if (Status == UserStatus.Banned)
        {
            return;
        }

        Status = UserStatus.Banned;
        SecurityStamp = Guid.CreateVersion7();
        MarkUpdated(utcNow);
    }

    public void Unban(DateTimeOffset utcNow)
    {
        if (Status == UserStatus.Active)
        {
            return;
        }

        Status = UserStatus.Active;
        SecurityStamp = Guid.CreateVersion7();
        MarkUpdated(utcNow);
    }

    private static string ValidateEmail(string email)
    {
        ArgumentException.ThrowIfNullOrWhiteSpace(email);
        string trimmed = email.Trim().Normalize(NormalizationForm.FormC);

        if (trimmed.Length > MaxEmailLength || !trimmed.Contains('@', StringComparison.Ordinal))
        {
            throw new DomainException(Error.Validation("USER_EMAIL_INVALID"));
        }

        return trimmed;
    }

    private static string SanitizeDisplayName(string? displayName, string fallbackEmail)
    {
        string candidate = string.IsNullOrWhiteSpace(displayName)
            ? fallbackEmail.Split('@')[0]
            : displayName;

        string normalized = candidate.Trim().Normalize(NormalizationForm.FormC);
        if (normalized.Length == 0)
        {
            normalized = "Reader";
        }

        return normalized.Length <= MaxDisplayNameLength
            ? normalized
            : normalized[..MaxDisplayNameLength];
    }

    private static Uri? SanitizeAvatarUrl(Uri? avatarUrl)
    {
        if (avatarUrl is null || !avatarUrl.IsAbsoluteUri)
        {
            return null;
        }

        return string.Equals(avatarUrl.Scheme, Uri.UriSchemeHttps, StringComparison.OrdinalIgnoreCase)
            ? avatarUrl
            : null;
    }
}
