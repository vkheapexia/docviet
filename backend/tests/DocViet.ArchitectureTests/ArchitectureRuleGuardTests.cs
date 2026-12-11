using DocViet.Infrastructure.Persistence;
using Microsoft.AspNetCore.Http;
using NetArchTest.Rules;
using Shouldly;
using Xunit;

namespace DocViet.ArchitectureTests;

public sealed class ArchitectureRuleGuardTests
{
    [Fact]
    public void ApplicationPurityRule_WhenTypeDependsOnAppDbContext_ReturnsFailureWithViolatingTypeName()
    {
        PredicateList violatingSample = Types
            .InAssembly(typeof(ArchitectureRuleGuardTests).Assembly)
            .That()
            .HaveName(nameof(ViolatingSamples.FakeApplicationHandlerUsingDbContext));

        TestResult result = LayerDependencyTests.CheckApplicationPurity(violatingSample);

        result.IsSuccessful.ShouldBeFalse();
        result.FailingTypes.ShouldNotBeNull();
        result.FailingTypes.ShouldContain(type =>
            type.Name == nameof(ViolatingSamples.FakeApplicationHandlerUsingDbContext));
    }

    [Fact]
    public void DomainPurityRule_WhenTypeDependsOnAspNetCore_ReturnsFailureWithViolatingTypeName()
    {
        PredicateList violatingSample = Types
            .InAssembly(typeof(ArchitectureRuleGuardTests).Assembly)
            .That()
            .HaveName(nameof(ViolatingSamples.FakeDomainServiceUsingAspNetCore));

        TestResult result = LayerDependencyTests.CheckDomainPurity(violatingSample);

        result.IsSuccessful.ShouldBeFalse();
        result.FailingTypes.ShouldNotBeNull();
        result.FailingTypes.ShouldContain(type =>
            type.Name == nameof(ViolatingSamples.FakeDomainServiceUsingAspNetCore));
    }

    private static class ViolatingSamples
    {
        internal sealed class FakeApplicationHandlerUsingDbContext
        {
            public AppDbContext? LeakedDbContext { get; init; }
        }

        internal sealed class FakeDomainServiceUsingAspNetCore
        {
            public HttpContext? LeakedHttpContext { get; init; }
        }
    }
}
