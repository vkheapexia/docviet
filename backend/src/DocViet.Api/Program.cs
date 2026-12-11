using System.Text.Json;
using System.Text.Json.Serialization;
using DocViet.Api;
using DocViet.Api.Extensions;
using DocViet.Api.Middleware;
using DocViet.Api.Services;
using DocViet.Application;
using DocViet.Application.Abstractions;
using DocViet.Infrastructure;
using Microsoft.FeatureManagement;

WebApplicationBuilder builder = WebApplication.CreateBuilder(args);

builder.Services.ConfigureHttpJsonOptions(options =>
{
    options.SerializerOptions.PropertyNamingPolicy = JsonNamingPolicy.CamelCase;
    options.SerializerOptions.DefaultIgnoreCondition = JsonIgnoreCondition.WhenWritingNull;
    options.SerializerOptions.Converters.Add(new JsonStringEnumConverter(JsonNamingPolicy.CamelCase));
});

builder.Services.AddHttpContextAccessor();
builder.Services.AddScoped<ICurrentUser, HttpCurrentUser>();

builder.Services.AddProblemDetails(options =>
{
    options.CustomizeProblemDetails = context =>
        DocVietProblemDetails.EnrichDefaults(context.ProblemDetails, context.HttpContext);
});

builder.Services.AddExceptionHandler<GlobalExceptionHandler>();

builder.Services.AddFeatureManagement(builder.Configuration.GetSection("Features"));

builder.Services.AddApplication();
builder.Services.AddInfrastructure(builder.Configuration);
builder.Services.AddEndpoints(DocViet.Api.AssemblyReference.Assembly);

WebApplication app = builder.Build();

app.UseMiddleware<RequestIdMiddleware>();
app.UseExceptionHandler();
app.UseStatusCodePages();

RouteGroupBuilder apiV1 = app.MapGroup("/api/v1");
app.MapEndpoints(apiV1);

await app.RunAsync().ConfigureAwait(false);

public partial class Program
{
    protected Program()
    {
    }
}

