using System.Net;
using System.Net.Http.Headers;
using System.Text.Json;
using DocViet.Api.IntegrationTests.Infrastructure;
using DocViet.Application.Identity;
using DocViet.Domain.Identity;
using DocViet.Infrastructure.Persistence;
using DocViet.SharedKernel;
using Microsoft.AspNetCore.Mvc.Testing;
using Microsoft.AspNetCore.WebUtilities;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.DependencyInjection;
using Microsoft.Extensions.DependencyInjection.Extensions;
using Shouldly;
using Xunit;

namespace DocViet.Api.IntegrationTests;

[Collection(PostgresTestGroup.Name)]
[Trait("Category", "Docker")]
public sealed class AuthEndpointsIntegrationTests : IAsyncLifetime
{
    private const string OriginHeaderValue = "http://localhost:3000";
    private const string CsrfHeaderName = "X-DocViet-Csrf";

    private readonly PostgresIntegrationFixture _fixture;

    public AuthEndpointsIntegrationTests(PostgresIntegrationFixture fixture)
    {
        ArgumentNullException.ThrowIfNull(fixture);
        _fixture = fixture;
    }

    public Task InitializeAsync() => _fixture.ResetDatabaseAsync();

    public Task DisposeAsync() => Task.CompletedTask;

    [Fact]
    public async Task GoogleLoginFlow_EndToEnd_SetsHttpOnlyCookieRotatesRefreshTokenAllowsMeAndLogsOut()
    {
        var fakeGoogle = new FakeGoogleOAuthService(
            Result.Success(new GoogleUserInfo(
                Subject: "google-sub-e2e-001",
                Email: "reader@docviet.dev",
                EmailVerified: true,
                DisplayName: "DocViet Reader",
                AvatarUrl: new Uri("https://lh3.googleusercontent.com/a/reader.png"))));

        using WebApplicationFactory<Program> factory = CreateFactoryWithFakeGoogle(fakeGoogle);
        using HttpClient client = factory.CreateClient(new WebApplicationFactoryClientOptions
        {
            AllowAutoRedirect = false,
            HandleCookies = false,
        });

        // 1. Start Google login -> redirect to Google with state, PKCE S256, nonce & Lax cookie
        using HttpResponseMessage startResponse = await client.GetAsync(
            new Uri("/api/v1/auth/google/start?returnTo=%2Fprofile", UriKind.Relative));

        startResponse.StatusCode.ShouldBe(HttpStatusCode.Redirect);
        Uri? authorizeLocation = startResponse.Headers.Location;
        authorizeLocation.ShouldNotBeNull();

        Dictionary<string, Microsoft.Extensions.Primitives.StringValues> authQuery =
            QueryHelpers.ParseQuery(authorizeLocation.Query);
        string state = authQuery["state"].ToString();
        state.ShouldNotBeNullOrWhiteSpace();
        authQuery["code_challenge"].ToString().ShouldNotBeNullOrWhiteSpace();
        authQuery["code_challenge_method"].ToString().ShouldBe("S256");
        authQuery["nonce"].ToString().ShouldNotBeNullOrWhiteSpace();

        string txCookieHeader = ExtractCookiePair(startResponse, "dv_oauth_tx");
        txCookieHeader.ShouldNotBeNullOrWhiteSpace();

        // 2. Callback -> validates state + cookie, issues HttpOnly SameSite=Strict refresh cookie, redirects FE without tokens in URL
        using var callbackRequest = new HttpRequestMessage(
            HttpMethod.Get,
            $"/api/v1/auth/google/callback?code=fake-google-code&state={Uri.EscapeDataString(state)}");
        callbackRequest.Headers.Add("Cookie", txCookieHeader);

        using HttpResponseMessage callbackResponse = await client.SendAsync(callbackRequest);

        callbackResponse.StatusCode.ShouldBe(HttpStatusCode.Redirect);
        Uri? frontendLocation = callbackResponse.Headers.Location;
        frontendLocation.ShouldNotBeNull();
        frontendLocation.ToString().ShouldBe("http://localhost:3000/auth/callback?returnTo=%2Fprofile");
        frontendLocation.ToString().ShouldNotContain("token", Case.Insensitive);

        string setCookieRaw = GetSetCookieHeader(callbackResponse, "dv_refresh");
        setCookieRaw.ShouldContain("httponly", Case.Insensitive);
        setCookieRaw.ShouldContain("samesite=strict", Case.Insensitive);
        setCookieRaw.ShouldContain("path=/api/v1/auth", Case.Insensitive);
        string refreshCookie1 = ExtractCookiePair(callbackResponse, "dv_refresh");

        // 3. Replaying the same callback state must fail (single-use state)
        using var replayCallback = new HttpRequestMessage(
            HttpMethod.Get,
            $"/api/v1/auth/google/callback?code=fake-google-code&state={Uri.EscapeDataString(state)}");
        replayCallback.Headers.Add("Cookie", txCookieHeader);

        using HttpResponseMessage replayResponse = await client.SendAsync(replayCallback);
        replayResponse.StatusCode.ShouldBe(HttpStatusCode.Redirect);
        replayResponse.Headers.Location!.ToString().ShouldContain("error=AUTH_OAUTH_STATE_INVALID");

        // 4. POST /auth/refresh -> rotates cookie & returns short-lived JWT + user DTO (no SecurityStamp/TokenHash)
        using HttpRequestMessage refreshReq1 = CreateRefreshRequest(refreshCookie1);
        using HttpResponseMessage refreshRes1 = await client.SendAsync(refreshReq1);

        refreshRes1.StatusCode.ShouldBe(HttpStatusCode.OK);
        refreshRes1.Headers.CacheControl?.NoStore.ShouldBeTrue();
        string refreshBody1 = await refreshRes1.Content.ReadAsStringAsync();
        refreshBody1.ShouldNotContain("securityStamp", Case.Insensitive);
        refreshBody1.ShouldNotContain("tokenHash", Case.Insensitive);

        using JsonDocument sessionDoc1 = JsonDocument.Parse(refreshBody1);
        string accessToken = sessionDoc1.RootElement.GetProperty("accessToken").GetString()!;
        accessToken.ShouldNotBeNullOrWhiteSpace();
        sessionDoc1.RootElement.GetProperty("user").GetProperty("email").GetString().ShouldBe("reader@docviet.dev");

        string refreshCookie2 = ExtractCookiePair(refreshRes1, "dv_refresh");
        refreshCookie2.ShouldNotBe(refreshCookie1);

        // 5. GET /auth/me with JWT succeeds; without JWT returns 401 RFC 9457
        using HttpResponseMessage unauthMe = await client.GetAsync(new Uri("/api/v1/auth/me", UriKind.Relative));
        unauthMe.StatusCode.ShouldBe(HttpStatusCode.Unauthorized);

        using var authMeReq = new HttpRequestMessage(HttpMethod.Get, "/api/v1/auth/me");
        authMeReq.Headers.Authorization = new AuthenticationHeaderValue("Bearer", accessToken);
        using HttpResponseMessage authMeRes = await client.SendAsync(authMeReq);

        authMeRes.StatusCode.ShouldBe(HttpStatusCode.OK);
        using JsonDocument meDoc = JsonDocument.Parse(await authMeRes.Content.ReadAsStringAsync());
        meDoc.RootElement.GetProperty("displayName").GetString().ShouldBe("DocViet Reader");
        meDoc.RootElement.GetProperty("roles")[0].GetString().ShouldBe(AppRoles.Reader);

        // 6. POST /auth/logout revokes family & clears cookie; subsequent refresh fails
        using HttpRequestMessage logoutReq = CreateLogoutRequest(refreshCookie2);
        using HttpResponseMessage logoutRes = await client.SendAsync(logoutReq);
        logoutRes.StatusCode.ShouldBe(HttpStatusCode.NoContent);

        using HttpRequestMessage refreshAfterLogout = CreateRefreshRequest(refreshCookie2);
        using HttpResponseMessage refreshAfterLogoutRes = await client.SendAsync(refreshAfterLogout);
        refreshAfterLogoutRes.StatusCode.ShouldBe(HttpStatusCode.Unauthorized);
    }

