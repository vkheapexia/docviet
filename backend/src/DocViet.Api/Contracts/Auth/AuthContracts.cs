using DocViet.Application.Identity;

namespace DocViet.Api.Contracts.Auth;

public sealed record AuthUserResponse(
    Guid Id,
    string Email,
    string DisplayName,
    Uri? AvatarUrl,
    IReadOnlyList<string> Roles,
    bool AgeConfirmed)
{
    public static AuthUserResponse FromDto(AuthUserDto dto)
    {
        ArgumentNullException.ThrowIfNull(dto);

        return new AuthUserResponse(
            dto.Id,
            dto.Email,
            dto.DisplayName,
            dto.AvatarUrl,
            dto.Roles,
            dto.AgeConfirmed);
    }
}

public sealed record AuthSessionResponse(
    string AccessToken,
    DateTimeOffset ExpiresAtUtc,
    AuthUserResponse User)
{
    public static AuthSessionResponse FromDto(AuthSessionDto dto)
    {
        ArgumentNullException.ThrowIfNull(dto);

        return new AuthSessionResponse(
            dto.AccessToken,
            dto.AccessTokenExpiresAtUtc,
            AuthUserResponse.FromDto(dto.User));
    }
}
