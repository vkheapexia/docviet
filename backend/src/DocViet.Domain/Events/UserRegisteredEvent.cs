using DocViet.SharedKernel;

namespace DocViet.Domain.Events;

public sealed record UserRegisteredEvent(
    Guid EventId,
    Guid UserId,
    string Provider,
    DateTimeOffset OccurredOnUtc) : IDomainEvent;