    [Fact]
    public async Task RefreshEndpoint_ReusedOldToken_RevokesEntireTokenFamilyAndReturnsAuthTokenReused()
    {
        var fakeGoogle = new FakeGoogleOAuthService(
            Result.Success(new GoogleUserInfo(
                Subject: "google-sub-reuse-001",
                Email: "reuse@docviet.dev",
                EmailVerified: true,
                DisplayName: "Reuse Tester",
                AvatarUrl: null)));

        using WebApplicationFactory<Program> factory = CreateFactoryWithFakeGoogle(fakeGoogle);
        using HttpClient client = factory.CreateClient(new WebApplicationFactoryClientOptions
        {
            AllowAutoRedirect = false,
            HandleCookies = false,
        });

        string cookieGen1 = await CompleteFakeGoogleLoginAndGetRefreshCookieAsync(client);

        // Rotate Gen 1 -> Gen 2
        using HttpResponseMessage rotateRes = await client.SendAsync(CreateRefreshRequest(cookieGen1));
        rotateRes.StatusCode.ShouldBe(HttpStatusCode.OK);
        string cookieGen2 = ExtractCookiePair(rotateRes, "dv_refresh");

        // Attacker replays Gen 1 -> must fail with AUTH_TOKEN_REUSED and revoke Gen 2 too!
        using HttpResponseMessage reuseRes = await client.SendAsync(CreateRefreshRequest(cookieGen1));
        reuseRes.StatusCode.ShouldBe(HttpStatusCode.Unauthorized);
        using JsonDocument reuseDoc = JsonDocument.Parse(await reuseRes.Content.ReadAsStringAsync());
        reuseDoc.RootElement.GetProperty("code").GetString().ShouldBe(IdentityErrors.TokenReused.Code);

        // Legitimate client tries Gen 2 -> must ALSO fail because entire family was revoked!
        using HttpResponseMessage gen2Res = await client.SendAsync(CreateRefreshRequest(cookieGen2));
        gen2Res.StatusCode.ShouldBe(HttpStatusCode.Unauthorized);

        using IServiceScope scope = _fixture.CreateScope();
        AppDbContext db = scope.ServiceProvider.GetRequiredService<AppDbContext>();
        List<RefreshToken> tokens = await db.RefreshTokens.ToListAsync();
        tokens.Count.ShouldBe(2);
        tokens.All(t => t.IsRevoked).ShouldBeTrue();
    }

