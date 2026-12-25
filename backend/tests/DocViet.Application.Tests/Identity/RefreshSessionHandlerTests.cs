using DocViet.Application.Abstractions;
using DocViet.Application.Identity;
using DocViet.Application.Identity.Commands.RefreshSession;
using DocViet.Domain.Identity;
using DocViet.SharedKernel;
using Microsoft.Extensions.Logging.Abstractions;
using NSubstitute;
using Shouldly;
using Xunit;

namespace DocViet.Application.Tests.Identity;

public sealed class RefreshSessionHandlerTests
{
    private static readonly DateTimeOffset _now = new(2026, 12, 26, 12, 0, 0, TimeSpan.Zero);
    private static readonly string _oldHash = new('a', 64);
    private static readonly string _newHash = new('b', 64);
    private static readonly string _deviceHash = new('c', 64);

    [Fact]
    public async Task Handle_ActiveRefreshToken_RotatesTokenAndReturnsNewAccessToken()
    {
        IRefreshTokenRepository refreshRepo = Substitute.For<IRefreshTokenRepository>();
        IUserRepository userRepo = Substitute.For<IUserRepository>();
        ITokenService tokenService = Substitute.For<ITokenService>();
        IUnitOfWork unitOfWork = Substitute.For<IUnitOfWork>();
        IClock clock = Substitute.For<IClock>();

        User user = User.CreateFromExternalLogin(
            "reader@docviet.dev",
            "Reader",
            null,
            OAuthProviders.Google,
            "sub-1",
            _now.AddDays(-1));
        RefreshToken existing = RefreshToken.CreateNewFamily(
            user.Id,
            _oldHash,
            _deviceHash,
            _now.AddHours(-1),
            _now.AddDays(13));

        clock.UtcNow.Returns(_now);
        tokenService.ComputeSha256Hex("raw-old-token").Returns(_oldHash);
        tokenService.ComputeDeviceFingerprintHash("Edge", "127.0.0.1").Returns(_deviceHash);
        tokenService.GenerateRefreshToken(_now)
            .Returns(new RefreshTokenPair("raw-new-token", _newHash, _now.AddDays(14)));
        tokenService.GenerateAccessToken(user, _now)
            .Returns(new AccessTokenResult("jwt-access-token", _now.AddMinutes(15)));

        refreshRepo.GetByTokenHashAsync(_oldHash, Arg.Any<CancellationToken>()).Returns(existing);
        userRepo.GetByIdAsync(user.Id, Arg.Any<CancellationToken>()).Returns(user);

        RefreshToken? added = null;
        await refreshRepo.AddAsync(Arg.Do<RefreshToken>(t => added = t), Arg.Any<CancellationToken>());

        var handler = new RefreshSessionHandler(
            refreshRepo,
            userRepo,
            tokenService,
            unitOfWork,
            clock,
            NullLogger<RefreshSessionHandler>.Instance);

        Result<AuthSessionDto> result = await handler.Handle(
            new RefreshSessionCommand("raw-old-token", "Edge", "127.0.0.1"),
            CancellationToken.None);

        result.IsSuccess.ShouldBeTrue();
        result.Value.AccessToken.ShouldBe("jwt-access-token");
        result.Value.RefreshToken.ShouldBe("raw-new-token");
        result.Value.User.Id.ShouldBe(user.Id);

        existing.IsRevoked.ShouldBeTrue();
        added.ShouldNotBeNull();
        added.TokenFamilyId.ShouldBe(existing.TokenFamilyId);
        existing.ReplacedByTokenId.ShouldBe(added.Id);
        await unitOfWork.Received(1).CommitTransactionAsync(Arg.Any<CancellationToken>());
    }

    [Fact]
    public async Task Handle_AlreadyRevokedRefreshToken_RevokesEntireFamilyCommitsAndReturnsTokenReused()
    {
        IRefreshTokenRepository refreshRepo = Substitute.For<IRefreshTokenRepository>();
        IUserRepository userRepo = Substitute.For<IUserRepository>();
        ITokenService tokenService = Substitute.For<ITokenService>();
        IUnitOfWork unitOfWork = Substitute.For<IUnitOfWork>();
        IClock clock = Substitute.For<IClock>();

        Guid userId = Guid.CreateVersion7();
        RefreshToken reused = RefreshToken.CreateNewFamily(
            userId,
            _oldHash,
            _deviceHash,
            _now.AddHours(-2),
            _now.AddDays(13));
        reused.MarkRotated(Guid.CreateVersion7(), _now.AddHours(-1));

        clock.UtcNow.Returns(_now);
        tokenService.ComputeSha256Hex("stolen-old-token").Returns(_oldHash);
        refreshRepo.GetByTokenHashAsync(_oldHash, Arg.Any<CancellationToken>()).Returns(reused);
        refreshRepo.RevokeFamilyAsync(reused.TokenFamilyId, "ReuseDetected", _now, Arg.Any<CancellationToken>())
            .Returns(2);

        var handler = new RefreshSessionHandler(
            refreshRepo,
            userRepo,
            tokenService,
            unitOfWork,
            clock,
            NullLogger<RefreshSessionHandler>.Instance);

        Result<AuthSessionDto> result = await handler.Handle(
            new RefreshSessionCommand("stolen-old-token", "AttackerUA", "10.0.0.1"),
            CancellationToken.None);

        result.IsFailure.ShouldBeTrue();
        result.Error.Code.ShouldBe(IdentityErrors.TokenReused.Code);
        await refreshRepo.Received(1)
            .RevokeFamilyAsync(reused.TokenFamilyId, "ReuseDetected", _now, Arg.Any<CancellationToken>());
        await unitOfWork.Received(1).CommitTransactionAsync(Arg.Any<CancellationToken>());
    }

