# 0007. Flutter Web/PWA & Riverpod (`riverpod_generator`) cho State Management

- **Status:** Accepted
- **Date:** 2026-12-15
- **Related Tasks / ADRs:** `DV-008`, `DV-009`, `DV-013`, `DV-014`, [ADR-0005](./0005-jwt-refresh-rotation-token-strategy.md)

## Context

DocViet cần phục vụ cả **Reader app** (Homepage, All-Stories, Chapter Reader có zoom, bộ lọc B&W, nhạc nền, lớp phủ Speech Bubble) và **Creator Studio** (Page editor, Speech Bubble kéo-thả tọa độ chuẩn hóa 0..1) trên **Web + Mobile Web/PWA** ở Phase 1, sau đó đóng gói thành **Android/iOS native app** ở Phase 3 với nguồn lực **1 developer duy nhất**.

Do đó, tầng Frontend đòi hỏi:
- Một codebase duy nhất chia sẻ tối đa logic nghiệp vụ và UI giữa Web và Mobile.
- Kiến trúc Feature-first Clean Architecture tách rõ `presentation → domain ← data`, dễ test không phụ thuộc widget tree.
- Giải pháp quản lý state & dependency injection (DI) ít boilerplate, an toàn kiểu lúc biên dịch (compile-time safety), tích hợp tự nhiên với luồng bất đồng bộ (`AsyncValue`), `go_router` route guards và `dio` interceptors.

## Decision

Chọn **Flutter (Dart 3.x)** kết hợp **Riverpod (`flutter_riverpod` + `riverpod_annotation` + `riverpod_generator`)**, **`go_router`** và **`freezed` / `json_serializable`**:

1. **Cấu trúc Feature-first Clean Architecture:**
   - Tầng lõi (`frontend/lib/app/`, `frontend/lib/core/`): cấu hình `AppEnv`, `FeatureFlags`, `LocaleController` (`en` mặc định, `vi` bổ sung qua `gen-l10n`), `SessionController`, `DioClientFactory`, ánh xạ lỗi RFC 9457 → sealed `Failure` (`freezed`), và design system Apple Liquid Glass (`core/widgets/`).
   - 8 feature độc lập (`auth`, `home`, `stories`, `reader`, `creator_public`, `profile`, `studio`, `admin`), mỗi feature chia 3 tầng `data/` → `domain/` ← `presentation/` (tầng `domain` tuyệt đối không import `data` hay `presentation`).
2. **Riverpod Code-Generation làm xương sống State & DI:**
   - Mọi provider và controller dùng annotation `@riverpod` / `@Riverpod(keepAlive: true)` sinh code bằng `build_runner`, tuân thủ hậu tố `*Provider` / `*Controller`.
   - Trạng thái bất đồng bộ sử dụng `AsyncNotifier` + `AsyncValue.guard` và mô hình `Result` / sealed `Failure` để UI hiển thị đúng trạng thái loading/error/data theo ARB key.
   - Cho phép override trực tiếp mọi provider trong `ProviderContainer` / `ProviderScope` khi viết unit test và widget test (kết hợp `mocktail`).
3. **Điều hướng tích hợp với Riverpod (`go_router`):**
   - `appRouterProvider` lắng nghe `sessionControllerProvider` và `featureFlagsProvider` qua `ChangeNotifier` bridge (`refreshListenable`) để đánh giá lại `RouteGuards.evaluate(...)` mỗi khi đổi role hoặc feature flag mà không tái tạo đối tượng `GoRouter`.
4. **Hạn chế SEO/Audio trên Flutter Web (được nhận diện và xử lý theo Phase):**
   - Phase 1 bổ sung endpoint HTML tối giản `/share/stories/{slug}` ở backend trả Open Graph/Twitter meta cho bot mạng xã hội (Facebook, Zalo, Discord), cùng Media Session API cho audio nền; SSR đầy đủ và app Mobile native (audio nền ổn định + offline cache) được lên lịch cho Phase 3.

## Alternatives Considered

