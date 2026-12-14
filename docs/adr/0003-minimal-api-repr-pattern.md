# 0003. Minimal API theo mẫu REPR (`1 file = 1 endpoint`)

- **Status:** Accepted
- **Date:** 2026-12-15
- **Related Tasks / ADRs:** `DV-005`, `DV-006`, `DV-007`, `DV-014`, [ADR-0001](./0001-modular-monolith-clean-architecture.md), [ADR-0004](./0004-cqrs-dispatcher-choice.md)

## Context

Tầng HTTP (`DocViet.Api`) phục vụ 4 nhóm truy cập với yêu cầu phân quyền và phơi bày tài liệu khác nhau: `Public` (Guest/Reader), `Reader`, `Studio` (Creator), và `Admin`. Với định hướng Clean Architecture + CQRS-lite, mỗi endpoint chỉ nên làm đúng một việc mỏng: tiếp nhận HTTP Request Contract, gửi `Command`/`Query` qua `ISender`, và ánh xạ `Result<T>` sang HTTP response hoặc lỗi chuẩn **RFC 9457 Problem Details** kèm `code` và `traceId` (không trả câu chữ UI từ backend).

Đồng thời, dự án cần sinh đặc tả OpenAPI nhất quán (qua `Microsoft.AspNetCore.OpenApi` + `Scalar` ở Dev/Staging) mà không phải gánh boilerplate nặng nề của MVC Controllers truyền thống.

## Decision

Sử dụng **ASP.NET Core Minimal API** tổ chức theo mẫu **REPR (Request – Endpoint – Response)** với nguyên tắc **`1 file = 1 endpoint`**:

1. **Tự động phát hiện & đăng ký endpoint qua `IEndpoint`:**
   - Mỗi endpoint là một `sealed class` implement `IEndpoint` (`void MapEndpoint(IEndpointRouteBuilder app)`) nằm trong `DocViet.Api/Endpoints/{Public,Reader,Studio,Admin}/`.
   - Composition root (`Program.cs`) quét và đăng ký tự động bằng `AddEndpoints(Assembly)` và `MapEndpoints(apiV1)` gắn dưới tiền tố phiên bản `/api/v1` (route danh từ số nhiều `kebab-case`, JSON `camelCase`, enum dạng `string`, thời gian UTC ISO-8601).
2. **Tách biệt HTTP Contract và Domain:**
   - Mỗi endpoint định nghĩa Request/Response DTO tường minh (trong `Contracts/` hoặc cục bộ cùng file endpoint), tuyệt đối không bind trực tiếp vào hay trả ra Domain Entity (chống Mass Assignment và Excessive Data Exposure).
   - Endpoint không chứa logic nghiệp vụ và không chạm `AppDbContext`/`Infrastructure`; mọi xử lý đi qua `ISender`.
3. **Chuẩn hóa phản hồi lỗi (RFC 9457 Problem Details):**
   - Ánh xạ `Result` / `Result<T>` thống nhất qua `ResultExtensions.ToHttpResult(...)` và `DocVietProblemDetails`.
   - Ngoại lệ bất ngờ đi qua `GlobalExceptionHandler` (`IExceptionHandler`), luôn gắn `code`, `traceId` và `errors[]` (khi lỗi validation), tuyệt đối không lộ stack trace hay chi tiết DB ở Production.
4. **OpenAPI & Bảo mật tài liệu:**
   - Sử dụng `Microsoft.AspNetCore.OpenApi` tích hợp sẵn của .NET 10 kết hợp `Scalar.AspNetCore` chỉ bật ở Development/Staging, tắt hoàn toàn ở Production.

## Alternatives Considered

