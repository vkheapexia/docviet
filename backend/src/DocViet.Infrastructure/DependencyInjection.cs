using DocViet.Application.Abstractions;
using DocViet.Infrastructure.Health;
using DocViet.Infrastructure.Options;
using DocViet.Infrastructure.Persistence;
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

        services.AddHttpClient(StorageHealthCheck.HttpClientName);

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
        services.AddSingleton<IClock, SystemClock>();
        services.AddTransient<PostgresHealthCheck>();
        services.AddTransient<StorageHealthCheck>();

        return services;
    }
}

