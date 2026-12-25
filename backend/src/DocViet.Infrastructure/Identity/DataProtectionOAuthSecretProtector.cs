using System.Security.Cryptography;
using DocViet.Application.Identity;
using Microsoft.AspNetCore.DataProtection;

namespace DocViet.Infrastructure.Identity;

internal sealed class DataProtectionOAuthSecretProtector : IOAuthSecretProtector
{
    private const string Purpose = "DocViet.Identity.OAuthPkceVerifier.v1";
    private readonly IDataProtector _protector;

    public DataProtectionOAuthSecretProtector(IDataProtectionProvider dataProtectionProvider)
    {
        ArgumentNullException.ThrowIfNull(dataProtectionProvider);
        _protector = dataProtectionProvider.CreateProtector(Purpose);
    }

    public string Protect(string plaintext)
    {
        ArgumentException.ThrowIfNullOrWhiteSpace(plaintext);
        return _protector.Protect(plaintext);
    }

    public string? TryUnprotect(string protectedValue)
    {
        if (string.IsNullOrWhiteSpace(protectedValue))
        {
            return null;
        }

        try
        {
            return _protector.Unprotect(protectedValue);
        }
        catch (CryptographicException)
        {
            return null;
        }
    }
}
