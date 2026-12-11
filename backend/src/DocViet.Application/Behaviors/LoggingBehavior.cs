using System.Diagnostics;
using DocViet.Application.Abstractions.Messaging;
using DocViet.SharedKernel;
using Microsoft.Extensions.Logging;

namespace DocViet.Application.Behaviors;

internal sealed class LoggingBehavior<TRequest, TResponse> : IPipelineBehavior<TRequest, TResponse>
    where TRequest : IRequest<TResponse>
    where TResponse : Result
{
    private readonly ILogger<LoggingBehavior<TRequest, TResponse>> _logger;

    public LoggingBehavior(ILogger<LoggingBehavior<TRequest, TResponse>> logger)
    {
        ArgumentNullException.ThrowIfNull(logger);
        _logger = logger;
    }

    public async Task<TResponse> Handle(
        TRequest request,
        RequestHandlerNext<TResponse> next,
        CancellationToken cancellationToken)
    {
        string requestName = typeof(TRequest).Name;
        long startedAt = Stopwatch.GetTimestamp();

        ApplicationLogMessages.HandlingRequest(_logger, requestName);

        try
        {
            TResponse response = await next(cancellationToken).ConfigureAwait(false);
            double elapsedMs = Stopwatch.GetElapsedTime(startedAt).TotalMilliseconds;

            if (response.IsSuccess)
            {
                ApplicationLogMessages.HandledRequestSuccessfully(_logger, requestName, elapsedMs);
            }
            else
            {
                ApplicationLogMessages.HandledRequestWithFailure(
                    _logger,
                    requestName,
                    response.Error.Code,
                    response.Error.Type,
                    elapsedMs);
            }

            return response;
        }
        catch (Exception ex)
        {
            double elapsedMs = Stopwatch.GetElapsedTime(startedAt).TotalMilliseconds;
            ApplicationLogMessages.RequestThrewUnhandledException(_logger, ex, requestName, elapsedMs);
            throw;
        }
    }
}

internal static partial class ApplicationLogMessages
{
    [LoggerMessage(
        EventId = 1001,
        Level = LogLevel.Information,
        Message = "Handling request {RequestName}")]
    public static partial void HandlingRequest(ILogger logger, string requestName);

    [LoggerMessage(
        EventId = 1002,
        Level = LogLevel.Information,
        Message = "Handled request {RequestName} successfully in {ElapsedMs:F1}ms")]
    public static partial void HandledRequestSuccessfully(ILogger logger, string requestName, double elapsedMs);

    [LoggerMessage(
        EventId = 1003,
        Level = LogLevel.Warning,
        Message = "Handled request {RequestName} with failure {ErrorCode} ({ErrorType}) in {ElapsedMs:F1}ms")]
    public static partial void HandledRequestWithFailure(
        ILogger logger,
        string requestName,
        string errorCode,
        ErrorType errorType,
        double elapsedMs);

    [LoggerMessage(
        EventId = 1004,
        Level = LogLevel.Error,
        Message = "Request {RequestName} failed with unhandled exception after {ElapsedMs:F1}ms")]
    public static partial void RequestThrewUnhandledException(
        ILogger logger,
        Exception exception,
        string requestName,
        double elapsedMs);
}
