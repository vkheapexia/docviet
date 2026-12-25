using DocViet.SharedKernel;

namespace DocViet.Domain.Identity;

public static class IdentityErrors
{
    public static readonly Error AuthRequired = Error.Unauthenticated("AUTH_REQUIRED");
    public static readonly Error TokenExpired = Error.Unauthenticated("AUTH_TOKEN_EXPIRED");
    public static readonly Error TokenReused = Error.Unauthenticated("AUTH_TOKEN_REUSED");
    public static readonly Error UserBanned = Error.Forbidden("AUTH_USER_BANNED");
    public static readonly Error OAuthStateInvalid = Error.Validation("AUTH_OAUTH_STATE_INVALID");
    public static readonly Error OAuthFailed = Error.Unauthenticated("AUTH_OAUTH_FAILED");
    public static readonly Error EmailNotVerified = Error.Forbidden("AUTH_EMAIL_NOT_VERIFIED");
    public static readonly Error InvalidReturnUrl = Error.Validation("AUTH_INVALID_RETURN_URL");
    public static readonly Error CsrfValidationFailed = Error.Forbidden("AUTH_CSRF_VALIDATION_FAILED");
    public static readonly Error UserNotFound = Error.NotFound("USER_NOT_FOUND");
}
