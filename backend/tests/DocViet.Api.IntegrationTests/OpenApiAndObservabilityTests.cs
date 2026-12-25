using System.Collections.Concurrent;
using System.Globalization;
using System.Net;
using System.Text.Json;
using DocViet.Api.Extensions;
using DocViet.Api.Logging;
using DocViet.SharedKernel;
using Microsoft.AspNetCore.Builder;
using Microsoft.AspNetCore.Hosting;
using Microsoft.AspNetCore.Http;
using Microsoft.AspNetCore.Mvc.Testing;
using Microsoft.AspNetCore.Routing;
using Microsoft.Extensions.Configuration;
using Microsoft.Extensions.DependencyInjection;
using Microsoft.Extensions.Logging;
using OpenTelemetry.Exporter;
using Serilog.Core;
using Serilog.Events;
using Shouldly;
using Xunit;

namespace DocViet.Api.IntegrationTests;

public sealed class OpenApiAndObservabilityTests
{
    [Fact]
    public async Task OpenApiAndScalar_InDevelopment_Return200WithExpectedMetadata()
    {
        using WebApplicationFactory<Program> factory = CreateFactory(
            environment: "Development",
            configureServices: services => services.AddTransient<IEndpoint, SampleOpenApiEndpoints>());

        using HttpClient client = factory.CreateClient();

        using HttpResponseMessage openApiResponse = await client.GetAsync(
            new Uri("/openapi/v1.json", UriKind.Relative));
        openApiResponse.StatusCode.ShouldBe(HttpStatusCode.OK);

        using JsonDocument openApiDoc = JsonDocument.Parse(await openApiResponse.Content.ReadAsStringAsync());
        JsonElement root = openApiDoc.RootElement;
        root.GetProperty("info").GetProperty("title").GetString().ShouldBe("DocViet API");
        root.GetProperty("info").GetProperty("version").GetString().ShouldBe("v1");

        JsonElement bearerScheme = root
            .GetProperty("components")
            .GetProperty("securitySchemes")
            .GetProperty("Bearer");
        bearerScheme.GetProperty("type").GetString().ShouldBe("http");
        bearerScheme.GetProperty("scheme").GetString().ShouldBe("bearer");

        using HttpResponseMessage scalarResponse = await client.GetAsync(
            new Uri("/scalar/v1", UriKind.Relative));
        scalarResponse.StatusCode.ShouldBe(HttpStatusCode.OK);
        string scalarHtml = await scalarResponse.Content.ReadAsStringAsync();
        scalarHtml.ShouldContain("DocViet API Reference");
    }

    [Fact]
    public async Task OpenApiAndScalar_InProduction_Return404EvenWhenConfigEnablesOpenApi()
    {
        using WebApplicationFactory<Program> factory = CreateFactory(
            environment: "Production",
            configuration: new Dictionary<string, string?>
            {
                ["ConnectionStrings:Default"] = "Host=127.0.0.1;Port=5432;Database=docviet;Username=docviet_app;Password=test",
                ["Jwt:Issuer"] = "https://api.docviet.local",
                ["Jwt:Audience"] = "https://docviet.local",
                ["Jwt:SigningKey"] = "CHANGE_ME_TEST_JWT_SIGNING_KEY_AT_LEAST_32_CHARS",
                ["Auth:FrontendBaseUrl"] = "https://docviet.local",
                ["Auth:Google:ClientId"] = "CHANGE_ME_TEST_CLIENT_ID",
                ["Auth:Google:ClientSecret"] = "CHANGE_ME_TEST_CLIENT_SECRET",
                ["Auth:Google:CallbackUri"] = "https://api.docviet.local/api/v1/auth/google/callback",
                ["OpenApi:Enabled"] = "true",
                ["OpenApi:StagingAccessKey"] = "should-still-be-ignored-in-production",
            });

        using HttpClient client = factory.CreateClient();

        using HttpResponseMessage openApiResponse = await client.GetAsync(
            new Uri("/openapi/v1.json", UriKind.Relative));
        openApiResponse.StatusCode.ShouldBe(HttpStatusCode.NotFound);

        using HttpResponseMessage scalarResponse = await client.GetAsync(
            new Uri("/scalar/v1", UriKind.Relative));
        scalarResponse.StatusCode.ShouldBe(HttpStatusCode.NotFound);
    }

