using DocViet.Application.Abstractions;
using DocViet.Application.Abstractions.Messaging;
using DocViet.Domain.Identity;
using DocViet.SharedKernel;

namespace DocViet.Application.Identity.Queries.GetCurrentUser;

public sealed record GetCurrentUserQuery : IQuery<AuthUserDto>;

public sealed class GetCurrentUserHandler : IRequestHandler<GetCurrentUserQuery, Result<AuthUserDto>>
{
    private readonly ICurrentUser _currentUser;
    private readonly IUserRepository _userRepository;

    public GetCurrentUserHandler(ICurrentUser currentUser, IUserRepository userRepository)
    {
        ArgumentNullException.ThrowIfNull(currentUser);
        ArgumentNullException.ThrowIfNull(userRepository);

        _currentUser = currentUser;
        _userRepository = userRepository;
    }

    public async Task<Result<AuthUserDto>> Handle(
        GetCurrentUserQuery request,
        CancellationToken cancellationToken)
    {
        ArgumentNullException.ThrowIfNull(request);

        if (!_currentUser.IsAuthenticated || !_currentUser.UserId.HasValue)
        {
            return Result.Failure<AuthUserDto>(IdentityErrors.AuthRequired);
        }

        User? user = await _userRepository
            .GetByIdAsync(_currentUser.UserId.Value, cancellationToken)
            .ConfigureAwait(false);

        if (user is null)
        {
            return Result.Failure<AuthUserDto>(IdentityErrors.AuthRequired);
        }

        Result authCheck = user.EnsureCanAuthenticate();
        if (authCheck.IsFailure)
        {
            return Result.Failure<AuthUserDto>(authCheck.Error);
        }

        return Result.Success(AuthUserDto.FromDomain(user));
    }
}
