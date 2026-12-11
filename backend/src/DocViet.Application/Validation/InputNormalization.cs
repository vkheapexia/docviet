using System.Text;

namespace DocViet.Application.Validation;

public static class InputNormalization
{
    public static string NormalizeText(string? value)
    {
        if (string.IsNullOrWhiteSpace(value))
        {
            return string.Empty;
        }

        return value.Trim().Normalize(NormalizationForm.FormC);
    }
}