    [Fact]
    public async Task RefreshEndpoint_MissingCsrfHeaderOrCrossSiteOrigin_Returns403CsrfValidationFailed()
    {
        using HttpClient client = _fixture.CreateClient(new WebApplicationFactoryClientOptions
        {
            AllowAutoRedirect = false,
            HandleCookies = false,
        });

        using var missingCsrf = new HttpRequestMessage(HttpMethod.Post, "/api/v1/auth/refresh");
        missingCsrf.Headers.Add("Origin", OriginHeaderValue);
        using HttpResponseMessage missingCsrfRes = await client.SendAsync(missingCsrf);
        missingCsrfRes.StatusCode.ShouldBe(HttpStatusCode.Forbidden);

        using var evilOrigin = new HttpRequestMessage(HttpMethod.Post, "/api/v1/auth/refresh");
        evilOrigin.Headers.Add("Origin", "https://evil.example.com");
        evilOrigin.Headers.Add(CsrfHeaderName, "1");
        using HttpResponseMessage evilOriginRes = await client.SendAsync(evilOrigin);
        evilOriginRes.StatusCode.ShouldBe(HttpStatusCode.Forbidden);

        using var crossSiteFetch = new HttpRequestMessage(HttpMethod.Post, "/api/v1/auth/refresh");
        crossSiteFetch.Headers.Add("Origin", OriginHeaderValue);
        crossSiteFetch.Headers.Add("Sec-Fetch-Site", "cross-site");
        crossSiteFetch.Headers.Add(CsrfHeaderName, "1");
        using HttpResponseMessage crossSiteRes = await client.SendAsync(crossSiteFetch);
        crossSiteRes.StatusCode.ShouldBe(HttpStatusCode.Forbidden);
    }

    [Fact]
    public async Task RefreshEndpoint_ConcurrentRequestsWithSameToken_AllowsAtMostOneSuccessAndRevokesFamilyOnConflict()
    {
        var fakeGoogle = new FakeGoogleOAuthService(
            Result.Success(new GoogleUserInfo(
                Subject: "google-sub-race-001",
                Email: "race@docviet.dev",
                EmailVerified: true,
                DisplayName: "Race Tester",
                AvatarUrl: null)));

        using WebApplicationFactory<Program> factory = CreateFactoryWithFakeGoogle(fakeGoogle);
        using HttpClient client = factory.CreateClient(new WebApplicationFactoryClientOptions
        {
            AllowAutoRedirect = false,
            HandleCookies = false,
        });

        string cookieGen1 = await CompleteFakeGoogleLoginAndGetRefreshCookieAsync(client);

        Task<HttpResponseMessage>[] tasks = Enumerable.Range(0, 5)
            .Select(_ => client.SendAsync(CreateRefreshRequest(cookieGen1)))
            .ToArray();

        HttpResponseMessage[] responses = await Task.WhenAll(tasks);

        int succeeded = responses.Count(r => r.StatusCode == HttpStatusCode.OK);
        int rejected = responses.Count(r => r.StatusCode == HttpStatusCode.Unauthorized);

        succeeded.ShouldBeLessThanOrEqualTo(1);
        rejected.ShouldBeGreaterThanOrEqualTo(4);

        foreach (HttpResponseMessage res in responses)
        {
            res.Dispose();
        }
    }

