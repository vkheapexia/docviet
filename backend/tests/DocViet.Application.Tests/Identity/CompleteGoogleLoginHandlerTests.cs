using DocViet.Application.Abstractions;
using DocViet.Application.Identity;
using DocViet.Application.Identity.Commands.CompleteGoogleLogin;
using DocViet.Domain.Identity;
using DocViet.SharedKernel;
using Microsoft.Extensions.Logging.Abstractions;
using NSubstitute;
using Shouldly;
using Xunit;

namespace DocViet.Application.Tests.Identity;

public sealed class CompleteGoogleLoginHandlerTests
{
    private static readonly DateTimeOffset _now = new(2026, 12, 26, 12, 0, 0, TimeSpan.Zero);
    private static readonly string _stateHash = new('1', 64);
    private static readonly string _cookieHash = new('2', 64);
    private static readonly string _refreshHash = new('3', 64);
    private static readonly string _deviceHash = new('4', 64);

    [Fact]
    public async Task Handle_NewGoogleUser_ConsumesTransactionCreatesUserAndIssuesRefreshToken()
    {
        IOAuthTransactionRepository txRepo = Substitute.For<IOAuthTransactionRepository>();
        IUserRepository userRepo = Substitute.For<IUserRepository>();
        IRefreshTokenRepository refreshRepo = Substitute.For<IRefreshTokenRepository>();
        IGoogleOAuthService googleOAuth = Substitute.For<IGoogleOAuthService>();
        ITokenService tokenService = Substitute.For<ITokenService>();
        IOAuthSecretProtector protector = Substitute.For<IOAuthSecretProtector>();
        IUnitOfWork unitOfWork = Substitute.For<IUnitOfWork>();
        IClock clock = Substitute.For<IClock>();

        clock.UtcNow.Returns(_now);
        tokenService.ComputeSha256Hex("valid-state").Returns(_stateHash);
        tokenService.ComputeSha256Hex("valid-cookie").Returns(_cookieHash);
        tokenService.ComputeDeviceFingerprintHash("Edge/130", "127.0.0.1").Returns(_deviceHash);
        tokenService.GenerateRefreshToken(_now).Returns(
            new RefreshTokenPair("raw-refresh-token", _refreshHash, _now.AddDays(14)));
        protector.TryUnprotect("protected-verifier").Returns("plain-verifier");

        OAuthTransaction tx = OAuthTransaction.Create(
            OAuthProviders.Google,
            _stateHash,
            _cookieHash,
            "protected-verifier",
            "expected-nonce",
            "/stories",
            _now.AddMinutes(-2),
            _now.AddMinutes(8));

        txRepo.GetByStateHashAsync(_stateHash, Arg.Any<CancellationToken>()).Returns(tx);
        googleOAuth
            .ExchangeCodeAndValidateIdTokenAsync("auth-code", "plain-verifier", "expected-nonce", Arg.Any<CancellationToken>())
            .Returns(Result.Success(new GoogleUserInfo(
                "google-sub-001",
                "reader@docviet.dev",
                true,
                "DocViet Reader",
                new Uri("https://lh3.googleusercontent.com/a/user.png"))));

        User? createdUser = null;
        await userRepo.AddAsync(Arg.Do<User>(u => createdUser = u), Arg.Any<CancellationToken>());

        RefreshToken? createdToken = null;
        await refreshRepo.AddAsync(Arg.Do<RefreshToken>(rt => createdToken = rt), Arg.Any<CancellationToken>());

        var handler = new CompleteGoogleLoginHandler(
            txRepo,
            userRepo,
            refreshRepo,
            googleOAuth,
            tokenService,
            protector,
            unitOfWork,
            clock,
            NullLogger<CompleteGoogleLoginHandler>.Instance);

        Result<CompleteGoogleLoginResult> result = await handler.Handle(
            new CompleteGoogleLoginCommand("auth-code", "valid-state", "valid-cookie", "Edge/130", "127.0.0.1"),
            CancellationToken.None);

        result.IsSuccess.ShouldBeTrue();
        result.Value.RawRefreshToken.ShouldBe("raw-refresh-token");
        result.Value.ReturnTo.ShouldBe("/stories");

        tx.IsConsumed.ShouldBeTrue();
        createdUser.ShouldNotBeNull();
        createdUser.Email.ShouldBe("reader@docviet.dev");
        createdUser.HasRole(AppRoles.Reader).ShouldBeTrue();
        createdToken.ShouldNotBeNull();
        createdToken.UserId.ShouldBe(createdUser.Id);
        createdToken.TokenHash.ShouldBe(_refreshHash);

        await unitOfWork.Received(2).CommitTransactionAsync(Arg.Any<CancellationToken>());
    }

