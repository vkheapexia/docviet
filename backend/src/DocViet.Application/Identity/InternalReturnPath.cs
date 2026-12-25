using DocViet.Domain.Identity;

namespace DocViet.Application.Identity;

public static class InternalReturnPath
{
    public static string? Sanitize(string? rawTarget)
    {
        if (string.IsNullOrWhiteSpace(rawTarget))
        {
            return null;
        }

        string trimmed = rawTarget.Trim();
        if (trimmed.Length > OAuthTransaction.MaxReturnToLength ||
            !trimmed.StartsWith('/') ||
            trimmed.StartsWith("//", StringComparison.Ordinal) ||
            trimmed.Contains('\\', StringComparison.Ordinal))
        {
            return null;
        }

        foreach (char c in trimmed)
        {
            if (char.IsControl(c))
            {
                return null;
            }
        }

        if (!Uri.TryCreate(trimmed, UriKind.Relative, out _))
        {
            return null;
        }

        int queryIndex = trimmed.IndexOfAny(['?', '#']);
        string pathOnly = queryIndex >= 0 ? trimmed[..queryIndex] : trimmed;

        if (string.Equals(pathOnly, "/login", StringComparison.OrdinalIgnoreCase) ||
            string.Equals(pathOnly, "/auth/callback", StringComparison.OrdinalIgnoreCase))
        {
            return null;
        }

        return trimmed;
    }
}
