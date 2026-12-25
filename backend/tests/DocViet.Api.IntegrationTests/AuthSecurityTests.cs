using System.Net;
using System.Net.Http.Headers;
using System.Security.Claims;
using System.Text;
using System.Text.Json;
using DocViet.Domain.Identity;
using Microsoft.AspNetCore.Hosting;
using Microsoft.AspNetCore.Mvc.Testing;
using Microsoft.Extensions.Configuration;
using Microsoft.Extensions.Options;
using Microsoft.IdentityModel.JsonWebTokens;
using Microsoft.IdentityModel.Tokens;
using Shouldly;
using Xunit;

namespace DocViet.Api.IntegrationTests;

public sealed class AuthSecurityTests
{
    private const string TestSigningKey = "CHANGE_ME_LOCAL_JWT_SIGNING_KEY_AT_LEAST_32_CHARS";

    [Fact]
    public void Startup_MissingJwtSigningKey_InProduction_FailsFastWithOptionsValidationException()
    {
        using var factory = new WebApplicationFactory<Program>().WithWebHostBuilder(builder =>
        {
            builder.UseEnvironment("Production");
            builder.ConfigureAppConfiguration((_, config) =>
            {
                config.AddInMemoryCollection(new Dictionary<string, string?>
                {
                    ["ConnectionStrings:Default"] = "Host=127.0.0.1;Port=5432;Database=docviet;Username=docviet_app;Password=test",
                    ["Jwt:Issuer"] = "https://api.docviet.local",
                    ["Jwt:Audience"] = "https://docviet.local",
                    ["Jwt:SigningKey"] = string.Empty,
                    ["Auth:FrontendBaseUrl"] = "https://docviet.local",
                    ["Auth:Google:ClientId"] = "CHANGE_ME_CLIENT_ID",
                    ["Auth:Google:ClientSecret"] = "CHANGE_ME_CLIENT_SECRET",
                    ["Auth:Google:CallbackUri"] = "https://api.docviet.local/api/v1/auth/google/callback",
                });
            });
        });

        Should.Throw<OptionsValidationException>(() => factory.CreateClient());
    }

    [Fact]
    public async Task ProtectedEndpoint_MissingOrTamperedJwt_Returns401Rfc9457ProblemDetails()
    {
        using var factory = new WebApplicationFactory<Program>().WithWebHostBuilder(builder =>
        {
            builder.UseEnvironment("Development");
        });
        using HttpClient client = factory.CreateClient();

        // 1. Missing Bearer token
        using HttpResponseMessage missingResponse = await client.GetAsync(
            new Uri("/api/v1/auth/me", UriKind.Relative));

        missingResponse.StatusCode.ShouldBe(HttpStatusCode.Unauthorized);
        missingResponse.Content.Headers.ContentType?.MediaType.ShouldBe("application/problem+json");
        using JsonDocument missingDoc = JsonDocument.Parse(await missingResponse.Content.ReadAsStringAsync());
        missingDoc.RootElement.GetProperty("code").GetString().ShouldBe("AUTH_REQUIRED");
        missingDoc.RootElement.GetProperty("traceId").GetString().ShouldNotBeNullOrWhiteSpace();

        // 2. Wrong signing key JWT
        string wrongKeyJwt = CreateJwt(
            signingKey: "DIFFERENT_SIGNING_KEY_THAT_MUST_BE_REJECTED_BY_API",
            issuer: "https://api.docviet.local",
            audience: "https://docviet.local",
            expiresUtc: DateTime.UtcNow.AddMinutes(10));

        using var wrongKeyReq = new HttpRequestMessage(HttpMethod.Get, "/api/v1/auth/me");
        wrongKeyReq.Headers.Authorization = new AuthenticationHeaderValue("Bearer", wrongKeyJwt);
        using HttpResponseMessage wrongKeyRes = await client.SendAsync(wrongKeyReq);
        wrongKeyRes.StatusCode.ShouldBe(HttpStatusCode.Unauthorized);

        // 3. Expired JWT
        string expiredJwt = CreateJwt(
            signingKey: TestSigningKey,
            issuer: "https://api.docviet.local",
            audience: "https://docviet.local",
            expiresUtc: DateTime.UtcNow.AddMinutes(-5));

        using var expiredReq = new HttpRequestMessage(HttpMethod.Get, "/api/v1/auth/me");
        expiredReq.Headers.Authorization = new AuthenticationHeaderValue("Bearer", expiredJwt);
        using HttpResponseMessage expiredRes = await client.SendAsync(expiredReq);
        expiredRes.StatusCode.ShouldBe(HttpStatusCode.Unauthorized);

        // 4. Wrong audience JWT
        string wrongAudJwt = CreateJwt(
            signingKey: TestSigningKey,
            issuer: "https://api.docviet.local",
            audience: "https://evil.other-app.example",
            expiresUtc: DateTime.UtcNow.AddMinutes(10));

        using var wrongAudReq = new HttpRequestMessage(HttpMethod.Get, "/api/v1/auth/me");
        wrongAudReq.Headers.Authorization = new AuthenticationHeaderValue("Bearer", wrongAudJwt);
        using HttpResponseMessage wrongAudRes = await client.SendAsync(wrongAudReq);
        wrongAudRes.StatusCode.ShouldBe(HttpStatusCode.Unauthorized);

        // 5. alg=none unsigned JWT (constructed dynamically so static secret scanners do not flag a literal JWT)
        string algNoneHeader = Base64UrlEncoder.Encode("""{"alg":"none","typ":"JWT"}""");
        string algNonePayload = Base64UrlEncoder.Encode("""{"sub":"00000000-0000-0000-0000-000000000001","role":"Admin"}""");
        string algNoneJwt = $"{algNoneHeader}.{algNonePayload}.";
        using var algNoneReq = new HttpRequestMessage(HttpMethod.Get, "/api/v1/auth/me");
        algNoneReq.Headers.Authorization = new AuthenticationHeaderValue("Bearer", algNoneJwt);
        using HttpResponseMessage algNoneRes = await client.SendAsync(algNoneReq);
        algNoneRes.StatusCode.ShouldBe(HttpStatusCode.Unauthorized);
    }

