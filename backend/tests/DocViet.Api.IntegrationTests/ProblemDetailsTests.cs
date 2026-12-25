using System.Net;
using System.Text.Json;
using DocViet.Api.Extensions;
using DocViet.SharedKernel;
using Microsoft.AspNetCore.Builder;
using Microsoft.AspNetCore.Hosting;
using Microsoft.AspNetCore.Http;
using Microsoft.AspNetCore.Mvc.Testing;
using Microsoft.AspNetCore.Routing;
using Microsoft.Extensions.Configuration;
using Microsoft.Extensions.DependencyInjection;
using Microsoft.Extensions.Options;
using Shouldly;
using Xunit;

namespace DocViet.Api.IntegrationTests;

public sealed class ProblemDetailsTests : IClassFixture<ProblemDetailsTests.TestApiFactory>
{
    private readonly HttpClient _client;

    public ProblemDetailsTests(TestApiFactory factory)
    {
        ArgumentNullException.ThrowIfNull(factory);
        _client = factory.CreateClient();
    }

    [Theory]
    [InlineData("validation", HttpStatusCode.BadRequest, "VALIDATION_FAILED")]
    [InlineData("unauthenticated", HttpStatusCode.Unauthorized, "AUTH_REQUIRED")]
    [InlineData("forbidden", HttpStatusCode.Forbidden, "CHAPTER_LOCKED")]
    [InlineData("not-found", HttpStatusCode.NotFound, "STORY_NOT_FOUND")]
    [InlineData("conflict", HttpStatusCode.Conflict, "CHAPTER_NUMBER_TAKEN")]
    [InlineData("precondition", HttpStatusCode.PreconditionFailed, "STALE_VERSION")]
    [InlineData("rate-limited", HttpStatusCode.TooManyRequests, "RATE_LIMITED")]
    [InlineData("unexpected", HttpStatusCode.InternalServerError, "INTERNAL_ERROR")]
    public async Task ResultMapping_AllErrorTypes_ReturnsExpectedRfc9457ProblemDetails(
        string scenario,
        HttpStatusCode expectedStatus,
        string expectedCode)
    {
        using HttpResponseMessage response = await _client.GetAsync(
            new Uri($"/api/v1/_test/errors/{scenario}", UriKind.Relative));

        response.StatusCode.ShouldBe(expectedStatus);
        response.Content.Headers.ContentType?.MediaType.ShouldBe("application/problem+json");
        response.Headers.Contains("X-Request-Id").ShouldBeTrue();

        using JsonDocument payload = JsonDocument.Parse(await response.Content.ReadAsStringAsync());
        JsonElement root = payload.RootElement;

        root.GetProperty("status").GetInt32().ShouldBe((int)expectedStatus);
        root.GetProperty("code").GetString().ShouldBe(expectedCode);
        root.GetProperty("traceId").GetString().ShouldNotBeNullOrWhiteSpace();
        root.GetProperty("type").GetString().ShouldNotBeNullOrWhiteSpace();
        root.GetProperty("title").GetString().ShouldNotBeNullOrWhiteSpace();

        if (scenario == "validation")
        {
            JsonElement errors = root.GetProperty("errors");
            errors.GetArrayLength().ShouldBe(1);
            errors[0].GetProperty("field").GetString().ShouldBe("title");
            errors[0].GetProperty("code").GetString().ShouldBe("STORY_TITLE_REQUIRED");
        }

        if (scenario == "rate-limited")
        {
            response.Headers.TryGetValues("Retry-After", out IEnumerable<string>? values).ShouldBeTrue();
            values.ShouldNotBeNull();
            values.ShouldContain("45");
        }
    }

    [Fact]
    public async Task UnhandledException_Returns500ProblemDetailsWithoutLeakingInternalDetails()
    {
        using HttpResponseMessage response = await _client.GetAsync(
            new Uri("/api/v1/_test/exceptions/unhandled", UriKind.Relative));

        response.StatusCode.ShouldBe(HttpStatusCode.InternalServerError);
        response.Content.Headers.ContentType?.MediaType.ShouldBe("application/problem+json");

        string body = await response.Content.ReadAsStringAsync();
        body.ShouldNotContain("SENSITIVE_SQL_CONNECTION_DETAILS");
        body.ShouldNotContain("StackTrace");

        using JsonDocument payload = JsonDocument.Parse(body);
        JsonElement root = payload.RootElement;
        root.GetProperty("code").GetString().ShouldBe("INTERNAL_ERROR");
        root.GetProperty("traceId").GetString().ShouldNotBeNullOrWhiteSpace();
    }

