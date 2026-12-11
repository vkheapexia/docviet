# Architecture Decision Records (ADRs)

Mỗi quyết định kiến trúc quan trọng của **DocViet** được ghi nhận theo mẫu [0000-template.md](./0000-template.md) với quy ước tên file `NNNN-kebab-case-title.md`.

## Danh sách ADR theo kế hoạch

| Số | File | Chủ đề | Trạng thái | Task |
| :---: | :--- | :--- | :---: | :---: |
| 0001 | `0001-modular-monolith-clean-architecture.md` | Modular Monolith & Clean Architecture (.NET 10) | Planned | `DV-014` |
| 0002 | `0002-postgresql-primary-database.md` | PostgreSQL làm nguồn sự thật duy nhất (tách schema theo module) | Planned | `DV-014` |
| 0003 | `0003-minimal-api-repr-pattern.md` | Minimal API theo mẫu REPR (`1 file = 1 endpoint`) | Planned | `DV-014` |
| 0004 | `0004-cqrs-dispatcher-choice.md` | CQRS-lite & lựa chọn thư viện MIT/Apache (tránh license thương mại) | Planned | `DV-014` |
| 0005 | `0005-jwt-refresh-rotation-token-strategy.md` | Chiến lược JWT Access + Refresh Token Rotation & Cookie HttpOnly | Planned | `DV-014` |
| 0006 | `0006-private-media-bucket-signed-urls.md` | Bucket media riêng tư (MinIO/R2) & Signed URL ngắn hạn | Planned | Phase 1 |
| 0007 | `0007-flutter-riverpod-state-management.md` | Flutter Web/PWA & Riverpod (`riverpod_generator`) | Planned | `DV-014` |
| 0008 | `0008-rate-limiting-inmemory-to-redis.md` | Rate limiting từ in-memory lên Redis khi scale | Planned | Phase 1 |
| 0009 | `0009-free-tier-hosting-strategy.md` | Chiến lược hosting free tier (Cloud Run, Neon, R2, Cloudflare Pages) | Planned | Phase 0-1 |
| 0010 | `0010-guest-reading-policy-and-age-gate.md` | Chính sách đọc thử Guest Chapter 1 & Age Gate 18+ | Planned | Phase 1 |

