using DocViet.Domain.Identity;
using DocViet.Infrastructure.Options;
using Microsoft.AspNetCore.Authentication.JwtBearer;
using Microsoft.AspNetCore.Authorization;
using Microsoft.Extensions.Options;
using Microsoft.IdentityModel.Tokens;
using DocVietCorsOptions = DocViet.Infrastructure.Options.CorsOptions;

namespace DocViet.Api.Extensions;

public static class AuthExtensions
{
    public const string CorsPolicyName = "DocVietCors";
    public const string ReaderOrAbovePolicy = "ReaderOrAbove";
    public const string CreatorOnlyPolicy = "CreatorOnly";
    public const string AdminOnlyPolicy = "AdminOnly";

    private static readonly string[] _validJwtAlgorithms =
    [
        SecurityAlgorithms.HmacSha256,
    ];

    public static WebApplicationBuilder AddDocVietAuth(this WebApplicationBuilder builder)
    {
        ArgumentNullException.ThrowIfNull(builder);

        builder.Services.AddDataProtection();

        builder.Services
            .AddAuthentication(JwtBearerDefaults.AuthenticationScheme)
            .AddJwtBearer();

        // Bind JwtBearerOptions lazily from resolved IOptions<JwtOptions> so late
        // configuration sources (user-secrets, env vars, WebApplicationFactory overrides)
        // always stay 100% in sync with JwtTokenService.
        builder.Services
            .AddOptions<JwtBearerOptions>(JwtBearerDefaults.AuthenticationScheme)
            .Configure<IOptions<JwtOptions>, IHostEnvironment>((options, jwtOptionsAccessor, env) =>
            {
                JwtOptions jwtOptions = jwtOptionsAccessor.Value;

                options.MapInboundClaims = false;
                options.RequireHttpsMetadata = !env.IsDevelopment();
                options.TokenValidationParameters = new TokenValidationParameters
                {
                    ValidateIssuer = true,
                    ValidIssuer = jwtOptions.Issuer,
                    ValidateAudience = true,
                    ValidAudience = jwtOptions.Audience,
                    ValidateLifetime = true,
                    ClockSkew = TimeSpan.FromSeconds(30),
                    ValidateIssuerSigningKey = true,
                    IssuerSigningKey = jwtOptions.CreateSigningKey(),
                    ValidAlgorithms = _validJwtAlgorithms,
                    NameClaimType = "sub",
                    RoleClaimType = "role",
                };
            });

        builder.Services.AddAuthorization(options =>
        {
            // Default policy requires authentication; applied to the entire /api/v1 route group
            // so every API endpoint is deny-by-default while unmatched routes still return 404.
            options.DefaultPolicy = new AuthorizationPolicyBuilder()
                .RequireAuthenticatedUser()
                .Build();

            options.AddPolicy(ReaderOrAbovePolicy, policy =>
                policy.RequireRole(AppRoles.Reader, AppRoles.VipReader, AppRoles.Creator, AppRoles.Admin));

            options.AddPolicy(CreatorOnlyPolicy, policy =>
                policy.RequireRole(AppRoles.Creator));

            options.AddPolicy(AdminOnlyPolicy, policy =>
                policy.RequireRole(AppRoles.Admin));
        });

        builder.Services.AddCors();
        builder.Services
            .AddOptions<Microsoft.AspNetCore.Cors.Infrastructure.CorsOptions>()
            .Configure<IOptions<DocVietCorsOptions>>((cors, docVietCorsAccessor) =>
            {
                string[] allowedOrigins = docVietCorsAccessor.Value
                    .GetNormalizedOrigins()
                    .ToArray();

                cors.AddPolicy(CorsPolicyName, policy =>
                {
                    if (allowedOrigins.Length > 0)
                    {
                        policy.WithOrigins(allowedOrigins)
                            .AllowCredentials()
                            .AllowAnyMethod()
                            .WithHeaders(
                                "Accept",
                                "Accept-Language",
                                "Authorization",
                                "Content-Type",
                                "If-Match",
                                "Idempotency-Key",
                                "X-Request-Id",
                                "X-DocViet-Csrf")
                            .WithExposedHeaders("X-Request-Id", "ETag", "Retry-After");
                    }
                });
            });

        return builder;
    }
}