    [Fact]
    public async Task OpenApi_InStaging_RequiresAccessKeyAndExcludesInternalEndpoints()
    {
        const string StagingKey = "docviet-staging-openapi-key-2026";

        using WebApplicationFactory<Program> factory = CreateFactory(
            environment: "Staging",
            configuration: new Dictionary<string, string?>
            {
                ["ConnectionStrings:Default"] = "Host=127.0.0.1;Port=5432;Database=docviet;Username=docviet_app;Password=test",
                ["Jwt:Issuer"] = "https://api.docviet.local",
                ["Jwt:Audience"] = "https://docviet.local",
                ["Jwt:SigningKey"] = "CHANGE_ME_TEST_JWT_SIGNING_KEY_AT_LEAST_32_CHARS",
                ["Auth:FrontendBaseUrl"] = "https://staging.docviet.local",
                ["Auth:Google:ClientId"] = "CHANGE_ME_TEST_CLIENT_ID",
                ["Auth:Google:ClientSecret"] = "CHANGE_ME_TEST_CLIENT_SECRET",
                ["Auth:Google:CallbackUri"] = "https://api-staging.docviet.local/api/v1/auth/google/callback",
                ["OpenApi:Enabled"] = "true",
                ["OpenApi:StagingAccessKey"] = StagingKey,
                ["OpenApi:IncludeInternalEndpoints"] = "false",
            },
            configureServices: services => services.AddTransient<IEndpoint, SampleOpenApiEndpoints>());

        using HttpClient client = factory.CreateClient();

        using HttpResponseMessage missingKeyResponse = await client.GetAsync(
            new Uri("/openapi/v1.json", UriKind.Relative));
        missingKeyResponse.StatusCode.ShouldBe(HttpStatusCode.Unauthorized);
        missingKeyResponse.Content.Headers.ContentType?.MediaType.ShouldBe("application/problem+json");

        using var wrongKeyRequest = new HttpRequestMessage(HttpMethod.Get, "/openapi/v1.json");
        wrongKeyRequest.Headers.Add(OpenApiExtensions.StagingAccessKeyHeader, "wrong-key");
        using HttpResponseMessage wrongKeyResponse = await client.SendAsync(wrongKeyRequest);
        wrongKeyResponse.StatusCode.ShouldBe(HttpStatusCode.Unauthorized);

        using var validKeyRequest = new HttpRequestMessage(HttpMethod.Get, "/openapi/v1.json");
        validKeyRequest.Headers.Add(OpenApiExtensions.StagingAccessKeyHeader, StagingKey);
        using HttpResponseMessage validKeyResponse = await client.SendAsync(validKeyRequest);
        validKeyResponse.StatusCode.ShouldBe(HttpStatusCode.OK);

        string json = await validKeyResponse.Content.ReadAsStringAsync();
        json.ShouldContain("/api/v1/public-ping");
        json.ShouldNotContain("/api/v1/admin/secret-panel");
        json.ShouldNotContain("/api/v1/studio/drafts");
    }

    [Fact]
    public async Task OpenApi_InStagingWithoutConfiguredAccessKey_FailsClosedWith404()
    {
        using WebApplicationFactory<Program> factory = CreateFactory(
            environment: "Staging",
            configuration: new Dictionary<string, string?>
            {
                ["ConnectionStrings:Default"] = "Host=127.0.0.1;Port=5432;Database=docviet;Username=docviet_app;Password=test",
                ["Jwt:Issuer"] = "https://api.docviet.local",
                ["Jwt:Audience"] = "https://docviet.local",
                ["Jwt:SigningKey"] = "CHANGE_ME_TEST_JWT_SIGNING_KEY_AT_LEAST_32_CHARS",
                ["Auth:FrontendBaseUrl"] = "https://staging.docviet.local",
                ["Auth:Google:ClientId"] = "CHANGE_ME_TEST_CLIENT_ID",
                ["Auth:Google:ClientSecret"] = "CHANGE_ME_TEST_CLIENT_SECRET",
                ["Auth:Google:CallbackUri"] = "https://api-staging.docviet.local/api/v1/auth/google/callback",
                ["OpenApi:Enabled"] = "true",
                ["OpenApi:StagingAccessKey"] = string.Empty,
            });

        using HttpClient client = factory.CreateClient();
        using HttpResponseMessage response = await client.GetAsync(new Uri("/openapi/v1.json", UriKind.Relative));

        response.StatusCode.ShouldBe(HttpStatusCode.NotFound);
    }

