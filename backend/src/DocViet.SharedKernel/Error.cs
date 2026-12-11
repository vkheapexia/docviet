namespace DocViet.SharedKernel;

public sealed record Error
{
    public static readonly Error None = new(string.Empty, ErrorType.Unexpected);

    public Error(
        string code,
        ErrorType type,
        IReadOnlyDictionary<string, object?>? parameters = null,
        IReadOnlyList<FieldError>? fieldErrors = null)
    {
        ArgumentNullException.ThrowIfNull(code);

        Code = code;
        Type = type;
        Parameters = parameters;
        FieldErrors = fieldErrors;
    }

    public string Code { get; }

    public ErrorType Type { get; }

    public IReadOnlyDictionary<string, object?>? Parameters { get; }

    public IReadOnlyList<FieldError>? FieldErrors { get; }

    public static Error Validation(
        string code = "VALIDATION_FAILED",
        IReadOnlyList<FieldError>? fieldErrors = null,
        IReadOnlyDictionary<string, object?>? parameters = null) =>
        new(code, ErrorType.Validation, parameters, fieldErrors);

    public static Error Unauthenticated(
        string code = "AUTH_REQUIRED",
        IReadOnlyDictionary<string, object?>? parameters = null) =>
        new(code, ErrorType.Unauthenticated, parameters);

    public static Error Forbidden(
        string code = "FORBIDDEN",
        IReadOnlyDictionary<string, object?>? parameters = null) =>
        new(code, ErrorType.Forbidden, parameters);

    public static Error NotFound(
        string code = "RESOURCE_NOT_FOUND",
        IReadOnlyDictionary<string, object?>? parameters = null) =>
        new(code, ErrorType.NotFound, parameters);

    public static Error Conflict(
        string code = "CONFLICT",
        IReadOnlyDictionary<string, object?>? parameters = null) =>
        new(code, ErrorType.Conflict, parameters);

    public static Error PreconditionFailed(
        string code = "STALE_VERSION",
        IReadOnlyDictionary<string, object?>? parameters = null) =>
        new(code, ErrorType.PreconditionFailed, parameters);

    public static Error RateLimited(
        int? retryAfterSeconds = null,
        string code = "RATE_LIMITED")
    {
        IReadOnlyDictionary<string, object?>? parameters = retryAfterSeconds.HasValue
            ? new Dictionary<string, object?> { ["retryAfterSeconds"] = retryAfterSeconds.Value }
            : null;

        return new Error(code, ErrorType.RateLimited, parameters);
    }

    public static Error Unexpected(
        string code = "INTERNAL_ERROR",
        IReadOnlyDictionary<string, object?>? parameters = null) =>
        new(code, ErrorType.Unexpected, parameters);
}

