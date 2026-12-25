using System.ComponentModel.DataAnnotations;

namespace DocViet.Infrastructure.Options;

public sealed class AuthOptions
{
    public const string SectionName = "Auth";

    [Required]
    public Uri? FrontendBaseUrl { get; init; }

    public bool CookieSecure { get; init; } = true;

    [Required]
    [MinLength(1)]
    public string RefreshCookieName { get; init; } = "dv_refresh";

    [Required]
    [MinLength(1)]
    public string OAuthTransactionCookieName { get; init; } = "dv_oauth_tx";
}
