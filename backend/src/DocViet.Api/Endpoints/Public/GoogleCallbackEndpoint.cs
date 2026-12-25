using DocViet.Api.Extensions;
using DocViet.Api.Services;
using DocViet.Application.Abstractions.Messaging;
using DocViet.Application.Identity.Commands.CompleteGoogleLogin;
using DocViet.Domain.Identity;
using DocViet.SharedKernel;

namespace DocViet.Api.Endpoints.Public;

public sealed class GoogleCallbackEndpoint : IEndpoint
{
    public void MapEndpoint(IEndpointRouteBuilder app)
    {
        ArgumentNullException.ThrowIfNull(app);

        app.MapGet("/auth/google/callback", HandleAsync)
            .AllowAnonymous()
            .WithTags("Auth")
            .WithSummary("Completes Google OAuth callback, sets HttpOnly refresh cookie, and redirects to Frontend.")
            .Produces(StatusCodes.Status302Found);
    }

    private static async Task<IResult> HandleAsync(
        string? code,
        string? state,
        string? error,
        ISender sender,
        IAuthCookieService cookieService,
        HttpContext httpContext,
        CancellationToken cancellationToken)
    {
        httpContext.Response.Headers.CacheControl = "private, no-store";

        string? cookieBindingToken = cookieService.ReadOAuthTransactionCookie(httpContext);
        cookieService.ClearOAuthTransactionCookie(httpContext);

        if (!string.IsNullOrWhiteSpace(error))
        {
            return Results.Redirect(
                cookieService.BuildFrontendLoginErrorUri(IdentityErrors.OAuthFailed.Code).ToString());
        }

        if (string.IsNullOrWhiteSpace(code) ||
            string.IsNullOrWhiteSpace(state) ||
            string.IsNullOrWhiteSpace(cookieBindingToken))
        {
            return Results.Redirect(
                cookieService.BuildFrontendLoginErrorUri(IdentityErrors.OAuthStateInvalid.Code).ToString());
        }

        string? userAgent = httpContext.Request.Headers.UserAgent.FirstOrDefault();
        string? remoteIp = httpContext.Connection.RemoteIpAddress?.ToString();

        Result<CompleteGoogleLoginResult> result = await sender
            .Send(
                new CompleteGoogleLoginCommand(code, state, cookieBindingToken, userAgent, remoteIp),
                cancellationToken)
            .ConfigureAwait(false);

        if (result.IsFailure)
        {
            return Results.Redirect(
                cookieService.BuildFrontendLoginErrorUri(result.Error.Code).ToString());
        }

        cookieService.SetRefreshTokenCookie(
            httpContext,
            result.Value.RawRefreshToken,
            result.Value.RefreshTokenExpiresAtUtc);

        Uri callbackUri = cookieService.BuildFrontendCallbackUri(result.Value.ReturnTo);
        return Results.Redirect(callbackUri.ToString());
    }
}