    [Fact]
    public async Task CookieEndpoints_CrossSiteOrMissingCsrfHeader_Returns403ProblemDetails()
    {
        using var factory = new WebApplicationFactory<Program>().WithWebHostBuilder(builder =>
        {
            builder.UseEnvironment("Development");
        });
        using HttpClient client = factory.CreateClient();

        using var refreshNoHeader = new HttpRequestMessage(HttpMethod.Post, "/api/v1/auth/refresh");
        refreshNoHeader.Headers.Add("Origin", "http://localhost:3000");
        using HttpResponseMessage res1 = await client.SendAsync(refreshNoHeader);
        res1.StatusCode.ShouldBe(HttpStatusCode.Forbidden);

        using JsonDocument doc = JsonDocument.Parse(await res1.Content.ReadAsStringAsync());
        doc.RootElement.GetProperty("code").GetString().ShouldBe(IdentityErrors.CsrfValidationFailed.Code);

        using var logoutEvilOrigin = new HttpRequestMessage(HttpMethod.Post, "/api/v1/auth/logout");
        logoutEvilOrigin.Headers.Add("Origin", "https://attacker.example.com");
        logoutEvilOrigin.Headers.Add("X-DocViet-Csrf", "1");
        using HttpResponseMessage res2 = await client.SendAsync(logoutEvilOrigin);
        res2.StatusCode.ShouldBe(HttpStatusCode.Forbidden);
    }

    private static string CreateJwt(string signingKey, string issuer, string audience, DateTime expiresUtc)
    {
        var key = new SymmetricSecurityKey(Encoding.UTF8.GetBytes(signingKey)) { KeyId = "dev-key-1" };
        var credentials = new SigningCredentials(key, SecurityAlgorithms.HmacSha256);
        var handler = new JsonWebTokenHandler { MapInboundClaims = false };

        return handler.CreateToken(new SecurityTokenDescriptor
        {
            Issuer = issuer,
            Audience = audience,
            Subject = new ClaimsIdentity(
            [
                new Claim(JwtRegisteredClaimNames.Sub, Guid.CreateVersion7().ToString("D")),
                new Claim("role", AppRoles.Reader),
            ]),
            NotBefore = expiresUtc.AddMinutes(-15),
            Expires = expiresUtc,
            SigningCredentials = credentials,
        });
    }
}
