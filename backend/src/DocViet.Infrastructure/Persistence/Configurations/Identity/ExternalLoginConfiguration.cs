using DocViet.Domain.Identity;
using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;

namespace DocViet.Infrastructure.Persistence.Configurations.Identity;

internal sealed class ExternalLoginConfiguration : IEntityTypeConfiguration<ExternalLogin>
{
    public void Configure(EntityTypeBuilder<ExternalLogin> builder)
    {
        builder.ToTable("external_logins", UserConfiguration.Schema);

        builder.HasKey(e => e.Id)
            .HasName("pk_external_logins");

        builder.Property(e => e.Id)
            .HasColumnName("id")
            .ValueGeneratedNever();

        builder.Property(e => e.UserId)
            .HasColumnName("user_id")
            .IsRequired();

        builder.Property(e => e.Provider)
            .HasColumnName("provider")
            .HasMaxLength(32)
            .IsRequired();

        builder.Property(e => e.ProviderKey)
            .HasColumnName("provider_key")
            .HasMaxLength(256)
            .IsRequired();

        builder.Property(e => e.ProviderEmail)
            .HasColumnName("provider_email")
            .HasMaxLength(User.MaxEmailLength);

        builder.Property(e => e.CreatedAtUtc)
            .HasColumnName("created_at_utc")
            .IsRequired();

        builder.HasIndex(e => new { e.Provider, e.ProviderKey })
            .IsUnique()
            .HasDatabaseName("uq_external_logins_provider_provider_key");

        builder.HasIndex(e => e.UserId)
            .HasDatabaseName("ix_external_logins_user_id");
    }
}
