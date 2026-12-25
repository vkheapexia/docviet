using System.Text.Json;
using DocViet.Infrastructure.Health;
using Microsoft.AspNetCore.Diagnostics.HealthChecks;
using Microsoft.Extensions.Diagnostics.HealthChecks;

namespace DocViet.Api.Extensions;

public static class HealthCheckExtensions
{
    public const string ReadyTag = "ready";

    private static readonly JsonSerializerOptions _jsonOptions = new()
    {
        PropertyNamingPolicy = JsonNamingPolicy.CamelCase,
    };

    public static IServiceCollection AddDocVietHealthChecks(this IServiceCollection services)
    {
        ArgumentNullException.ThrowIfNull(services);

        services.AddHealthChecks()
            .AddCheck<PostgresHealthCheck>(
                name: "postgres",
                failureStatus: HealthStatus.Unhealthy,
                tags: [ReadyTag])
            .AddCheck<StorageHealthCheck>(
                name: "storage",
                failureStatus: HealthStatus.Unhealthy,
                tags: [ReadyTag]);

        return services;
    }

    public static WebApplication MapDocVietHealthChecks(this WebApplication app)
    {
        ArgumentNullException.ThrowIfNull(app);

        app.MapHealthChecks(
            "/health/live",
            new HealthCheckOptions
            {
                Predicate = _ => false,
                ResponseWriter = WriteHealthResponseAsync,
                ResultStatusCodes =
                {
                    [HealthStatus.Healthy] = StatusCodes.Status200OK,
                    [HealthStatus.Degraded] = StatusCodes.Status503ServiceUnavailable,
                    [HealthStatus.Unhealthy] = StatusCodes.Status503ServiceUnavailable,
                },
            })
            .AllowAnonymous()
            .ExcludeFromDescription();

        app.MapHealthChecks(
            "/health/ready",
            new HealthCheckOptions
            {
                Predicate = registration => registration.Tags.Contains(ReadyTag),
                ResponseWriter = WriteHealthResponseAsync,
                ResultStatusCodes =
                {
                    [HealthStatus.Healthy] = StatusCodes.Status200OK,
                    [HealthStatus.Degraded] = StatusCodes.Status503ServiceUnavailable,
                    [HealthStatus.Unhealthy] = StatusCodes.Status503ServiceUnavailable,
                },
            })
            .AllowAnonymous()
            .ExcludeFromDescription();

        return app;
    }

    private static Task WriteHealthResponseAsync(HttpContext context, HealthReport report)
    {
        context.Response.ContentType = "application/json; charset=utf-8";
        context.Response.Headers.CacheControl = "no-store";

        // Deliberately omit exception messages, descriptions, and data dictionaries
        // so infrastructure details or connection strings can never leak to callers.
        var payload = new HealthResponse(
            Status: report.Status.ToString(),
            DurationMs: Math.Round(report.TotalDuration.TotalMilliseconds, 2),
            Checks: report.Entries
                .Select(entry => new HealthCheckEntryResponse(
                    Name: entry.Key,
                    Status: entry.Value.Status.ToString(),
                    DurationMs: Math.Round(entry.Value.Duration.TotalMilliseconds, 2)))
                .ToArray());

        return context.Response.WriteAsJsonAsync(payload, _jsonOptions, context.RequestAborted);
    }

    private sealed record HealthResponse(
        string Status,
        double DurationMs,
        IReadOnlyList<HealthCheckEntryResponse> Checks);

    private sealed record HealthCheckEntryResponse(
        string Name,
        string Status,
        double DurationMs);
}
