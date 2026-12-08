# DocViet — Project Rules & Architecture Guidelines

Quy tắc bắt buộc cho toàn bộ codebase **DocViet** (Modular Monolith .NET 10 + Flutter Web/Mobile). Tham chiếu chi tiết tại `../DocViet — Technical & Delivery Plan.docx` và `../DocViet_Backlog.xlsx`.

---

## 1. Kiến trúc & Quy tắc phụ thuộc (Dependency Rules)

### Backend (.NET 10 — Modular Monolith + Clean Architecture)
- **Tách tầng:**
  - `DocViet.SharedKernel`: `Result<T>`, `Error`, `Entity`, `AggregateRoot`, `ValueObject`, `IDomainEvent`. Không phụ thuộc tầng nào.
  - `DocViet.Domain`: Entity, Value Object, Aggregate, Domain Event, Domain Service, Interface Repository. **Tuyệt đối không** tham chiếu EF Core, ASP.NET Core hay thư viện ngoài.
  - `DocViet.Application`: Use case (`Command`/`Query`/`Handler`), DTO, `FluentValidation`, interface hạ tầng (`IClock`, `ICurrentUser`, `IUnitOfWork`, `IStorageService`, `IEmailSender`, `IPaymentGateway`), Authorization Handler (`OwnsResource`, `CanReadChapter`), Pipeline Behaviors (`ValidationBehavior`, `TransactionBehavior`, `LoggingBehavior`). Chỉ phụ thuộc `Domain` và `SharedKernel`.
  - `DocViet.Infrastructure`: `AppDbContext`, EF Configuration, Repository impl, ReadService (Projection/Dapper), Identity/OAuth/JWT, S3 Storage, Jobs, Caching, Email, Payment. Phụ thuộc `Application` và `Domain`.
  - `DocViet.Api`: Minimal API theo mẫu **REPR** (`1 file = 1 endpoint`), HTTP Request/Response Contracts, Middleware, DI composition. Chỉ phụ thuộc `Application` (và `Infrastructure` chỉ để đăng ký DI).
- **Ranh giới Module (Bounded Contexts):** `Identity`, `Catalog`, `Reading`, `Engagement`, `Creators`, `Media`, `Moderation`, `Admin` (sau này `Billing`, `Store`, `Live`).
  - Mỗi module sở hữu **schema PostgreSQL riêng** (`identity`, `catalog`, `reading`, ...).
  - **Cấm** truy vấn chéo schema trong code; giao tiếp giữa các module qua interface hoặc Domain Event + Outbox.
  - Quy tắc phụ thuộc được kiểm chứng bằng `DocViet.ArchitectureTests` (`NetArchTest`).

### Frontend (Flutter — Feature-first + Clean Architecture)
- **Tách tầng trong mỗi feature** (`frontend/lib/features/<feature>/`):
  - `presentation/` (`pages/`, `widgets/`, `controllers/` dùng Riverpod) → `domain/` (`entities/`, `repositories/` abstract, `usecases/`) ← `data/` (`datasources/`, `models/` dùng `freezed`, `repositories/*_impl.dart`).
  - Tầng `domain` không import `data` hoặc `presentation`.

---

## 2. Tech Stack & Ràng buộc License

- **Backend:** .NET 10 (LTS), ASP.NET Core Minimal API (REPR), CQRS-lite (`Mediator` bản MIT hoặc tự viết — **CẤM** dùng `MediatR`, `AutoMapper`, `FluentAssertions` v8+ vì license thương mại), `FluentValidation`, `Mapperly` (source generator) hoặc map thủ công, `EF Core 10` + `Npgsql` (concurrency token `xmin`) / `Dapper`, `HybridCache`, `Serilog` + `OpenTelemetry`, `Microsoft.FeatureManagement`.
  - Test BE: `xUnit`, `NSubstitute`, `Shouldly`, `Testcontainers` (PostgreSQL), `Respawn`, `WebApplicationFactory`, `NetArchTest`, `Bogus`.
- **Frontend:** Flutter stable + Dart 3.x, `riverpod_generator`, `go_router`, `dio`, `freezed` + `json_serializable`, `flutter gen-l10n` (ARB: `en` mặc định, `vi` bổ sung), `very_good_analysis`, `flutter_test`, `mocktail`, `sentry_flutter`.

---

## 3. Phạm vi Phase 0–1 (MVP)