    [Fact]
    public async Task Handle_MismatchedCookieBinding_FailsWithOAuthStateInvalidAndDoesNotCallGoogle()
    {
        IOAuthTransactionRepository txRepo = Substitute.For<IOAuthTransactionRepository>();
        IUserRepository userRepo = Substitute.For<IUserRepository>();
        IRefreshTokenRepository refreshRepo = Substitute.For<IRefreshTokenRepository>();
        IGoogleOAuthService googleOAuth = Substitute.For<IGoogleOAuthService>();
        ITokenService tokenService = Substitute.For<ITokenService>();
        IOAuthSecretProtector protector = Substitute.For<IOAuthSecretProtector>();
        IUnitOfWork unitOfWork = Substitute.For<IUnitOfWork>();
        IClock clock = Substitute.For<IClock>();

        clock.UtcNow.Returns(_now);
        tokenService.ComputeSha256Hex("valid-state").Returns(_stateHash);
        tokenService.ComputeSha256Hex("wrong-cookie").Returns(new string('9', 64));

        OAuthTransaction tx = OAuthTransaction.Create(
            OAuthProviders.Google,
            _stateHash,
            _cookieHash,
            "protected-verifier",
            "expected-nonce",
            null,
            _now.AddMinutes(-1),
            _now.AddMinutes(9));
        txRepo.GetByStateHashAsync(_stateHash, Arg.Any<CancellationToken>()).Returns(tx);

        var handler = new CompleteGoogleLoginHandler(
            txRepo,
            userRepo,
            refreshRepo,
            googleOAuth,
            tokenService,
            protector,
            unitOfWork,
            clock,
            NullLogger<CompleteGoogleLoginHandler>.Instance);

        Result<CompleteGoogleLoginResult> result = await handler.Handle(
            new CompleteGoogleLoginCommand("auth-code", "valid-state", "wrong-cookie", null, null),
            CancellationToken.None);

        result.IsFailure.ShouldBeTrue();
        result.Error.Code.ShouldBe(IdentityErrors.OAuthStateInvalid.Code);
        await googleOAuth.DidNotReceiveWithAnyArgs()
            .ExchangeCodeAndValidateIdTokenAsync(default!, default!, default!, default);
    }

    [Fact]
    public async Task Handle_UnverifiedEmail_FailsWithEmailNotVerifiedAfterConsumingState()
    {
        IOAuthTransactionRepository txRepo = Substitute.For<IOAuthTransactionRepository>();
        IUserRepository userRepo = Substitute.For<IUserRepository>();
        IRefreshTokenRepository refreshRepo = Substitute.For<IRefreshTokenRepository>();
        IGoogleOAuthService googleOAuth = Substitute.For<IGoogleOAuthService>();
        ITokenService tokenService = Substitute.For<ITokenService>();
        IOAuthSecretProtector protector = Substitute.For<IOAuthSecretProtector>();
        IUnitOfWork unitOfWork = Substitute.For<IUnitOfWork>();
        IClock clock = Substitute.For<IClock>();

        clock.UtcNow.Returns(_now);
        tokenService.ComputeSha256Hex("valid-state").Returns(_stateHash);
        tokenService.ComputeSha256Hex("valid-cookie").Returns(_cookieHash);
        protector.TryUnprotect("protected-verifier").Returns("plain-verifier");

        OAuthTransaction tx = OAuthTransaction.Create(
            OAuthProviders.Google,
            _stateHash,
            _cookieHash,
            "protected-verifier",
            "expected-nonce",
            null,
            _now.AddMinutes(-1),
            _now.AddMinutes(9));
        txRepo.GetByStateHashAsync(_stateHash, Arg.Any<CancellationToken>()).Returns(tx);

        googleOAuth
            .ExchangeCodeAndValidateIdTokenAsync("auth-code", "plain-verifier", "expected-nonce", Arg.Any<CancellationToken>())
            .Returns(Result.Success(new GoogleUserInfo("sub", "unverified@example.com", false, "User", null)));

        var handler = new CompleteGoogleLoginHandler(
            txRepo,
            userRepo,
            refreshRepo,
            googleOAuth,
            tokenService,
            protector,
            unitOfWork,
            clock,
            NullLogger<CompleteGoogleLoginHandler>.Instance);

        Result<CompleteGoogleLoginResult> result = await handler.Handle(
            new CompleteGoogleLoginCommand("auth-code", "valid-state", "valid-cookie", null, null),
            CancellationToken.None);

        result.IsFailure.ShouldBeTrue();
        result.Error.Code.ShouldBe(IdentityErrors.EmailNotVerified.Code);
        tx.IsConsumed.ShouldBeTrue();
        await refreshRepo.DidNotReceiveWithAnyArgs().AddAsync(default!, default);
    }

