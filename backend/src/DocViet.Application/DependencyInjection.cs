using System.Reflection;
using DocViet.Application.Abstractions.Messaging;
using DocViet.Application.Behaviors;
using FluentValidation;
using Microsoft.Extensions.DependencyInjection;

namespace DocViet.Application;

public static class DependencyInjection
{
    public static IServiceCollection AddApplication(
        this IServiceCollection services,
        params Assembly[] additionalAssemblies)
    {
        ArgumentNullException.ThrowIfNull(services);

        Assembly[] assemblies = [AssemblyReference.Assembly, .. additionalAssemblies];

        services.AddScoped<ISender, Sender>();

        RegisterRequestHandlers(services, assemblies);

        foreach (Assembly assembly in assemblies.Distinct())
        {
            services.AddValidatorsFromAssembly(assembly, includeInternalTypes: true);
        }

        // Execution order (outermost -> innermost): Logging -> Validation -> Transaction -> Handler
        services.AddScoped(typeof(IPipelineBehavior<,>), typeof(LoggingBehavior<,>));
        services.AddScoped(typeof(IPipelineBehavior<,>), typeof(ValidationBehavior<,>));
        services.AddScoped(typeof(IPipelineBehavior<,>), typeof(TransactionBehavior<,>));

        return services;
    }

    private static void RegisterRequestHandlers(IServiceCollection services, Assembly[] assemblies)
    {
        Type openHandlerInterface = typeof(IRequestHandler<,>);

        IEnumerable<Type> concreteTypes = assemblies
            .Distinct()
            .SelectMany(assembly => assembly.GetTypes())
            .Where(type => type is { IsClass: true, IsAbstract: false, IsGenericTypeDefinition: false });

        foreach (Type implementationType in concreteTypes)
        {
            IEnumerable<Type> handlerInterfaces = implementationType
                .GetInterfaces()
                .Where(iface => iface.IsGenericType && iface.GetGenericTypeDefinition() == openHandlerInterface);

            foreach (Type serviceType in handlerInterfaces)
            {
                services.AddScoped(serviceType, implementationType);
            }
        }
    }
}

