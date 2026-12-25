using DocViet.Domain.Events;
using DocViet.Domain.Identity;
using DocViet.SharedKernel;
using Shouldly;
using Xunit;

namespace DocViet.Domain.Tests.Identity;

public sealed class UserTests
{
    private static readonly DateTimeOffset _now = new(2026, 12, 26, 10, 0, 0, TimeSpan.Zero);

    [Fact]
    public void CreateFromExternalLogin_ValidInputs_CreatesActiveReaderWithExternalLoginAndEvent()
    {
        var avatar = new Uri("https://lh3.googleusercontent.com/a/avatar.png");

        User user = User.CreateFromExternalLogin(
            "  Reader@Example.com  ",
            "  DocViet Reader  ",
            avatar,
            "Google",
            "google-sub-123",
            _now);

        user.Id.ShouldNotBe(Guid.Empty);
        user.Email.ShouldBe("Reader@Example.com");
        user.NormalizedEmail.ShouldBe("READER@EXAMPLE.COM");
        user.DisplayName.ShouldBe("DocViet Reader");
        user.AvatarUrl.ShouldBe(avatar);
        user.Status.ShouldBe(UserStatus.Active);
        user.SecurityStamp.ShouldNotBe(Guid.Empty);
        user.HasRole(AppRoles.Reader).ShouldBeTrue();
        user.HasPrivilegedRole().ShouldBeFalse();
        user.ExternalLogins.Count.ShouldBe(1);
        user.ExternalLogins.Single().Provider.ShouldBe(OAuthProviders.Google);
        user.ExternalLogins.Single().ProviderKey.ShouldBe("google-sub-123");

        user.DomainEvents.Count.ShouldBe(1);
        var registered = user.DomainEvents.Single().ShouldBeOfType<UserRegisteredEvent>();
        registered.UserId.ShouldBe(user.Id);
        registered.Provider.ShouldBe(OAuthProviders.Google);
    }

    [Fact]
    public void CreateFromExternalLogin_NonHttpsAvatar_DiscardsAvatarUrl()
    {
        User user = User.CreateFromExternalLogin(
            "reader@example.com",
            string.Empty,
            new Uri("http://insecure.example.com/avatar.png"),
            OAuthProviders.Google,
            "google-sub-456",
            _now);

        user.AvatarUrl.ShouldBeNull();
        user.DisplayName.ShouldBe("reader");
    }

    [Fact]
    public void CreateFromExternalLogin_InvalidEmail_ThrowsDomainException()
    {
        DomainException ex = Should.Throw<DomainException>(() =>
            User.CreateFromExternalLogin(
                "not-an-email",
                "Reader",
                null,
                OAuthProviders.Google,
                "google-sub-123",
                _now));

        ex.Error.Code.ShouldBe("USER_EMAIL_INVALID");
    }

    [Fact]
    public void BanAndUnban_UpdatesStatusAndRotatesSecurityStamp()
    {
        User user = User.CreateFromExternalLogin(
            "reader@example.com",
            "Reader",
            null,
            OAuthProviders.Google,
            "google-sub-123",
            _now);
        Guid initialStamp = user.SecurityStamp;

        user.EnsureCanAuthenticate().IsSuccess.ShouldBeTrue();

        user.Ban(_now.AddMinutes(5));
        user.Status.ShouldBe(UserStatus.Banned);
        user.SecurityStamp.ShouldNotBe(initialStamp);
        Result authAfterBan = user.EnsureCanAuthenticate();
        authAfterBan.IsFailure.ShouldBeTrue();
        authAfterBan.Error.Code.ShouldBe(IdentityErrors.UserBanned.Code);

        Guid bannedStamp = user.SecurityStamp;
        user.Unban(_now.AddMinutes(10));
        user.Status.ShouldBe(UserStatus.Active);
        user.SecurityStamp.ShouldNotBe(bannedStamp);
        user.EnsureCanAuthenticate().IsSuccess.ShouldBeTrue();
    }

    [Fact]
    public void AddRole_CreatorOrAdmin_MarksUserAsPrivilegedAndIsIdempotent()
    {
        User user = User.CreateFromExternalLogin(
            "creator@example.com",
            "Creator",
            null,
            OAuthProviders.Google,
            "google-sub-789",
            _now);

        user.AddRole(AppRoles.Creator, _now.AddMinutes(1));
        user.AddRole("creator", _now.AddMinutes(2));

        user.HasRole(AppRoles.Creator).ShouldBeTrue();
        user.HasPrivilegedRole().ShouldBeTrue();
        user.Roles.Count.ShouldBe(2);
    }

    [Fact]
    public void LinkExternalLogin_DuplicateProviderKey_IsIdempotent()
    {
        User user = User.CreateFromExternalLogin(
            "reader@example.com",
            "Reader",
            null,
            OAuthProviders.Google,
            "google-sub-123",
            _now);

        user.LinkExternalLogin(OAuthProviders.Google, "google-sub-123", "reader@example.com", _now.AddMinutes(1));
        user.LinkExternalLogin(OAuthProviders.Facebook, "fb-sub-999", "reader@example.com", _now.AddMinutes(2));

        user.ExternalLogins.Count.ShouldBe(2);
    }

    [Fact]
    public void SyncExternalProfile_MissingAvatar_PopulatesHttpsAvatarWithoutOverwritingDisplayName()
    {
        User user = User.CreateFromExternalLogin(
            "reader@example.com",
            "Custom Name",
            null,
            OAuthProviders.Google,
            "google-sub-123",
            _now);

        var newAvatar = new Uri("https://lh3.googleusercontent.com/a/new.png");
        user.SyncExternalProfile("Google Name", newAvatar, _now.AddMinutes(3));

        user.DisplayName.ShouldBe("Custom Name");
        user.AvatarUrl.ShouldBe(newAvatar);
    }
}
