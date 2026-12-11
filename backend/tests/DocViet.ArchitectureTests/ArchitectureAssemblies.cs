using System.Reflection;
using NetArchTest.Rules;
using Shouldly;

namespace DocViet.ArchitectureTests;

internal static class ArchitectureAssemblies
{
    public const string SharedKernelNamespace = "DocViet.SharedKernel";
    public const string DomainNamespace = "DocViet.Domain";
    public const string ApplicationNamespace = "DocViet.Application";
    public const string InfrastructureNamespace = "DocViet.Infrastructure";
    public const string ApiNamespace = "DocViet.Api";

    public static readonly Assembly SharedKernel = typeof(DocViet.SharedKernel.Result).Assembly;
    public static readonly Assembly Domain = DocViet.Domain.AssemblyReference.Assembly;
    public static readonly Assembly Application = DocViet.Application.AssemblyReference.Assembly;
    public static readonly Assembly Infrastructure = DocViet.Infrastructure.AssemblyReference.Assembly;
    public static readonly Assembly Api = DocViet.Api.AssemblyReference.Assembly;

    public static readonly Assembly[] AllProductionAssemblies =
    [
        SharedKernel,
        Domain,
        Application,
        Infrastructure,
        Api,
    ];

    public static readonly string[] BoundedContexts =
    [
        "Identity",
        "Catalog",
        "Reading",
        "Engagement",
        "Creators",
        "Media",
        "Moderation",
        "Admin",
    ];

    public static readonly string[] ForbiddenCommercialLibraries =
    [
        "MediatR",
        "AutoMapper",
        "FluentAssertions",
    ];

    public static void AssertSuccessful(TestResult result, string ruleDescription)
    {
        ArgumentNullException.ThrowIfNull(result);
        ArgumentException.ThrowIfNullOrWhiteSpace(ruleDescription);

        string failingTypes = result.FailingTypes is { Count: > 0 }
            ? string.Join(", ", result.FailingTypes.Select(t => t.FullName ?? t.Name))
            : "<none>";

        result.IsSuccessful.ShouldBeTrue(
            $"{ruleDescription} failed. Violating types: {failingTypes}");
    }
}
