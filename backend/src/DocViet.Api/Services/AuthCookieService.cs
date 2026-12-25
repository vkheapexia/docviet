using DocViet.Domain.Identity;
using DocViet.Infrastructure.Options;
using Microsoft.Extensions.Options;

namespace DocViet.Api.Services;

public interface IAuthCookieService
{
    void SetOAuthTransactionCookie(HttpContext httpContext, string bindingToken, DateTimeOffset expiresAtUtc);

    string? ReadOAuthTransactionCookie(HttpContext httpContext);

    void ClearOAuthTransactionCookie(HttpContext httpContext);

    void SetRefreshTokenCookie(HttpContext httpContext, string rawRefreshToken, DateTimeOffset expiresAtUtc);

    string? ReadRefreshTokenCookie(HttpContext httpContext);

    void ClearRefreshTokenCookie(HttpContext httpContext);

    bool ValidateCookieCsrf(HttpContext httpContext);

    Uri BuildFrontendCallbackUri(string? returnTo);

    Uri BuildFrontendLoginErrorUri(string errorCode);
}

internal sealed class AuthCookieService : IAuthCookieService
{
    public const string CsrfHeaderName = "X-DocViet-Csrf";
    private const string RefreshCookiePath = "/api/v1/auth";
    private const string OAuthCallbackCookiePath = "/api/v1/auth/google/callback";

    private readonly AuthOptions _authOptions;
    private readonly HashSet<string> _allowedOrigins;

    public AuthCookieService(
        IOptions<AuthOptions> authOptions,
        IOptions<CorsOptions> corsOptions)
    {
        ArgumentNullException.ThrowIfNull(authOptions);
        ArgumentNullException.ThrowIfNull(corsOptions);

        _authOptions = authOptions.Value;
        _allowedOrigins = new HashSet<string>(
            corsOptions.Value.GetNormalizedOrigins(),
            StringComparer.OrdinalIgnoreCase);
    }

    public void SetOAuthTransactionCookie(
        HttpContext httpContext,
        string bindingToken,
        DateTimeOffset expiresAtUtc)
    {
        ArgumentNullException.ThrowIfNull(httpContext);
        ArgumentException.ThrowIfNullOrWhiteSpace(bindingToken);

        httpContext.Response.Cookies.Append(
            _authOptions.OAuthTransactionCookieName,
            bindingToken,
            new CookieOptions
            {
                HttpOnly = true,
                Secure = _authOptions.CookieSecure,
                // Lax is required so top-level GET redirect back from Google includes the state cookie.
                SameSite = SameSiteMode.Lax,
                Path = OAuthCallbackCookiePath,
                Expires = expiresAtUtc,
                IsEssential = true,
            });
    }

    public string? ReadOAuthTransactionCookie(HttpContext httpContext)
    {
        ArgumentNullException.ThrowIfNull(httpContext);

        return httpContext.Request.Cookies.TryGetValue(_authOptions.OAuthTransactionCookieName, out string? value)
            ? value
            : null;
    }

    public void ClearOAuthTransactionCookie(HttpContext httpContext)
    {
        ArgumentNullException.ThrowIfNull(httpContext);

        httpContext.Response.Cookies.Delete(
            _authOptions.OAuthTransactionCookieName,
            new CookieOptions
            {
                HttpOnly = true,
                Secure = _authOptions.CookieSecure,
                SameSite = SameSiteMode.Lax,
                Path = OAuthCallbackCookiePath,
                IsEssential = true,
            });
    }

    public void SetRefreshTokenCookie(
        HttpContext httpContext,
        string rawRefreshToken,
        DateTimeOffset expiresAtUtc)
    {
        ArgumentNullException.ThrowIfNull(httpContext);
        ArgumentException.ThrowIfNullOrWhiteSpace(rawRefreshToken);

        httpContext.Response.Cookies.Append(
            _authOptions.RefreshCookieName,
            rawRefreshToken,
            new CookieOptions
            {
                HttpOnly = true,
                Secure = _authOptions.CookieSecure,
                SameSite = SameSiteMode.Strict,
                Path = RefreshCookiePath,
                Expires = expiresAtUtc,
                IsEssential = true,
            });
    }

