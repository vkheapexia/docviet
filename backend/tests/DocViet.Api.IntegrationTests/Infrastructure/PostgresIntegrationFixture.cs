using Microsoft.AspNetCore.Hosting;
using Microsoft.AspNetCore.Mvc.Testing;
using Microsoft.Extensions.Configuration;
using Microsoft.Extensions.DependencyInjection;
using Npgsql;
using Respawn;
using Respawn.Graph;
using Testcontainers.PostgreSql;
using Xunit;

namespace DocViet.Api.IntegrationTests.Infrastructure;

public sealed class PostgresIntegrationFixture : IAsyncLifetime
{
    private static readonly string[] _trackedSchemas =
    [
        "public",
        "identity",
        "catalog",
        "reading",
        "engagement",
        "creators",
        "media",
        "moderation",
        "admin",
    ];

    private readonly PostgreSqlContainer _container = new PostgreSqlBuilder("postgres:17-alpine")
        .WithDatabase("docviet_test")
        .WithUsername("docviet_test")
        .WithPassword("docviet_test_pass")
        .WithCleanUp(true)
        .Build();

    private WebApplicationFactory<Program>? _factory;

    public string ConnectionString => _container.GetConnectionString();

    public IServiceProvider Services =>
        _factory?.Services ?? throw new InvalidOperationException("Fixture has not been initialized.");

    public HttpClient CreateClient() =>
        (_factory ?? throw new InvalidOperationException("Fixture has not been initialized.")).CreateClient();

    public IServiceScope CreateScope() => Services.CreateScope();

    public async Task InitializeAsync()
    {
        await _container.StartAsync().ConfigureAwait(false);

        string connectionString = _container.GetConnectionString();
        _factory = new WebApplicationFactory<Program>().WithWebHostBuilder(builder =>
        {
            builder.UseEnvironment("Development");
            builder.ConfigureAppConfiguration((_, configBuilder) =>
            {
                configBuilder.AddInMemoryCollection(new Dictionary<string, string?>
                {
                    ["ConnectionStrings:Default"] = connectionString,
                    ["ConnectionStrings:Migrations"] = connectionString,
                    ["Storage:HealthCheckEnabled"] = "false",
                });
            });
        });
    }

    public async Task ResetDatabaseAsync(CancellationToken cancellationToken = default)
    {
        await using var connection = new NpgsqlConnection(ConnectionString);
        await connection.OpenAsync(cancellationToken).ConfigureAwait(false);

        if (!await HasResettableTablesAsync(connection, cancellationToken).ConfigureAwait(false))
        {
            return;
        }

        Respawner respawner = await Respawner.CreateAsync(
            connection,
            new RespawnerOptions
            {
                DbAdapter = DbAdapter.Postgres,
                SchemasToInclude = _trackedSchemas,
                TablesToIgnore = [new Table("__ef_migrations_history")],
            }).ConfigureAwait(false);

        await respawner.ResetAsync(connection).ConfigureAwait(false);
    }

    public async Task DisposeAsync()
    {
        if (_factory is not null)
        {
            await _factory.DisposeAsync().ConfigureAwait(false);
            _factory = null;
        }

        await _container.DisposeAsync().ConfigureAwait(false);
    }

    private static async Task<bool> HasResettableTablesAsync(
        NpgsqlConnection connection,
        CancellationToken cancellationToken)
    {
        const string Sql = """
            SELECT EXISTS (
                SELECT 1
                FROM information_schema.tables
                WHERE table_type = 'BASE TABLE'
                  AND table_schema = ANY(@schemas)
                  AND table_name <> '__ef_migrations_history'
            );
            """;

        await using var command = new NpgsqlCommand(Sql, connection);
        command.Parameters.AddWithValue("schemas", _trackedSchemas);

        object? result = await command.ExecuteScalarAsync(cancellationToken).ConfigureAwait(false);
        return result is true;
    }
}

