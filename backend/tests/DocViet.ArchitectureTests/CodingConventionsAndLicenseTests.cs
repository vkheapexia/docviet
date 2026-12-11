using System.Reflection;
using DocViet.Api.Extensions;
using DocViet.Application.Abstractions.Messaging;
using DocViet.SharedKernel;
using FluentValidation;
using NetArchTest.Rules;
using Shouldly;
using Xunit;

namespace DocViet.ArchitectureTests;

public sealed class CodingConventionsAndLicenseTests
{
    [Fact]
    public void RequestHandlers_ShouldHaveHandlerSuffixAndBeSealed()
    {
        PredicateList handlers = Types
            .InAssembly(ArchitectureAssemblies.Application)
            .That()
            .ImplementInterface(typeof(IRequestHandler<,>))
            .And()
            .AreNotAbstract();

        if (!handlers.GetTypes().Any())
        {
            return;
        }

        TestResult result = handlers
            .Should()
            .HaveNameEndingWith("Handler")
            .And()
            .BeSealed()
            .GetResult();

        ArchitectureAssemblies.AssertSuccessful(
            result,
            "Application request handlers must end with 'Handler' and be sealed");
    }

    [Fact]
    public void Validators_ShouldHaveValidatorSuffixAndBeSealed()
    {
        PredicateList validators = Types
            .InAssembly(ArchitectureAssemblies.Application)
            .That()
            .Inherit(typeof(AbstractValidator<>))
            .And()
            .AreNotAbstract();

        if (!validators.GetTypes().Any())
        {
            return;
        }

        TestResult result = validators
            .Should()
            .HaveNameEndingWith("Validator")
            .And()
            .BeSealed()
            .GetResult();

        ArchitectureAssemblies.AssertSuccessful(
            result,
            "Application FluentValidation validators must end with 'Validator' and be sealed");
    }

    [Fact]
    public void PipelineBehaviors_ShouldHaveBehaviorSuffixAndBeSealed()
    {
        PredicateList behaviors = Types
            .InAssembly(ArchitectureAssemblies.Application)
            .That()
            .ImplementInterface(typeof(IPipelineBehavior<,>))
            .And()
            .AreNotAbstract();

        behaviors.GetTypes().ShouldNotBeEmpty();

        TestResult result = behaviors
            .Should()
            .HaveNameEndingWith("Behavior")
            .And()
            .BeSealed()
            .GetResult();

        ArchitectureAssemblies.AssertSuccessful(
            result,
            "Application pipeline behaviors must end with 'Behavior' and be sealed");
    }

    [Fact]
    public void ApiEndpoints_ShouldResideInEndpointsNamespaceAndBeSealed()
    {
        PredicateList endpoints = Types
            .InAssembly(ArchitectureAssemblies.Api)
            .That()
            .ImplementInterface<IEndpoint>()
            .And()
            .AreNotAbstract();

        if (!endpoints.GetTypes().Any())
        {
            return;
        }

        TestResult result = endpoints
            .Should()
            .ResideInNamespace($"{ArchitectureAssemblies.ApiNamespace}.Endpoints")
            .And()
            .BeSealed()
            .GetResult();

        ArchitectureAssemblies.AssertSuccessful(
            result,
            "REPR endpoints in DocViet.Api must reside in DocViet.Api.Endpoints and be sealed");
    }

    [Fact]
    public void DomainEntities_ShouldNotExposePublicParameterlessConstructors()
    {
        IEnumerable<IType> entityTypes = Types
            .InAssembly(ArchitectureAssemblies.Domain)
            .That()
            .Inherit(typeof(Entity<>))
            .And()
            .AreNotAbstract()
            .GetTypes();

        foreach (IType entityType in entityTypes)
        {
            ConstructorInfo? publicParameterless = entityType.ReflectionType.GetConstructor(
                BindingFlags.Instance | BindingFlags.Public,
                binder: null,
                types: Type.EmptyTypes,
                modifiers: null);

            publicParameterless.ShouldBeNull(
                $"Domain entity '{entityType.FullName}' must not expose a public parameterless constructor.");
        }
    }

    [Fact]
    public void ProductionAssemblies_ShouldNotReferenceForbiddenCommercialLibraries()
    {
        foreach (Assembly assembly in ArchitectureAssemblies.AllProductionAssemblies)
        {
            AssemblyName[] references = assembly.GetReferencedAssemblies();

            foreach (string forbidden in ArchitectureAssemblies.ForbiddenCommercialLibraries)
            {
                references.ShouldNotContain(
                    reference => reference.Name != null &&
                        (string.Equals(reference.Name, forbidden, StringComparison.OrdinalIgnoreCase) ||
                         reference.Name.StartsWith(forbidden + ".", StringComparison.OrdinalIgnoreCase)),
                    $"Assembly '{assembly.GetName().Name}' must not reference commercial-license package '{forbidden}'.");
            }

            TestResult result = Types
                .InAssembly(assembly)
                .ShouldNot()
                .HaveDependencyOnAny(ArchitectureAssemblies.ForbiddenCommercialLibraries)
                .GetResult();

            ArchitectureAssemblies.AssertSuccessful(
                result,
                $"Assembly '{assembly.GetName().Name}' must not depend on MediatR, AutoMapper, or FluentAssertions");
        }
    }
}
