using System.Net.Http.Json;
using System.Security.Cryptography;
using System.Text;
using System.Text.Json.Serialization;
using DocViet.Application.Identity;
using DocViet.Domain.Identity;
using DocViet.Infrastructure.Options;
using DocViet.SharedKernel;
using Microsoft.Extensions.Logging;
using Microsoft.Extensions.Options;
using Microsoft.IdentityModel.JsonWebTokens;
using Microsoft.IdentityModel.Protocols;
using Microsoft.IdentityModel.Protocols.OpenIdConnect;
using Microsoft.IdentityModel.Tokens;

namespace DocViet.Infrastructure.Identity;

internal sealed class GoogleOAuthService : IGoogleOAuthService
{
    public const string HttpClientName = "GoogleOAuth";

    private static readonly string[] _validGoogleIssuers =
    [
        "https://accounts.google.com",
        "accounts.google.com",
    ];

    private static readonly string[] _validIdTokenAlgorithms =
    [
        SecurityAlgorithms.RsaSha256,
        SecurityAlgorithms.EcdsaSha256,
    ];

    private static readonly JsonWebTokenHandler _tokenHandler = new()
    {
        MapInboundClaims = false,
    };

    private readonly IHttpClientFactory _httpClientFactory;
    private readonly GoogleOAuthOptions _options;
    private readonly ConfigurationManager<OpenIdConnectConfiguration> _oidcConfigurationManager;
    private readonly ILogger<GoogleOAuthService> _logger;

    public GoogleOAuthService(
        IHttpClientFactory httpClientFactory,
        IOptions<GoogleOAuthOptions> options,
        ILogger<GoogleOAuthService> logger)
    {
        ArgumentNullException.ThrowIfNull(httpClientFactory);
        ArgumentNullException.ThrowIfNull(options);
        ArgumentNullException.ThrowIfNull(logger);

        _httpClientFactory = httpClientFactory;
        _options = options.Value;
        _logger = logger;

        HttpClient discoveryClient = _httpClientFactory.CreateClient(HttpClientName);
        var documentRetriever = new HttpDocumentRetriever(discoveryClient)
        {
            RequireHttps = string.Equals(
                _options.DiscoveryDocumentEndpoint.Scheme,
                Uri.UriSchemeHttps,
                StringComparison.OrdinalIgnoreCase),
        };

        _oidcConfigurationManager = new ConfigurationManager<OpenIdConnectConfiguration>(
            _options.DiscoveryDocumentEndpoint.ToString(),
            new OpenIdConnectConfigurationRetriever(),
            documentRetriever);
    }

    public Uri BuildAuthorizationUri(string state, string codeChallenge, string nonce)
    {
        ArgumentException.ThrowIfNullOrWhiteSpace(state);
        ArgumentException.ThrowIfNullOrWhiteSpace(codeChallenge);
        ArgumentException.ThrowIfNullOrWhiteSpace(nonce);

        Uri callbackUri = _options.CallbackUri
            ?? throw new InvalidOperationException("Auth:Google:CallbackUri is not configured.");

        string query = string.Join(
            '&',
            $"client_id={Uri.EscapeDataString(_options.ClientId)}",
            $"redirect_uri={Uri.EscapeDataString(callbackUri.ToString())}",
            "response_type=code",
            $"scope={Uri.EscapeDataString("openid email profile")}",
            $"state={Uri.EscapeDataString(state)}",
            $"nonce={Uri.EscapeDataString(nonce)}",
            $"code_challenge={Uri.EscapeDataString(codeChallenge)}",
            "code_challenge_method=S256",
            "prompt=select_account");

        var builder = new UriBuilder(_options.AuthorizationEndpoint) { Query = query };
        return builder.Uri;
    }

    public async Task<Result<GoogleUserInfo>> ExchangeCodeAndValidateIdTokenAsync(
        string authorizationCode,
        string codeVerifier,
        string expectedNonce,
        CancellationToken cancellationToken = default)
    {
        ArgumentException.ThrowIfNullOrWhiteSpace(authorizationCode);
        ArgumentException.ThrowIfNullOrWhiteSpace(codeVerifier);
        ArgumentException.ThrowIfNullOrWhiteSpace(expectedNonce);

        Uri callbackUri = _options.CallbackUri
            ?? throw new InvalidOperationException("Auth:Google:CallbackUri is not configured.");

        try
        {
            using HttpClient client = _httpClientFactory.CreateClient(HttpClientName);
            using var content = new FormUrlEncodedContent(new Dictionary<string, string>
            {
                ["code"] = authorizationCode,
                ["client_id"] = _options.ClientId,
                ["client_secret"] = _options.ClientSecret,
                ["redirect_uri"] = callbackUri.ToString(),
                ["grant_type"] = "authorization_code",
                ["code_verifier"] = codeVerifier,
            });

            using HttpResponseMessage response = await client
                .PostAsync(_options.TokenEndpoint, content, cancellationToken)
                .ConfigureAwait(false);

            if (!response.IsSuccessStatusCode)
            {
                GoogleOAuthLogMessages.TokenExchangeHttpFailure(_logger, (int)response.StatusCode);
                return Result.Failure<GoogleUserInfo>(IdentityErrors.OAuthFailed);
            }

            GoogleTokenResponse? tokenPayload = await response.Content
                .ReadFromJsonAsync<GoogleTokenResponse>(cancellationToken)
                .ConfigureAwait(false);

            if (tokenPayload is null || string.IsNullOrWhiteSpace(tokenPayload.IdToken))
            {
                GoogleOAuthLogMessages.MissingIdToken(_logger);
                return Result.Failure<GoogleUserInfo>(IdentityErrors.OAuthFailed);
            }

            return await ValidateIdTokenAsync(tokenPayload.IdToken, expectedNonce, cancellationToken)
                .ConfigureAwait(false);
        }
        catch (HttpRequestException ex)
        {
            GoogleOAuthLogMessages.GoogleCommunicationError(_logger, ex);
            return Result.Failure<GoogleUserInfo>(IdentityErrors.OAuthFailed);
        }
        catch (TaskCanceledException ex) when (!cancellationToken.IsCancellationRequested)
        {
            GoogleOAuthLogMessages.GoogleCommunicationError(_logger, ex);
            return Result.Failure<GoogleUserInfo>(IdentityErrors.OAuthFailed);
        }
    }

