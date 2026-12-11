namespace DocViet.Application.Abstractions;

public interface IPaymentGateway
{
    string ProviderName { get; }
}

