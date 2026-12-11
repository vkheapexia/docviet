using System.Reflection;
using Shouldly;
using Xunit;

namespace DocViet.ArchitectureTests;

public sealed class LayerSmokeTests
{
    // Full NetArchTest rules will be added in DV-007.
    [Fact]
    public void SharedKernelAndDomain_HaveNoFrameworkReferences()
    {
        AssemblyName[] sharedKernelRefs = typeof(DocViet.SharedKernel.Result).Assembly.GetReferencedAssemblies();
        AssemblyName[] domainRefs = DocViet.Domain.AssemblyReference.Assembly.GetReferencedAssemblies();

        sharedKernelRefs.ShouldNotContain(a => a.Name != null && a.Name.StartsWith("DocViet.", StringComparison.Ordinal));
        domainRefs.ShouldNotContain(a => a.Name != null && a.Name.StartsWith("Microsoft.EntityFrameworkCore", StringComparison.Ordinal));
        domainRefs.ShouldNotContain(a => a.Name != null && a.Name.StartsWith("Microsoft.AspNetCore", StringComparison.Ordinal));
    }
}

