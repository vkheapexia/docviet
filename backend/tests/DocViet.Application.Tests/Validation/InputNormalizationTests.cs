using System.Text;
using DocViet.Application.Validation;
using Shouldly;
using Xunit;

namespace DocViet.Application.Tests.Validation;

public sealed class InputNormalizationTests
{
    [Fact]
    public void NormalizeText_DecomposedVietnameseUnicodeWithWhitespace_TrimsAndNormalizesToNfc()
    {
        string decomposed = "  Đọc Việt  ".Normalize(NormalizationForm.FormD);

        string normalized = InputNormalization.NormalizeText(decomposed);

        normalized.ShouldBe("Đọc Việt");
        normalized.IsNormalized(NormalizationForm.FormC).ShouldBeTrue();
    }

    [Fact]
    public void NormalizeText_NullOrWhitespace_ReturnsEmptyString()
    {
        InputNormalization.NormalizeText(null).ShouldBe(string.Empty);
        InputNormalization.NormalizeText("   \t\r\n ").ShouldBe(string.Empty);
    }
}