| Phương án | Ưu điểm | Nhược điểm / Lý do không chọn |
| :--- | :--- | :--- |
| ASP.NET Core MVC Controllers (`ControllerBase`) | Quen thuộc với nhiều dev .NET, hỗ trợ filter/attribute phong phú | Controller nhanh chóng phình to thành "God Controller" với hàng chục action và dependency không dùng hết; dễ xung đột merge; nhiều overhead không cần thiết cho API JSON thuần |
| FastEndpoints (thư viện thứ ba) | Hỗ trợ sẵn mẫu REPR, validation, mapping và Swagger tích hợp | Thêm một framework phụ thuộc bên ngoài bao trùm toàn bộ tầng HTTP; Minimal API trên .NET 10 + `IEndpoint` tự viết (~45 dòng) đã đáp ứng trọn vẹn REPR và tương thích 100% với OpenAPI native của Microsoft |
| gRPC / GraphQL | Hiệu năng cao (gRPC) hoặc truy vấn linh hoạt (GraphQL) | Phức tạp hóa caching HTTP/CDN (Cloudflare), rate limiting theo route, xử lý cookie `HttpOnly` trên Flutter Web và tăng diện tích tấn công (GraphQL query depth/introspection) không cần thiết cho MVP |

## Consequences

### Positive
- Mỗi endpoint nhỏ gọn, tách biệt theo đúng Single Responsibility Principle (SRP), dễ đọc, dễ review PR và dễ viết integration test theo từng route.
- Nhóm thư mục `Endpoints/Public`, `Reader`, `Studio`, `Admin` ánh xạ trực tiếp sang ma trận phân quyền, giúp rà soát BOLA/IDOR và policy authorization rất trực quan.
- Hiệu năng cao, ít cấp phát bộ nhớ, dùng trực tiếp tính năng OpenAPI native của .NET 10 (không phụ thuộc Swashbuckle hay framework ngoài).
- Định dạng lỗi RFC 9457 thống nhất giúp phía Flutter (`ErrorInterceptor` + `ProblemDetailsDto`) xử lý toàn bộ lỗi API bằng một cơ chế duy nhất.

### Trade-offs & Risks
- Số lượng file trong `DocViet.Api/Endpoints/` sẽ tăng tương ứng với số API (cần duy trì cấu trúc thư mục rõ ràng theo nhóm role và module).
- Minimal API không có model-binding filter/action-filter theo kiểu MVC; các hành vi cross-cutting phải thiết kế qua Endpoint Filter, Middleware hoặc Application Pipeline Behavior.
- Phải nhớ khai báo đầy đủ metadata OpenAPI (`.Produces<...>()`, `.ProducesProblem(...)`, tags, summary) trên từng endpoint để schema sinh ra chính xác cho client.

### Verification / Enforcement
- **Cấu trúc REPR & đăng ký endpoint:** [EndpointExtensions.cs](../../backend/src/DocViet.Api/Extensions/EndpointExtensions.cs), [Program.cs](../../backend/src/DocViet.Api/Program.cs), [ResultExtensions.cs](../../backend/src/DocViet.Api/Extensions/ResultExtensions.cs).
- **Problem Details & OpenAPI:** [DocVietProblemDetails.cs](../../backend/src/DocViet.Api/Extensions/DocVietProblemDetails.cs), [GlobalExceptionHandler.cs](../../backend/src/DocViet.Api/Middleware/GlobalExceptionHandler.cs), [OpenApiExtensions.cs](../../backend/src/DocViet.Api/Extensions/OpenApiExtensions.cs).
- **Architecture tests ([DocViet.ArchitectureTests](../../backend/tests/DocViet.ArchitectureTests/)):**
  - [CodingConventionsAndLicenseTests.cs](../../backend/tests/DocViet.ArchitectureTests/CodingConventionsAndLicenseTests.cs): `ApiEndpoints_ShouldResideInEndpointsNamespaceAndBeSealed` cưỡng chế mọi `IEndpoint` phải nằm trong `DocViet.Api.Endpoints` và là `sealed`.
  - [LayerDependencyTests.cs](../../backend/tests/DocViet.ArchitectureTests/LayerDependencyTests.cs): `ApiEndpoints_ShouldNotDependDirectlyOnInfrastructureOrEntityFramework` chặn endpoint gọi thẳng `Infrastructure` hay EF Core.
- **Integration tests:** [ProblemDetailsTests.cs](../../backend/tests/DocViet.Api.IntegrationTests/ProblemDetailsTests.cs) và [OpenApiAndObservabilityTests.cs](../../backend/tests/DocViet.Api.IntegrationTests/OpenApiAndObservabilityTests.cs) chạy trên mọi PR.

