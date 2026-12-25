using DocViet.Domain.Identity;

namespace DocViet.Application.Identity;

public sealed record AccessTokenResult(
    string Token,
    DateTimeOffset ExpiresAtUtc);

public sealed record RefreshTokenPair(
    string RawToken,
    string TokenHash,
    DateTimeOffset ExpiresAtUtc);

public interface ITokenService
{
    AccessTokenResult GenerateAccessToken(User user, DateTimeOffset utcNow);

    RefreshTokenPair GenerateRefreshToken(DateTimeOffset utcNow);

    string GenerateOpaqueSecret(int byteCount = 32);

    string ComputeSha256Hex(string rawValue);

    string ComputePkceCodeChallenge(string codeVerifier);

    string ComputeDeviceFingerprintHash(string? userAgent, string? remoteIpAddress);
}