    [Fact]
    public async Task Observability_HttpRequest_LogsContainMatchingTraceIdRequestIdAndRedactedSensitiveFields()
    {
        var sink = new InMemoryLogEventSink();

        using WebApplicationFactory<Program> factory = CreateFactory(
            environment: "Development",
            configureServices: services =>
            {
                services.AddSingleton<ILogEventSink>(sink);
                services.AddTransient<IEndpoint, SampleObservabilityEndpoints>();
            });

        using HttpClient client = factory.CreateClient();
        using var request = new HttpRequestMessage(
            HttpMethod.Get,
            "/api/v1/_test/observability?access_token=QUERY_SECRET_SHOULD_NOT_BE_LOGGED");
        request.Headers.Add("X-Request-Id", "req-trace-verify-001");

        using HttpResponseMessage response = await client.SendAsync(request);

        response.StatusCode.ShouldBe(HttpStatusCode.NotFound);
        response.Headers.GetValues("X-Request-Id").ShouldContain("req-trace-verify-001");

        using JsonDocument payload = JsonDocument.Parse(await response.Content.ReadAsStringAsync());
        string? problemTraceId = payload.RootElement.GetProperty("traceId").GetString();
        problemTraceId.ShouldNotBeNullOrWhiteSpace();

        List<LogEvent> events = [.. sink.Events];
        events.ShouldNotBeEmpty();

        LogEvent customEvent = events.Single(e =>
            e.MessageTemplate.Text.Contains("Observability probe", StringComparison.Ordinal));

        customEvent.Properties["TraceId"].ToString().Trim('"').ShouldBe(problemTraceId);
        customEvent.Properties["RequestId"].ToString().Trim('"').ShouldBe("req-trace-verify-001");
        customEvent.Properties["Environment"].ToString().Trim('"').ShouldBe("Development");
        customEvent.Properties["ServiceName"].ToString().Trim('"').ShouldBe("docviet-api");
        customEvent.Properties.ContainsKey("Version").ShouldBeTrue();

        customEvent.Properties["AccessToken"].ToString().Trim('"')
            .ShouldBe(SensitiveDataRedactor.RedactedPlaceholder);
        customEvent.Properties["UserEmail"].ToString().Trim('"')
            .ShouldBe("r***@docviet.dev");

        string serializedPayload = customEvent.Properties["Payload"].ToString();
        serializedPayload.ShouldContain(SensitiveDataRedactor.RedactedPlaceholder);
        serializedPayload.ShouldContain("a***@docviet.dev");
        serializedPayload.ShouldNotContain("RAW_REFRESH_TOKEN_SECRET");
        serializedPayload.ShouldNotContain("RAW_COOKIE_SECRET");
        serializedPayload.ShouldNotContain("author@docviet.dev");

        foreach (LogEvent logEvent in events)
        {
            string rendered = logEvent.RenderMessage(CultureInfo.InvariantCulture);
            rendered.ShouldNotContain("QUERY_SECRET_SHOULD_NOT_BE_LOGGED");
            rendered.ShouldNotContain("RAW_ACCESS_TOKEN_SECRET");
            rendered.ShouldNotContain("RAW_REFRESH_TOKEN_SECRET");
            rendered.ShouldNotContain("reader@docviet.dev");
        }
    }

    [Theory]
    [InlineData("http://127.0.0.1:5341/ingest/otlp", "v1/traces", OtlpExportProtocol.HttpProtobuf, "http://127.0.0.1:5341/ingest/otlp/v1/traces")]
    [InlineData("http://127.0.0.1:5341/ingest/otlp/", "v1/metrics", OtlpExportProtocol.HttpProtobuf, "http://127.0.0.1:5341/ingest/otlp/v1/metrics")]
    [InlineData("http://127.0.0.1:5341/ingest/otlp/v1/traces", "v1/traces", OtlpExportProtocol.HttpProtobuf, "http://127.0.0.1:5341/ingest/otlp/v1/traces")]
    [InlineData("http://127.0.0.1:4317", "v1/traces", OtlpExportProtocol.Grpc, "http://127.0.0.1:4317/")]
    public void BuildOtlpSignalEndpoint_NormalizesProtocolPath(
        string baseUrl,
        string signalPath,
        OtlpExportProtocol protocol,
        string expected)
    {
        Uri result = ObservabilityExtensions.BuildOtlpSignalEndpoint(new Uri(baseUrl), signalPath, protocol);

        result.ToString().ShouldBe(expected);
    }

