namespace DocViet.Domain.Identity;

public static class OAuthProviders
{
    public const string Google = "google";
    public const string Facebook = "facebook";

    public static bool IsSupported(string? provider) =>
        string.Equals(provider?.Trim(), Google, StringComparison.OrdinalIgnoreCase) ||
        string.Equals(provider?.Trim(), Facebook, StringComparison.OrdinalIgnoreCase);

    public static string Normalize(string provider)
    {
        ArgumentException.ThrowIfNullOrWhiteSpace(provider);

        string trimmed = provider.Trim();
        if (string.Equals(trimmed, Google, StringComparison.OrdinalIgnoreCase))
        {
            return Google;
        }

        if (string.Equals(trimmed, Facebook, StringComparison.OrdinalIgnoreCase))
        {
            return Facebook;
        }

        throw new ArgumentOutOfRangeException(nameof(provider), provider, "Unsupported OAuth provider.");
    }
}
