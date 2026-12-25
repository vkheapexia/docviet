using DocViet.Domain.Identity;
using DocViet.SharedKernel;
using Shouldly;
using Xunit;

namespace DocViet.Domain.Tests.Identity;

public sealed class OAuthTransactionTests
{
    private static readonly DateTimeOffset _now = new(2026, 12, 26, 10, 0, 0, TimeSpan.Zero);

    [Fact]
    public void MarkConsumed_ActiveTransaction_ConsumesOnceAndRejectsReplay()
    {
        OAuthTransaction tx = OAuthTransaction.Create(
            OAuthProviders.Google,
            new string('1', 64),
            new string('2', 64),
            "protected-pkce-verifier",
            "nonce-abc",
            "/profile",
            _now,
            _now.AddMinutes(10));

        tx.CanConsume(_now.AddMinutes(1)).ShouldBeTrue();

        tx.MarkConsumed(_now.AddMinutes(2));

        tx.IsConsumed.ShouldBeTrue();
        tx.CanConsume(_now.AddMinutes(3)).ShouldBeFalse();

        DomainException ex = Should.Throw<DomainException>(() => tx.MarkConsumed(_now.AddMinutes(3)));
        ex.Error.Code.ShouldBe(IdentityErrors.OAuthStateInvalid.Code);
    }

    [Fact]
    public void MarkConsumed_ExpiredTransaction_ThrowsOAuthStateInvalid()
    {
        OAuthTransaction tx = OAuthTransaction.Create(
            OAuthProviders.Google,
            new string('1', 64),
            new string('2', 64),
            "protected-pkce-verifier",
            "nonce-abc",
            null,
            _now,
            _now.AddMinutes(10));

        tx.IsExpired(_now.AddMinutes(10)).ShouldBeTrue();
        tx.CanConsume(_now.AddMinutes(10)).ShouldBeFalse();

        DomainException ex = Should.Throw<DomainException>(() => tx.MarkConsumed(_now.AddMinutes(11)));
        ex.Error.Code.ShouldBe(IdentityErrors.OAuthStateInvalid.Code);
    }
}
