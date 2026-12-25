using System.Security.Cryptography;
using System.Text;
using DocViet.Api.Options;
using DocViet.SharedKernel;
using Microsoft.AspNetCore.Mvc;
using Microsoft.Extensions.Options;
using Microsoft.OpenApi;
using Scalar.AspNetCore;

namespace DocViet.Api.Extensions;

public static class OpenApiExtensions
{
    public const string DocumentName = "v1";
    public const string StagingAccessKeyHeader = "X-OpenApi-Key";

    private static readonly string[] _internalPathPrefixes =
    [
        "api/v1/admin",
        "api/v1/studio",
        "api/v1/_test",
    ];

    public static WebApplicationBuilder AddDocVietOpenApi(this WebApplicationBuilder builder)
    {
        ArgumentNullException.ThrowIfNull(builder);

        builder.Services.AddOptions<OpenApiOptions>()
            .Bind(builder.Configuration.GetSection(OpenApiOptions.SectionName));

        OpenApiOptions openApiOptions = builder.Configuration
            .GetSection(OpenApiOptions.SectionName)
            .Get<OpenApiOptions>() ?? new OpenApiOptions();

        builder.Services.AddOpenApi(DocumentName, options =>
        {
            options.ShouldInclude = apiDescription =>
            {
                if (openApiOptions.IncludeInternalEndpoints)
                {
                    return true;
                }

                string relativePath = (apiDescription.RelativePath ?? string.Empty).TrimStart('/');
                foreach (string prefix in _internalPathPrefixes)
                {
                    if (relativePath.StartsWith(prefix, StringComparison.OrdinalIgnoreCase))
                    {
                        return false;
                    }
                }

                return true;
            };

            options.AddDocumentTransformer((document, _, _) =>
            {
                document.Info = new OpenApiInfo
                {
                    Title = "DocViet API",
                    Version = DocumentName,
                    Description = "DocViet Modular Monolith REST API (.NET 10, REPR Minimal API).",
                };

                document.Components ??= new OpenApiComponents();
                document.Components.SecuritySchemes ??= new Dictionary<string, IOpenApiSecurityScheme>();
                document.Components.SecuritySchemes["Bearer"] = new OpenApiSecurityScheme
                {
                    Type = SecuritySchemeType.Http,
                    Scheme = "bearer",
                    BearerFormat = "JWT",
                    Description = "JWT access token provided via Authorization header: Bearer {token}",
                };

                return Task.CompletedTask;
            });
        });

        return builder;
    }

    public static WebApplication MapDocVietOpenApi(this WebApplication app)
    {
        ArgumentNullException.ThrowIfNull(app);

        // Defense in depth: OpenAPI and Scalar are strictly disabled in Production
        // regardless of configuration overrides (Security Plan 6.7).
        if (app.Environment.IsProduction())
        {
            return app;
        }

        OpenApiOptions options = app.Services.GetRequiredService<IOptions<OpenApiOptions>>().Value;
        if (!options.Enabled)
        {
            return app;
        }

        if (!app.Environment.IsDevelopment())
        {
            // Non-Development environments (e.g. Staging) fail closed if no access key is configured.
            if (string.IsNullOrWhiteSpace(options.StagingAccessKey))
            {
                return app;
            }

            byte[] expectedKeyBytes = Encoding.UTF8.GetBytes(options.StagingAccessKey);
            app.UseWhen(
                context => IsOpenApiPath(context.Request.Path),
                branch => branch.Use(async (context, next) =>
                {
                    if (HasValidAccessKey(context, expectedKeyBytes))
                    {
                        await next(context).ConfigureAwait(false);
                        return;
                    }

                    IProblemDetailsService problemDetailsService =
                        context.RequestServices.GetRequiredService<IProblemDetailsService>();

                    ProblemDetails problem = DocVietProblemDetails.Create(
                        Error.Unauthenticated(),
                        context);
                    context.Response.StatusCode = StatusCodes.Status401Unauthorized;

                    await problemDetailsService.WriteAsync(new ProblemDetailsContext
                    {
                        HttpContext = context,
                        ProblemDetails = problem,
                    }).ConfigureAwait(false);
                }));
        }

        app.MapOpenApi("/openapi/{documentName}.json")
            .AllowAnonymous();
        app.MapScalarApiReference("/scalar", scalar =>
        {
            scalar.Title = "DocViet API Reference";
            scalar.OpenApiRoutePattern = "/openapi/{documentName}.json";
        }).AllowAnonymous();

        return app;
    }

    private static bool IsOpenApiPath(PathString path) =>
        path.StartsWithSegments("/openapi", StringComparison.OrdinalIgnoreCase) ||
        path.StartsWithSegments("/scalar", StringComparison.OrdinalIgnoreCase);

    private static bool HasValidAccessKey(HttpContext context, byte[] expectedKeyBytes)
    {
        if (!context.Request.Headers.TryGetValue(StagingAccessKeyHeader, out var values))
        {
            return false;
        }

        string? provided = values.FirstOrDefault();
        if (string.IsNullOrEmpty(provided))
        {
            return false;
        }

        byte[] providedBytes = Encoding.UTF8.GetBytes(provided);
        return CryptographicOperations.FixedTimeEquals(providedBytes, expectedKeyBytes);
    }
}
