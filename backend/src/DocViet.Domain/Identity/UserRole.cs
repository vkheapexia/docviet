namespace DocViet.Domain.Identity;

public sealed class UserRole
{
    private UserRole()
    {
        Role = string.Empty;
    }

    internal UserRole(Guid userId, string role, DateTimeOffset assignedAtUtc)
    {
        if (userId == Guid.Empty)
        {
            throw new ArgumentException("UserId must not be empty.", nameof(userId));
        }

        UserId = userId;
        Role = AppRoles.Normalize(role);
        AssignedAtUtc = assignedAtUtc;
    }

    public Guid UserId { get; private set; }

    public string Role { get; private set; }

    public DateTimeOffset AssignedAtUtc { get; private set; }
}
