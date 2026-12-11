using DocViet.SharedKernel;

namespace DocViet.Application.Abstractions.Messaging;

public interface IRequest<out TResponse>;

public interface ICommandBase;

public interface ICommand : IRequest<Result>, ICommandBase;

public interface ICommand<TResponse> : IRequest<Result<TResponse>>, ICommandBase;

public interface IQuery<TResponse> : IRequest<Result<TResponse>>;

