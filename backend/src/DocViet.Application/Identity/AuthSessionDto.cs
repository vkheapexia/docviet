using DocViet.Domain.Identity;

namespace DocViet.Application.Identity;

public sealed record AuthUserDto(
    Guid Id,
    string Email,
    string DisplayName,
    Uri? AvatarUrl,
    IReadOnlyList<string> Roles,
    bool AgeConfirmed)
{
    public static AuthUserDto FromDomain(User user)
    {
        ArgumentNullException.ThrowIfNull(user);

        return new AuthUserDto(
            user.Id,
            user.Email,
            user.DisplayName,
            user.AvatarUrl,
            user.GetRoleNames(),
            user.AgeConfirmedAtUtc.HasValue);
    }
}

public sealed record AuthSessionDto(
    string AccessToken,
    DateTimeOffset AccessTokenExpiresAtUtc,
    string RefreshToken,
    DateTimeOffset RefreshTokenExpiresAtUtc,
    AuthUserDto User);