| Phương án | Ưu điểm | Nhược điểm / Lý do không chọn |
| :--- | :--- | :--- |
| `BLoC / Cubit` (`flutter_bloc`) | Quy chuẩn nghiêm ngặt, phổ biến trong team lớn, tách rõ Event/State | Lượng boilerplate lớn cho solo dev (nhiều file Event/State cho mỗi màn hình); chỉ giải quyết state mà vẫn phải tự ghép thêm DI (`get_it`/`injectable`) riêng |
| `Provider` / `ChangeNotifier` | Đơn giản, tích hợp sẵn trong tài liệu cơ bản của Flutter | Phụ thuộc chặt vào `BuildContext` (gây lỗi runtime `ProviderNotFoundException`), khó tổ hợp nhiều nguồn state bất đồng bộ và dễ rò rỉ lifecycle khi dùng chung với `go_router`/`dio` |
| `GetX` | Viết nhanh, tích hợp sẵn routing + DI + state | Service locator toàn cục ẩn phụ thuộc, khó cô lập khi test, coupling cao và đi ngược nguyên tắc Clean Architecture của DocViet |
| Tách Web (React/Next.js) + Mobile (Flutter) thành 2 codebase | Web nhẹ hơn lần tải đầu và hỗ trợ SSR tự nhiên | Nhân đôi công sức phát triển và bảo trì cho 1 developer (đặc biệt phải viết lại toàn bộ Chapter Reader và Speech Bubble editor 2 lần) |

## Consequences

### Positive
- Một codebase duy nhất cho Web/PWA (Phase 1) và Android/iOS (Phase 3), đồng nhất tuyệt đối giao diện hiển thị truyện và trình chỉnh sửa Speech Bubble.
- Riverpod đóng đồng thời hai vai trò **State Management + Dependency Injection** an toàn lúc biên dịch, không phụ thuộc `BuildContext`, rất dễ viết unit/widget test.
- Kết hợp `freezed` + `very_good_analysis` phát hiện sớm lỗi nullability, thiếu nhánh xử lý `Failure` và giữ chất lượng mã ổn định.
- Đổi trạng thái đăng nhập (`SessionController`), ngôn ngữ (`LocaleController`) hoặc feature flag phản ứng tức thì trên toàn bộ router và UI.

### Trade-offs & Risks
- Phụ thuộc vào bước sinh mã `dart run build_runner build` (`*.g.dart`, `*.freezed.dart`); nếu dev quên chạy lại sau khi sửa provider/model sẽ làm lệch code sinh ra (được chặn tự động trong CI).
- Flutter Web có dung lượng tải lần đầu lớn hơn ứng dụng HTML thuần và crawler không đọc được canvas trực tiếp; cần theo dõi hiệu năng tải trang đầu (mục tiêu ≤ 2 giây trên 4G), bật PWA shell cache (`DV-068`) và endpoint Open Graph (`/share/stories/{slug}`, `DV-069`).
- Trình duyệt di động hạn chế chạy audio nền khi tắt màn hình — được chấp nhận có kiểm soát ở Phase 1 và giải quyết dứt điểm bằng app Mobile ở Phase 3.

### Verification / Enforcement
- **Dependencies & Lint:** [pubspec.yaml](../../frontend/pubspec.yaml) (`flutter_riverpod`, `riverpod_annotation`, `riverpod_generator`, `go_router`, `dio`, `freezed`, `very_good_analysis`) và [analysis_options.yaml](../../frontend/analysis_options.yaml).
- **Triển khai nền tảng (`DV-008`, `DV-009`):** [app_router.dart](../../frontend/lib/app/router/app_router.dart), [route_guards.dart](../../frontend/lib/app/router/route_guards.dart), [session_controller.dart](../../frontend/lib/core/auth/session_controller.dart), [locale_controller.dart](../../frontend/lib/core/config/locale_controller.dart), [app_config_providers.dart](../../frontend/lib/core/config/app_config_providers.dart), [network_providers.dart](../../frontend/lib/core/network/network_providers.dart), [failure.dart](../../frontend/lib/core/error/failure.dart).
- **CI tự động trên mọi PR ([ci-frontend.yml](../../.github/workflows/ci-frontend.yml)):** Kiểm tra `flutter pub get`, đồng bộ codegen (`build_runner` + `gen-l10n` không tạo diff), `dart format --set-exit-if-changed`, `flutter analyze`, `flutter test` ([app_router_test.dart](../../frontend/test/app/router/app_router_test.dart), [route_guards_test.dart](../../frontend/test/app/router/route_guards_test.dart), [locale_controller_test.dart](../../frontend/test/core/config/locale_controller_test.dart), [interceptors_test.dart](../../frontend/test/core/network/interceptors_test.dart)) và `flutter build web`.

