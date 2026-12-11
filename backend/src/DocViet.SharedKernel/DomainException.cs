namespace DocViet.SharedKernel;

public sealed class DomainException : Exception
{
    public DomainException()
        : this(Error.Conflict("DOMAIN_INVARIANT_VIOLATION"))
    {
    }

    public DomainException(string message)
        : base(message)
    {
        Error = Error.Conflict("DOMAIN_INVARIANT_VIOLATION");
    }

    public DomainException(string message, Exception innerException)
        : base(message, innerException)
    {
        Error = Error.Conflict("DOMAIN_INVARIANT_VIOLATION");
    }

    public DomainException(Error error)
        : base(error?.Code ?? throw new ArgumentNullException(nameof(error)))
    {
        Error = error;
    }

    public DomainException(Error error, Exception innerException)
        : base(error?.Code ?? throw new ArgumentNullException(nameof(error)), innerException)
    {
        Error = error;
    }

    public Error Error { get; }
}

