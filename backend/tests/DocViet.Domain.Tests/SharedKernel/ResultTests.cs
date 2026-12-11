using DocViet.SharedKernel;
using Shouldly;
using Xunit;

namespace DocViet.Domain.Tests.SharedKernel;

public sealed class ResultTests
{
    [Fact]
    public void Success_NonGeneric_ReturnsIsSuccessTrueAndErrorNone()
    {
        Result result = Result.Success();

        result.IsSuccess.ShouldBeTrue();
        result.IsFailure.ShouldBeFalse();
        result.Error.ShouldBe(Error.None);
    }

    [Fact]
    public void Success_Generic_ReturnsValueAndMatchesSuccessBranch()
    {
        Result<int> result = Result.Success(42);

        result.IsSuccess.ShouldBeTrue();
        result.Value.ShouldBe(42);
        result.Match(v => v * 2, _ => -1).ShouldBe(84);
    }

    [Fact]
    public void Failure_WithErrorNone_ThrowsArgumentException()
    {
        Should.Throw<ArgumentException>(() => Result.Failure(Error.None));
    }

    [Fact]
    public void Failure_Generic_AccessingValueThrowsInvalidOperationException()
    {
        Error error = Error.NotFound("STORY_NOT_FOUND");
        Result<string> result = Result.Failure<string>(error);

        result.IsFailure.ShouldBeTrue();
        result.Error.ShouldBe(error);
        Should.Throw<InvalidOperationException>(() => _ = result.Value);
        result.Match(_ => "ok", err => err.Code).ShouldBe("STORY_NOT_FOUND");
    }

    [Fact]
    public void ErrorFactories_CreateExpectedErrorTypesAndMetadata()
    {
        FieldError[] fieldErrors = [new FieldError("title", "NOT_EMPTY")];

        Error.Validation("VALIDATION_FAILED", fieldErrors).Type.ShouldBe(ErrorType.Validation);
        Error.Unauthenticated().Type.ShouldBe(ErrorType.Unauthenticated);
        Error.Forbidden("CHAPTER_LOCKED").Type.ShouldBe(ErrorType.Forbidden);
        Error.NotFound("STORY_NOT_FOUND").Type.ShouldBe(ErrorType.NotFound);
        Error.Conflict("CHAPTER_NUMBER_TAKEN").Type.ShouldBe(ErrorType.Conflict);
        Error.PreconditionFailed().Type.ShouldBe(ErrorType.PreconditionFailed);

        Error rateLimited = Error.RateLimited(retryAfterSeconds: 30);
        rateLimited.Type.ShouldBe(ErrorType.RateLimited);
        rateLimited.Parameters.ShouldNotBeNull();
        rateLimited.Parameters["retryAfterSeconds"].ShouldBe(30);

        Error.Unexpected().Type.ShouldBe(ErrorType.Unexpected);
    }
}

