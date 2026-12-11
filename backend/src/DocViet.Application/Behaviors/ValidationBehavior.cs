using System.Text;
using DocViet.Application.Abstractions.Messaging;
using DocViet.SharedKernel;
using FluentValidation;
using FluentValidation.Results;

namespace DocViet.Application.Behaviors;

internal sealed class ValidationBehavior<TRequest, TResponse> : IPipelineBehavior<TRequest, TResponse>
    where TRequest : IRequest<TResponse>
    where TResponse : Result, IResultFailureFactory<TResponse>
{
    private readonly IEnumerable<IValidator<TRequest>> _validators;

    public ValidationBehavior(IEnumerable<IValidator<TRequest>> validators)
    {
        ArgumentNullException.ThrowIfNull(validators);
        _validators = validators;
    }

    public async Task<TResponse> Handle(
        TRequest request,
        RequestHandlerNext<TResponse> next,
        CancellationToken cancellationToken)
    {
        if (!_validators.Any())
        {
            return await next(cancellationToken).ConfigureAwait(false);
        }

        var context = new ValidationContext<TRequest>(request);

        ValidationResult[] validationResults = await Task.WhenAll(
            _validators.Select(validator => validator.ValidateAsync(context, cancellationToken)))
            .ConfigureAwait(false);

        List<FieldError> fieldErrors = validationResults
            .SelectMany(result => result.Errors)
            .Where(failure => failure is not null)
            .Select(MapFieldError)
            .Distinct()
            .ToList();

        if (fieldErrors.Count > 0)
        {
            return TResponse.CreateFailure(Error.Validation("VALIDATION_FAILED", fieldErrors));
        }

        return await next(cancellationToken).ConfigureAwait(false);
    }

    private static FieldError MapFieldError(ValidationFailure failure)
    {
        string field = ToCamelCasePath(failure.PropertyName);
        string code = NormalizeErrorCode(failure.ErrorCode);

        return new FieldError(field, code);
    }

    private static string ToCamelCasePath(string? propertyPath)
    {
        if (string.IsNullOrWhiteSpace(propertyPath))
        {
            return string.Empty;
        }

        string[] segments = propertyPath.Split('.');
        for (int i = 0; i < segments.Length; i++)
        {
            string segment = segments[i];
            if (segment.Length > 0 && char.IsUpper(segment[0]))
            {
                segments[i] = string.Concat(char.ToLowerInvariant(segment[0]), segment[1..]);
            }
        }

        return string.Join('.', segments);
    }

    private static string NormalizeErrorCode(string? rawCode)
    {
        if (string.IsNullOrWhiteSpace(rawCode))
        {
            return "INVALID_VALUE";
        }

        // Keep already-normalized UPPER_SNAKE_CASE codes (e.g., STORY_TITLE_REQUIRED)
        if (rawCode.All(c => char.IsUpper(c) || char.IsDigit(c) || c == '_'))
        {
            return rawCode;
        }

        string trimmed = rawCode.EndsWith("Validator", StringComparison.Ordinal)
            ? rawCode[..^"Validator".Length]
            : rawCode;

        var builder = new StringBuilder(trimmed.Length + 8);
        for (int i = 0; i < trimmed.Length; i++)
        {
            char current = trimmed[i];
            if (i > 0 && char.IsUpper(current) && !char.IsUpper(trimmed[i - 1]) && trimmed[i - 1] != '_')
            {
                builder.Append('_');
            }

            builder.Append(char.ToUpperInvariant(current));
        }

        return builder.Length > 0 ? builder.ToString() : "INVALID_VALUE";
    }
}
