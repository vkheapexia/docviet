using Xunit;

namespace DocViet.Api.IntegrationTests.Infrastructure;

[CollectionDefinition(Name)]
public sealed class PostgresTestGroup : ICollectionFixture<PostgresIntegrationFixture>
{
    public const string Name = "PostgresIntegration";
}

