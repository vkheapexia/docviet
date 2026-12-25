using System.Buffers.Text;
using System.Net;
using System.Net.Sockets;
using System.Security.Claims;
using System.Security.Cryptography;
using System.Text;
using DocViet.Application.Identity;
using DocViet.Domain.Identity;
using DocViet.Infrastructure.Options;
using Microsoft.Extensions.Options;
using Microsoft.IdentityModel.JsonWebTokens;
using Microsoft.IdentityModel.Tokens;

namespace DocViet.Infrastructure.Identity;

internal sealed class JwtTokenService : ITokenService
{
    private static readonly JsonWebTokenHandler _tokenHandler = new()
    {
        MapInboundClaims = false,
    };

    private readonly JwtOptions _options;
    private readonly SigningCredentials _signingCredentials;

    public JwtTokenService(IOptions<JwtOptions> options)
    {
        ArgumentNullException.ThrowIfNull(options);
        _options = options.Value;
        _signingCredentials = new SigningCredentials(
            _options.CreateSigningKey(),
            SecurityAlgorithms.HmacSha256);
    }

    public AccessTokenResult GenerateAccessToken(User user, DateTimeOffset utcNow)
    {
        ArgumentNullException.ThrowIfNull(user);

        int lifetimeMinutes = user.HasPrivilegedRole()
            ? _options.AccessTokenMinutesPrivileged
            : _options.AccessTokenMinutesReader;

        DateTimeOffset expiresAtUtc = utcNow.AddMinutes(lifetimeMinutes);

        var claims = new List<Claim>
        {
            new(JwtRegisteredClaimNames.Sub, user.Id.ToString("D")),
            new(JwtRegisteredClaimNames.Jti, Guid.CreateVersion7().ToString("D")),
            new("sst", user.SecurityStamp.ToString("D")),
        };

        foreach (string role in user.GetRoleNames())
        {
            claims.Add(new Claim("role", role));
        }

        var descriptor = new SecurityTokenDescriptor
        {
            Issuer = _options.Issuer,
            Audience = _options.Audience,
            Subject = new ClaimsIdentity(claims),
            NotBefore = utcNow.UtcDateTime,
            IssuedAt = utcNow.UtcDateTime,
            Expires = expiresAtUtc.UtcDateTime,
            SigningCredentials = _signingCredentials,
        };

        string token = _tokenHandler.CreateToken(descriptor);
        return new AccessTokenResult(token, expiresAtUtc);
    }

    public RefreshTokenPair GenerateRefreshToken(DateTimeOffset utcNow)
    {
        string rawToken = GenerateOpaqueSecret(32);
        string tokenHash = ComputeSha256Hex(rawToken);
        DateTimeOffset expiresAtUtc = utcNow.AddDays(_options.RefreshTokenDays);

        return new RefreshTokenPair(rawToken, tokenHash, expiresAtUtc);
    }

    public string GenerateOpaqueSecret(int byteCount = 32)
    {
        if (byteCount < 16)
        {
            throw new ArgumentOutOfRangeException(nameof(byteCount), "Opaque secret must be at least 16 bytes.");
        }

        byte[] buffer = RandomNumberGenerator.GetBytes(byteCount);
        return Base64Url.EncodeToString(buffer);
    }

    public string ComputeSha256Hex(string rawValue)
    {
        ArgumentException.ThrowIfNullOrWhiteSpace(rawValue);
        byte[] bytes = Encoding.UTF8.GetBytes(rawValue);
        byte[] hash = SHA256.HashData(bytes);
        return Convert.ToHexStringLower(hash);
    }

    public string ComputePkceCodeChallenge(string codeVerifier)
    {
        ArgumentException.ThrowIfNullOrWhiteSpace(codeVerifier);
        byte[] bytes = Encoding.ASCII.GetBytes(codeVerifier);
        byte[] hash = SHA256.HashData(bytes);
        return Base64Url.EncodeToString(hash);
    }

    public string ComputeDeviceFingerprintHash(string? userAgent, string? remoteIpAddress)
    {
        string normalizedUa = string.IsNullOrWhiteSpace(userAgent)
            ? "unknown-ua"
            : userAgent.Trim();

        if (normalizedUa.Length > 256)
        {
            normalizedUa = normalizedUa[..256];
        }

        string ipPrefix = MaskIpPrefix(remoteIpAddress);
        return ComputeSha256Hex($"{normalizedUa}|{ipPrefix}");
    }

    private static string MaskIpPrefix(string? remoteIpAddress)
    {
        if (string.IsNullOrWhiteSpace(remoteIpAddress) ||
            !IPAddress.TryParse(remoteIpAddress.Trim(), out IPAddress? ip))
        {
            return "unknown-ip";
        }

        if (ip.IsIPv4MappedToIPv6)
        {
            ip = ip.MapToIPv4();
        }

        byte[] bytes = ip.GetAddressBytes();
        if (ip.AddressFamily == AddressFamily.InterNetwork && bytes.Length == 4)
        {
            return $"{bytes[0]}.{bytes[1]}.{bytes[2]}.0/24";
        }

        if (ip.AddressFamily == AddressFamily.InterNetworkV6 && bytes.Length == 16)
        {
            return $"{bytes[0]:x2}{bytes[1]:x2}:{bytes[2]:x2}{bytes[3]:x2}:{bytes[4]:x2}{bytes[5]:x2}::/48";
        }

        return "unknown-ip";
    }
}