    [Theory]
    [InlineData("Password", true)]
    [InlineData("refresh_token", true)]
    [InlineData("AuthorizationHeader", true)]
    [InlineData("ConnectionString", true)]
    [InlineData("ChapterContent", true)]
    [InlineData("TraceId", false)]
    [InlineData("RequestId", false)]
    [InlineData("StoryTitle", false)]
    public void SensitiveDataRedactor_IsSensitiveKey_MatchesExpectedKeys(string key, bool expected)
    {
        SensitiveDataRedactor.IsSensitiveKey(key).ShouldBe(expected);
    }

    [Theory]
    [InlineData("reader@docviet.dev", "r***@docviet.dev")]
    [InlineData("a@b.co", "a***@b.co")]
    [InlineData("not-an-email", "[REDACTED]")]
    [InlineData("", "[REDACTED]")]
    [InlineData(null, "[REDACTED]")]
    public void SensitiveDataRedactor_MaskEmail_MasksAsExpected(string? input, string expected)
    {
        SensitiveDataRedactor.MaskEmail(input).ShouldBe(expected);
    }

    private static WebApplicationFactory<Program> CreateFactory(
        string environment,
        IDictionary<string, string?>? configuration = null,
        Action<IServiceCollection>? configureServices = null) =>
        new WebApplicationFactory<Program>().WithWebHostBuilder(builder =>
        {
            builder.UseEnvironment(environment);

            if (configuration is not null)
            {
                builder.ConfigureAppConfiguration((_, configBuilder) =>
                {
                    configBuilder.AddInMemoryCollection(configuration);
                });
            }

            if (configureServices is not null)
            {
                builder.ConfigureServices(configureServices);
            }
        });

    private sealed class InMemoryLogEventSink : ILogEventSink
    {
        private readonly ConcurrentQueue<LogEvent> _events = new();

        public IReadOnlyCollection<LogEvent> Events => _events;

        public void Emit(LogEvent logEvent)
        {
            _events.Enqueue(logEvent);
        }
    }

    private sealed class SampleOpenApiEndpoints : IEndpoint
    {
        public void MapEndpoint(IEndpointRouteBuilder app)
        {
            app.MapGet("/public-ping", () => Results.Ok(new { ok = true }));
            app.MapGet("/admin/secret-panel", () => Results.Ok(new { ok = true }));
            app.MapGet("/studio/drafts", () => Results.Ok(new { ok = true }));
        }
    }

    private sealed class SampleObservabilityEndpoints : IEndpoint
    {
        public void MapEndpoint(IEndpointRouteBuilder app)
        {
            app.MapGet("/_test/observability", (HttpContext httpContext, ILogger<SampleObservabilityEndpoints> logger) =>
            {
                var payload = new SensitiveSamplePayload(
                    StoryTitle: "DocViet Pilot",
                    RefreshToken: "RAW_REFRESH_TOKEN_SECRET",
                    Cookie: "RAW_COOKIE_SECRET",
                    AuthorEmail: "author@docviet.dev");

#pragma warning disable CA1848, CA1873 // Intentionally exercising dynamic Serilog destructuring & property enrichment in tests
                logger.LogInformation(
                    "Observability probe executed for {AccessToken} {UserEmail} {@Payload}",
                    "RAW_ACCESS_TOKEN_SECRET",
                    "reader@docviet.dev",
                    payload);
#pragma warning restore CA1848, CA1873

                return Result.Failure(Error.NotFound("STORY_NOT_FOUND")).ToHttpResult(httpContext);
            }).AllowAnonymous();
        }
    }

    private sealed record SensitiveSamplePayload(
        string StoryTitle,
        string RefreshToken,
        string Cookie,
        string AuthorEmail);
}
