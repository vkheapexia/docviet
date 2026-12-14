# 0004. CQRS-lite & lựa chọn Dispatcher tự viết (tránh rủi ro license thương mại)

- **Status:** Accepted
- **Date:** 2026-12-15
- **Related Tasks / ADRs:** `DV-005`, `DV-007`, `DV-014`, [ADR-0001](./0001-modular-monolith-clean-architecture.md), [ADR-0003](./0003-minimal-api-repr-pattern.md)

## Context

DocViet áp dụng mô hình **CQRS-lite** ở tầng `DocViet.Application`: tách rõ `Command` (ghi trạng thái, đi qua Aggregate + transaction) và `Query` (đọc projection DTO, không mở transaction), đồng thời cần một pipeline hành vi dùng chung (logging, validation bằng `FluentValidation`, quản lý transaction qua `IUnitOfWork`) chạy nhất quán quanh mọi use case.

Tuy nhiên, từ năm 2025 một số thư viện phổ biến trong hệ sinh thái .NET như **`MediatR`**, **`AutoMapper`** và **`FluentAssertions` v8+** đã chuyển sang mô hình **license thương mại**. Vì DocViet có định hướng mở gói VIP Reader, gói Creator và Store (thương mại hóa), việc phụ thuộc vào các gói có ràng buộc license thương mại sẽ tạo rủi ro pháp lý và chi phí duy trì không đáng có.

## Decision

1. **Tự viết CQRS Dispatcher gọn nhẹ trong `DocViet.Application`:**
   - Định nghĩa bộ abstraction tối giản thuộc quyền sở hữu của dự án trong `DocViet.Application/Abstractions/Messaging/`:
     - `IRequest<TResponse>`, `ICommand<TResponse>`, `IQuery<TResponse>` (phân biệt rõ ghi/đọc ngay ở kiểu dữ liệu).
     - `IRequestHandler<TRequest, TResponse>`.
     - `IPipelineBehavior<TRequest, TResponse>` và delegate `RequestHandlerNext<TResponse>`.
     - `ISender` và triển khai `internal sealed class Sender`.
   - `Sender` sử dụng `ConcurrentDictionary<Type, object>` để cache generic wrapper theo kiểu request (tránh lặp reflection tạo wrapper ở mỗi lần gọi), resolve `IRequestHandler<,>` và chuỗi `IPipelineBehavior<,>` từ `Microsoft.Extensions.DependencyInjection`.
   - Đăng ký tự động toàn bộ handler và `FluentValidation` validator theo assembly trong `DependencyInjection.AddApplication(...)` với thứ tự pipeline cố định từ ngoài vào trong:
     **`LoggingBehavior` → `ValidationBehavior` → `TransactionBehavior` → `Handler`**.
2. **Quy tắc trả lỗi nghiệp vụ:**
   - Handler trả về `Result` hoặc `Result<T>` thay vì ném exception cho các lỗi nghiệp vụ dự đoán được; `ValidationBehavior` gom lỗi `FluentValidation` và short-circuit trả về `Result` lỗi `VALIDATION_FAILED` trước khi vào transaction/handler.
   - `TransactionBehavior` chỉ bọc transaction cho `ICommand` (không bọc cho `IQuery`) và tự rollback khi handler trả lỗi hoặc ném ngoại lệ.
3. **Chính sách License cho toàn bộ Backend:**
   - Chỉ sử dụng các thư viện mã nguồn mở giấy phép thân thiện thương mại (MIT / Apache-2.0 / BSD / PostgreSQL).
   - **Cấm tuyệt đối** `MediatR`, `AutoMapper` và `FluentAssertions` v8+; thay bằng dispatcher tự viết, mapping thủ công (hoặc `Mapperly` source generator khi cần) và `Shouldly` cho test assertion.

## Alternatives Considered

