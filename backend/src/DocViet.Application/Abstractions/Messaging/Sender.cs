using System.Collections.Concurrent;
using Microsoft.Extensions.DependencyInjection;

namespace DocViet.Application.Abstractions.Messaging;

internal sealed class Sender : ISender
{
    private static readonly ConcurrentDictionary<Type, object> _wrapperCache = new();
    private readonly IServiceProvider _serviceProvider;

    public Sender(IServiceProvider serviceProvider)
    {
        ArgumentNullException.ThrowIfNull(serviceProvider);
        _serviceProvider = serviceProvider;
    }

    public Task<TResponse> Send<TResponse>(
        IRequest<TResponse> request,
        CancellationToken cancellationToken = default)
    {
        ArgumentNullException.ThrowIfNull(request);

        Type requestType = request.GetType();
        var wrapper = (RequestHandlerWrapper<TResponse>)_wrapperCache.GetOrAdd(
            requestType,
            static type =>
            {
                Type wrapperType = typeof(RequestHandlerWrapperImpl<,>).MakeGenericType(type, typeof(TResponse));
                return Activator.CreateInstance(wrapperType)
                    ?? throw new InvalidOperationException($"Could not create handler wrapper for '{type.FullName}'.");
            });

        return wrapper.Handle(request, _serviceProvider, cancellationToken);
    }

    private abstract class RequestHandlerWrapper<TResponse>
    {
        public abstract Task<TResponse> Handle(
            IRequest<TResponse> request,
            IServiceProvider serviceProvider,
            CancellationToken cancellationToken);
    }

    private sealed class RequestHandlerWrapperImpl<TRequest, TResponse> : RequestHandlerWrapper<TResponse>
        where TRequest : IRequest<TResponse>
    {
        public override Task<TResponse> Handle(
            IRequest<TResponse> request,
            IServiceProvider serviceProvider,
            CancellationToken cancellationToken)
        {
            IRequestHandler<TRequest, TResponse> handler =
                serviceProvider.GetRequiredService<IRequestHandler<TRequest, TResponse>>();

            var typedRequest = (TRequest)request;

            RequestHandlerNext<TResponse> pipeline = ct => handler.Handle(typedRequest, ct);

            IEnumerable<IPipelineBehavior<TRequest, TResponse>> behaviors =
                serviceProvider.GetServices<IPipelineBehavior<TRequest, TResponse>>();

            foreach (IPipelineBehavior<TRequest, TResponse> behavior in behaviors.Reverse())
            {
                RequestHandlerNext<TResponse> next = pipeline;
                IPipelineBehavior<TRequest, TResponse> currentBehavior = behavior;
                pipeline = ct => currentBehavior.Handle(typedRequest, next, ct);
            }

            return pipeline(cancellationToken);
        }
    }
}
