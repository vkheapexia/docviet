using System.Globalization;

namespace DocViet.Api.Logging;

public static class SensitiveDataRedactor
{
    public const string RedactedPlaceholder = "[REDACTED]";

    private static readonly string[] _sensitiveKeyFragments =
    [
        "password",
        "passwd",
        "pwd",
        "secret",
        "token",
        "cookie",
        "authorization",
        "apikey",
        "signingkey",
        "connectionstring",
        "privatekey",
        "chaptercontent",
        "credential",
        "passphrase",
        "bearer",
        "codeverifier",
        "idtoken",
        "clientsecret",
    ];

    public static bool IsSensitiveKey(string? propertyName)
    {
        if (string.IsNullOrWhiteSpace(propertyName))
        {
            return false;
        }

        string normalized = NormalizeKey(propertyName);
        foreach (string fragment in _sensitiveKeyFragments)
        {
            if (normalized.Contains(fragment, StringComparison.Ordinal))
            {
                return true;
            }
        }

        return false;
    }

    public static bool IsEmailKey(string? propertyName)
    {
        if (string.IsNullOrWhiteSpace(propertyName))
        {
            return false;
        }

        string normalized = NormalizeKey(propertyName);
        return normalized.Contains("email", StringComparison.Ordinal);
    }

    public static string MaskEmail(string? rawEmail)
    {
        if (string.IsNullOrWhiteSpace(rawEmail))
        {
            return RedactedPlaceholder;
        }

        string trimmed = rawEmail.Trim();
        int atIndex = trimmed.IndexOf('@', StringComparison.Ordinal);
        if (atIndex <= 0 || atIndex == trimmed.Length - 1)
        {
            return RedactedPlaceholder;
        }

        string localPart = trimmed[..atIndex];
        string domainPart = trimmed[(atIndex + 1)..];
        char firstChar = localPart[0];

        return string.Create(CultureInfo.InvariantCulture, $"{firstChar}***@{domainPart}");
    }

    private static string NormalizeKey(string propertyName)
    {
        Span<char> buffer = propertyName.Length <= 128
            ? stackalloc char[propertyName.Length]
            : new char[propertyName.Length];

        int count = 0;
        foreach (char c in propertyName)
        {
            if (char.IsLetterOrDigit(c))
            {
                buffer[count++] = char.ToLowerInvariant(c);
            }
        }

        return new string(buffer[..count]);
    }
}
