using DocViet.Domain.Identity;
using DocViet.SharedKernel;
using Shouldly;
using Xunit;

namespace DocViet.Domain.Tests.Identity;

public sealed class RefreshTokenTests
{
    private static readonly DateTimeOffset _now = new(2026, 12, 26, 10, 0, 0, TimeSpan.Zero);
    private static readonly string _hashA = new('a', RefreshToken.HashHexLength);
    private static readonly string _hashB = new('b', RefreshToken.HashHexLength);
    private static readonly string _deviceHash = new('f', RefreshToken.HashHexLength);

    [Fact]
    public void CreateNewFamily_ValidParameters_CreatesActiveToken()
    {
        Guid userId = Guid.CreateVersion7();
        RefreshToken token = RefreshToken.CreateNewFamily(
            userId,
            _hashA,
            _deviceHash,
            _now,
            _now.AddDays(14));

        token.Id.ShouldNotBe(Guid.Empty);
        token.TokenFamilyId.ShouldNotBe(Guid.Empty);
        token.UserId.ShouldBe(userId);
        token.IsActive(_now.AddDays(1)).ShouldBeTrue();
        token.IsRevoked.ShouldBeFalse();
        token.IsReused().ShouldBeFalse();
        token.IsExpired(_now.AddDays(14)).ShouldBeTrue();
    }

    [Fact]
    public void CreateRotated_ActiveToken_RevokesOldTokenAndPreservesFamily()
    {
        Guid userId = Guid.CreateVersion7();
        RefreshToken initial = RefreshToken.CreateNewFamily(
            userId,
            _hashA,
            _deviceHash,
            _now,
            _now.AddDays(14));

        DateTimeOffset rotatedAt = _now.AddHours(2);
        RefreshToken rotated = RefreshToken.CreateRotated(
            initial,
            _hashB,
            _deviceHash,
            rotatedAt,
            rotatedAt.AddDays(14));

        rotated.TokenFamilyId.ShouldBe(initial.TokenFamilyId);
        rotated.UserId.ShouldBe(initial.UserId);
        rotated.IsActive(rotatedAt.AddMinutes(1)).ShouldBeTrue();

        initial.IsRevoked.ShouldBeTrue();
        initial.IsReused().ShouldBeTrue();
        initial.ReplacedByTokenId.ShouldBe(rotated.Id);
        initial.RevocationReason.ShouldBe("Rotated");
        initial.RevokedAtUtc.ShouldBe(rotatedAt);
    }

    [Fact]
    public void CreateRotated_AlreadyRevokedToken_ThrowsTokenReusedDomainException()
    {
        RefreshToken initial = RefreshToken.CreateNewFamily(
            Guid.CreateVersion7(),
            _hashA,
            _deviceHash,
            _now,
            _now.AddDays(14));

        initial.Revoke("Logout", _now.AddMinutes(5));

        DomainException ex = Should.Throw<DomainException>(() =>
            RefreshToken.CreateRotated(
                initial,
                _hashB,
                _deviceHash,
                _now.AddMinutes(10),
                _now.AddDays(14)));

        ex.Error.Code.ShouldBe(IdentityErrors.TokenReused.Code);
    }

    [Fact]
    public void CreateNewFamily_InvalidSha256Length_ThrowsArgumentException()
    {
        Should.Throw<ArgumentException>(() =>
            RefreshToken.CreateNewFamily(
                Guid.CreateVersion7(),
                "too-short",
                _deviceHash,
                _now,
                _now.AddDays(14)));
    }
}
