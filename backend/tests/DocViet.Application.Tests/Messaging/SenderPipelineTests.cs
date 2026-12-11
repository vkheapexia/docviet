using DocViet.Application;
using DocViet.Application.Abstractions;
using DocViet.Application.Abstractions.Messaging;
using DocViet.SharedKernel;
using FluentValidation;
using Microsoft.Extensions.DependencyInjection;
using NSubstitute;
using Shouldly;
using Xunit;

namespace DocViet.Application.Tests.Messaging;

public sealed class SenderPipelineTests
{
    [Fact]
    public async Task Send_ValidCommand_ExecutesHandlerSavesAndCommitsTransaction()
    {
        IUnitOfWork unitOfWork = Substitute.For<IUnitOfWork>();
        using ServiceProvider provider = BuildServiceProvider(unitOfWork);
        ISender sender = provider.GetRequiredService<ISender>();

        Result<string> result = await sender.Send(new CreateSampleCommand("DocViet Story"));

        result.IsSuccess.ShouldBeTrue();
        result.Value.ShouldBe("CREATED:DocViet Story");
        await unitOfWork.Received(1).BeginTransactionAsync(Arg.Any<CancellationToken>());
        await unitOfWork.Received(1).SaveChangesAsync(Arg.Any<CancellationToken>());
        await unitOfWork.Received(1).CommitTransactionAsync(Arg.Any<CancellationToken>());
        await unitOfWork.DidNotReceive().RollbackTransactionAsync(Arg.Any<CancellationToken>());
    }

    [Fact]
    public async Task Send_InvalidCommand_ShortCircuitsValidationWithoutOpeningTransaction()
    {
        IUnitOfWork unitOfWork = Substitute.For<IUnitOfWork>();
        using ServiceProvider provider = BuildServiceProvider(unitOfWork);
        ISender sender = provider.GetRequiredService<ISender>();

        Result<string> result = await sender.Send(new CreateSampleCommand(string.Empty));

        result.IsFailure.ShouldBeTrue();
        result.Error.Type.ShouldBe(ErrorType.Validation);
        result.Error.Code.ShouldBe("VALIDATION_FAILED");
        result.Error.FieldErrors.ShouldNotBeNull();
        result.Error.FieldErrors.ShouldContain(fe => fe.Field == "title" && fe.Code == "STORY_TITLE_REQUIRED");

        await unitOfWork.DidNotReceive().BeginTransactionAsync(Arg.Any<CancellationToken>());
        await unitOfWork.DidNotReceive().SaveChangesAsync(Arg.Any<CancellationToken>());
        await unitOfWork.DidNotReceive().CommitTransactionAsync(Arg.Any<CancellationToken>());
    }

    [Fact]
    public async Task Send_CommandReturningFailure_RollsBackTransactionWithoutSaving()
    {
        IUnitOfWork unitOfWork = Substitute.For<IUnitOfWork>();
        using ServiceProvider provider = BuildServiceProvider(unitOfWork);
        ISender sender = provider.GetRequiredService<ISender>();

        Result<string> result = await sender.Send(new CreateSampleCommand("DUPLICATE"));

        result.IsFailure.ShouldBeTrue();
        result.Error.Type.ShouldBe(ErrorType.Conflict);
        result.Error.Code.ShouldBe("SAMPLE_DUPLICATE");

        await unitOfWork.Received(1).BeginTransactionAsync(Arg.Any<CancellationToken>());
        await unitOfWork.DidNotReceive().SaveChangesAsync(Arg.Any<CancellationToken>());
        await unitOfWork.DidNotReceive().CommitTransactionAsync(Arg.Any<CancellationToken>());
        await unitOfWork.Received(1).RollbackTransactionAsync(Arg.Any<CancellationToken>());
    }

    [Fact]
    public async Task Send_CommandThrowingException_RollsBackTransactionAndRethrows()
    {
        IUnitOfWork unitOfWork = Substitute.For<IUnitOfWork>();
        using ServiceProvider provider = BuildServiceProvider(unitOfWork);
        ISender sender = provider.GetRequiredService<ISender>();

        await Should.ThrowAsync<InvalidOperationException>(() =>
            sender.Send(new CreateSampleCommand("THROW")));

        await unitOfWork.Received(1).BeginTransactionAsync(Arg.Any<CancellationToken>());
        await unitOfWork.Received(1).RollbackTransactionAsync(Arg.Any<CancellationToken>());
        await unitOfWork.DidNotReceive().CommitTransactionAsync(Arg.Any<CancellationToken>());
    }

    [Fact]
    public async Task Send_Query_ExecutesHandlerWithoutOpeningTransaction()
    {
        IUnitOfWork unitOfWork = Substitute.For<IUnitOfWork>();
        using ServiceProvider provider = BuildServiceProvider(unitOfWork);
        ISender sender = provider.GetRequiredService<ISender>();

        Result<string> result = await sender.Send(new GetSampleQuery("docviet"));

        result.IsSuccess.ShouldBeTrue();
        result.Value.ShouldBe("QUERY:docviet");
        await unitOfWork.DidNotReceive().BeginTransactionAsync(Arg.Any<CancellationToken>());
        await unitOfWork.DidNotReceive().SaveChangesAsync(Arg.Any<CancellationToken>());
    }

    private static ServiceProvider BuildServiceProvider(IUnitOfWork unitOfWork)
    {
        var services = new ServiceCollection();
        services.AddLogging();
        services.AddSingleton(unitOfWork);
        services.AddApplication(typeof(SenderPipelineTests).Assembly);
        return services.BuildServiceProvider();
    }

    private sealed record CreateSampleCommand(string Title) : ICommand<string>;

    private sealed class CreateSampleCommandValidator : AbstractValidator<CreateSampleCommand>
    {
        public CreateSampleCommandValidator()
        {
            RuleFor(x => x.Title)
                .NotEmpty()
                .WithErrorCode("STORY_TITLE_REQUIRED");
        }
    }

    private sealed class CreateSampleCommandHandler : ICommandHandler<CreateSampleCommand, string>
    {
        public Task<Result<string>> Handle(CreateSampleCommand request, CancellationToken cancellationToken)
        {
            if (request.Title == "DUPLICATE")
            {
                return Task.FromResult(Result.Failure<string>(Error.Conflict("SAMPLE_DUPLICATE")));
            }

            if (request.Title == "THROW")
            {
                throw new InvalidOperationException("Simulated failure");
            }

            return Task.FromResult(Result.Success($"CREATED:{request.Title}"));
        }
    }

    private sealed record GetSampleQuery(string Slug) : IQuery<string>;

    private sealed class GetSampleQueryHandler : IQueryHandler<GetSampleQuery, string>
    {
        public Task<Result<string>> Handle(GetSampleQuery request, CancellationToken cancellationToken) =>
            Task.FromResult(Result.Success($"QUERY:{request.Slug}"));
    }
}

