using DocViet.Infrastructure.Options;
using Microsoft.Extensions.Diagnostics.HealthChecks;
using Microsoft.Extensions.Logging;
using Microsoft.Extensions.Options;
using Npgsql;

namespace DocViet.Infrastructure.Health;

public sealed class PostgresHealthCheck : IHealthCheck
{
    private static readonly TimeSpan _probeTimeout = TimeSpan.FromSeconds(3);
    private readonly DatabaseOptions _databaseOptions;
    private readonly ILogger<PostgresHealthCheck> _logger;

    public PostgresHealthCheck(
        IOptions<DatabaseOptions> databaseOptions,
        ILogger<PostgresHealthCheck> logger)
    {
        ArgumentNullException.ThrowIfNull(databaseOptions);
        ArgumentNullException.ThrowIfNull(logger);

        _databaseOptions = databaseOptions.Value;
        _logger = logger;
    }

    public async Task<HealthCheckResult> CheckHealthAsync(
        HealthCheckContext context,
        CancellationToken cancellationToken = default)
    {
        using var timeoutCts = CancellationTokenSource.CreateLinkedTokenSource(cancellationToken);
        timeoutCts.CancelAfter(_probeTimeout);

        try
        {
            await using var connection = new NpgsqlConnection(_databaseOptions.Default);
            await connection.OpenAsync(timeoutCts.Token).ConfigureAwait(false);

            await using var command = new NpgsqlCommand("SELECT 1;", connection);
            command.CommandTimeout = (int)_probeTimeout.TotalSeconds;
            object? result = await command.ExecuteScalarAsync(timeoutCts.Token).ConfigureAwait(false);

            return result is not null
                ? HealthCheckResult.Healthy()
                : HealthCheckResult.Unhealthy("Database probe returned no result.");
        }
        catch (OperationCanceledException) when (cancellationToken.IsCancellationRequested)
        {
            throw;
        }
        catch (Exception ex) when (ex is NpgsqlException or TimeoutException or OperationCanceledException or InvalidOperationException)
        {
            PostgresHealthLogMessages.ReadinessCheckFailed(_logger, ex.GetType().Name);
            return HealthCheckResult.Unhealthy("Database unavailable.");
        }
    }
}

internal static partial class PostgresHealthLogMessages
{
    [LoggerMessage(
        EventId = 3001,
        Level = LogLevel.Warning,
        Message = "PostgreSQL readiness health check failed with {ExceptionType}")]
    public static partial void ReadinessCheckFailed(ILogger logger, string exceptionType);
}
