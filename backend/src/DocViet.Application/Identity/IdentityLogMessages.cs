using Microsoft.Extensions.Logging;

namespace DocViet.Application.Identity;

internal static partial class IdentityLogMessages
{
    [LoggerMessage(
        EventId = 2001,
        Level = LogLevel.Information,
        Message = "User {UserId} authenticated via {Provider} (NewUser={IsNewUser})")]
    public static partial void UserAuthenticated(
        ILogger logger,
        Guid userId,
        string provider,
        bool isNewUser);

    [LoggerMessage(
        EventId = 2002,
        Level = LogLevel.Warning,
        Message = "Refresh token reuse detected for User {UserId}, TokenFamily {TokenFamilyId}, ReusedToken {ReusedTokenId}. Revoked {RevokedCount} tokens in family")]
    public static partial void RefreshTokenReuseDetected(
        ILogger logger,
        Guid userId,
        Guid tokenFamilyId,
        Guid reusedTokenId,
        int revokedCount);

    [LoggerMessage(
        EventId = 2003,
        Level = LogLevel.Warning,
        Message = "Rejected authentication attempt for banned User {UserId}")]
    public static partial void BannedUserAuthenticationRejected(
        ILogger logger,
        Guid userId);

    [LoggerMessage(
        EventId = 2004,
        Level = LogLevel.Warning,
        Message = "Rejected OAuth callback due to invalid, expired, or replayed state transaction")]
    public static partial void OAuthStateValidationFailed(ILogger logger);

    [LoggerMessage(
        EventId = 2005,
        Level = LogLevel.Information,
        Message = "User {UserId} logged out and revoked {RevokedCount} refresh tokens in family {TokenFamilyId}")]
    public static partial void UserLoggedOut(
        ILogger logger,
        Guid userId,
        Guid tokenFamilyId,
        int revokedCount);
}
