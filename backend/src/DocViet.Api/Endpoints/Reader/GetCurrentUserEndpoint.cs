using DocViet.Api.Contracts.Auth;
using DocViet.Api.Extensions;
using DocViet.Application.Abstractions.Messaging;
using DocViet.Application.Identity;
using DocViet.Application.Identity.Queries.GetCurrentUser;
using DocViet.SharedKernel;

namespace DocViet.Api.Endpoints.Reader;

public sealed class GetCurrentUserEndpoint : IEndpoint
{
    public void MapEndpoint(IEndpointRouteBuilder app)
    {
        ArgumentNullException.ThrowIfNull(app);

        app.MapGet("/auth/me", HandleAsync)
            .RequireAuthorization()
            .WithTags("Auth")
            .WithSummary("Returns the currently authenticated user's session profile.")
            .Produces<AuthUserResponse>(StatusCodes.Status200OK)
            .ProducesProblem(StatusCodes.Status401Unauthorized)
            .ProducesProblem(StatusCodes.Status403Forbidden);
    }

    private static async Task<IResult> HandleAsync(
        ISender sender,
        HttpContext httpContext,
        CancellationToken cancellationToken)
    {
        httpContext.Response.Headers.CacheControl = "private, no-store";

        Result<AuthUserDto> result = await sender
            .Send(new GetCurrentUserQuery(), cancellationToken)
            .ConfigureAwait(false);

        return result.ToHttpResult(
            httpContext,
            dto => Results.Ok(AuthUserResponse.FromDto(dto)));
    }
}
