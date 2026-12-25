using DocViet.SharedKernel;

namespace DocViet.Application.Identity;

public sealed record GoogleUserInfo(
    string Subject,
    string Email,
    bool EmailVerified,
    string? DisplayName,
    Uri? AvatarUrl);

public interface IGoogleOAuthService
{
    Uri BuildAuthorizationUri(string state, string codeChallenge, string nonce);

    Task<Result<GoogleUserInfo>> ExchangeCodeAndValidateIdTokenAsync(
        string authorizationCode,
        string codeVerifier,
        string expectedNonce,
        CancellationToken cancellationToken = default);
}
