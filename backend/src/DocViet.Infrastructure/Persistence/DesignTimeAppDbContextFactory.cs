using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Design;

namespace DocViet.Infrastructure.Persistence;

/// <summary>
/// Design-time factory for <c>dotnet ef migrations</c> using the DDL-privileged
/// <c>ConnectionStrings__Migrations</c> (<c>docviet_migrator</c>) connection string.
/// </summary>
public sealed class DesignTimeAppDbContextFactory : IDesignTimeDbContextFactory<AppDbContext>
{
    private const string DefaultLocalMigrationConnection =
        "Host=127.0.0.1;Port=5432;Database=docviet;Username=docviet_migrator;Password=CHANGE_ME_LOCAL_PG_MIGRATORPASS";

    public AppDbContext CreateDbContext(string[] args)
    {
        string connectionString =
            Environment.GetEnvironmentVariable("ConnectionStrings__Migrations")
            ?? Environment.GetEnvironmentVariable("DOCVIET_MIGRATIONS_CONNECTION")
            ?? DefaultLocalMigrationConnection;

        var optionsBuilder = new DbContextOptionsBuilder<AppDbContext>();
        optionsBuilder.UseNpgsql(
            connectionString,
            npgsql => npgsql.MigrationsHistoryTable("__ef_migrations_history", "public"));

        return new AppDbContext(optionsBuilder.Options);
    }
}
