---
name: docviet-backend-slice
description: >-
  Use this skill when implementing or modifying a backend feature, API endpoint,
  use case, domain aggregate, or database entity in DocViet (.NET 10 Modular
  Monolith, Clean Architecture, REPR Minimal API). Kích hoạt khi cần thêm tính
  năng hoặc endpoint mới cho backend DocViet.
---

# DocViet Backend Vertical Slice

Quy trình chuẩn để thêm hoặc sửa một nghiệp vụ ở `backend/` theo đúng Modular Monolith, Clean Architecture, CQRS-lite và REPR Minimal API.

## 1. Xác định Module & Hợp đồng API

1. Chọn đúng bounded context: `Identity`, `Catalog`, `Reading`, `Engagement`, `Creators`, `Media`, `Moderation`, `Admin`.
2. Xác định nhóm endpoint trong `DocViet.Api/Endpoints/`:
   - `Public/`: `AllowAnonymous` tường minh (Home, Auth, Stories, Chapter pages cho Guest, Share Open Graph).
   - `Reader/`: Yêu cầu `ReaderOrAbove`.
   - `Studio/`: Yêu cầu `CreatorOnly` (kèm `ConfiguredCreatorId` ở Phase 1).
   - `Admin/`: Yêu cầu `AdminOnly`.
3. Kiểm tra quy ước route & DTO: `/api/v1/<kebab-case-plural>`, ID dùng UUIDv7 (`Guid.CreateVersion7()`), JSON `camelCase`, phân trang offset (`pageSize <= 50`) hoặc cursor, lỗi trả mã `UPPER_SNAKE_CASE` + `params` (không trả UI text).

## 2. Triển khai qua 4 tầng (từ trong ra ngoài)

1. **`DocViet.Domain/<Module>/`:**
   - Tạo/cập nhật Entity, AggregateRoot, ValueObject, Domain Event (thì quá khứ).
   - Bảo vệ invariant trong constructor/factory/method (không setter `public`); vi phạm invariant ném `DomainException` hoặc trả `Result<T>`.
   - Khai báo interface Repository ghi (`I<Aggregate>Repository`) tại đây; **không** tham chiếu EF Core hay thư viện ngoài.
2. **`DocViet.Application/<Module>/<Feature>/`:**
   - Tạo thư mục `Commands/<Verb><Noun>/` hoặc `Queries/Get<Noun>/`.
   - Với **Command**: tạo `<Verb><Noun>Command`, `<Verb><Noun>Validator` (FluentValidation — trim/NFC input, allow-list sort/embed, limit size), `<Verb><Noun>Handler` (trả `Result<T>`, thực thi qua `IUnitOfWork` / `TransactionBehavior`).
   - Với **Query**: tạo `Get<Noun>Query`, `Get<Noun>Handler`, `<Noun>Dto` tường minh (đọc projection trực tiếp, không load Aggregate).
   - Nếu thao tác trên tài nguyên thuộc sở hữu hoặc có điều kiện đọc (`CanReadChapter`, `OwnsResource`), gọi `IAuthorizationService.AuthorizeAsync(...)` trong handler sau khi tải tài nguyên. Tài nguyên `Draft`/`Scheduled` hoặc của người khác phải trả `404`.
3. **`DocViet.Infrastructure/`:**
   - `Persistence/Configurations/`: Cấu hình `IEntityTypeConfiguration<T>` vào đúng **schema của module**, đặt tên bảng/cột `snake_case`, prefix `pk_`, `fk_`, `ix_`, `uq_`, bật `xmin` concurrency token.
   - `Persistence/Repositories/` hoặc `ReadServices/`: Implement repository/projection (chỉ EF Core LINQ / `FromSql` interpolated / Dapper có tham số; luôn filter `creator_id` ở Studio và global filter cho Published/SoftDelete).
   - Nếu có tranh chấp dữ liệu (rating upsert, publish chương, reorder page), dùng ràng buộc `UNIQUE` + câu lệnh SQL atomic hoặc `xmin` + `If-Match`.
4. **`DocViet.Api/`:**
   - `Contracts/`: Tạo Request/Response HTTP DTO riêng (chống mass assignment, không expose Entity).
   - `Endpoints/<Group>/`: **1 file = 1 endpoint** theo mẫu REPR (`Route` + `RequireAuthorization(...)` + `RateLimiting` policy nếu cần + map request sang Command/Query + map `Result<T>` sang HTTP / RFC 9457 Problem Details).
   - Thêm `Idempotency-Key` cho POST nhạy cảm, `ETag`/`If-Match` cho cập nhật có tranh chấp.

## 3. Viết Test (Bắt buộc)

1. **Unit Tests (`DocViet.Domain.Tests`, `DocViet.Application.Tests`):**
   - Đặt tên `Method_Scenario_ExpectedResult`. Inject `IClock` giả lập để deterministic; dùng `Bogus` tạo dữ liệu, `Shouldly` + `NSubstitute` cho assertion/mock.
   - Mục tiêu coverage: Domain ≥ 90%, Application ≥ 80%.
2. **Integration Tests (`DocViet.Api.IntegrationTests`):**
   - Dùng `WebApplicationFactory` + `Testcontainers` (PostgreSQL thật) + `Respawn` (không mock DB).
   - Mỗi endpoint có **≥ 1 happy path** và **≥ 1 negative case** (validation, 401/403/404/409/412).
   - Cập nhật **Authorization Matrix test** (endpoint × role × owner/non-owner) và **DTO snapshot test** (đảm bảo không lộ PII/field nội bộ).
3. **Architecture Tests (`DocViet.ArchitectureTests`):**
   - Chạy `NetArchTest` đảm bảo không vi phạm Dependency Rule và `Application` không dùng `DbContext`.

## 4. Kiểm tra hoàn tất

Chạy các lệnh sau từ thư mục `backend/` và xác nhận tất cả đều pass (0 warning, 0 test fail):
- `dotnet build --no-restore -warnaserror` (hoặc cấu hình trong `Directory.Build.props`)
- `dotnet format --verify-no-changes`
- `dotnet test`

