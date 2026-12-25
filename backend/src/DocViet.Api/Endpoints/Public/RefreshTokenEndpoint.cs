using DocViet.Api.Contracts.Auth;
using DocViet.Api.Extensions;
using DocViet.Api.Services;
using DocViet.Application.Abstractions.Messaging;
using DocViet.Application.Identity;
using DocViet.Application.Identity.Commands.RefreshSession;
using DocViet.Domain.Identity;
using DocViet.SharedKernel;

namespace DocViet.Api.Endpoints.Public;

public sealed class RefreshTokenEndpoint : IEndpoint
{
    public void MapEndpoint(IEndpointRouteBuilder app)
    {
        ArgumentNullException.ThrowIfNull(app);

        app.MapPost("/auth/refresh", HandleAsync)
            .AllowAnonymous()
            .WithTags("Auth")
            .WithSummary("Rotates the HttpOnly refresh cookie and returns a short-lived JWT access token.")
            .Produces<AuthSessionResponse>(StatusCodes.Status200OK)
            .ProducesProblem(StatusCodes.Status401Unauthorized)
            .ProducesProblem(StatusCodes.Status403Forbidden);
    }

    private static async Task<IResult> HandleAsync(
        ISender sender,
        IAuthCookieService cookieService,
        HttpContext httpContext,
        CancellationToken cancellationToken)
    {
        httpContext.Response.Headers.CacheControl = "private, no-store";

        if (!cookieService.ValidateCookieCsrf(httpContext))
        {
            return IdentityErrors.CsrfValidationFailed.ToProblemResult(httpContext);
        }

        string? rawRefreshToken = cookieService.ReadRefreshTokenCookie(httpContext);
        string? userAgent = httpContext.Request.Headers.UserAgent.FirstOrDefault();
        string? remoteIp = httpContext.Connection.RemoteIpAddress?.ToString();

        Result<AuthSessionDto> result = await sender
            .Send(new RefreshSessionCommand(rawRefreshToken, userAgent, remoteIp), cancellationToken)
            .ConfigureAwait(false);

        if (result.IsFailure)
        {
            cookieService.ClearRefreshTokenCookie(httpContext);
            return result.Error.ToProblemResult(httpContext);
        }

        cookieService.SetRefreshTokenCookie(
            httpContext,
            result.Value.RefreshToken,
            result.Value.RefreshTokenExpiresAtUtc);

        return Results.Ok(AuthSessionResponse.FromDto(result.Value));
    }
}
