using DocViet.Application.Abstractions;
using DocViet.Application.Identity;
using DocViet.Application.Identity.Commands.StartGoogleLogin;
using DocViet.Domain.Identity;
using DocViet.SharedKernel;
using NSubstitute;
using Shouldly;
using Xunit;

namespace DocViet.Application.Tests.Identity;

public sealed class StartGoogleLoginHandlerTests
{
    private static readonly DateTimeOffset _now = new(2026, 12, 26, 12, 0, 0, TimeSpan.Zero);

    [Fact]
    public async Task Handle_ValidReturnTo_PersistsProtectedOAuthTransactionAndReturnsAuthorizeUri()
    {
        IOAuthTransactionRepository transactionRepo = Substitute.For<IOAuthTransactionRepository>();
        IGoogleOAuthService googleOAuthService = Substitute.For<IGoogleOAuthService>();
        ITokenService tokenService = Substitute.For<ITokenService>();
        IOAuthSecretProtector secretProtector = Substitute.For<IOAuthSecretProtector>();
        IClock clock = Substitute.For<IClock>();

        clock.UtcNow.Returns(_now);
        tokenService.GenerateOpaqueSecret(32).Returns("raw-state", "raw-cookie-binding", "raw-nonce");
        tokenService.GenerateOpaqueSecret(48).Returns("raw-pkce-verifier");
        tokenService.ComputeSha256Hex("raw-state").Returns(new string('1', 64));
        tokenService.ComputeSha256Hex("raw-cookie-binding").Returns(new string('2', 64));
        tokenService.ComputePkceCodeChallenge("raw-pkce-verifier").Returns("pkce-challenge-s256");
        secretProtector.Protect("raw-pkce-verifier").Returns("protected-verifier");

        var expectedUri = new Uri("https://accounts.google.com/o/oauth2/v2/auth?state=raw-state");
        googleOAuthService
            .BuildAuthorizationUri("raw-state", "pkce-challenge-s256", "raw-nonce")
            .Returns(expectedUri);

        OAuthTransaction? captured = null;
        await transactionRepo.AddAsync(
            Arg.Do<OAuthTransaction>(tx => captured = tx),
            Arg.Any<CancellationToken>());

        var handler = new StartGoogleLoginHandler(
            transactionRepo,
            googleOAuthService,
            tokenService,
            secretProtector,
            clock);

        Result<StartGoogleLoginResult> result = await handler.Handle(
            new StartGoogleLoginCommand("/profile"),
            CancellationToken.None);

        result.IsSuccess.ShouldBeTrue();
        result.Value.AuthorizationUri.ShouldBe(expectedUri);
        result.Value.CookieBindingToken.ShouldBe("raw-cookie-binding");
        result.Value.ExpiresAtUtc.ShouldBe(_now.AddMinutes(10));

        captured.ShouldNotBeNull();
        captured.Provider.ShouldBe(OAuthProviders.Google);
        captured.StateHash.ShouldBe(new string('1', 64));
        captured.CookieBindingHash.ShouldBe(new string('2', 64));
        captured.CodeVerifierProtected.ShouldBe("protected-verifier");
        captured.Nonce.ShouldBe("raw-nonce");
        captured.ReturnTo.ShouldBe("/profile");
    }

    [Fact]
    public async Task Handle_ExternalOpenRedirectReturnTo_StripsReturnTo()
    {
        IOAuthTransactionRepository transactionRepo = Substitute.For<IOAuthTransactionRepository>();
        IGoogleOAuthService googleOAuthService = Substitute.For<IGoogleOAuthService>();
        ITokenService tokenService = Substitute.For<ITokenService>();
        IOAuthSecretProtector secretProtector = Substitute.For<IOAuthSecretProtector>();
        IClock clock = Substitute.For<IClock>();

        clock.UtcNow.Returns(_now);
        tokenService.GenerateOpaqueSecret(Arg.Any<int>()).Returns("secret-value");
        tokenService.ComputeSha256Hex(Arg.Any<string>()).Returns(new string('a', 64));
        tokenService.ComputePkceCodeChallenge(Arg.Any<string>()).Returns("challenge");
        secretProtector.Protect(Arg.Any<string>()).Returns("protected");
        googleOAuthService
            .BuildAuthorizationUri(Arg.Any<string>(), Arg.Any<string>(), Arg.Any<string>())
            .Returns(new Uri("https://accounts.google.com/o/oauth2/v2/auth"));

        OAuthTransaction? captured = null;
        await transactionRepo.AddAsync(
            Arg.Do<OAuthTransaction>(tx => captured = tx),
            Arg.Any<CancellationToken>());

        var handler = new StartGoogleLoginHandler(
            transactionRepo,
            googleOAuthService,
            tokenService,
            secretProtector,
            clock);

        Result<StartGoogleLoginResult> result = await handler.Handle(
            new StartGoogleLoginCommand("https://evil.example.com"),
            CancellationToken.None);

        result.IsSuccess.ShouldBeTrue();
        captured.ShouldNotBeNull();
        captured.ReturnTo.ShouldBeNull();
    }
}