    public string? ReadRefreshTokenCookie(HttpContext httpContext)
    {
        ArgumentNullException.ThrowIfNull(httpContext);

        return httpContext.Request.Cookies.TryGetValue(_authOptions.RefreshCookieName, out string? value)
            ? value
            : null;
    }

    public void ClearRefreshTokenCookie(HttpContext httpContext)
    {
        ArgumentNullException.ThrowIfNull(httpContext);

        httpContext.Response.Cookies.Delete(
            _authOptions.RefreshCookieName,
            new CookieOptions
            {
                HttpOnly = true,
                Secure = _authOptions.CookieSecure,
                SameSite = SameSiteMode.Strict,
                Path = RefreshCookiePath,
                IsEssential = true,
            });
    }

    public bool ValidateCookieCsrf(HttpContext httpContext)
    {
        ArgumentNullException.ThrowIfNull(httpContext);

        // 1. Require custom header so cross-site HTML forms cannot trigger cookie mutations.
        if (!httpContext.Request.Headers.TryGetValue(CsrfHeaderName, out var csrfHeader) ||
            string.IsNullOrWhiteSpace(csrfHeader.FirstOrDefault()))
        {
            return false;
        }

        // 2. Reject explicit cross-site fetches reported by modern browsers.
        if (httpContext.Request.Headers.TryGetValue("Sec-Fetch-Site", out var fetchSiteValues))
        {
            string? fetchSite = fetchSiteValues.FirstOrDefault();
            if (!string.IsNullOrWhiteSpace(fetchSite) &&
                !string.Equals(fetchSite, "same-origin", StringComparison.OrdinalIgnoreCase) &&
                !string.Equals(fetchSite, "same-site", StringComparison.OrdinalIgnoreCase) &&
                !string.Equals(fetchSite, "none", StringComparison.OrdinalIgnoreCase))
            {
                return false;
            }
        }

        // 3. When Origin is present, enforce exact match against allowed origins or API self-origin.
        if (httpContext.Request.Headers.TryGetValue("Origin", out var originValues))
        {
            string? origin = originValues.FirstOrDefault()?.Trim();
            if (string.IsNullOrWhiteSpace(origin))
            {
                return false;
            }

            if (IsAllowedOrigin(origin, httpContext))
            {
                return true;
            }

            return false;
        }

        return true;
    }

    public Uri BuildFrontendCallbackUri(string? returnTo)
    {
        Uri baseUri = GetFrontendBaseUri();
        var builder = new UriBuilder(new Uri(baseUri, "/auth/callback"));

        if (!string.IsNullOrWhiteSpace(returnTo))
        {
            builder.Query = $"returnTo={Uri.EscapeDataString(returnTo)}";
        }

        return builder.Uri;
    }

    public Uri BuildFrontendLoginErrorUri(string errorCode)
    {
        Uri baseUri = GetFrontendBaseUri();
        string safeCode = string.IsNullOrWhiteSpace(errorCode)
            ? IdentityErrors.OAuthFailed.Code
            : errorCode.Trim();

        var builder = new UriBuilder(new Uri(baseUri, "/login"))
        {
            Query = $"error={Uri.EscapeDataString(safeCode)}",
        };

        return builder.Uri;
    }

    private Uri GetFrontendBaseUri() =>
        _authOptions.FrontendBaseUrl
        ?? throw new InvalidOperationException("Auth:FrontendBaseUrl is not configured.");

    private bool IsAllowedOrigin(string origin, HttpContext httpContext)
    {
        if (!Uri.TryCreate(origin, UriKind.Absolute, out Uri? parsedOrigin))
        {
            return false;
        }

        string normalized = parsedOrigin.GetLeftPart(UriPartial.Authority);
        if (_allowedOrigins.Contains(normalized))
        {
            return true;
        }

        string frontendAuthority = GetFrontendBaseUri().GetLeftPart(UriPartial.Authority);
        if (string.Equals(normalized, frontendAuthority, StringComparison.OrdinalIgnoreCase))
        {
            return true;
        }

        if (httpContext.Request.Host.HasValue)
        {
            string selfAuthority = $"{httpContext.Request.Scheme}://{httpContext.Request.Host.Value}";
            if (string.Equals(normalized, selfAuthority, StringComparison.OrdinalIgnoreCase))
            {
                return true;
            }
        }

        return false;
    }
}
