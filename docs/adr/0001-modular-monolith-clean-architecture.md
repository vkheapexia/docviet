# 0001. Modular Monolith & Clean Architecture (.NET 10)

- **Status:** Accepted
- **Date:** 2026-12-15
- **Related Tasks / ADRs:** `DV-005`, `DV-007`, `DV-014`, [ADR-0002](./0002-postgresql-primary-database.md), [ADR-0003](./0003-minimal-api-repr-pattern.md), [ADR-0004](./0004-cqrs-dispatcher-choice.md)

## Context

DocViet được phát triển bởi một solo developer trên ngân sách ưu tiên free tier ở Phase 0–1 (Google Cloud Run + Neon Free + Cloudflare R2), nhưng có lộ trình mở rộng rõ ràng sang nhiều domain độc lập ở Phase 2–3 (VIP/Billing, Store `shop.`, Live `live.`, Multi-Creator).

Hệ thống cần đồng thời đáp ứng:
- Tốc độ phát triển cao và chi phí vận hành tối giản cho 1 người (1 deployable, 1 pipeline build/test, debug cục bộ dễ dàng).
- Bảo vệ nghiệp vụ cốt lõi (phân quyền đọc chương, state machine xuất bản, bảo mật tài nguyên) không bị rò rỉ phụ thuộc vào framework web hay ORM.
- Ranh giới giữa các Bounded Context đủ nghiêm ngặt ngay từ đầu để sau này có thể tách `shop.` hoặc `live.` thành service độc lập mà không phải viết lại toàn bộ hệ thống.
- Nền tảng runtime ổn định dài hạn (`.NET 10 LTS`, pinned qua `global.json`).

## Decision

Áp dụng kiến trúc **Modular Monolith kết hợp Clean Architecture** trên **.NET 10 (LTS)** với một đơn vị triển khai duy nhất (`DocViet.Api`):

1. **Phân tầng phụ thuộc hướng vào trong (Dependency Rule):**
   - `DocViet.SharedKernel`: Chứa `Result<T>`, `Error`, `ErrorType`, `FieldError`, `Entity<TId>`, `AggregateRoot<TId>`, `AuditableEntity<TId>`, `ValueObject`, `IDomainEvent`, `DomainException`. Không phụ thuộc tầng nào hay thư viện ngoài.
   - `DocViet.Domain`: Chứa Entity, Value Object, Aggregate, Domain Event, Domain Service, interface Repository. Chỉ phụ thuộc `DocViet.SharedKernel` và .NET BCL; **tuyệt đối không** tham chiếu EF Core, ASP.NET Core, Npgsql hay thư viện hạ tầng.
   - `DocViet.Application`: Chứa Use Case (`Command`/`Query`/`Handler`), DTO, `FluentValidation`, interface hạ tầng (`IClock`, `ICurrentUser`, `IUnitOfWork`, `IStorageService`, `IEmailSender`, `IPaymentGateway`), Authorization Handler và Pipeline Behaviors. Chỉ phụ thuộc `DocViet.Domain` và `DocViet.SharedKernel`.
   - `DocViet.Infrastructure`: Triển khai `AppDbContext`, EF Core Configuration, Repository, ReadService (Projection/Dapper), Identity/OAuth/JWT, S3 Storage, Jobs, Caching, Email, Payment. Phụ thuộc `DocViet.Application` và `DocViet.Domain`.
   - `DocViet.Api`: Cổng HTTP Minimal API theo mẫu REPR, Contracts, Middleware, Observability, DI composition. Chỉ phụ thuộc `DocViet.Application` (và `DocViet.Infrastructure` duy nhất cho mục đích đăng ký DI ở composition root; các endpoint không được tham chiếu trực tiếp `Infrastructure` hay EF Core).
2. **Tách module theo Bounded Contexts:**
   - Gồm 8 module nền tảng: `Identity`, `Catalog`, `Reading`, `Engagement`, `Creators`, `Media`, `Moderation`, `Admin` (sau này mở rộng `Billing`, `Store`, `Live`).
   - Phase 1–2 tách module bằng thư mục + namespace trong các tầng và **schema PostgreSQL riêng** cho từng module ([ADR-0002](./0002-postgresql-primary-database.md)), chưa tách mỗi module thành 4–5 `.csproj` riêng để tránh phình số project với solo dev.
   - Cấm module này phụ thuộc trực tiếp vào tầng `Domain` hoặc `Application` của module khác và cấm truy vấn chéo schema; giao tiếp liên module đi qua abstraction hoặc Domain Event + Outbox.
