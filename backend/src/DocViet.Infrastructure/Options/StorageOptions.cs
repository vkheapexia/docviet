using System.ComponentModel.DataAnnotations;

namespace DocViet.Infrastructure.Options;

public sealed class StorageOptions
{
    public const string SectionName = "Storage";

    public Uri? Endpoint { get; init; }

    public string? Bucket { get; init; }

    public Uri? PublicBaseUrl { get; init; }

    public Uri? HealthCheckUrl { get; init; }

    public bool HealthCheckEnabled { get; init; } = true;

    [Range(1, 30)]
    public int HealthCheckTimeoutSeconds { get; init; } = 3;
}
