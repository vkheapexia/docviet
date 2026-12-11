namespace DocViet.SharedKernel;

public abstract class AuditableEntity<TId> : Entity<TId>
    where TId : notnull
{
    protected AuditableEntity(TId id, DateTimeOffset createdAtUtc)
        : base(id)
    {
        CreatedAtUtc = createdAtUtc;
        UpdatedAtUtc = createdAtUtc;
    }

    protected AuditableEntity()
    {
    }

    public DateTimeOffset CreatedAtUtc { get; protected set; }

    public DateTimeOffset UpdatedAtUtc { get; protected set; }

    protected void MarkUpdated(DateTimeOffset utcNow)
    {
        UpdatedAtUtc = utcNow;
    }
}

