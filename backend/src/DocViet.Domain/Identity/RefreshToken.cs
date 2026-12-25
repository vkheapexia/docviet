using DocViet.SharedKernel;

namespace DocViet.Domain.Identity;

public sealed class RefreshToken : Entity<Guid>
{
    public const int HashHexLength = 64;
    public const int MaxRevocationReasonLength = 64;

    private RefreshToken()
    {
        TokenHash = string.Empty;
        DeviceFingerprintHash = string.Empty;
    }

    private RefreshToken(
        Guid id,
        Guid userId,
        Guid tokenFamilyId,
        string tokenHash,
        string deviceFingerprintHash,
        DateTimeOffset createdAtUtc,
        DateTimeOffset expiresAtUtc)
        : base(id)
    {
        if (userId == Guid.Empty)
        {
            throw new ArgumentException("UserId must not be empty.", nameof(userId));
        }

        if (tokenFamilyId == Guid.Empty)
        {
            throw new ArgumentException("TokenFamilyId must not be empty.", nameof(tokenFamilyId));
        }

        ValidateSha256Hex(tokenHash, nameof(tokenHash));
        ValidateSha256Hex(deviceFingerprintHash, nameof(deviceFingerprintHash));

        if (expiresAtUtc <= createdAtUtc)
        {
            throw new ArgumentException("Refresh token expiry must be in the future.", nameof(expiresAtUtc));
        }

        UserId = userId;
        TokenFamilyId = tokenFamilyId;
        TokenHash = tokenHash;
        DeviceFingerprintHash = deviceFingerprintHash;
        CreatedAtUtc = createdAtUtc;
        ExpiresAtUtc = expiresAtUtc;
    }

    public Guid UserId { get; private set; }

    public Guid TokenFamilyId { get; private set; }

    public string TokenHash { get; private set; }

    public string DeviceFingerprintHash { get; private set; }

    public DateTimeOffset CreatedAtUtc { get; private set; }

    public DateTimeOffset ExpiresAtUtc { get; private set; }

    public DateTimeOffset? RevokedAtUtc { get; private set; }

    public Guid? ReplacedByTokenId { get; private set; }

    public string? RevocationReason { get; private set; }

    public bool IsRevoked => RevokedAtUtc.HasValue;

    public bool IsExpired(DateTimeOffset utcNow) => utcNow >= ExpiresAtUtc;

    public bool IsActive(DateTimeOffset utcNow) => !IsRevoked && !IsExpired(utcNow);

    public bool IsReused() => IsRevoked;

    public static RefreshToken CreateNewFamily(
        Guid userId,
        string tokenHash,
        string deviceFingerprintHash,
        DateTimeOffset createdAtUtc,
        DateTimeOffset expiresAtUtc) =>
        new(
            Guid.CreateVersion7(),
            userId,
            Guid.CreateVersion7(),
            tokenHash,
            deviceFingerprintHash,
            createdAtUtc,
            expiresAtUtc);

    public static RefreshToken CreateRotated(
        RefreshToken previousToken,
        string newTokenHash,
        string deviceFingerprintHash,
        DateTimeOffset createdAtUtc,
        DateTimeOffset expiresAtUtc)
    {
        ArgumentNullException.ThrowIfNull(previousToken);

        if (!previousToken.IsActive(createdAtUtc))
        {
            throw new DomainException(IdentityErrors.TokenReused);
        }

        var replacement = new RefreshToken(
            Guid.CreateVersion7(),
            previousToken.UserId,
            previousToken.TokenFamilyId,
            newTokenHash,
            deviceFingerprintHash,
            createdAtUtc,
            expiresAtUtc);

        previousToken.MarkRotated(replacement.Id, createdAtUtc);
        return replacement;
    }

    public void MarkRotated(Guid replacedByTokenId, DateTimeOffset utcNow)
    {
        if (replacedByTokenId == Guid.Empty)
        {
            throw new ArgumentException("ReplacedByTokenId must not be empty.", nameof(replacedByTokenId));
        }

        if (IsRevoked)
        {
            throw new DomainException(IdentityErrors.TokenReused);
        }

        ReplacedByTokenId = replacedByTokenId;
        RevokedAtUtc = utcNow;
        RevocationReason = "Rotated";
    }

    public void Revoke(string reason, DateTimeOffset utcNow)
    {
        ArgumentException.ThrowIfNullOrWhiteSpace(reason);

        if (IsRevoked)
        {
            return;
        }

        string trimmed = reason.Trim();
        RevokedAtUtc = utcNow;
        RevocationReason = trimmed.Length <= MaxRevocationReasonLength
            ? trimmed
            : trimmed[..MaxRevocationReasonLength];
    }

    private static void ValidateSha256Hex(string value, string paramName)
    {
        ArgumentException.ThrowIfNullOrWhiteSpace(value, paramName);

        if (value.Length != HashHexLength)
        {
            throw new ArgumentException("Expected a 64-character SHA-256 hex digest.", paramName);
        }
    }
}
