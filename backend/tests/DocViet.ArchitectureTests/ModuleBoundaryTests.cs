using NetArchTest.Rules;
using Xunit;

namespace DocViet.ArchitectureTests;

public sealed class ModuleBoundaryTests
{
    public static TheoryData<string, string> CrossModulePairs
    {
        get
        {
            var data = new TheoryData<string, string>();
            foreach (string source in ArchitectureAssemblies.BoundedContexts)
            {
                foreach (string target in ArchitectureAssemblies.BoundedContexts)
                {
                    if (!string.Equals(source, target, StringComparison.Ordinal))
                    {
                        data.Add(source, target);
                    }
                }
            }

            return data;
        }
    }

    [Theory]
    [MemberData(nameof(CrossModulePairs))]
    public void DomainModule_ShouldNotDependDirectlyOnOtherDomainModules(
        string sourceModule,
        string targetModule)
    {
        string sourceNamespace = $"{ArchitectureAssemblies.DomainNamespace}.{sourceModule}";
        string targetNamespace = $"{ArchitectureAssemblies.DomainNamespace}.{targetModule}";

        PredicateList moduleTypes = Types
            .InAssembly(ArchitectureAssemblies.Domain)
            .That()
            .ResideInNamespace(sourceNamespace);

        if (!moduleTypes.GetTypes().Any())
        {
            return;
        }

        TestResult result = moduleTypes
            .ShouldNot()
            .HaveDependencyOnAny(targetNamespace)
            .GetResult();

        ArchitectureAssemblies.AssertSuccessful(
            result,
            $"Domain module '{sourceModule}' must not directly depend on Domain module '{targetModule}'");
    }

    [Theory]
    [MemberData(nameof(CrossModulePairs))]
    public void ApplicationModule_ShouldNotDependDirectlyOnOtherApplicationModules(
        string sourceModule,
        string targetModule)
    {
        string sourceNamespace = $"{ArchitectureAssemblies.ApplicationNamespace}.{sourceModule}";
        string targetNamespace = $"{ArchitectureAssemblies.ApplicationNamespace}.{targetModule}";

        PredicateList moduleTypes = Types
            .InAssembly(ArchitectureAssemblies.Application)
            .That()
            .ResideInNamespace(sourceNamespace);

        if (!moduleTypes.GetTypes().Any())
        {
            return;
        }

        TestResult result = moduleTypes
            .ShouldNot()
            .HaveDependencyOnAny(targetNamespace)
            .GetResult();

        ArchitectureAssemblies.AssertSuccessful(
            result,
            $"Application module '{sourceModule}' must not directly depend on Application module '{targetModule}'");
    }
}
