using System.ComponentModel.DataAnnotations;

namespace DocViet.Infrastructure.Options;

public sealed class DatabaseOptions
{
    public const string SectionName = "ConnectionStrings";

    [Required(AllowEmptyStrings = false)]
    public string Default { get; init; } = string.Empty;

    public string? Migrations { get; init; }
}

