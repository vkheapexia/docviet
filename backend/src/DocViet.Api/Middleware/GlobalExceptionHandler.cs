using System.Text.Json;
using DocViet.Api.Extensions;
using DocViet.SharedKernel;
using Microsoft.AspNetCore.Diagnostics;
using Microsoft.AspNetCore.Mvc;

namespace DocViet.Api.Middleware;

internal sealed class GlobalExceptionHandler : IExceptionHandler
{
    private readonly IProblemDetailsService _problemDetailsService;
    private readonly ILogger<GlobalExceptionHandler> _logger;

    public GlobalExceptionHandler(
        IProblemDetailsService problemDetailsService,
        ILogger<GlobalExceptionHandler> logger)
    {
        ArgumentNullException.ThrowIfNull(problemDetailsService);
        ArgumentNullException.ThrowIfNull(logger);

        _problemDetailsService = problemDetailsService;
        _logger = logger;
    }

    public async ValueTask<bool> TryHandleAsync(
        HttpContext httpContext,
        Exception exception,
        CancellationToken cancellationToken)
    {
        ArgumentNullException.ThrowIfNull(httpContext);
        ArgumentNullException.ThrowIfNull(exception);

        if (exception is OperationCanceledException && httpContext.RequestAborted.IsCancellationRequested)
        {
            httpContext.Response.StatusCode = 499;
            return true;
        }

        string traceId = DocVietProblemDetails.ResolveTraceId(httpContext);
        Error error = MapExceptionToError(exception, traceId);

        ProblemDetails problem = DocVietProblemDetails.Create(error, httpContext);
        httpContext.Response.StatusCode = problem.Status ?? StatusCodes.Status500InternalServerError;

        return await _problemDetailsService.TryWriteAsync(
            new ProblemDetailsContext
            {
                HttpContext = httpContext,
                ProblemDetails = problem,
                Exception = null, // Never allow framework middleware to leak exception details into HTTP responses
            }).ConfigureAwait(false);
    }

    private Error MapExceptionToError(Exception exception, string traceId)
    {
        switch (exception)
        {
            case DomainException domainException:
                GlobalExceptionLogMessages.DomainExceptionHandled(_logger, domainException.Error.Code, traceId);
                return domainException.Error;

            case BadHttpRequestException:
            case JsonException:
                GlobalExceptionLogMessages.BadRequestExceptionHandled(_logger, exception.GetType().Name, traceId);
                return Error.Validation("INVALID_REQUEST");

            default:
                GlobalExceptionLogMessages.UnhandledExceptionOccurred(_logger, exception, traceId);
                return Error.Unexpected("INTERNAL_ERROR");
        }
    }
}

internal static partial class GlobalExceptionLogMessages
{
    [LoggerMessage(
        EventId = 2001,
        Level = LogLevel.Warning,
        Message = "Domain exception handled with code {ErrorCode} (TraceId: {TraceId})")]
    public static partial void DomainExceptionHandled(ILogger logger, string errorCode, string traceId);

    [LoggerMessage(
        EventId = 2002,
        Level = LogLevel.Warning,
        Message = "Malformed HTTP request ({ExceptionType}) rejected (TraceId: {TraceId})")]
    public static partial void BadRequestExceptionHandled(ILogger logger, string exceptionType, string traceId);

    [LoggerMessage(
        EventId = 2003,
        Level = LogLevel.Error,
        Message = "Unhandled exception occurred (TraceId: {TraceId})")]
    public static partial void UnhandledExceptionOccurred(ILogger logger, Exception exception, string traceId);
}