3. **Chính sách tách service:** Chỉ xem xét tách module thành deployable riêng (Phase 3) khi có số liệu đo lường thực tế về tải hoặc nhu cầu scale độc lập.

## Alternatives Considered

| Phương án | Ưu điểm | Nhược điểm / Lý do không chọn |
| :--- | :--- | :--- |
| Microservices ngay từ Phase 0 | Scale và deploy độc lập từng dịch vụ, cô lập lỗi ở mức process | Quá tải vận hành cho 1 developer; phát sinh distributed transaction, network latency, nhiều container/service vượt ngưỡng free tier; làm chậm thời gian ra mắt MVP |
| Kiến trúc N-Layer / Transaction Script truyền thống (`Controller → Service → DbContext`) | Khởi tạo rất nhanh ở vài tính năng đầu | Nghiệp vụ bám chặt EF Core và ASP.NET Core; các bảng dễ bị join chéo tùy tiện; khó viết unit test cô lập và rất tốn công tách `shop.`/`live.` ở Phase 3 |
| Vertical Slice thuần không tách tầng `Domain` | Ít file/abstraction cho CRUD đơn giản | Khó kiểm soát invariant phức tạp (state machine `Chapter`, `IChapterAccessPolicy`, `Subscription`) và dễ lặp lại logic nghiệp vụ giữa các slice |
| Tách sẵn mỗi Bounded Context thành bộ `.csproj` riêng ngay Phase 0 | Cưỡng chế ranh giới ở mức MSBuild project reference | Tạo ra 25–30 project khi codebase còn rỗng; tăng thời gian build và bảo trì file `.csproj` không cần thiết khi `NetArchTest` đã cưỡng chế được ở mức namespace |

## Consequences

### Positive
- Chỉ 1 binary/container cần build, deploy và vận hành trên Cloud Run ở Phase 0–1, giữ chi phí ở mức free tier.
- Luồng ghi nghiệp vụ nằm trong 1 ACID transaction đơn giản qua `IUnitOfWork` + `TransactionBehavior`, tránh độ phức tạp của distributed transaction sớm.
- Tầng `Domain` và `Application` thuần túy giúp đạt mục tiêu coverage cao (Domain ≥ 90%, Application ≥ 80%) mà không cần khởi động web host hay DB.
- Ranh giới module rõ ràng bằng namespace + schema mở đường tách `shop.` và `live.` trong tương lai.

### Trade-offs & Risks
- Chi phí boilerplate ban đầu cao hơn N-Layer (cần tách Entity, DTO, Command/Query, Validator, Endpoint Contract).
- Nếu không kiểm soát kỷ luật code, lập trình viên vẫn có thể vô tình đưa phụ thuộc chéo qua `AppDbContext` dùng chung; cần review kỹ các query trong `Infrastructure` không join xuyên schema.
- Mọi module chia sẻ chung một process và một vòng đời deploy cho đến khi tách ở Phase 3.

### Verification / Enforcement
- **Architecture tests tự động trên mọi PR ([ci-backend.yml](../../.github/workflows/ci-backend.yml)):**
  - [LayerDependencyTests.cs](../../backend/tests/DocViet.ArchitectureTests/LayerDependencyTests.cs): Kiểm chứng quy tắc phụ thuộc assembly và namespace cho `SharedKernel`, `Domain`, `Application`, `Infrastructure`, `Api.Endpoints`, `Api.Middleware`/`Services`.
  - [ModuleBoundaryTests.cs](../../backend/tests/DocViet.ArchitectureTests/ModuleBoundaryTests.cs): Kiểm chứng cặp đôi (`CrossModulePairs`) giữa toàn bộ 8 Bounded Context trong [ArchitectureAssemblies.cs](../../backend/tests/DocViet.ArchitectureTests/ArchitectureAssemblies.cs) không tham chiếu chéo nhau ở tầng `Domain` và `Application`.
- **Biên dịch nghiêm ngặt ([Directory.Build.props](../../backend/Directory.Build.props)):** Bật `TargetFramework=net10.0`, `Nullable=enable`, `TreatWarningsAsErrors=true`, `EnableNETAnalyzers=true` và `EnforceCodeStyleInBuild=true`.
- **Quy chuẩn bắt buộc:** Ghi nhận tại [AGENTS.md](../../AGENTS.md).