    private async Task<Result<GoogleUserInfo>> ValidateIdTokenAsync(
        string idToken,
        string expectedNonce,
        CancellationToken cancellationToken)
    {
        OpenIdConnectConfiguration oidcConfig = await _oidcConfigurationManager
            .GetConfigurationAsync(cancellationToken)
            .ConfigureAwait(false);

        var validationParameters = new TokenValidationParameters
        {
            ValidateIssuer = true,
            ValidIssuers = _validGoogleIssuers,
            ValidateAudience = true,
            ValidAudience = _options.ClientId,
            ValidateLifetime = true,
            ClockSkew = TimeSpan.FromSeconds(30),
            ValidateIssuerSigningKey = true,
            IssuerSigningKeys = oidcConfig.SigningKeys,
            ValidAlgorithms = _validIdTokenAlgorithms,
        };

        TokenValidationResult validationResult = await _tokenHandler
            .ValidateTokenAsync(idToken, validationParameters)
            .ConfigureAwait(false);

        if (!validationResult.IsValid || validationResult.ClaimsIdentity is null)
        {
            GoogleOAuthLogMessages.IdTokenValidationFailed(_logger, validationResult.Exception);
            return Result.Failure<GoogleUserInfo>(IdentityErrors.OAuthFailed);
        }

        string? tokenNonce = validationResult.ClaimsIdentity.FindFirst("nonce")?.Value;
        if (string.IsNullOrWhiteSpace(tokenNonce) || !FixedTimeEqualsUtf8(tokenNonce, expectedNonce))
        {
            GoogleOAuthLogMessages.NonceMismatch(_logger);
            return Result.Failure<GoogleUserInfo>(IdentityErrors.OAuthStateInvalid);
        }

        string? subject = validationResult.ClaimsIdentity.FindFirst(JwtRegisteredClaimNames.Sub)?.Value;
        string? email = validationResult.ClaimsIdentity.FindFirst(JwtRegisteredClaimNames.Email)?.Value;
        string? emailVerifiedRaw = validationResult.ClaimsIdentity.FindFirst("email_verified")?.Value;
        string? name = validationResult.ClaimsIdentity.FindFirst("name")?.Value;
        string? picture = validationResult.ClaimsIdentity.FindFirst("picture")?.Value;

        if (string.IsNullOrWhiteSpace(subject) || string.IsNullOrWhiteSpace(email))
        {
            return Result.Failure<GoogleUserInfo>(IdentityErrors.OAuthFailed);
        }

        bool emailVerified = string.Equals(emailVerifiedRaw, "true", StringComparison.OrdinalIgnoreCase);
        Uri? avatarUri = Uri.TryCreate(picture, UriKind.Absolute, out Uri? parsedAvatar)
            ? parsedAvatar
            : null;

        return Result.Success(new GoogleUserInfo(subject, email, emailVerified, name, avatarUri));
    }

    private static bool FixedTimeEqualsUtf8(string left, string right)
    {
        byte[] leftBytes = Encoding.UTF8.GetBytes(left);
        byte[] rightBytes = Encoding.UTF8.GetBytes(right);
        return leftBytes.Length == rightBytes.Length &&
               CryptographicOperations.FixedTimeEquals(leftBytes, rightBytes);
    }

    private sealed record GoogleTokenResponse(
        [property: JsonPropertyName("id_token")] string? IdToken);
}

internal static partial class GoogleOAuthLogMessages
{
    [LoggerMessage(
        EventId = 2101,
        Level = LogLevel.Warning,
        Message = "Google OAuth token exchange returned HTTP {StatusCode}")]
    public static partial void TokenExchangeHttpFailure(ILogger logger, int statusCode);

    [LoggerMessage(
        EventId = 2102,
        Level = LogLevel.Warning,
        Message = "Google OAuth token response did not include an id_token")]
    public static partial void MissingIdToken(ILogger logger);

    [LoggerMessage(
        EventId = 2103,
        Level = LogLevel.Warning,
        Message = "Google OAuth id_token validation failed")]
    public static partial void IdTokenValidationFailed(ILogger logger, Exception? exception);

    [LoggerMessage(
        EventId = 2104,
        Level = LogLevel.Warning,
        Message = "Google OAuth id_token nonce did not match the stored transaction nonce")]
    public static partial void NonceMismatch(ILogger logger);

    [LoggerMessage(
        EventId = 2105,
        Level = LogLevel.Error,
        Message = "Failed to communicate with Google OAuth endpoints")]
    public static partial void GoogleCommunicationError(ILogger logger, Exception exception);
}
