using DocViet.Application.Abstractions;
using DocViet.Application.Identity;
using DocViet.Application.Identity.Commands.Logout;
using DocViet.Application.Identity.Queries.GetCurrentUser;
using DocViet.Domain.Identity;
using DocViet.SharedKernel;
using Microsoft.Extensions.Logging.Abstractions;
using NSubstitute;
using Shouldly;
using Xunit;

namespace DocViet.Application.Tests.Identity;

public sealed class LogoutAndGetCurrentUserHandlerTests
{
    private static readonly DateTimeOffset _now = new(2026, 12, 26, 12, 0, 0, TimeSpan.Zero);

    [Fact]
    public async Task LogoutHandler_ExistingToken_RevokesTokenFamily()
    {
        IRefreshTokenRepository refreshRepo = Substitute.For<IRefreshTokenRepository>();
        ITokenService tokenService = Substitute.For<ITokenService>();
        IClock clock = Substitute.For<IClock>();

        string hash = new('d', 64);
        RefreshToken token = RefreshToken.CreateNewFamily(
            Guid.CreateVersion7(),
            hash,
            new string('e', 64),
            _now.AddHours(-1),
            _now.AddDays(13));

        clock.UtcNow.Returns(_now);
        tokenService.ComputeSha256Hex("raw-rt").Returns(hash);
        refreshRepo.GetByTokenHashAsync(hash, Arg.Any<CancellationToken>()).Returns(token);

        var handler = new LogoutHandler(
            refreshRepo,
            tokenService,
            clock,
            NullLogger<LogoutHandler>.Instance);

        Result result = await handler.Handle(new LogoutCommand("raw-rt"), CancellationToken.None);

        result.IsSuccess.ShouldBeTrue();
        await refreshRepo.Received(1)
            .RevokeFamilyAsync(token.TokenFamilyId, "Logout", _now, Arg.Any<CancellationToken>());
    }

    [Fact]
    public async Task LogoutHandler_MissingToken_SucceedsIdempotently()
    {
        IRefreshTokenRepository refreshRepo = Substitute.For<IRefreshTokenRepository>();
        ITokenService tokenService = Substitute.For<ITokenService>();
        IClock clock = Substitute.For<IClock>();

        var handler = new LogoutHandler(
            refreshRepo,
            tokenService,
            clock,
            NullLogger<LogoutHandler>.Instance);

        Result result = await handler.Handle(new LogoutCommand(null), CancellationToken.None);

        result.IsSuccess.ShouldBeTrue();
        await refreshRepo.DidNotReceiveWithAnyArgs().RevokeFamilyAsync(default, default!, default, default);
    }

    [Fact]
    public async Task GetCurrentUserHandler_AuthenticatedActiveUser_ReturnsAuthUserDto()
    {
        ICurrentUser currentUser = Substitute.For<ICurrentUser>();
        IUserRepository userRepo = Substitute.For<IUserRepository>();

        User user = User.CreateFromExternalLogin(
            "reader@docviet.dev",
            "Reader",
            null,
            OAuthProviders.Google,
            "sub-1",
            _now);

        currentUser.IsAuthenticated.Returns(true);
        currentUser.UserId.Returns(user.Id);
        userRepo.GetByIdAsync(user.Id, Arg.Any<CancellationToken>()).Returns(user);

        var handler = new GetCurrentUserHandler(currentUser, userRepo);
        Result<AuthUserDto> result = await handler.Handle(new GetCurrentUserQuery(), CancellationToken.None);

        result.IsSuccess.ShouldBeTrue();
        result.Value.Id.ShouldBe(user.Id);
        result.Value.Email.ShouldBe("reader@docviet.dev");
        result.Value.Roles.ShouldContain(AppRoles.Reader);
    }

    [Fact]
    public async Task GetCurrentUserHandler_Unauthenticated_ReturnsAuthRequired()
    {
        ICurrentUser currentUser = Substitute.For<ICurrentUser>();
        IUserRepository userRepo = Substitute.For<IUserRepository>();
        currentUser.IsAuthenticated.Returns(false);

        var handler = new GetCurrentUserHandler(currentUser, userRepo);
        Result<AuthUserDto> result = await handler.Handle(new GetCurrentUserQuery(), CancellationToken.None);

        result.IsFailure.ShouldBeTrue();
        result.Error.Code.ShouldBe(IdentityErrors.AuthRequired.Code);
    }
}