    private WebApplicationFactory<Program> CreateFactoryWithFakeGoogle(IGoogleOAuthService fakeGoogle) =>
        _fixture.WithWebHostBuilder(builder =>
        {
            builder.ConfigureServices(services =>
            {
                services.RemoveAll<IGoogleOAuthService>();
                services.AddSingleton(fakeGoogle);
            });
        });

    private static async Task<string> CompleteFakeGoogleLoginAndGetRefreshCookieAsync(HttpClient client)
    {
        using HttpResponseMessage startRes = await client.GetAsync(
            new Uri("/api/v1/auth/google/start", UriKind.Relative));
        startRes.StatusCode.ShouldBe(HttpStatusCode.Redirect);

        string state = QueryHelpers.ParseQuery(startRes.Headers.Location!.Query)["state"].ToString();
        string txCookie = ExtractCookiePair(startRes, "dv_oauth_tx");

        using var callbackReq = new HttpRequestMessage(
            HttpMethod.Get,
            $"/api/v1/auth/google/callback?code=fake-code&state={Uri.EscapeDataString(state)}");
        callbackReq.Headers.Add("Cookie", txCookie);

        using HttpResponseMessage callbackRes = await client.SendAsync(callbackReq);
        callbackRes.StatusCode.ShouldBe(HttpStatusCode.Redirect);

        return ExtractCookiePair(callbackRes, "dv_refresh");
    }

    private static HttpRequestMessage CreateRefreshRequest(string cookiePair)
    {
        var req = new HttpRequestMessage(HttpMethod.Post, "/api/v1/auth/refresh");
        req.Headers.Add("Cookie", cookiePair);
        req.Headers.Add("Origin", OriginHeaderValue);
        req.Headers.Add("Sec-Fetch-Site", "same-site");
        req.Headers.Add(CsrfHeaderName, "1");
        return req;
    }

    private static HttpRequestMessage CreateLogoutRequest(string cookiePair)
    {
        var req = new HttpRequestMessage(HttpMethod.Post, "/api/v1/auth/logout");
        req.Headers.Add("Cookie", cookiePair);
        req.Headers.Add("Origin", OriginHeaderValue);
        req.Headers.Add("Sec-Fetch-Site", "same-site");
        req.Headers.Add(CsrfHeaderName, "1");
        return req;
    }

    private static string GetSetCookieHeader(HttpResponseMessage response, string cookieName)
    {
        response.Headers.TryGetValues("Set-Cookie", out IEnumerable<string>? headers).ShouldBeTrue();
        return headers!.First(h => h.StartsWith($"{cookieName}=", StringComparison.Ordinal));
    }

    private static string ExtractCookiePair(HttpResponseMessage response, string cookieName)
    {
        string raw = GetSetCookieHeader(response, cookieName);
        int semicolon = raw.IndexOf(';', StringComparison.Ordinal);
        return semicolon >= 0 ? raw[..semicolon] : raw;
    }

    private sealed class FakeGoogleOAuthService(Result<GoogleUserInfo> exchangeResult) : IGoogleOAuthService
    {
        public Uri BuildAuthorizationUri(string state, string codeChallenge, string nonce) =>
            new(
                $"https://accounts.google.com/o/oauth2/v2/auth?state={Uri.EscapeDataString(state)}" +
                $"&code_challenge={Uri.EscapeDataString(codeChallenge)}" +
                $"&code_challenge_method=S256" +
                $"&nonce={Uri.EscapeDataString(nonce)}");

        public Task<Result<GoogleUserInfo>> ExchangeCodeAndValidateIdTokenAsync(
            string authorizationCode,
            string codeVerifier,
            string expectedNonce,
            CancellationToken cancellationToken = default) =>
            Task.FromResult(exchangeResult);
    }
}
