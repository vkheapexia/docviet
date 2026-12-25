using DocViet.Application.Identity;
using Shouldly;
using Xunit;

namespace DocViet.Application.Tests.Identity;

public sealed class InternalReturnPathTests
{
    [Theory]
    [InlineData("/stories", "/stories")]
    [InlineData("/stories/silent-lanterns?chapter=1", "/stories/silent-lanterns?chapter=1")]
    [InlineData("  /profile  ", "/profile")]
    public void Sanitize_ValidInternalPath_ReturnsTrimmedPath(string input, string expected)
    {
        InternalReturnPath.Sanitize(input).ShouldBe(expected);
    }

    [Theory]
    [InlineData(null)]
    [InlineData("")]
    [InlineData("   ")]
    [InlineData("https://evil.example.com/phish")]
    [InlineData("//evil.example.com")]
    [InlineData("/\\evil.example.com")]
    [InlineData("/login")]
    [InlineData("/login?from=/profile")]
    [InlineData("/auth/callback")]
    [InlineData("stories/no-leading-slash")]
    [InlineData("/stories\r\nSet-Cookie: evil=1")]
    public void Sanitize_UnsafeOrLoopingPath_ReturnsNull(string? input)
    {
        InternalReturnPath.Sanitize(input).ShouldBeNull();
    }
}
