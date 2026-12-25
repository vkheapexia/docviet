using DocViet.SharedKernel;

namespace DocViet.Domain.Events;

public sealed record RefreshTokenReuseDetectedEvent(
    Guid EventId,
    Guid UserId,
    Guid TokenFamilyId,
    Guid ReusedTokenId,
    DateTimeOffset OccurredOnUtc) : IDomainEvent;
