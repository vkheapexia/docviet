# 0002. PostgreSQL làm nguồn sự thật duy nhất (tách schema theo module)

- **Status:** Accepted
- **Date:** 2026-12-15
- **Related Tasks / ADRs:** `DV-004`, `DV-005`, `DV-006`, `DV-007`, `DV-014`, [ADR-0001](./0001-modular-monolith-clean-architecture.md)

## Context

DocViet xử lý dữ liệu có tính quan hệ và yêu cầu toàn vẹn cao: phân quyền tài khoản/phiên đăng nhập, cấu trúc `Folder → Story → Chapter → Page → SpeechBubble`, state machine xuất bản chương, upsert rating không trùng lặp, kiểm soát tranh chấp đồng thời (concurrency), nhật ký `AuditLog` append-only, và tìm kiếm truyện tiếng Việt không dấu. Về sau ở Phase 2–3 còn bổ sung thanh toán VIP (`payment_events`, `subscriptions`) và tồn kho `Store`.

Đồng thời, hệ thống phải:
- Chạy mượt ở Phase 0–1 trên gói free tier (**Neon Free**: 1 GB/project, 100 CU-giờ/tháng) và Docker Compose local không vướng chi phí license.
- Hỗ trợ cô lập dữ liệu giữa các Bounded Context của Modular Monolith ([ADR-0001](./0001-modular-monolith-clean-architecture.md)) và nguyên tắc đặc quyền tối thiểu (least privilege).

## Decision

Chọn **PostgreSQL 17+** làm **nguồn sự thật duy nhất (Single Source of Truth)** cho toàn bộ dữ liệu nghiệp vụ và transactional state:

1. **Cô lập theo Schema & Tách quyền DB Role (Least Privilege):**
   - Mỗi Bounded Context sở hữu một schema riêng: `identity`, `catalog`, `reading`, `engagement`, `creators`, `media`, `moderation`, `admin` (mở rộng thêm `billing`, `store`, `live` ở Phase 2–3).
   - Cấm truy vấn chéo schema trong code ứng dụng.
   - Tách 2 database role riêng biệt:
     - `docviet_migrator` (`ConnectionStrings__Migrations`): sở hữu schema và có quyền DDL, chỉ chạy trong job/bước migration (Production không tự chạy migration lúc app khởi động).
     - `docviet_app` (`ConnectionStrings__Default`): chỉ có quyền DML (`SELECT`, `INSERT`, `UPDATE`, `DELETE` và dùng `SEQUENCE`) trên các schema được cấp, không có DDL/COPY/superuser.
2. **Chiến lược truy cập dữ liệu (EF Core 10 + Npgsql / Dapper):**
   - Dùng **EF Core 10 + `Npgsql.EntityFrameworkCore.PostgreSQL`** cho luồng ghi (Command), quản lý migration code-first (sinh SQL idempotent cho Staging/Production theo mẫu expand → migrate → contract) và optimistic concurrency qua system column `xmin`.
   - Dùng EF projection `AsNoTracking()` hoặc **Dapper** cho các truy vấn đọc nặng (Homepage Top 20, All-Stories, Dashboard) để tối ưu hiệu năng.
   - 100% truy vấn tham số hóa; **cấm** `FromSqlRaw` / `ExecuteSqlRaw` ghép chuỗi.
3. **Tính năng nền tảng tận dụng trực tiếp từ PostgreSQL:**
   - Ràng buộc toàn vẹn và chống race condition ở mức DB: `PK`, `FK`, `UNIQUE`, `CHECK`, partial unique index, `INSERT ... ON CONFLICT DO UPDATE`, `UPDATE ... WHERE` có điều kiện, `FOR UPDATE SKIP LOCKED` (cho job), và `SERIALIZABLE` kèm retry `SQLSTATE 40001` cho luồng tiền/tồn kho.
   - Tìm kiếm tiếng Việt không dấu ngay từ Phase 1 bằng extension `unaccent` + `pg_trgm` (trì hoãn search engine riêng như Meilisearch/OpenSearch sang Phase 3 khi có nhu cầu tải).
   - Lưu nội dung trang truyện có cấu trúc bằng `jsonb` thay vì HTML thô.
   - Quy ước đặt tên: `snake_case`, bảng số nhiều, có `created_at`, `updated_at`, concurrency token `xmin`, tiền tố constraint/index `pk_`, `fk_`, `ix_`, `uq_`, khóa công khai `UUIDv7` (`Guid.CreateVersion7()`).
