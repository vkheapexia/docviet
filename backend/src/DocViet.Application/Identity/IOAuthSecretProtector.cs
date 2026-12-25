namespace DocViet.Application.Identity;

public interface IOAuthSecretProtector
{
    string Protect(string plaintext);

    string? TryUnprotect(string protectedValue);
}
