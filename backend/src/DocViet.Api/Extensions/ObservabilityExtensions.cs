using System.Globalization;
using System.Reflection;
using DocViet.Api.Logging;
using DocViet.Api.Options;
using DocViet.Application.Abstractions;
using Npgsql;
using OpenTelemetry.Exporter;
using OpenTelemetry.Metrics;
using OpenTelemetry.Resources;
using OpenTelemetry.Trace;
using Serilog;
using Serilog.Core;
using Serilog.Events;
using Serilog.Formatting.Compact;

namespace DocViet.Api.Extensions;

public static class ObservabilityExtensions
{
    public const string ApiActivitySourceName = "DocViet.Api";
    public const string ApplicationActivitySourceName = "DocViet.Application";

    public static Logger CreateBootstrapLogger() =>
        new LoggerConfiguration()
            .MinimumLevel.Information()
            .MinimumLevel.Override("Microsoft", LogEventLevel.Warning)
            .Enrich.FromLogContext()
            .WriteTo.Console(formatProvider: CultureInfo.InvariantCulture)
            .CreateLogger();

    public static WebApplicationBuilder AddObservability(this WebApplicationBuilder builder)
    {
        ArgumentNullException.ThrowIfNull(builder);

        builder.Services.AddOptions<SerilogOptions>()
            .Bind(builder.Configuration.GetSection(SerilogOptions.SectionName));

        builder.Services.AddOptions<OtelOptions>()
            .Bind(builder.Configuration.GetSection(OtelOptions.SectionName));

        string appVersion = ResolveApplicationVersion();

        builder.AddSerilogLogging(appVersion);
        builder.AddOpenTelemetryTelemetry(appVersion);

        return builder;
    }

    public static WebApplication UseRequestObservability(this WebApplication app)
    {
        ArgumentNullException.ThrowIfNull(app);

        app.UseSerilogRequestLogging(options =>
        {
            options.MessageTemplate =
                "HTTP {RequestMethod} {RequestPath} responded {StatusCode} in {Elapsed:0.0000} ms";

            options.GetLevel = (httpContext, _, exception) =>
            {
                if (exception is not null || httpContext.Response.StatusCode >= StatusCodes.Status500InternalServerError)
                {
                    return LogEventLevel.Error;
                }

                if (httpContext.Response.StatusCode >= StatusCodes.Status400BadRequest)
                {
                    return LogEventLevel.Warning;
                }

                if (IsHealthEndpoint(httpContext.Request.Path))
                {
                    return LogEventLevel.Verbose;
                }

                return LogEventLevel.Information;
            };

            options.EnrichDiagnosticContext = (diagnosticContext, httpContext) =>
            {
                diagnosticContext.Set("TraceId", DocVietProblemDetails.ResolveTraceId(httpContext));
                diagnosticContext.Set("RequestId", httpContext.TraceIdentifier);
                diagnosticContext.Set("RequestHost", httpContext.Request.Host.Value);
                diagnosticContext.Set("RequestScheme", httpContext.Request.Scheme);

                ICurrentUser? currentUser = httpContext.RequestServices.GetService<ICurrentUser>();
                if (currentUser?.UserId is Guid userId)
                {
                    diagnosticContext.Set("UserId", userId.ToString("D"));
                }
            };
        });

        return app;
    }

    public static Uri BuildOtlpSignalEndpoint(Uri baseEndpoint, string signalPath, OtlpExportProtocol protocol)
    {
        ArgumentNullException.ThrowIfNull(baseEndpoint);
        ArgumentException.ThrowIfNullOrWhiteSpace(signalPath);

        if (protocol == OtlpExportProtocol.Grpc)
        {
            return baseEndpoint;
        }

        string normalizedSignal = signalPath.TrimStart('/');
        string normalizedPath = baseEndpoint.AbsolutePath.TrimEnd('/');
        if (normalizedPath.EndsWith("/" + normalizedSignal, StringComparison.OrdinalIgnoreCase))
        {
            return baseEndpoint;
        }

        var uriBuilder = new UriBuilder(baseEndpoint)
        {
            Path = $"{normalizedPath}/{normalizedSignal}",
        };

        return uriBuilder.Uri;
    }

    internal static bool IsValidHttpUri(Uri? uri) =>
        uri is { IsAbsoluteUri: true } &&
        (string.Equals(uri.Scheme, Uri.UriSchemeHttp, StringComparison.OrdinalIgnoreCase) ||
         string.Equals(uri.Scheme, Uri.UriSchemeHttps, StringComparison.OrdinalIgnoreCase));

