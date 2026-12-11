using System.Diagnostics;
using Serilog.Core;
using Serilog.Events;

namespace DocViet.Api.Logging;

public sealed class ActivityTraceEnricher : ILogEventEnricher
{
    public void Enrich(LogEvent logEvent, ILogEventPropertyFactory propertyFactory)
    {
        ArgumentNullException.ThrowIfNull(logEvent);
        ArgumentNullException.ThrowIfNull(propertyFactory);

        Activity? activity = Activity.Current;
        if (activity is not null && activity.TraceId != default)
        {
            logEvent.AddOrUpdateProperty(propertyFactory.CreateProperty("TraceId", activity.TraceId.ToString()));
            logEvent.AddOrUpdateProperty(propertyFactory.CreateProperty("SpanId", activity.SpanId.ToString()));
        }

        RequestLogScope? scope = RequestLogScope.Current;
        if (scope is null)
        {
            return;
        }

        if (activity is null || activity.TraceId == default)
        {
            logEvent.AddOrUpdateProperty(propertyFactory.CreateProperty("TraceId", scope.TraceId));
        }

        // Override ASP.NET Core's early hosting RequestId (raw Kestrel TraceIdentifier)
        // with the normalized X-Request-Id resolved by RequestIdMiddleware.
        logEvent.AddOrUpdateProperty(propertyFactory.CreateProperty("RequestId", scope.RequestId));

        if (!string.IsNullOrEmpty(scope.UserId))
        {
            logEvent.AddOrUpdateProperty(propertyFactory.CreateProperty("UserId", scope.UserId));
        }
    }
}

internal sealed class RequestLogScope
{
    private static readonly AsyncLocal<RequestLogScope?> _current = new();

    private RequestLogScope(string traceId, string requestId, string? userId)
    {
        TraceId = traceId;
        RequestId = requestId;
        UserId = userId;
    }

    public static RequestLogScope? Current => _current.Value;

    public string TraceId { get; }

    public string RequestId { get; }

    public string? UserId { get; }

    public static IDisposable Begin(string traceId, string requestId, string? userId)
    {
        RequestLogScope? previous = _current.Value;
        _current.Value = new RequestLogScope(traceId, requestId, userId);
        return new ScopeRestorer(previous);
    }

    private sealed class ScopeRestorer(RequestLogScope? previous) : IDisposable
    {
        public void Dispose()
        {
            _current.Value = previous;
        }
    }
}
