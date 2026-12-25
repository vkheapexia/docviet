using System.ComponentModel.DataAnnotations;
using System.Text;
using Microsoft.IdentityModel.Tokens;

namespace DocViet.Infrastructure.Options;

public sealed class JwtOptions
{
    public const string SectionName = "Jwt";

    [Required]
    [MinLength(1)]
    public string Issuer { get; init; } = string.Empty;

    [Required]
    [MinLength(1)]
    public string Audience { get; init; } = string.Empty;

    [Required]
    [MinLength(1)]
    public string KeyId { get; init; } = "docviet-key-1";

    [Required]
    [MinLength(32)]
    public string SigningKey { get; init; } = string.Empty;

    [Range(1, 60)]
    public int AccessTokenMinutesReader { get; init; } = 15;

    [Range(1, 30)]
    public int AccessTokenMinutesPrivileged { get; init; } = 10;

    [Range(1, 90)]
    public int RefreshTokenDays { get; init; } = 14;

    public SymmetricSecurityKey CreateSigningKey()
    {
        byte[] keyBytes = Encoding.UTF8.GetBytes(SigningKey);
        return new SymmetricSecurityKey(keyBytes) { KeyId = KeyId };
    }
}
