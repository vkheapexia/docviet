using System.Text.Json;
using System.Text.Json.Serialization;
using DocViet.Api.Extensions;
using DocViet.Api.Middleware;
using DocViet.Api.Services;
using DocViet.Application;
using DocViet.Application.Abstractions;
using DocViet.Infrastructure;
using Microsoft.FeatureManagement;
using Serilog.Core;

using Logger startupLogger = ObservabilityExtensions.CreateBootstrapLogger();

try
{
    WebApplicationBuilder builder = WebApplication.CreateBuilder(args);

    builder.WebHost.ConfigureKestrel(options => options.AddServerHeader = false);

    builder.AddObservability();
    builder.AddDocVietOpenApi();
    builder.AddDocVietAuth();

    builder.Services.ConfigureHttpJsonOptions(options =>
    {
        options.SerializerOptions.PropertyNamingPolicy = JsonNamingPolicy.CamelCase;
        options.SerializerOptions.DefaultIgnoreCondition = JsonIgnoreCondition.WhenWritingNull;
        options.SerializerOptions.Converters.Add(new JsonStringEnumConverter(JsonNamingPolicy.CamelCase));
    });

    builder.Services.AddHttpContextAccessor();
    builder.Services.AddScoped<ICurrentUser, HttpCurrentUser>();
    builder.Services.AddSingleton<IAuthCookieService, AuthCookieService>();

    builder.Services.AddProblemDetails(options =>
    {
        options.CustomizeProblemDetails = context =>
            DocVietProblemDetails.EnrichDefaults(context.ProblemDetails, context.HttpContext);
    });

    builder.Services.AddExceptionHandler<GlobalExceptionHandler>();

    builder.Services.AddFeatureManagement(builder.Configuration.GetSection("Features"));

    builder.Services.AddApplication();
    builder.Services.AddInfrastructure(builder.Configuration);
    builder.Services.AddDocVietHealthChecks();
    builder.Services.AddEndpoints(DocViet.Api.AssemblyReference.Assembly);

    WebApplication app = builder.Build();

    app.UseMiddleware<RequestIdMiddleware>();
    app.UseRequestObservability();
    app.UseExceptionHandler();
    app.UseStatusCodePages();
    app.UseCors(AuthExtensions.CorsPolicyName);
    app.UseAuthentication();
    app.UseMiddleware<LogContextEnrichmentMiddleware>();
    app.UseAuthorization();

    app.MapDocVietHealthChecks();
    app.MapDocVietOpenApi();

    RouteGroupBuilder apiV1 = app.MapGroup("/api/v1").RequireAuthorization();
    app.MapEndpoints(apiV1);

    await app.RunAsync().ConfigureAwait(false);
}
catch (Exception ex) when (ex is not HostAbortedException)
{
    startupLogger.Fatal(ex, "DocViet.Api terminated unexpectedly during startup");
    throw;
}

public partial class Program
{
    protected Program()
    {
    }
}
