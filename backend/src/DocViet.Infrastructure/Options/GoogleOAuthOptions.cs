using System.ComponentModel.DataAnnotations;

namespace DocViet.Infrastructure.Options;

public sealed class GoogleOAuthOptions
{
    public const string SectionName = "Auth:Google";

    [Required]
    [MinLength(1)]
    public string ClientId { get; init; } = string.Empty;

    [Required]
    [MinLength(1)]
    public string ClientSecret { get; init; } = string.Empty;

    [Required]
    public Uri? CallbackUri { get; init; }

    public Uri AuthorizationEndpoint { get; init; } =
        new("https://accounts.google.com/o/oauth2/v2/auth");

    public Uri TokenEndpoint { get; init; } =
        new("https://oauth2.googleapis.com/token");

    public Uri DiscoveryDocumentEndpoint { get; init; } =
        new("https://accounts.google.com/.well-known/openid-configuration");

    public string Issuer { get; init; } = "https://accounts.google.com";
}
