namespace DocViet.Application.Abstractions;

public interface ICurrentUser
{
    Guid? UserId { get; }

    bool IsAuthenticated { get; }

    IReadOnlySet<string> Roles { get; }

    bool IsInRole(string role);
}

