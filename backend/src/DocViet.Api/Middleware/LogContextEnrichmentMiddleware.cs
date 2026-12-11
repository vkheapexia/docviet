using DocViet.Api.Extensions;
using DocViet.Api.Logging;
using DocViet.Application.Abstractions;

namespace DocViet.Api.Middleware;

internal sealed class LogContextEnrichmentMiddleware
{
    private readonly RequestDelegate _next;

    public LogContextEnrichmentMiddleware(RequestDelegate next)
    {
        ArgumentNullException.ThrowIfNull(next);
        _next = next;
    }

    public async Task InvokeAsync(HttpContext context, ICurrentUser currentUser)
    {
        ArgumentNullException.ThrowIfNull(context);
        ArgumentNullException.ThrowIfNull(currentUser);

        string traceId = DocVietProblemDetails.ResolveTraceId(context);
        string requestId = context.TraceIdentifier;
        string? userId = currentUser.UserId?.ToString("D");

        using (RequestLogScope.Begin(traceId, requestId, userId))
        {
            await _next(context).ConfigureAwait(false);
        }
    }
}
