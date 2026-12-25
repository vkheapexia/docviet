using DocViet.Api.Extensions;
using DocViet.Api.Services;
using DocViet.Application.Abstractions.Messaging;
using DocViet.Application.Identity.Commands.StartGoogleLogin;
using DocViet.SharedKernel;

namespace DocViet.Api.Endpoints.Public;

public sealed class StartGoogleLoginEndpoint : IEndpoint
{
    public void MapEndpoint(IEndpointRouteBuilder app)
    {
        ArgumentNullException.ThrowIfNull(app);

        app.MapGet("/auth/google/start", HandleAsync)
            .AllowAnonymous()
            .WithTags("Auth")
            .WithSummary("Starts Google OAuth 2.0 + OIDC login with PKCE (S256), state, and nonce.")
            .Produces(StatusCodes.Status302Found)
            .ProducesProblem(StatusCodes.Status400BadRequest);
    }

    private static async Task<IResult> HandleAsync(
        string? returnTo,
        ISender sender,
        IAuthCookieService cookieService,
        HttpContext httpContext,
        CancellationToken cancellationToken)
    {
        httpContext.Response.Headers.CacheControl = "private, no-store";

        Result<StartGoogleLoginResult> result = await sender
            .Send(new StartGoogleLoginCommand(returnTo), cancellationToken)
            .ConfigureAwait(false);

        if (result.IsFailure)
        {
            return result.Error.ToProblemResult(httpContext);
        }

        cookieService.SetOAuthTransactionCookie(
            httpContext,
            result.Value.CookieBindingToken,
            result.Value.ExpiresAtUtc);

        return Results.Redirect(result.Value.AuthorizationUri.ToString());
    }
}