    [Fact]
    public async Task Handle_ExpiredRefreshToken_ReturnsTokenExpired()
    {
        IRefreshTokenRepository refreshRepo = Substitute.For<IRefreshTokenRepository>();
        IUserRepository userRepo = Substitute.For<IUserRepository>();
        ITokenService tokenService = Substitute.For<ITokenService>();
        IUnitOfWork unitOfWork = Substitute.For<IUnitOfWork>();
        IClock clock = Substitute.For<IClock>();

        RefreshToken expired = RefreshToken.CreateNewFamily(
            Guid.CreateVersion7(),
            _oldHash,
            _deviceHash,
            _now.AddDays(-20),
            _now.AddDays(-1));

        clock.UtcNow.Returns(_now);
        tokenService.ComputeSha256Hex("expired-token").Returns(_oldHash);
        refreshRepo.GetByTokenHashAsync(_oldHash, Arg.Any<CancellationToken>()).Returns(expired);

        var handler = new RefreshSessionHandler(
            refreshRepo,
            userRepo,
            tokenService,
            unitOfWork,
            clock,
            NullLogger<RefreshSessionHandler>.Instance);

        Result<AuthSessionDto> result = await handler.Handle(
            new RefreshSessionCommand("expired-token", null, null),
            CancellationToken.None);

        result.IsFailure.ShouldBeTrue();
        result.Error.Code.ShouldBe(IdentityErrors.TokenExpired.Code);
        await unitOfWork.Received(1).RollbackTransactionAsync(Arg.Any<CancellationToken>());
    }

    [Fact]
    public async Task Handle_ConcurrentRotationConflict_RevokesEntireFamilyInFreshTransaction()
    {
        IRefreshTokenRepository refreshRepo = Substitute.For<IRefreshTokenRepository>();
        IUserRepository userRepo = Substitute.For<IUserRepository>();
        ITokenService tokenService = Substitute.For<ITokenService>();
        IUnitOfWork unitOfWork = Substitute.For<IUnitOfWork>();
        IClock clock = Substitute.For<IClock>();

        User user = User.CreateFromExternalLogin(
            "reader@docviet.dev",
            "Reader",
            null,
            OAuthProviders.Google,
            "sub-race",
            _now.AddDays(-1));
        RefreshToken existing = RefreshToken.CreateNewFamily(
            user.Id,
            _oldHash,
            _deviceHash,
            _now.AddHours(-1),
            _now.AddDays(13));

        clock.UtcNow.Returns(_now);
        tokenService.ComputeSha256Hex("race-token").Returns(_oldHash);
        tokenService.ComputeDeviceFingerprintHash(Arg.Any<string?>(), Arg.Any<string?>()).Returns(_deviceHash);
        tokenService.GenerateRefreshToken(_now)
            .Returns(new RefreshTokenPair("raw-new", _newHash, _now.AddDays(14)));
        refreshRepo.GetByTokenHashAsync(_oldHash, Arg.Any<CancellationToken>()).Returns(existing);
        userRepo.GetByIdAsync(user.Id, Arg.Any<CancellationToken>()).Returns(user);

        unitOfWork.SaveChangesAsync(Arg.Any<CancellationToken>())
            .Returns(_ => Task.FromException<int>(new ConcurrencyException()));

        var handler = new RefreshSessionHandler(
            refreshRepo,
            userRepo,
            tokenService,
            unitOfWork,
            clock,
            NullLogger<RefreshSessionHandler>.Instance);

        Result<AuthSessionDto> result = await handler.Handle(
            new RefreshSessionCommand("race-token", null, null),
            CancellationToken.None);

        result.IsFailure.ShouldBeTrue();
        result.Error.Code.ShouldBe(IdentityErrors.TokenReused.Code);
        await refreshRepo.Received(1)
            .RevokeFamilyAsync(existing.TokenFamilyId, "ConcurrentReuseDetected", _now, Arg.Any<CancellationToken>());
        await unitOfWork.Received(1).CommitTransactionAsync(Arg.Any<CancellationToken>());
    }
}
