namespace DocViet.Infrastructure.Options;

public sealed class CorsOptions
{
    public const string SectionName = "Cors";

    public string[] AllowedOrigins { get; init; } = [];

    public IReadOnlyList<string> GetNormalizedOrigins()
    {
        var origins = new List<string>();
        foreach (string entry in AllowedOrigins)
        {
            if (string.IsNullOrWhiteSpace(entry))
            {
                continue;
            }

            foreach (string part in entry.Split(',', StringSplitOptions.RemoveEmptyEntries | StringSplitOptions.TrimEntries))
            {
                if (Uri.TryCreate(part, UriKind.Absolute, out Uri? uri) &&
                    (string.Equals(uri.Scheme, Uri.UriSchemeHttp, StringComparison.OrdinalIgnoreCase) ||
                     string.Equals(uri.Scheme, Uri.UriSchemeHttps, StringComparison.OrdinalIgnoreCase)))
                {
                    origins.Add(uri.GetLeftPart(UriPartial.Authority));
                }
            }
        }

        return origins.Distinct(StringComparer.OrdinalIgnoreCase).ToArray();
    }
}
