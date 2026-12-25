namespace DocViet.Domain.Identity;

public static class AppRoles
{
    public const string Reader = "Reader";
    public const string VipReader = "VipReader";
    public const string Creator = "Creator";
    public const string Admin = "Admin";

    private static readonly HashSet<string> _all = new(StringComparer.OrdinalIgnoreCase)
    {
        Reader,
        VipReader,
        Creator,
        Admin,
    };

    public static IReadOnlySet<string> All => _all;

    public static bool IsValid(string? role) =>
        !string.IsNullOrWhiteSpace(role) && _all.Contains(role.Trim());

    public static string Normalize(string role)
    {
        ArgumentException.ThrowIfNullOrWhiteSpace(role);

        string trimmed = role.Trim();
        if (string.Equals(trimmed, Reader, StringComparison.OrdinalIgnoreCase))
        {
            return Reader;
        }

        if (string.Equals(trimmed, VipReader, StringComparison.OrdinalIgnoreCase))
        {
            return VipReader;
        }

        if (string.Equals(trimmed, Creator, StringComparison.OrdinalIgnoreCase))
        {
            return Creator;
        }

        if (string.Equals(trimmed, Admin, StringComparison.OrdinalIgnoreCase))
        {
            return Admin;
        }

        throw new ArgumentOutOfRangeException(nameof(role), role, "Unsupported DocViet application role.");
    }

    public static bool IsPrivileged(string? role) =>
        string.Equals(role, Creator, StringComparison.OrdinalIgnoreCase) ||
        string.Equals(role, Admin, StringComparison.OrdinalIgnoreCase);
}