| Phương án | Ưu điểm | Nhược điểm / Lý do không chọn |
| :--- | :--- | :--- |
| `MediatR` | Phổ biến rộng rãi, tài liệu phong phú, quen tay với dev .NET | Đã chuyển sang license thương mại từ 2025; rủi ro chi phí/pháp lý khi DocViet thương mại hóa; nhiều tính năng không dùng tới |
| `Mediator` (source generator, MIT — `martinothamar/Mediator`) | Giấy phép MIT, sinh mã lúc biên dịch không dùng reflection, hiệu năng cao | Thêm phụ thuộc ngoài và source generator cho một nhu cầu chỉ khoảng ~70 dòng code; vẫn giữ làm phương án nâng cấp mở nếu về sau benchmark cho thấy cần zero-reflection/NativeAOT |
| Inject `Handler` trực tiếp vào từng Endpoint (không có dispatcher/pipeline) | Loại bỏ hoàn toàn tầng trung gian `ISender`, dễ điều hướng `Go to Definition` | Phải gọi lặp lại logging, `FluentValidation` và `IUnitOfWork` transaction trong từng endpoint hoặc viết decorator thủ công cho mọi handler; dễ quên kiểm tra validation/transaction ở endpoint mới |

## Consequences

### Positive
- **Zero rủi ro license:** Toàn bộ cơ chế dispatch và pipeline nằm trong mã nguồn nội bộ (~70 dòng ở `Sender.cs`), hoàn toàn kiểm soát hành vi và nâng cấp theo `.NET 10+` không phải chờ bên thứ ba.
- **Đảm bảo tính nhất quán (Cross-cutting guarantees):** Mọi Command/Query tự động đi qua đúng thứ tự `Logging → Validation → Transaction`; `Query` không bao giờ mở transaction thừa.
- **Dễ kiểm thử:** `AddApplication(additionalAssemblies)` cho phép test trực tiếp toàn bộ pipeline với fake handler/validator/unit-of-work mà không cần ASP.NET host.

### Trade-offs & Risks
- `Sender.cs` dùng `MakeGenericType` + `Activator.CreateInstance` một lần duy nhất cho mỗi kiểu request rồi cache trong `ConcurrentDictionary`; chi phí runtime gần như bằng 0 sau lần gọi đầu tiên, nhưng chưa tương thích hoàn toàn với NativeAOT (hiện DocViet không bật NativeAOT). Nếu cần AOT trong tương lai, có thể thay thế bên trong `ISender` bằng `Mediator` (MIT) mà không phải sửa chữ ký handler/endpoint.
- Điều hướng từ endpoint tới handler đi qua `ISender.Send(...)` nên cần tuân thủ quy ước đặt tên chặt (`<Verb><Noun>Command` ↔ `<Verb><Noun>Handler` trong cùng thư mục use case) để tìm nhanh.

### Verification / Enforcement
- **Triển khai thực tế:** [Sender.cs](../../backend/src/DocViet.Application/Abstractions/Messaging/Sender.cs), [ISender.cs](../../backend/src/DocViet.Application/Abstractions/Messaging/ISender.cs), [IPipelineBehavior.cs](../../backend/src/DocViet.Application/Abstractions/Messaging/IPipelineBehavior.cs), [DependencyInjection.cs](../../backend/src/DocViet.Application/DependencyInjection.cs), [LoggingBehavior.cs](../../backend/src/DocViet.Application/Behaviors/LoggingBehavior.cs), [ValidationBehavior.cs](../../backend/src/DocViet.Application/Behaviors/ValidationBehavior.cs), [TransactionBehavior.cs](../../backend/src/DocViet.Application/Behaviors/TransactionBehavior.cs).
- **Kiểm chứng pipeline:** [SenderPipelineTests.cs](../../backend/tests/DocViet.Application.Tests/Messaging/SenderPipelineTests.cs) xác minh thứ tự chạy behavior, short-circuit khi validation fail và rollback/commit transaction.
- **Cưỡng chế license & quy ước trong CI:** [CodingConventionsAndLicenseTests.cs](../../backend/tests/DocViet.ArchitectureTests/CodingConventionsAndLicenseTests.cs) (`ProductionAssemblies_ShouldNotReferenceForbiddenCommercialLibraries`, `RequestHandlers_ShouldHaveHandlerSuffixAndBeSealed`, `Validators_ShouldHaveValidatorSuffixAndBeSealed`, `PipelineBehaviors_ShouldHaveBehaviorSuffixAndBeSealed`) và danh sách gói tập trung tại [Directory.Packages.props](../../backend/Directory.Packages.props).

