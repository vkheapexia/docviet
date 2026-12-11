using DocViet.SharedKernel;
using Shouldly;
using Xunit;

namespace DocViet.Domain.Tests.SharedKernel;

public sealed class BuildingBlocksTests
{
    [Fact]
    public void Entity_SameIdAndType_AreEqual()
    {
        Guid id = Guid.CreateVersion7();
        var first = new SampleEntity(id);
        var second = new SampleEntity(id);

        first.Equals(second).ShouldBeTrue();
        (first == second).ShouldBeTrue();
        first.GetHashCode().ShouldBe(second.GetHashCode());
    }

    [Fact]
    public void Entity_DefaultIds_AreNotEqual()
    {
        var first = new SampleEntity(Guid.Empty);
        var second = new SampleEntity(Guid.Empty);

        first.Equals(second).ShouldBeFalse();
        (first != second).ShouldBeTrue();
    }

    [Fact]
    public void AggregateRoot_RaiseAndClearDomainEvents_ManagesEventsCorrectly()
    {
        DateTimeOffset now = DateTimeOffset.UtcNow;
        var aggregate = new SampleAggregate(Guid.CreateVersion7(), now);

        aggregate.DoAction(now);

        aggregate.DomainEvents.Count.ShouldBe(1);
        aggregate.CreatedAtUtc.ShouldBe(now);

        aggregate.ClearDomainEvents();

        aggregate.DomainEvents.ShouldBeEmpty();
    }

    [Fact]
    public void ValueObject_SameComponents_AreEqual()
    {
        var first = new SampleSlug("doc-viet");
        var second = new SampleSlug("doc-viet");
        var different = new SampleSlug("other-slug");

        (first == second).ShouldBeTrue();
        first.GetHashCode().ShouldBe(second.GetHashCode());
        (first != different).ShouldBeTrue();
    }

    [Fact]
    public void DomainException_WithError_PreservesErrorAndCode()
    {
        Error error = Error.Conflict("CHAPTER_ALREADY_PUBLISHED");
        var exception = new DomainException(error);

        exception.Error.ShouldBe(error);
        exception.Message.ShouldBe("CHAPTER_ALREADY_PUBLISHED");
    }

    private sealed class SampleEntity : Entity<Guid>
    {
        public SampleEntity(Guid id)
            : base(id)
        {
        }
    }

    private sealed record SampleDomainEvent(Guid EventId, DateTimeOffset OccurredOnUtc) : IDomainEvent;

    private sealed class SampleAggregate : AggregateRoot<Guid>
    {
        public SampleAggregate(Guid id, DateTimeOffset createdAtUtc)
            : base(id, createdAtUtc)
        {
        }

        public void DoAction(DateTimeOffset utcNow)
        {
            MarkUpdated(utcNow);
            RaiseDomainEvent(new SampleDomainEvent(Guid.CreateVersion7(), utcNow));
        }
    }

    private sealed class SampleSlug : ValueObject
    {
        private readonly string _value;

        public SampleSlug(string value)
        {
            _value = value;
        }

        protected override IEnumerable<object?> GetEqualityComponents()
        {
            yield return _value;
        }
    }
}