    private static void AddSerilogLogging(this WebApplicationBuilder builder, string appVersion)
    {
        builder.Host.UseSerilog(
            (context, services, loggerConfiguration) =>
            {
                SerilogOptions serilogOptions = context.Configuration
                    .GetSection(SerilogOptions.SectionName)
                    .Get<SerilogOptions>() ?? new SerilogOptions();

                OtelOptions otelOptions = context.Configuration
                    .GetSection(OtelOptions.SectionName)
                    .Get<OtelOptions>() ?? new OtelOptions();

                bool isDevelopment = context.HostingEnvironment.IsDevelopment();
                bool useCompactJson = serilogOptions.UseCompactJsonConsole ?? !isDevelopment;

                loggerConfiguration
                    .MinimumLevel.Is(isDevelopment ? LogEventLevel.Debug : LogEventLevel.Information)
                    .MinimumLevel.Override("Microsoft", LogEventLevel.Warning)
                    .MinimumLevel.Override("Microsoft.AspNetCore", LogEventLevel.Warning)
                    .MinimumLevel.Override("Microsoft.EntityFrameworkCore", LogEventLevel.Warning)
                    .MinimumLevel.Override("System", LogEventLevel.Warning)
                    .ReadFrom.Configuration(context.Configuration)
                    .Enrich.FromLogContext()
                    .Enrich.WithProperty("ServiceName", otelOptions.ServiceName)
                    .Enrich.WithProperty("Environment", context.HostingEnvironment.EnvironmentName)
                    .Enrich.WithProperty("Version", appVersion)
                    .Enrich.With<ActivityTraceEnricher>()
                    .Enrich.With<SensitiveDataEnricher>()
                    .Destructure.With<SensitiveDataDestructuringPolicy>();

                if (useCompactJson)
                {
                    loggerConfiguration.WriteTo.Console(new RenderedCompactJsonFormatter());
                }
                else
                {
                    loggerConfiguration.WriteTo.Console(
                        outputTemplate: "[{Timestamp:HH:mm:ss} {Level:u3}] [{TraceId}] {Message:lj}{NewLine}{Exception}",
                        formatProvider: CultureInfo.InvariantCulture);
                }

                if (IsValidHttpUri(serilogOptions.SeqUrl))
                {
                    loggerConfiguration.WriteTo.Seq(
                        serilogOptions.SeqUrl!.ToString(),
                        formatProvider: CultureInfo.InvariantCulture);
                }

                foreach (ILogEventSink customSink in services.GetServices<ILogEventSink>())
                {
                    loggerConfiguration.WriteTo.Sink(customSink);
                }
            },
            preserveStaticLogger: true);
    }

    private static void AddOpenTelemetryTelemetry(this WebApplicationBuilder builder, string appVersion)
    {
        OtelOptions otelOptions = builder.Configuration
            .GetSection(OtelOptions.SectionName)
            .Get<OtelOptions>() ?? new OtelOptions();

        OtlpExportProtocol protocol = string.Equals(otelOptions.Protocol, "Grpc", StringComparison.OrdinalIgnoreCase)
            ? OtlpExportProtocol.Grpc
            : OtlpExportProtocol.HttpProtobuf;

        bool hasOtlpEndpoint = IsValidHttpUri(otelOptions.Endpoint);
        string environmentName = builder.Environment.EnvironmentName;

        builder.Services
            .AddOpenTelemetry()
            .ConfigureResource(resource => resource
                .AddService(
                    serviceName: otelOptions.ServiceName,
                    serviceVersion: appVersion)
                .AddAttributes(new Dictionary<string, object>
                {
                    ["deployment.environment"] = environmentName,
                }))
            .WithTracing(tracing =>
            {
                tracing
                    .AddSource(ApiActivitySourceName)
                    .AddSource(ApplicationActivitySourceName)
                    .AddAspNetCoreInstrumentation(options =>
                    {
                        options.RecordException = true;
                        options.Filter = httpContext => !IsHealthEndpoint(httpContext.Request.Path);
                    })
                    .AddHttpClientInstrumentation(options => options.RecordException = true)
                    .AddNpgsql();

                if (hasOtlpEndpoint)
                {
                    Uri traceEndpoint = BuildOtlpSignalEndpoint(otelOptions.Endpoint!, "v1/traces", protocol);
                    tracing.AddOtlpExporter(otlp =>
                    {
                        otlp.Endpoint = traceEndpoint;
                        otlp.Protocol = protocol;
                    });
                }
            })
            .WithMetrics(metrics =>
            {
                metrics
                    .AddAspNetCoreInstrumentation()
                    .AddHttpClientInstrumentation()
                    .AddRuntimeInstrumentation();

                if (hasOtlpEndpoint)
                {
                    Uri metricsEndpoint = BuildOtlpSignalEndpoint(otelOptions.Endpoint!, "v1/metrics", protocol);
                    metrics.AddOtlpExporter(otlp =>
                    {
                        otlp.Endpoint = metricsEndpoint;
                        otlp.Protocol = protocol;
                    });
                }
            });
    }

    private static bool IsHealthEndpoint(PathString path) =>
        path.StartsWithSegments("/health", StringComparison.OrdinalIgnoreCase);

    private static string ResolveApplicationVersion()
    {
        Assembly assembly = typeof(AssemblyReference).Assembly;
        string? informationalVersion = assembly
            .GetCustomAttribute<AssemblyInformationalVersionAttribute>()?
            .InformationalVersion;

        if (!string.IsNullOrWhiteSpace(informationalVersion))
        {
            return informationalVersion;
        }

        return assembly.GetName().Version?.ToString() ?? "0.1.0";
    }
}
