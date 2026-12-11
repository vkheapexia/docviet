namespace DocViet.Application.Abstractions;

public interface IClock
{
    DateTimeOffset UtcNow { get; }
}

