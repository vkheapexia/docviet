using System.Diagnostics;
using System.Globalization;
using DocViet.SharedKernel;
using Microsoft.AspNetCore.Mvc;

namespace DocViet.Api.Extensions;

public static class DocVietProblemDetails
{
    public static ProblemDetails Create(Error error, HttpContext httpContext)
    {
        ArgumentNullException.ThrowIfNull(error);
        ArgumentNullException.ThrowIfNull(httpContext);

        (int statusCode, string title, string typeUri) = MapMetadata(error.Type);

        if (error.Type == ErrorType.RateLimited &&
            error.Parameters is not null &&
            error.Parameters.TryGetValue("retryAfterSeconds", out object? retryObj) &&
            retryObj is not null)
        {
            string? retryAfter = Convert.ToString(retryObj, CultureInfo.InvariantCulture);
            if (!string.IsNullOrWhiteSpace(retryAfter))
            {
                httpContext.Response.Headers.RetryAfter = retryAfter;
            }
        }

        var problem = new ProblemDetails
        {
            Type = typeUri,
            Title = title,
            Status = statusCode,
            Instance = httpContext.Request.Path.Value,
        };

        problem.Extensions["code"] = error.Code;
        problem.Extensions["traceId"] = ResolveTraceId(httpContext);

        if (error.Parameters is { Count: > 0 })
        {
            problem.Extensions["params"] = error.Parameters;
        }

        if (error.FieldErrors is { Count: > 0 })
        {
            problem.Extensions["errors"] = error.FieldErrors;
        }

        return problem;
    }

    public static void EnrichDefaults(ProblemDetails problem, HttpContext httpContext)
    {
        ArgumentNullException.ThrowIfNull(problem);
        ArgumentNullException.ThrowIfNull(httpContext);

        int status = problem.Status ?? StatusCodes.Status500InternalServerError;
        (int _, string defaultTitle, string defaultType) = MapMetadata(MapStatusToErrorType(status));

        problem.Type ??= defaultType;
        problem.Title ??= defaultTitle;
        problem.Instance ??= httpContext.Request.Path.Value;

        if (!problem.Extensions.ContainsKey("code"))
        {
            problem.Extensions["code"] = MapDefaultCode(status);
        }

        // Always normalize traceId to the W3C TraceId so HTTP error payloads
        // match Serilog and OpenTelemetry traces (overriding ASP.NET Core's full traceparent default).
        problem.Extensions["traceId"] = ResolveTraceId(httpContext);
    }

    public static string ResolveTraceId(HttpContext httpContext)
    {
        ArgumentNullException.ThrowIfNull(httpContext);

        Activity? current = Activity.Current;
        if (current is not null && current.TraceId != default)
        {
            return current.TraceId.ToString();
        }

        return httpContext.TraceIdentifier;
    }

    private static (int StatusCode, string Title, string TypeUri) MapMetadata(ErrorType errorType) =>
        errorType switch
        {
            ErrorType.Validation => (
                StatusCodes.Status400BadRequest,
                "Bad Request",
                "https://datatracker.ietf.org/doc/html/rfc9110#section-15.5.1"),
            ErrorType.Unauthenticated => (
                StatusCodes.Status401Unauthorized,
                "Unauthorized",
                "https://datatracker.ietf.org/doc/html/rfc9110#section-15.5.2"),
            ErrorType.Forbidden => (
                StatusCodes.Status403Forbidden,
                "Forbidden",
                "https://datatracker.ietf.org/doc/html/rfc9110#section-15.5.4"),
            ErrorType.NotFound => (
                StatusCodes.Status404NotFound,
                "Not Found",
                "https://datatracker.ietf.org/doc/html/rfc9110#section-15.5.5"),
            ErrorType.Conflict => (
                StatusCodes.Status409Conflict,
                "Conflict",
                "https://datatracker.ietf.org/doc/html/rfc9110#section-15.5.10"),
            ErrorType.PreconditionFailed => (
                StatusCodes.Status412PreconditionFailed,
                "Precondition Failed",
                "https://datatracker.ietf.org/doc/html/rfc9110#section-15.5.13"),
            ErrorType.RateLimited => (
                StatusCodes.Status429TooManyRequests,
                "Too Many Requests",
                "https://datatracker.ietf.org/doc/html/rfc6585#section-4"),
            _ => (
                StatusCodes.Status500InternalServerError,
                "Internal Server Error",
                "https://datatracker.ietf.org/doc/html/rfc9110#section-15.6.1"),
        };

    private static ErrorType MapStatusToErrorType(int statusCode) =>
        statusCode switch
        {
            StatusCodes.Status400BadRequest => ErrorType.Validation,
            StatusCodes.Status401Unauthorized => ErrorType.Unauthenticated,
            StatusCodes.Status403Forbidden => ErrorType.Forbidden,
            StatusCodes.Status404NotFound => ErrorType.NotFound,
            StatusCodes.Status409Conflict => ErrorType.Conflict,
            StatusCodes.Status412PreconditionFailed => ErrorType.PreconditionFailed,
            StatusCodes.Status429TooManyRequests => ErrorType.RateLimited,
            _ => ErrorType.Unexpected,
        };

    private static string MapDefaultCode(int statusCode) =>
        statusCode switch
        {
            StatusCodes.Status400BadRequest => "INVALID_REQUEST",
            StatusCodes.Status401Unauthorized => "AUTH_REQUIRED",
            StatusCodes.Status403Forbidden => "FORBIDDEN",
            StatusCodes.Status404NotFound => "RESOURCE_NOT_FOUND",
            StatusCodes.Status405MethodNotAllowed => "METHOD_NOT_ALLOWED",
            StatusCodes.Status409Conflict => "CONFLICT",
            StatusCodes.Status412PreconditionFailed => "STALE_VERSION",
            StatusCodes.Status429TooManyRequests => "RATE_LIMITED",
            _ => "INTERNAL_ERROR",
        };
}