    [Fact]
    public async Task Handle_BannedExistingUser_FailsWithUserBannedAndDoesNotIssueRefreshToken()
    {
        IOAuthTransactionRepository txRepo = Substitute.For<IOAuthTransactionRepository>();
        IUserRepository userRepo = Substitute.For<IUserRepository>();
        IRefreshTokenRepository refreshRepo = Substitute.For<IRefreshTokenRepository>();
        IGoogleOAuthService googleOAuth = Substitute.For<IGoogleOAuthService>();
        ITokenService tokenService = Substitute.For<ITokenService>();
        IOAuthSecretProtector protector = Substitute.For<IOAuthSecretProtector>();
        IUnitOfWork unitOfWork = Substitute.For<IUnitOfWork>();
        IClock clock = Substitute.For<IClock>();

        clock.UtcNow.Returns(_now);
        tokenService.ComputeSha256Hex("valid-state").Returns(_stateHash);
        tokenService.ComputeSha256Hex("valid-cookie").Returns(_cookieHash);
        protector.TryUnprotect("protected-verifier").Returns("plain-verifier");

        OAuthTransaction tx = OAuthTransaction.Create(
            OAuthProviders.Google,
            _stateHash,
            _cookieHash,
            "protected-verifier",
            "expected-nonce",
            null,
            _now.AddMinutes(-1),
            _now.AddMinutes(9));
        txRepo.GetByStateHashAsync(_stateHash, Arg.Any<CancellationToken>()).Returns(tx);

        googleOAuth
            .ExchangeCodeAndValidateIdTokenAsync("auth-code", "plain-verifier", "expected-nonce", Arg.Any<CancellationToken>())
            .Returns(Result.Success(new GoogleUserInfo("sub-banned", "banned@example.com", true, "Banned", null)));

        User bannedUser = User.CreateFromExternalLogin(
            "banned@example.com",
            "Banned",
            null,
            OAuthProviders.Google,
            "sub-banned",
            _now.AddDays(-5));
        bannedUser.Ban(_now.AddDays(-1));

        userRepo.GetByExternalLoginAsync(OAuthProviders.Google, "sub-banned", Arg.Any<CancellationToken>())
            .Returns(bannedUser);

        var handler = new CompleteGoogleLoginHandler(
            txRepo,
            userRepo,
            refreshRepo,
            googleOAuth,
            tokenService,
            protector,
            unitOfWork,
            clock,
            NullLogger<CompleteGoogleLoginHandler>.Instance);

        Result<CompleteGoogleLoginResult> result = await handler.Handle(
            new CompleteGoogleLoginCommand("auth-code", "valid-state", "valid-cookie", null, null),
            CancellationToken.None);

        result.IsFailure.ShouldBeTrue();
        result.Error.Code.ShouldBe(IdentityErrors.UserBanned.Code);
        await refreshRepo.DidNotReceiveWithAnyArgs().AddAsync(default!, default);
    }
}
