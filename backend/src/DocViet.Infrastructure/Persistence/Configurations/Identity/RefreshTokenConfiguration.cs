using DocViet.Domain.Identity;
using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;

namespace DocViet.Infrastructure.Persistence.Configurations.Identity;

internal sealed class RefreshTokenConfiguration : IEntityTypeConfiguration<RefreshToken>
{
    public void Configure(EntityTypeBuilder<RefreshToken> builder)
    {
        builder.ToTable("refresh_tokens", UserConfiguration.Schema);

        builder.HasKey(t => t.Id)
            .HasName("pk_refresh_tokens");

        builder.Property(t => t.Id)
            .HasColumnName("id")
            .ValueGeneratedNever();

        builder.Property(t => t.UserId)
            .HasColumnName("user_id")
            .IsRequired();

        builder.Property(t => t.TokenFamilyId)
            .HasColumnName("token_family_id")
            .IsRequired();

        builder.Property(t => t.TokenHash)
            .HasColumnName("token_hash")
            .HasColumnType("character(64)")
            .HasMaxLength(RefreshToken.HashHexLength)
            .IsRequired();

        builder.Property(t => t.DeviceFingerprintHash)
            .HasColumnName("device_fingerprint_hash")
            .HasColumnType("character(64)")
            .HasMaxLength(RefreshToken.HashHexLength)
            .IsRequired();

        builder.Property(t => t.CreatedAtUtc)
            .HasColumnName("created_at_utc")
            .IsRequired();

        builder.Property(t => t.ExpiresAtUtc)
            .HasColumnName("expires_at_utc")
            .IsRequired();

        builder.Property(t => t.RevokedAtUtc)
            .HasColumnName("revoked_at_utc");

        builder.Property(t => t.ReplacedByTokenId)
            .HasColumnName("replaced_by_token_id");

        builder.Property(t => t.RevocationReason)
            .HasColumnName("revocation_reason")
            .HasMaxLength(RefreshToken.MaxRevocationReasonLength);

        builder.Property<uint>("xmin")
            .IsRowVersion();

        builder.HasIndex(t => t.TokenHash)
            .IsUnique()
            .HasDatabaseName("uq_refresh_tokens_token_hash");

        builder.HasIndex(t => t.TokenFamilyId)
            .HasDatabaseName("ix_refresh_tokens_token_family_id");

        builder.HasIndex(t => new { t.UserId, t.RevokedAtUtc })
            .HasDatabaseName("ix_refresh_tokens_user_id_revoked_at_utc");

        builder.HasOne<User>()
            .WithMany()
            .HasForeignKey(t => t.UserId)
            .HasConstraintName("fk_refresh_tokens_users_user_id")
            .OnDelete(DeleteBehavior.Cascade);
    }
}
