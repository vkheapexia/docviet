using DocViet.SharedKernel;
using Microsoft.AspNetCore.Mvc;

namespace DocViet.Api.Extensions;

public static class ResultExtensions
{
    public static IResult ToHttpResult(this Result result, HttpContext httpContext)
    {
        ArgumentNullException.ThrowIfNull(result);
        ArgumentNullException.ThrowIfNull(httpContext);

        return result.IsSuccess
            ? Results.NoContent()
            : result.Error.ToProblemResult(httpContext);
    }

    public static IResult ToHttpResult<TValue>(
        this Result<TValue> result,
        HttpContext httpContext,
        Func<TValue, IResult>? onSuccess = null)
    {
        ArgumentNullException.ThrowIfNull(result);
        ArgumentNullException.ThrowIfNull(httpContext);

        if (result.IsSuccess)
        {
            return onSuccess is not null
                ? onSuccess(result.Value)
                : Results.Ok(result.Value);
        }

        return result.Error.ToProblemResult(httpContext);
    }

    public static IResult ToProblemResult(this Error error, HttpContext httpContext)
    {
        ProblemDetails problem = DocVietProblemDetails.Create(error, httpContext);
        return Results.Problem(problem);
    }
}

