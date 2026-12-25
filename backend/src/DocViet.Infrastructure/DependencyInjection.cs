using DocViet.Application.Abstractions;
using DocViet.Application.Identity;
using DocViet.Domain.Identity;
using DocViet.Infrastructure.Health;
using DocViet.Infrastructure.Identity;
using DocViet.Infrastructure.Options;
using DocViet.Infrastructure.Persistence;
using DocViet.Infrastructure.Persistence.Repositories.Identity;
using DocViet.Infrastructure.Time;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.Configuration;
using Microsoft.Extensions.DependencyInjection;
using Microsoft.Extensions.Options;

namespace DocViet.Infrastructure;

public static class DependencyInjection
{
    public static IServiceCollection AddInfrastructure(
        this IServiceCollection services,
        IConfiguration configuration)
    {
        ArgumentNullException.ThrowIfNull(services);
        ArgumentNullException.ThrowIfNull(configuration);

        services.AddOptions<DatabaseOptions>()
            .Bind(configuration.GetSection(DatabaseOptions.SectionName))
            .ValidateDataAnnotations()
            .ValidateOnStart();

        services.AddOptions<CreatorOptions>()
            .Bind(configuration.GetSection(CreatorOptions.SectionName))
            .ValidateDataAnnotations()
            .ValidateOnStart();

        services.AddOptions<StorageOptions>()
            .Bind(configuration.GetSection(StorageOptions.SectionName))
            .ValidateDataAnnotations()
            .ValidateOnStart();

        services.AddOptions<JwtOptions>()
            .Bind(configuration.GetSection(JwtOptions.SectionName))
            .ValidateDataAnnotations()
            .ValidateOnStart();

        services.AddOptions<GoogleOAuthOptions>()
            .Bind(configuration.GetSection(GoogleOAuthOptions.SectionName))
            .ValidateDataAnnotations()
            .ValidateOnStart();

        services.AddOptions<AuthOptions>()
            .Bind(configuration.GetSection(AuthOptions.SectionName))
            .ValidateDataAnnotations()
            .ValidateOnStart();

        services.AddOptions<CorsOptions>()
            .Bind(configuration.GetSection(CorsOptions.SectionName));

        services.AddHttpClient(StorageHealthCheck.HttpClientName);
        services.AddHttpClient(GoogleOAuthService.HttpClientName, client =>
        {
            client.Timeout = TimeSpan.FromSeconds(10);
        });

        services.AddDbContext<AppDbContext>((serviceProvider, options) =>
        {
            DatabaseOptions dbOptions = serviceProvider
                .GetRequiredService<IOptions<DatabaseOptions>>()
                .Value;

            options.UseNpgsql(
                dbOptions.Default,
                npgsql => npgsql.MigrationsHistoryTable("__ef_migrations_history", "public"));
        });

        services.AddScoped<IUnitOfWork, UnitOfWork>();
        services.AddScoped<IUserRepository, UserRepository>();
        services.AddScoped<IRefreshTokenRepository, RefreshTokenRepository>();
        services.AddScoped<IOAuthTransactionRepository, OAuthTransactionRepository>();

        services.AddSingleton<IClock, SystemClock>();
        services.AddSingleton<ITokenService, JwtTokenService>();
        services.AddSingleton<IGoogleOAuthService, GoogleOAuthService>();
        services.AddSingleton<IOAuthSecretProtector, DataProtectionOAuthSecretProtector>();

        services.AddTransient<PostgresHealthCheck>();
        services.AddTransient<StorageHealthCheck>();

        return services;
    }
}
