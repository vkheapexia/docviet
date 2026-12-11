namespace DocViet.Application.Abstractions;

public sealed record EmailMessage(string ToAddress, string Subject, string PlainTextBody, string? HtmlBody = null);

public interface IEmailSender
{
    Task SendAsync(EmailMessage message, CancellationToken cancellationToken = default);
}