4. **Dịch vụ phụ trợ đúng vai trò:** Redis chỉ làm cache/rate-limit L2 khi chạy từ 2 instance; S3-compatible (MinIO/R2) chỉ lưu file media nhị phân; mọi trạng thái nghiệp vụ phải được xác nhận ACID trong PostgreSQL.

## Alternatives Considered

| Phương án | Ưu điểm | Nhược điểm / Lý do không chọn |
| :--- | :--- | :--- |
| SQL Server / Azure SQL | Tích hợp chặt hệ sinh thái .NET / EF Core | Chi phí license và hosting thương mại cao; không có free tier linh hoạt như Neon; container nặng hơn trên máy dev; thiếu hỗ trợ nhẹ gọn như `unaccent` + `pg_trgm` + `xmin` native |
| MySQL / MariaDB | Phổ biến, dễ tìm hosting | Kém hơn PostgreSQL về partial index, DDL transactional, `jsonb` indexing, `xmin` optimistic concurrency và full-text search tiếng Việt không dấu |
| MongoDB / NoSQL làm DB chính | Schema linh hoạt cho nội dung trang truyện JSON | Không phù hợp cho dữ liệu quan hệ chặt, báo cáo tổng hợp, thanh toán VIP/tồn kho đòi hỏi ACID nhiều bảng; PostgreSQL `jsonb` đã giải quyết tốt phần cấu trúc linh hoạt của `Page` |
| Một database vật lý riêng cho mỗi module ngay Phase 1 | Cô lập hạ tầng tuyệt đối | Phá vỡ giới hạn free tier của Neon; tăng độ phức tạp backup/restore, connection pool và giao dịch ban đầu không cần thiết |

## Consequences

### Positive
- Đảm bảo ACID mạnh mẽ, loại bỏ nhiều lớp race condition bằng constraint và câu lệnh nguyên tử ngay ở tầng DB.
- Tích hợp sẵn tìm kiếm tiếng Việt không dấu (`unaccent`, `pg_trgm`) và lưu trữ JSON có cấu trúc (`jsonb`), giúp Phase 1–2 không phải vận hành thêm search engine hay document store.
- Chạy đồng nhất từ local Docker (`postgres:17-alpine`), CI (`Testcontainers.PostgreSql`) đến Neon Free / managed Postgres ở Production mà không bị khóa chặt vào nhà cung cấp (vendor lock-in).
- Tách role `docviet_migrator` / `docviet_app` giảm thiểu thiệt hại nếu ứng dụng phát sinh lỗ hổng ở tầng truy vấn.

### Trade-offs & Risks
- Giới hạn **Neon Free** (1 GB dung lượng, 100 CU-giờ/tháng, compute auto-suspend sau 5 phút) có thể gây cold start cho request đầu tiên và yêu cầu giám sát quota hằng tuần + job dọn `view_events` thô sau 30 ngày.
- Dùng chung một `AppDbContext` đòi hỏi kỷ luật code để giữ nguyên tắc không join chéo schema.
- Cần cẩn trọng với quy trình migration expand → migrate → contract để luôn hỗ trợ rollback ứng dụng an toàn.

### Verification / Enforcement
- **Khởi tạo local chuẩn hóa:** [init-postgres.sh](../../infra/scripts/init-postgres.sh) và [compose.yml](../../infra/docker/compose.yml) tạo sẵn PostgreSQL 17, 2 extension `unaccent` + `pg_trgm`, 2 role `docviet_migrator` + `docviet_app`, và 8 schema module tách biệt.
- **Health check & Persistence:** [AppDbContext.cs](../../backend/src/DocViet.Infrastructure/Persistence/AppDbContext.cs), [UnitOfWork.cs](../../backend/src/DocViet.Infrastructure/Persistence/UnitOfWork.cs) và [PostgresHealthCheck.cs](../../backend/src/DocViet.Infrastructure/Health/PostgresHealthCheck.cs) (`/health/ready`).
- **Integration tests trên PostgreSQL thật trong CI:** [PostgresTestcontainersTests.cs](../../backend/tests/DocViet.Api.IntegrationTests/PostgresTestcontainersTests.cs) dùng `Testcontainers.PostgreSql` + `Respawn` chạy trên mọi PR ([ci-backend.yml](../../.github/workflows/ci-backend.yml)); không mock DB trong integration test.
- **Bảo mật truy vấn:** CodeQL (`cs/sql-injection`) chạy trong `security.yml` và quy tắc cấm `FromSqlRaw` trong [AGENTS.md](../../AGENTS.md).

