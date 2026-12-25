using DocViet.Domain.Identity;
using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;

namespace DocViet.Infrastructure.Persistence.Configurations.Identity;

internal sealed class OAuthTransactionConfiguration : IEntityTypeConfiguration<OAuthTransaction>
{
    public void Configure(EntityTypeBuilder<OAuthTransaction> builder)
    {
        builder.ToTable("oauth_transactions", UserConfiguration.Schema);

        builder.HasKey(t => t.Id)
            .HasName("pk_oauth_transactions");

        builder.Property(t => t.Id)
            .HasColumnName("id")
            .ValueGeneratedNever();

        builder.Property(t => t.Provider)
            .HasColumnName("provider")
            .HasMaxLength(32)
            .IsRequired();

        builder.Property(t => t.StateHash)
            .HasColumnName("state_hash")
            .HasColumnType("character(64)")
            .HasMaxLength(RefreshToken.HashHexLength)
            .IsRequired();

        builder.Property(t => t.CookieBindingHash)
            .HasColumnName("cookie_binding_hash")
            .HasColumnType("character(64)")
            .HasMaxLength(RefreshToken.HashHexLength)
            .IsRequired();

        builder.Property(t => t.CodeVerifierProtected)
            .HasColumnName("code_verifier_protected")
            .IsRequired();

        builder.Property(t => t.Nonce)
            .HasColumnName("nonce")
            .HasMaxLength(128)
            .IsRequired();

        builder.Property(t => t.ReturnTo)
            .HasColumnName("return_to")
            .HasMaxLength(OAuthTransaction.MaxReturnToLength);

        builder.Property(t => t.CreatedAtUtc)
            .HasColumnName("created_at_utc")
            .IsRequired();

        builder.Property(t => t.ExpiresAtUtc)
            .HasColumnName("expires_at_utc")
            .IsRequired();

        builder.Property(t => t.ConsumedAtUtc)
            .HasColumnName("consumed_at_utc");

        builder.Property<uint>("xmin")
            .IsRowVersion();

        builder.HasIndex(t => t.StateHash)
            .IsUnique()
            .HasDatabaseName("uq_oauth_transactions_state_hash");

        builder.HasIndex(t => t.ExpiresAtUtc)
            .HasDatabaseName("ix_oauth_transactions_expires_at_utc");
    }
}
