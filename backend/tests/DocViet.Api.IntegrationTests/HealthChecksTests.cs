using System.Net;
using System.Text.Json;
using Microsoft.AspNetCore.Hosting;
using Microsoft.AspNetCore.Mvc.Testing;
using Microsoft.Extensions.Configuration;
using Microsoft.Extensions.DependencyInjection;
using Microsoft.Extensions.Diagnostics.HealthChecks;
using Shouldly;
using Xunit;

namespace DocViet.Api.IntegrationTests;

public sealed class HealthChecksTests
{
    [Fact]
    public async Task HealthLive_Returns200HealthyWithoutRunningDependencyChecks()
    {
        using WebApplicationFactory<Program> factory = CreateFactory(new Dictionary<string, string?>
        {
            ["ConnectionStrings:Default"] = "Host=127.0.0.1;Port=1;Database=docviet;Username=docviet_app;Password=UNREACHABLE_SECRET",
            ["Storage:HealthCheckUrl"] = "http://127.0.0.1:1/minio/health/live",
        });

        using HttpClient client = factory.CreateClient();
        using HttpResponseMessage response = await client.GetAsync(new Uri("/health/live", UriKind.Relative));

        response.StatusCode.ShouldBe(HttpStatusCode.OK);
        response.Content.Headers.ContentType?.MediaType.ShouldBe("application/json");
        response.Headers.CacheControl?.NoStore.ShouldBeTrue();
        response.Headers.Contains("Server").ShouldBeFalse();

        using JsonDocument doc = JsonDocument.Parse(await response.Content.ReadAsStringAsync());
        JsonElement root = doc.RootElement;
        root.GetProperty("status").GetString().ShouldBe("Healthy");
        root.GetProperty("checks").GetArrayLength().ShouldBe(0);
    }

    [Fact]
    public async Task HealthReady_AllDependenciesHealthy_Returns200WithCheckBreakdown()
    {
        using WebApplicationFactory<Program> factory = CreateFactory(
            configureServices: services =>
            {
                services.Configure<HealthCheckServiceOptions>(options =>
                {
                    options.Registrations.Clear();
                    options.Registrations.Add(new HealthCheckRegistration(
                        "postgres",
                        new StaticHealthCheck(HealthCheckResult.Healthy()),
                        HealthStatus.Unhealthy,
                        ["ready"]));
                    options.Registrations.Add(new HealthCheckRegistration(
                        "storage",
                        new StaticHealthCheck(HealthCheckResult.Healthy()),
                        HealthStatus.Unhealthy,
                        ["ready"]));
                });
            });

        using HttpClient client = factory.CreateClient();
        using HttpResponseMessage response = await client.GetAsync(new Uri("/health/ready", UriKind.Relative));

        response.StatusCode.ShouldBe(HttpStatusCode.OK);
        response.Content.Headers.ContentType?.MediaType.ShouldBe("application/json");
        response.Headers.CacheControl?.NoStore.ShouldBeTrue();

        using JsonDocument doc = JsonDocument.Parse(await response.Content.ReadAsStringAsync());
        JsonElement root = doc.RootElement;
        root.GetProperty("status").GetString().ShouldBe("Healthy");

        JsonElement checks = root.GetProperty("checks");
        checks.GetArrayLength().ShouldBe(2);
        checks[0].GetProperty("name").GetString().ShouldBe("postgres");
        checks[0].GetProperty("status").GetString().ShouldBe("Healthy");
        checks[1].GetProperty("name").GetString().ShouldBe("storage");
        checks[1].GetProperty("status").GetString().ShouldBe("Healthy");
    }

    [Fact]
    public async Task HealthReady_DatabaseUnreachable_Returns503WithoutLeakingSecrets()
    {
        const string SecretPassword = "TOP_SECRET_POSTGRES_PASSWORD_999";

        using WebApplicationFactory<Program> factory = CreateFactory(new Dictionary<string, string?>
        {
            ["ConnectionStrings:Default"] =
                $"Host=127.0.0.1;Port=1;Database=docviet;Username=docviet_app;Password={SecretPassword};Timeout=1",
            ["Storage:HealthCheckEnabled"] = "false",
        });

        using HttpClient client = factory.CreateClient();
        using HttpResponseMessage response = await client.GetAsync(new Uri("/health/ready", UriKind.Relative));

        response.StatusCode.ShouldBe(HttpStatusCode.ServiceUnavailable);
        response.Content.Headers.ContentType?.MediaType.ShouldBe("application/json");
        response.Headers.CacheControl?.NoStore.ShouldBeTrue();

        string body = await response.Content.ReadAsStringAsync();
        body.ShouldNotContain(SecretPassword);
        body.ShouldNotContain("Npgsql");
        body.ShouldNotContain("StackTrace");

        using JsonDocument doc = JsonDocument.Parse(body);
        JsonElement root = doc.RootElement;
        root.GetProperty("status").GetString().ShouldBe("Unhealthy");

        JsonElement postgresCheck = root.GetProperty("checks")
            .EnumerateArray()
            .Single(c => c.GetProperty("name").GetString() == "postgres");
        postgresCheck.GetProperty("status").GetString().ShouldBe("Unhealthy");
    }

    [Fact]
    public async Task HealthReady_StorageUnreachable_Returns503Unhealthy()
    {
        using WebApplicationFactory<Program> factory = CreateFactory(
            configuration: new Dictionary<string, string?>
            {
                ["Storage:HealthCheckEnabled"] = "true",
                ["Storage:HealthCheckUrl"] = "http://127.0.0.1:1/minio/health/live",
                ["Storage:HealthCheckTimeoutSeconds"] = "1",
            },
            configureServices: services =>
            {
                services.Configure<HealthCheckServiceOptions>(options =>
                {
                    HealthCheckRegistration? existingPostgres = options.Registrations
                        .FirstOrDefault(r => r.Name == "postgres");
                    if (existingPostgres is not null)
                    {
                        options.Registrations.Remove(existingPostgres);
                    }

                    options.Registrations.Add(new HealthCheckRegistration(
                        "postgres",
                        new StaticHealthCheck(HealthCheckResult.Healthy()),
                        HealthStatus.Unhealthy,
                        ["ready"]));
                });
            });

        using HttpClient client = factory.CreateClient();
        using HttpResponseMessage response = await client.GetAsync(new Uri("/health/ready", UriKind.Relative));

        response.StatusCode.ShouldBe(HttpStatusCode.ServiceUnavailable);

        using JsonDocument doc = JsonDocument.Parse(await response.Content.ReadAsStringAsync());
        JsonElement root = doc.RootElement;
        root.GetProperty("status").GetString().ShouldBe("Unhealthy");

        JsonElement storageCheck = root.GetProperty("checks")
            .EnumerateArray()
            .Single(c => c.GetProperty("name").GetString() == "storage");
        storageCheck.GetProperty("status").GetString().ShouldBe("Unhealthy");
    }

    private static WebApplicationFactory<Program> CreateFactory(
        IDictionary<string, string?>? configuration = null,
        Action<IServiceCollection>? configureServices = null) =>
        new WebApplicationFactory<Program>().WithWebHostBuilder(builder =>
        {
            builder.UseEnvironment("Development");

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

    private sealed class StaticHealthCheck(HealthCheckResult result) : IHealthCheck
    {
        public Task<HealthCheckResult> CheckHealthAsync(
            HealthCheckContext context,
            CancellationToken cancellationToken = default) =>
            Task.FromResult(result);
    }
}
