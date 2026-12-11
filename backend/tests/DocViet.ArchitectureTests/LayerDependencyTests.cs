using System.Reflection;
using NetArchTest.Rules;
using Shouldly;
using Xunit;

namespace DocViet.ArchitectureTests;

public sealed class LayerDependencyTests
{
    private static readonly string[] _sharedKernelForbiddenDependencies =
    [
        ArchitectureAssemblies.DomainNamespace,
        ArchitectureAssemblies.ApplicationNamespace,
        ArchitectureAssemblies.InfrastructureNamespace,
        ArchitectureAssemblies.ApiNamespace,
        "Microsoft.EntityFrameworkCore",
        "Microsoft.AspNetCore",
        "Npgsql",
        "FluentValidation",
        "Serilog",
        "OpenTelemetry",
    ];

    private static readonly string[] _domainForbiddenDependencies =
    [
        ArchitectureAssemblies.ApplicationNamespace,
        ArchitectureAssemblies.InfrastructureNamespace,
        ArchitectureAssemblies.ApiNamespace,
        "Microsoft.EntityFrameworkCore",
        "Microsoft.AspNetCore",
        "Npgsql",
        "FluentValidation",
        "Serilog",
        "OpenTelemetry",
    ];

    private static readonly string[] _applicationForbiddenDependencies =
    [
        ArchitectureAssemblies.InfrastructureNamespace,
        ArchitectureAssemblies.ApiNamespace,
        "Microsoft.EntityFrameworkCore",
        "Microsoft.AspNetCore",
        "Npgsql",
        "Serilog",
        "OpenTelemetry",
    ];

    private static readonly string[] _endpointForbiddenDependencies =
    [
        ArchitectureAssemblies.InfrastructureNamespace,
        "Microsoft.EntityFrameworkCore",
        "Npgsql",
    ];

    [Fact]
    public void SharedKernel_ShouldNotDependOnAnyOtherLayerOrFramework()
    {
        AssertNoAssemblyReference(ArchitectureAssemblies.SharedKernel, _sharedKernelForbiddenDependencies);

        TestResult result = Types
            .InAssembly(ArchitectureAssemblies.SharedKernel)
            .ShouldNot()
            .HaveDependencyOnAny(_sharedKernelForbiddenDependencies)
            .GetResult();

        ArchitectureAssemblies.AssertSuccessful(
            result,
            "DocViet.SharedKernel must have zero dependencies on other layers or external frameworks");
    }

    [Fact]
    public void Domain_ShouldOnlyDependOnSharedKernel()
    {
        AssertNoAssemblyReference(ArchitectureAssemblies.Domain, _domainForbiddenDependencies);

        TestResult result = CheckDomainPurity(Types.InAssembly(ArchitectureAssemblies.Domain));

        ArchitectureAssemblies.AssertSuccessful(
            result,
            "DocViet.Domain must only depend on DocViet.SharedKernel and .NET BCL");
    }

    [Fact]
    public void Application_ShouldNotDependOnInfrastructureApiOrPersistenceFrameworks()
    {
        AssertNoAssemblyReference(ArchitectureAssemblies.Application, _applicationForbiddenDependencies);

        TestResult result = CheckApplicationPurity(Types.InAssembly(ArchitectureAssemblies.Application));

        ArchitectureAssemblies.AssertSuccessful(
            result,
            "DocViet.Application must not depend on Infrastructure, Api, EF Core, ASP.NET Core, or Npgsql");
    }

    [Fact]
    public void Infrastructure_ShouldNotDependOnApi()
    {
        AssertNoAssemblyReference(ArchitectureAssemblies.Infrastructure, [ArchitectureAssemblies.ApiNamespace]);

        TestResult result = Types
            .InAssembly(ArchitectureAssemblies.Infrastructure)
            .ShouldNot()
            .HaveDependencyOnAny(ArchitectureAssemblies.ApiNamespace)
            .GetResult();

        ArchitectureAssemblies.AssertSuccessful(
            result,
            "DocViet.Infrastructure must not depend on DocViet.Api");
    }

    [Fact]
    public void ApiEndpoints_ShouldNotDependDirectlyOnInfrastructureOrEntityFramework()
    {
        PredicateList endpoints = Types
            .InAssembly(ArchitectureAssemblies.Api)
            .That()
            .ResideInNamespace($"{ArchitectureAssemblies.ApiNamespace}.Endpoints");

        if (!endpoints.GetTypes().Any())
        {
            return;
        }

        TestResult result = endpoints
            .ShouldNot()
            .HaveDependencyOnAny(_endpointForbiddenDependencies)
            .GetResult();

        ArchitectureAssemblies.AssertSuccessful(
            result,
            "DocViet.Api.Endpoints must call Application/ISender and never reference Infrastructure or EF Core directly");
    }

    [Fact]
    public void ApiMiddlewareAndServices_ShouldNotDependOnPersistenceOrEntityFramework()
    {
        PredicateList apiComponents = Types
            .InAssembly(ArchitectureAssemblies.Api)
            .That()
            .ResideInNamespace($"{ArchitectureAssemblies.ApiNamespace}.Middleware")
            .Or()
            .ResideInNamespace($"{ArchitectureAssemblies.ApiNamespace}.Services");

        if (!apiComponents.GetTypes().Any())
        {
            return;
        }

        TestResult result = apiComponents
            .ShouldNot()
            .HaveDependencyOnAny(
                $"{ArchitectureAssemblies.InfrastructureNamespace}.Persistence",
                "Microsoft.EntityFrameworkCore",
                "Npgsql")
            .GetResult();

        ArchitectureAssemblies.AssertSuccessful(
            result,
            "DocViet.Api middleware and services must not depend directly on Persistence or EF Core");
    }

    internal static TestResult CheckDomainPurity(Types types) =>
        types.ShouldNot().HaveDependencyOnAny(_domainForbiddenDependencies).GetResult();

    internal static TestResult CheckApplicationPurity(Types types) =>
        types.ShouldNot().HaveDependencyOnAny(_applicationForbiddenDependencies).GetResult();

    internal static TestResult CheckApplicationPurity(PredicateList predicateList) =>
        predicateList.ShouldNot().HaveDependencyOnAny(_applicationForbiddenDependencies).GetResult();

    internal static TestResult CheckDomainPurity(PredicateList predicateList) =>
        predicateList.ShouldNot().HaveDependencyOnAny(_domainForbiddenDependencies).GetResult();

    private static void AssertNoAssemblyReference(Assembly assembly, string[] forbiddenPrefixes)
    {
        AssemblyName[] references = assembly.GetReferencedAssemblies();

        foreach (string forbidden in forbiddenPrefixes)
        {
            references.ShouldNotContain(
                reference => reference.Name != null &&
                    (string.Equals(reference.Name, forbidden, StringComparison.OrdinalIgnoreCase) ||
                     reference.Name.StartsWith(forbidden + ".", StringComparison.OrdinalIgnoreCase)),
                $"Assembly '{assembly.GetName().Name}' must not reference '{forbidden}'.");
        }
    }
}
