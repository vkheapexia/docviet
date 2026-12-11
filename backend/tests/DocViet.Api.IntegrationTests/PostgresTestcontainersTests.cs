using System.Net;
using System.Text.Json;
using DocViet.Api.IntegrationTests.Infrastructure;
using DocViet.Application.Abstractions;
using DocViet.Infrastructure.Persistence;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.DependencyInjection;
using Npgsql;
using Shouldly;
using Xunit;

namespace DocViet.Api.IntegrationTests;

[Collection(PostgresTestGroup.Name)]
[Trait("Category", "Docker")]
public sealed class PostgresTestcontainersTests
{
    private readonly PostgresIntegrationFixture _fixture;

    public PostgresTestcontainersTests(PostgresIntegrationFixture fixture)
    {
        ArgumentNullException.ThrowIfNull(fixture);
        _fixture = fixture;
    }

    [Fact]
    public async Task HealthReady_WithRealPostgresContainer_Returns200Healthy()
    {
        using HttpClient client = _fixture.CreateClient();

        using HttpResponseMessage response = await client.GetAsync(new Uri("/health/ready", UriKind.Relative));

        response.StatusCode.ShouldBe(HttpStatusCode.OK);
        response.Content.Headers.ContentType?.MediaType.ShouldBe("application/json");
        response.Headers.CacheControl?.NoStore.ShouldBeTrue();

        using JsonDocument doc = JsonDocument.Parse(await response.Content.ReadAsStringAsync());
        JsonElement root = doc.RootElement;
        root.GetProperty("status").GetString().ShouldBe("Healthy");

        JsonElement postgresCheck = root.GetProperty("checks")
            .EnumerateArray()
            .Single(c => c.GetProperty("name").GetString() == "postgres");
        postgresCheck.GetProperty("status").GetString().ShouldBe("Healthy");
    }

    [Fact]
    public async Task UnitOfWork_CommitAndRollback_EnforcesAtomicityOnRealPostgres()
    {
        await EnsureSmokeTableExistsAsync();

        try
        {
            await _fixture.ResetDatabaseAsync();

            Guid committedId = Guid.CreateVersion7();
            Guid rolledBackId = Guid.CreateVersion7();

            using (IServiceScope commitScope = _fixture.CreateScope())
            {
                AppDbContext dbContext = commitScope.ServiceProvider.GetRequiredService<AppDbContext>();
                IUnitOfWork unitOfWork = commitScope.ServiceProvider.GetRequiredService<IUnitOfWork>();

                await unitOfWork.BeginTransactionAsync();
                await dbContext.Database.ExecuteSqlAsync(
                    $"INSERT INTO public.dv007_smoke_items (id, label) VALUES ({committedId}, {"committed"})");
                await unitOfWork.CommitTransactionAsync();
            }

            using (IServiceScope rollbackScope = _fixture.CreateScope())
            {
                AppDbContext dbContext = rollbackScope.ServiceProvider.GetRequiredService<AppDbContext>();
                IUnitOfWork unitOfWork = rollbackScope.ServiceProvider.GetRequiredService<IUnitOfWork>();

                await unitOfWork.BeginTransactionAsync();
                await dbContext.Database.ExecuteSqlAsync(
                    $"INSERT INTO public.dv007_smoke_items (id, label) VALUES ({rolledBackId}, {"rolled-back"})");
                await unitOfWork.RollbackTransactionAsync();
            }

            List<Guid> persistedIds = await ReadSmokeItemIdsAsync();
            persistedIds.ShouldContain(committedId);
            persistedIds.ShouldNotContain(rolledBackId);
            persistedIds.Count.ShouldBe(1);
        }
        finally
        {
            await DropSmokeTableAsync();
        }
    }

    [Fact]
    public async Task Respawn_ResetDatabase_ClearsInsertedRowsDeterministically()
    {
        await EnsureSmokeTableExistsAsync();

        try
        {
            await using (var connection = new NpgsqlConnection(_fixture.ConnectionString))
            {
                await connection.OpenAsync();
                await using var insertCommand = new NpgsqlCommand(
                    "INSERT INTO public.dv007_smoke_items (id, label) VALUES (@id, @label);",
                    connection);
                insertCommand.Parameters.AddWithValue("id", Guid.CreateVersion7());
                insertCommand.Parameters.AddWithValue("label", "before-reset");
                await insertCommand.ExecuteNonQueryAsync();
            }

            (await ReadSmokeItemIdsAsync()).Count.ShouldBeGreaterThan(0);

            await _fixture.ResetDatabaseAsync();

            (await ReadSmokeItemIdsAsync()).ShouldBeEmpty();
        }
        finally
        {
            await DropSmokeTableAsync();
        }
    }

    private async Task EnsureSmokeTableExistsAsync()
    {
        await using var connection = new NpgsqlConnection(_fixture.ConnectionString);
        await connection.OpenAsync();
        await using var command = new NpgsqlCommand(
            """
            CREATE TABLE IF NOT EXISTS public.dv007_smoke_items (
                id uuid PRIMARY KEY,
                label text NOT NULL
            );
            """,
            connection);
        await command.ExecuteNonQueryAsync();
    }

    private async Task DropSmokeTableAsync()
    {
        await using var connection = new NpgsqlConnection(_fixture.ConnectionString);
        await connection.OpenAsync();
        await using var command = new NpgsqlCommand(
            "DROP TABLE IF EXISTS public.dv007_smoke_items;",
            connection);
        await command.ExecuteNonQueryAsync();
    }

    private async Task<List<Guid>> ReadSmokeItemIdsAsync()
    {
        var ids = new List<Guid>();
        await using var connection = new NpgsqlConnection(_fixture.ConnectionString);
        await connection.OpenAsync();
        await using var command = new NpgsqlCommand(
            "SELECT id FROM public.dv007_smoke_items;",
            connection);
        await using NpgsqlDataReader reader = await command.ExecuteReaderAsync();
        while (await reader.ReadAsync())
        {
            ids.Add(reader.GetGuid(0));
        }

        return ids;
    }
}

