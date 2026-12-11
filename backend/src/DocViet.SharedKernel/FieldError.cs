namespace DocViet.SharedKernel;

public sealed record FieldError(
    string Field,
    string Code,
    IReadOnlyDictionary<string, object?>? Parameters = null);

