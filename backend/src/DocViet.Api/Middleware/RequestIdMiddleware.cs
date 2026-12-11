using System.Text.RegularExpressions;

namespace DocViet.Api.Middleware;

internal sealed partial class RequestIdMiddleware
{
    public const string HeaderName = "X-Request-Id";
    private const int MaxRequestIdLength = 64;

    private readonly RequestDelegate _next;

    public RequestIdMiddleware(RequestDelegate next)
    {
        ArgumentNullException.ThrowIfNull(next);
        _next = next;
    }

    public Task InvokeAsync(HttpContext context)
    {
        ArgumentNullException.ThrowIfNull(context);

        string requestId = ResolveRequestId(context);
        context.TraceIdentifier = requestId;

        context.Response.OnStarting(() =>
        {
            context.Response.Headers[HeaderName] = requestId;
            return Task.CompletedTask;
        });

        return _next(context);
    }

    private static string ResolveRequestId(HttpContext context)
    {
        if (context.Request.Headers.TryGetValue(HeaderName, out var values))
        {
            string? candidate = values.FirstOrDefault()?.Trim();
            if (!string.IsNullOrEmpty(candidate) &&
                candidate.Length <= MaxRequestIdLength &&
                AllowedRequestIdPattern().IsMatch(candidate))
            {
                return candidate;
            }
        }

        return Guid.CreateVersion7().ToString("N");
    }

    [GeneratedRegex("^[a-zA-Z0-9._-]+$", RegexOptions.CultureInvariant)]
    private static partial Regex AllowedRequestIdPattern();
}

