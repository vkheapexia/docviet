namespace DocViet.Application.Abstractions.Messaging;

public delegate Task<TResponse> RequestHandlerNext<TResponse>(CancellationToken cancellationToken = default);

public interface IPipelineBehavior<in TRequest, TResponse>
    where TRequest : IRequest<TResponse>
{
    Task<TResponse> Handle(
        TRequest request,
        RequestHandlerNext<TResponse> next,
        CancellationToken cancellationToken);
}