- **1 Creator duy nhất:** Role `Creator` kiểm tra thêm `UserId == Creator:ConfiguredUserId`; không có endpoint nâng cấp lên Creator.
- **Tính năng chưa mở (Feature Flags = `false`):** `Features:VipReader`, `Features:CreatorPackage`, `Features:Live`, `Features:Store`. Endpoint tương ứng trả `404`; UI ẩn tab hoặc hiển thị Coming soon.
- **Quyền đọc chương (`IChapterAccessPolicy`):**
  - `Guest`: xem Homepage, All-Stories, Story detail, đọc thử **Chapter 1** (chỉ khi `FreeChapterLimit >= 1`). Chạm chương khóa trả `401 AUTH_REQUIRED`.
  - `Reader`: đọc các chương trong `FreeChapterLimit`. Vượt giới hạn trả `403 CHAPTER_LOCKED`.
  - `Story` có `AgeRating == Mature18Plus`: bắt buộc đã đăng nhập và có `AgeConfirmedAt` (chưa xác nhận trả `403 AGE_CONFIRMATION_REQUIRED`; ẩn ảnh bìa với Guest).
  - `Draft` / `Scheduled` hoặc tài nguyên không được phép thấy: trả **`404`**, tuyệt đối không trả `403` để tránh lộ sự tồn tại.

---

## 4. Quy ước đặt tên, API & Xử lý lỗi

### Đặt tên
- **C#:** Type/Method/Property `PascalCase`; Interface tiền tố `I`; private field `_camelCase`; param `camelCase`; async method hậu tố `Async` (trừ handler/endpoint).
- **Use case:** `<Verb><Noun>Command`, `Get<Noun>Query` + `*Handler` + `*Validator`.
- **Domain Event:** Thì quá khứ (`ChapterPublished`, `UserBanned`).
- **Test:** `Method_Scenario_ExpectedResult`.
- **Database:** `snake_case`, bảng số nhiều, có `created_at`, `updated_at`, concurrency token (`xmin`); prefix `pk_`, `fk_`, `ix_`, `uq_`.
- **API:** `/api/v1/...`, danh từ số nhiều `kebab-case`, JSON `camelCase`, enum dạng `string`, thời gian UTC ISO-8601, ID công khai dùng `Guid.CreateVersion7()` (UUIDv7).
- **Dart/Flutter:** File/thư mục `snake_case`; class/enum `PascalCase`; biến/hàm `lowerCamelCase`; provider hậu tố `Provider`/`Controller`; ARB key `feature_screen_element`.
- **Git:** Branch `feat/DV-XX-short-name`, `fix/...`, `chore/...`, `docs/...`; commit theo **Conventional Commits** (`feat(catalog): add free chapter limit`).

### Xử lý lỗi & Đa ngôn ngữ (i18n)
- **Backend không trả câu chữ UI:** Lỗi nghiệp vụ trả `Result<T>` với `Error(code, type, params)` (`code` viết `UPPER_SNAKE_CASE`, có prefix module như `CHAPTER_LOCKED`, `STORY_NOT_FOUND`). Lỗi HTTP map sang **RFC 9457 Problem Details** kèm `code`, `traceId`, `errors[]`.
- **Frontend:** Dio interceptor map response lỗi sang sealed `Failure`; UI tra câu thông báo từ `app_en.arb` / `app_vi.arb` theo `code`. **Cấm** hardcode chuỗi hiển thị trong widget.

---

## 5. Bảo mật & Chất lượng mã (Bắt buộc)

- **SQL Injection:** 100% LINQ / `FromSql` (interpolated) / Dapper có tham số. **Cấm** `FromSqlRaw` / `ExecuteSqlRaw` ghép chuỗi.
- **XSS / Embed:** Nội dung chương lưu JSON có cấu trúc; Comment là plain text; Embed chỉ lưu `provider` + `videoId` theo allow-list (YouTube/Vimeo).
- **Token & Secrets:** Web lưu refresh token trong cookie `HttpOnly; Secure; SameSite=Strict`; access token chỉ giữ trong bộ nhớ (**CẤM** lưu token trong `localStorage`). Không commit `.env` hay secret vào Git.
- **DTO & Mass Assignment:** Không bao giờ trả Entity ra API; tách Request DTO và Response DTO tường minh.
- **Upload:** Kiểm tra magic bytes, allow-list, re-encode ảnh (xóa EXIF), bucket private + signed URL (TTL <= 5 phút).
- **Logs:** Serilog không log token, cookie, secret, nội dung chương hay PII thô.
- **Code Quality:** BE bật `Nullable=enable` và `TreatWarningsAsErrors`; FE bật `very_good_analysis`. Mọi bug fix phải có regression test.