    [Fact]
    public async Task DomainException_ReturnsMappedProblemDetailsWithCodeAndTraceId()
    {
        using HttpResponseMessage response = await _client.GetAsync(
            new Uri("/api/v1/_test/exceptions/domain", UriKind.Relative));

        response.StatusCode.ShouldBe(HttpStatusCode.Conflict);
        response.Content.Headers.ContentType?.MediaType.ShouldBe("application/problem+json");

        using JsonDocument payload = JsonDocument.Parse(await response.Content.ReadAsStringAsync());
        JsonElement root = payload.RootElement;
        root.GetProperty("code").GetString().ShouldBe("CHAPTER_ALREADY_PUBLISHED");
        root.GetProperty("traceId").GetString().ShouldNotBeNullOrWhiteSpace();
    }

    [Fact]
    public async Task UnknownRoute_Returns404ProblemDetailsWithTraceIdAndCode()
    {
        using HttpResponseMessage response = await _client.GetAsync(
            new Uri("/api/v1/does-not-exist", UriKind.Relative));

        response.StatusCode.ShouldBe(HttpStatusCode.NotFound);
        response.Content.Headers.ContentType?.MediaType.ShouldBe("application/problem+json");

        using JsonDocument payload = JsonDocument.Parse(await response.Content.ReadAsStringAsync());
        JsonElement root = payload.RootElement;
        root.GetProperty("status").GetInt32().ShouldBe(404);
        root.GetProperty("code").GetString().ShouldBe("RESOURCE_NOT_FOUND");
        root.GetProperty("traceId").GetString().ShouldNotBeNullOrWhiteSpace();
    }

    [Fact]
    public async Task RequestIdHeader_ValidIncomingHeader_IsPropagatedInResponse()
    {
        const string ExpectedRequestId = "req-docviet-12345";
        using var request = new HttpRequestMessage(HttpMethod.Get, "/api/v1/_test/errors/not-found");
        request.Headers.Add("X-Request-Id", ExpectedRequestId);

        using HttpResponseMessage response = await _client.SendAsync(request);

        response.Headers.GetValues("X-Request-Id").ShouldContain(ExpectedRequestId);
    }

    [Fact]
    public void Startup_MissingDefaultConnectionString_FailsFastWithOptionsValidationException()
    {
        using var factory = new WebApplicationFactory<Program>().WithWebHostBuilder(builder =>
        {
            builder.UseEnvironment("Production");
            builder.ConfigureAppConfiguration((_, config) =>
            {
                config.AddInMemoryCollection(new Dictionary<string, string?>
                {
                    ["ConnectionStrings:Default"] = string.Empty,
                    ["Jwt:Issuer"] = "https://api.docviet.local",
                    ["Jwt:Audience"] = "https://docviet.local",
                    ["Jwt:SigningKey"] = "CHANGE_ME_TEST_JWT_SIGNING_KEY_AT_LEAST_32_CHARS",
                    ["Auth:FrontendBaseUrl"] = "https://docviet.local",
                    ["Auth:Google:ClientId"] = "CHANGE_ME_TEST_CLIENT_ID",
                    ["Auth:Google:ClientSecret"] = "CHANGE_ME_TEST_CLIENT_SECRET",
                    ["Auth:Google:CallbackUri"] = "https://api.docviet.local/api/v1/auth/google/callback",
                });
            });
        });

        Should.Throw<OptionsValidationException>(() => factory.CreateClient());
    }

    public sealed class TestApiFactory : WebApplicationFactory<Program>
    {
        protected override void ConfigureWebHost(IWebHostBuilder builder)
        {
            ArgumentNullException.ThrowIfNull(builder);

            builder.UseEnvironment("Development");
            builder.ConfigureServices(services =>
            {
                services.AddTransient<IEndpoint, TestProblemDetailsEndpoints>();
            });
        }
    }

    private sealed class TestProblemDetailsEndpoints : IEndpoint
    {
        public void MapEndpoint(IEndpointRouteBuilder app)
        {
            app.MapGet("/_test/errors/{scenario}", (string scenario, HttpContext httpContext) =>
            {
                Error error = scenario switch
                {
                    "validation" => Error.Validation(
                        "VALIDATION_FAILED",
                        [new FieldError("title", "STORY_TITLE_REQUIRED")]),
                    "unauthenticated" => Error.Unauthenticated(),
                    "forbidden" => Error.Forbidden("CHAPTER_LOCKED"),
                    "not-found" => Error.NotFound("STORY_NOT_FOUND"),
                    "conflict" => Error.Conflict("CHAPTER_NUMBER_TAKEN"),
                    "precondition" => Error.PreconditionFailed(),
                    "rate-limited" => Error.RateLimited(retryAfterSeconds: 45),
                    _ => Error.Unexpected(),
                };

                return Result.Failure(error).ToHttpResult(httpContext);
            }).AllowAnonymous();

            app.MapGet("/_test/exceptions/unhandled", () =>
            {
                throw new InvalidOperationException("SENSITIVE_SQL_CONNECTION_DETAILS");
            }).AllowAnonymous();

            app.MapGet("/_test/exceptions/domain", () =>
            {
                throw new DomainException(Error.Conflict("CHAPTER_ALREADY_PUBLISHED"));
            }).AllowAnonymous();
        }
    }
}

