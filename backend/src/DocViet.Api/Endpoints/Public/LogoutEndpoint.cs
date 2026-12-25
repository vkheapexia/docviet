using DocViet.Api.Extensions;
using DocViet.Api.Services;
using DocViet.Application.Abstractions.Messaging;
using DocViet.Application.Identity.Commands.Logout;
using DocViet.Domain.Identity;
using DocViet.SharedKernel;

namespace DocViet.Api.Endpoints.Public;

public sealed class LogoutEndpoint : IEndpoint
{
    public void MapEndpoint(IEndpointRouteBuilder app)
    {
        ArgumentNullException.ThrowIfNull(app);

        app.MapPost("/auth/logout", HandleAsync)
            .AllowAnonymous()
            .WithTags("Auth")
            .WithSummary("Revokes the active refresh token family and clears the HttpOnly refresh cookie.")
            .Produces(StatusCodes.Status204NoContent)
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

        Result result = await sender
            .Send(new LogoutCommand(rawRefreshToken), cancellationToken)
            .ConfigureAwait(false);

        cookieService.ClearRefreshTokenCookie(httpContext);
        return result.ToHttpResult(httpContext);
    }
}
