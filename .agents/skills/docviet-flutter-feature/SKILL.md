---
name: docviet-flutter-feature
description: >-
  Use this skill when creating or updating a Flutter feature, page, widget,
  Riverpod controller, data repository, or l10n text in DocViet frontend
  (Flutter Web/PWA first, feature-first Clean Architecture). Kích hoạt khi
  làm tính năng, màn hình hoặc sửa UI cho frontend DocViet.
---

# DocViet Flutter Feature

Quy trình chuẩn để xây dựng một feature trong `frontend/` theo mô hình feature-first + Clean Architecture, Riverpod, `go_router`, `dio`, `freezed` và `l10n`.

## 1. Cấu trúc thư mục chuẩn

Tạo hoặc cập nhật trong `frontend/lib/features/<feature_name>/` (đặt tên `snake_case`):

```text
lib/features/<feature_name>/
├── data/
│   ├── datasources/      # remote datasource dùng Dio
│   ├── models/           # DTO JSON dùng freezed + json_serializable
│   └── repositories/     # *_repository_impl.dart
├── domain/
│   ├── entities/         # Entity thuần Dart
│   ├── repositories/     # abstract class repository
│   └── usecases/         # (tùy độ phức tạp nghiệp vụ)
└── presentation/
    ├── controllers/      # Riverpod Notifier/Provider (*Provider / *Controller)
    ├── pages/            # Màn hình (*_page.dart)
    └── widgets/          # Widget con tách nhỏ
```

**Quy tắc phụ thuộc:** `presentation` → `domain` ← `data`. `domain` tuyệt đối không import `data` hay `presentation`.

## 2. Triển khai từng lớp

1. **Data & Models (`data/`):**
   - Dùng `freezed` + `json_serializable` cho Request/Response DTO (immutable).
   - Remote datasource gọi qua `core/network/dio_client.dart`. Không tự quản lý token trong feature; để interceptor xử lý gắn token, refresh token (cookie `HttpOnly` trên Web / `flutter_secure_storage` trên Mobile — **cấm** `localStorage`) và map lỗi sang sealed `Failure`.
2. **Domain (`domain/`):**
   - Định nghĩa entity và abstract repository trả về `Result` / `Failure` (hoặc ném `Failure` đã chuẩn hóa để controller bắt bằng `AsyncValue.guard`).
3. **Presentation (`presentation/`):**
   - State management dùng `riverpod_generator` (`@riverpod`), đặt tên kết thúc bằng `Provider` hoặc `Controller`.
   - Khai báo route mới trong `lib/app/` (`go_router`), cấu hình redirect/guard theo role (`Guest`, `Reader`, `Creator`, `Admin`) và feature flag (`core/config/`).
   - UI phải tuân thủ design system ở skill `docviet-ui-design` (Dark Smoked Liquid Glass, Pure White Monochrome kiểu visionOS, đường cong đồng tâm Superellipse/Capsule, Detached Ornaments, không xếp Glass on Glass), dùng widget chung tại `core/widgets/`.
   - UI phải responsive cho **Mobile Web / PWA** trước, tránh phụ thuộc thao tác chỉ có trên desktop.
   - Không đưa chuỗi chưa sanitize vào `HtmlElementView` / `dart:html`.

## 3. Đa ngôn ngữ (i18n — Bắt buộc)

1. **Cấm hardcode text hiển thị** trong widget (kể cả tiêu đề, nút, lỗi).
2. Thêm key vào cả `lib/l10n/app_en.arb` (mặc định) và `lib/l10n/app_vi.arb` theo chuẩn `feature_screen_element` (ví dụ: `reader_chapter_locked_title`).
3. Nếu Backend trả mã lỗi mới (`UPPER_SNAKE_CASE`), cập nhật mapper ở `core/error/` để map sang ARB key tương ứng.

## 4. Viết Test (`frontend/test/`)

Tạo file test phản chiếu đúng đường dẫn trong `lib/`:
- **Unit test** (`flutter_test` + `mocktail`): Test Controller/Notifier, Repository, Mapper (mục tiêu ≥ 70% logic).
- **Widget & Golden test**: Test các màn hình/widget trọng yếu (Reader, Speech Bubble, dialog Age Gate, trạng thái Locked/Loading/Error).

## 5. Kiểm tra hoàn tất

Chạy từ thư mục `frontend/` theo đúng thứ tự:
1. Sinh code nếu có thay đổi `@freezed` / `@riverpod` / `.arb`:
   `dart run build_runner build --delete-conflicting-outputs`
   `flutter gen-l10n`
2. Kiểm tra format & static analysis (`very_good_analysis`):
   `dart format --set-exit-if-changed .`
   `flutter analyze`
3. Chạy test:
   `flutter test`

