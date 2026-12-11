using DocViet.Infrastructure.Options;
using Microsoft.Extensions.Diagnostics.HealthChecks;
using Microsoft.Extensions.Logging;
using Microsoft.Extensions.Options;

namespace DocViet.Infrastructure.Health;

public sealed class StorageHealthCheck : IHealthCheck
{
    public const string HttpClientName = "DocVietStorageHealth";

    private readonly IHttpClientFactory _httpClientFactory;
    private readonly StorageOptions _storageOptions;
    private readonly ILogger<StorageHealthCheck> _logger;

    public StorageHealthCheck(
        IHttpClientFactory httpClientFactory,
        IOptions<StorageOptions> storageOptions,
        ILogger<StorageHealthCheck> logger)
    {
        ArgumentNullException.ThrowIfNull(httpClientFactory);
        ArgumentNullException.ThrowIfNull(storageOptions);
        ArgumentNullException.ThrowIfNull(logger);

        _httpClientFactory = httpClientFactory;
        _storageOptions = storageOptions.Value;
        _logger = logger;
    }

    public async Task<HealthCheckResult> CheckHealthAsync(
        HealthCheckContext context,
        CancellationToken cancellationToken = default)
    {
        if (!_storageOptions.HealthCheckEnabled)
        {
            return HealthCheckResult.Healthy();
        }

        Uri? probeUri = ResolveProbeUri(out bool requireSuccessStatus);
        if (probeUri is null)
        {
            return HealthCheckResult.Healthy();
        }

        using var timeoutCts = CancellationTokenSource.CreateLinkedTokenSource(cancellationToken);
        timeoutCts.CancelAfter(TimeSpan.FromSeconds(_storageOptions.HealthCheckTimeoutSeconds));

        try
        {
            HttpClient client = _httpClientFactory.CreateClient(HttpClientName);
            using var request = new HttpRequestMessage(
                requireSuccessStatus ? HttpMethod.Get : HttpMethod.Head,
                probeUri);

            using HttpResponseMessage response = await client
                .SendAsync(request, HttpCompletionOption.ResponseHeadersRead, timeoutCts.Token)
                .ConfigureAwait(false);

            bool isHealthy = requireSuccessStatus
                ? response.IsSuccessStatusCode
                : (int)response.StatusCode < 500;

            if (isHealthy)
            {
                return HealthCheckResult.Healthy();
            }

            StorageHealthLogMessages.ReadinessCheckReturnedErrorStatus(_logger, (int)response.StatusCode);
            return HealthCheckResult.Unhealthy("Storage unavailable.");
        }
        catch (OperationCanceledException) when (cancellationToken.IsCancellationRequested)
        {
            throw;
        }
        catch (Exception ex) when (ex is HttpRequestException or TaskCanceledException or OperationCanceledException)
        {
            StorageHealthLogMessages.ReadinessCheckFailed(_logger, ex.GetType().Name);
            return HealthCheckResult.Unhealthy("Storage unavailable.");
        }
    }

    private Uri? ResolveProbeUri(out bool requireSuccessStatus)
    {
        if (IsValidHttpUri(_storageOptions.HealthCheckUrl))
        {
            requireSuccessStatus = true;
            return _storageOptions.HealthCheckUrl;
        }

        if (IsValidHttpUri(_storageOptions.Endpoint))
        {
            requireSuccessStatus = false;
            return _storageOptions.Endpoint;
        }

        requireSuccessStatus = false;
        return null;
    }

    private static bool IsValidHttpUri(Uri? uri) =>
        uri is { IsAbsoluteUri: true } &&
        (string.Equals(uri.Scheme, Uri.UriSchemeHttp, StringComparison.OrdinalIgnoreCase) ||
         string.Equals(uri.Scheme, Uri.UriSchemeHttps, StringComparison.OrdinalIgnoreCase));
}

internal static partial class StorageHealthLogMessages
{
    [LoggerMessage(
        EventId = 3002,
        Level = LogLevel.Warning,
        Message = "Storage readiness health check returned unexpected HTTP status {StatusCode}")]
    public static partial void ReadinessCheckReturnedErrorStatus(ILogger logger, int statusCode);

    [LoggerMessage(
        EventId = 3003,
        Level = LogLevel.Warning,
        Message = "Storage readiness health check failed with {ExceptionType}")]
    public static partial void ReadinessCheckFailed(ILogger logger, string exceptionType);
}
