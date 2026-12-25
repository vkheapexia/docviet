namespace DocViet.SharedKernel;

public sealed class ConcurrencyException : Exception
{
    public ConcurrencyException()
        : base("A concurrency conflict occurred while saving changes.")
    {
    }

    public ConcurrencyException(string message)
        : base(message)
    {
    }

    public ConcurrencyException(string message, Exception innerException)
        : base(message, innerException)
    {
    }
}
