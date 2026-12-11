namespace DocViet.Infrastructure.Options;

public sealed class CreatorOptions
{
    public const string SectionName = "Creator";

    public Guid ConfiguredUserId { get; init; }
}

