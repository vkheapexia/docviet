namespace DocViet.Api.Options;

public sealed class SerilogOptions
{
    public const string SectionName = "Serilog";

    public Uri? SeqUrl { get; init; }

    public bool? UseCompactJsonConsole { get; init; }
}

public sealed class OtelOptions
{
    public const string SectionName = "Otel";

    public string ServiceName { get; init; } = "docviet-api";

    public Uri? Endpoint { get; init; }

    public string Protocol { get; init; } = "HttpProtobuf";
}

public sealed class OpenApiOptions
{
    public const string SectionName = "OpenApi";

    public bool Enabled { get; init; }

    public string? StagingAccessKey { get; init; }

    public bool IncludeInternalEndpoints { get; init; }
}
