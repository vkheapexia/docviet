# 0005. Chiến lược xác thực: OAuth-only, JWT ngắn hạn & Refresh Token Rotation

- **Status:** Accepted
- **Date:** 2026-12-15
- **Related Tasks / ADRs:** `DV-008`, `DV-009`, `DV-012`, `DV-013`, `DV-014`, `DV-058`, `DV-065`, [ADR-0007](./0007-flutter-riverpod-state-management.md)

## Context

DocViet hướng tới triển khai **Security by Design** (tham chiếu OWASP ASVS Level 2 & OWASP API Security Top 10) với trải nghiệm đăng nhập một chạm cho độc giả (Guest đọc thử Chapter 1, bấm Next Chapter để đăng nhập nhanh bằng Google/Facebook). Ứng dụng chạy trên **Flutter Web/PWA** ở Phase 1 (`docviet.domain` gọi `api.docviet.domain`) và mở rộng sang **Flutter Mobile (Android/iOS)** cùng subdomain `shop.`/`live.` ở Phase 3.

Các mối đe dọa trọng yếu cần triệt tiêu ngay từ thiết kế:
- Lộ mật khẩu người dùng hoặc tấn công credential stuffing.
- Đánh cắp phiên (Session Hijacking) qua XSS nếu lưu token trong `localStorage`.
- Tấn công CSRF vào endpoint làm mới phiên dùng cookie.
- Dùng lại refresh token đã bị đánh cắp hoặc user đã bị Admin ban vẫn tiếp tục truy cập được.

## Decision

Áp dụng mô hình xác thực **OAuth-only + JWT Access Token ngắn hạn trong bộ nhớ + Refresh Token Rotation trong Cookie `HttpOnly`** (Web) / **Secure Storage** (Mobile):

1. **OAuth-only trên nền ASP.NET Core Identity User Store:**
   - Chỉ hỗ trợ đăng nhập qua nhà cung cấp ngoài (**Google** ở Phase 0, bổ sung **Facebook** ở Phase 1) với bắt buộc **`state` + `PKCE` + `nonce`** và allow-list redirect URI. Không lưu mật khẩu trong DB để giảm tối đa bề mặt tấn công.
   - Lưu thông tin người dùng, role (`Reader`, `Creator`, `Admin`; sau này `VipReader`), `ExternalLogins`, `AgeConfirmedAt` và `security_stamp` trong schema `identity`.
2. **JWT Access Token ngắn hạn (Stateless, chỉ giữ trong RAM):**
   - Thời hạn sống ngắn: **10–15 phút** cho Reader; **5–10 phút** cho Creator/Admin.
   - Ký bằng thuật toán chuẩn (`ES256`/`RS256` hoặc `HS256` với khóa ≥ 256 bit từ secret store), luôn đính kèm `kid` để hỗ trợ xoay vòng khóa không downtime; luôn xác thực `iss`, `aud`, `exp`, `alg`.
   - Client gửi qua header `Authorization: Bearer <token>` và **chỉ giữ trong bộ nhớ ứng dụng** — **cấm tuyệt đối** lưu access token hoặc refresh token vào `localStorage`/`sessionStorage` hay truyền qua query string URL.
3. **Refresh Token Rotation & Reuse Detection:**
   - Sinh ngẫu nhiên ≥ 256 bit, sống **14–30 ngày**, chỉ lưu **bản băm (hash)** trong DB gắn với `token_family_id` và dấu thiết bị (hash User-Agent, hash IP prefix).
   - Mỗi lần gọi refresh sẽ cấp cặp token mới và vô hiệu hóa refresh token cũ.
   - **Phát hiện tái sử dụng (Reuse Detection):** Nếu một refresh token đã bị xoay vòng trước đó bị gửi lại, server lập tức **thu hồi toàn bộ token family**, trả `401 AUTH_TOKEN_REUSED` và buộc người dùng đăng nhập lại.
   - Khi logout, ban user hoặc đổi quyền: tăng `security_stamp` và thu hồi toàn bộ refresh token liên quan.
4. **Cơ chế lưu trữ Refresh Token & Chống CSRF theo nền tảng:**
   - **Flutter Web (Phase 1):** Server đặt refresh token vào cookie **`HttpOnly; Secure; SameSite=Strict`** (dùng tiền tố `__Host-` khi cùng host). Vì web app (`docviet.domain`) và API (`api.docviet.domain`) chung registrable domain (same-site), trình duyệt vẫn gửi cookie kèm `withCredentials: true` trong khi chặn cross-site. Endpoint dùng cookie (`/auth/refresh`, `/auth/logout`) kiểm tra thêm **`Origin` / `Sec-Fetch-Site`** và CORS allow-list chặt (không dùng `*` với credentials).
   - **Flutter Mobile (Phase 3):** Lưu refresh token trong Keychain (iOS) / Keystore (Android) thông qua `flutter_secure_storage`.
   - **Single-flight Refresh ở Client:** Khi nhiều request song song gặp `401`, `AuthInterceptor` gom về duy nhất 1 lời gọi refresh rồi replay lại các request đang chờ để tránh kích hoạt nhầm cơ chế reuse detection.
5. **Lộ trình mở rộng SSO (Phase 3):** Khi dựng `shop.` và `live.`, có thể nâng cấp sang OpenIddict chuẩn OIDC hoặc dùng chung cookie domain `.docviet.domain` mà không thay đổi mô hình lưu user hiện tại.

## Alternatives Considered

| Phương án | Ưu điểm | Nhược điểm / Lý do không chọn |
| :--- | :--- | :--- |
| Lưu JWT & Refresh Token trong `localStorage` | Dễ cài đặt trên SPA/Web, không cần cấu hình cookie & CORS `withCredentials` | Bất kỳ lỗ hổng XSS nào cũng có thể đọc trực tiếp token và chiếm quyền phiên dài hạn; vi phạm OWASP ASVS |
| Session Cookie truyền thống hoàn toàn (Server-side session trên mọi request) | Thu hồi phiên tức thì không cần đợi hết hạn access token | Mọi API đọc truyện đều phải tra DB/Redis để kiểm tra phiên (tốn CU-giờ Neon Free); phức tạp hơn khi phục vụ Flutter Mobile native ở Phase 3 |
| Tự quản lý tài khoản Email + Password truyền thống | Không phụ thuộc quá trình duyệt OAuth của Google/Facebook | Tăng mạnh bề mặt tấn công (brute-force, credential stuffing, quên mật khẩu, xác minh email, spam tài khoản ảo) và thêm nhiều luồng UI/BE không cần thiết cho MVP |
| Refresh Token tĩnh (không xoay vòng) | Đơn giản hơn, không lo race condition khi nhiều request cùng refresh | Nếu refresh token bị đánh cắp, kẻ tấn công dùng được suốt 14–30 ngày mà hệ thống không phát hiện được |

## Consequences

### Positive
- Giảm mạnh nguy cơ rò rỉ tài khoản do không lưu mật khẩu và chống đánh cắp token qua XSS nhờ `HttpOnly` cookie + in-memory access token.
- Phát hiện sớm hành vi đánh cắp refresh token thông qua cơ chế rotation + reuse detection theo token family.
- Giảm tải truy vấn DB cho các endpoint đọc mật độ cao nhờ JWT access token tự kiểm chứng chữ ký.
- Một thiết kế duy nhất dùng xuyên suốt cho cả Flutter Web (Phase 1) và Flutter Mobile (Phase 3).

### Trade-offs & Risks
- **Độ trễ thu hồi tối đa 5–15 phút:** Do access token stateless, khi user bị ban thì access token còn hạn vẫn qua được kiểm tra chữ ký cho đến khi hết hạn (trừ khi endpoint nhạy cảm kiểm tra `security_stamp` hoặc cache blacklist). Được giảm thiểu bằng TTL ngắn (5–10 phút cho Admin/Creator) và thu hồi toàn bộ refresh token ngay khi ban.
- **Phụ thuộc tên miền chung site trên Staging/Prod:** Cookie `SameSite=Strict` yêu cầu web app và `api.` nằm cùng registrable domain (hoặc cùng origin tạm thời khi chưa có domain riêng).
- **Yêu cầu đồng bộ single-flight ở client:** Nếu client gửi 2 request refresh đồng thời với cùng một refresh token cũ sẽ vô tình kích hoạt reuse detection; bắt buộc phải điều phối single-flight ở `AuthInterceptor`.
- **Phụ thuộc duyệt OAuth App:** Google OAuth consent screen và Facebook App Review cần nộp sớm từ Phase 0 (`DV-002`).

### Verification / Enforcement
- **Đã triển khai sẵn ở Frontend & Logging (`DV-006`, `DV-008`, `DV-009`):**
  - [session_controller.dart](../../frontend/lib/core/auth/session_controller.dart): Quản lý trạng thái phiên thuần trong RAM (`UserSession`), không dùng `localStorage`.
  - [http_client_adapter_config_web.dart](../../frontend/lib/core/network/http_client_adapter_config_web.dart): Bật `BrowserHttpClientAdapter(withCredentials: true)` cho cookie `HttpOnly` trên Web.
  - [auth_interceptor.dart](../../frontend/lib/core/network/interceptors/auth_interceptor.dart) & [interceptors_test.dart](../../frontend/test/core/network/interceptors_test.dart): Đã kiểm thử cơ chế gắn Bearer token và **single-flight refresh** khi nhiều request song song gặp `401`.
  - [SensitiveDataRedactor.cs](../../backend/src/DocViet.Api/Logging/SensitiveDataRedactor.cs): Redact token, cookie và trường nhạy cảm khỏi Serilog structured logs.
- **Sẽ hoàn tất và kiểm chứng đầy đủ tại các task kế tiếp:**
  - `DV-012` (BE Auth vertical slice): Integration tests cho Google OAuth PKCE/state, JWT validation (`iss`/`aud`/`exp`/`alg`/`kid`), refresh rotation và reuse detection thu hồi toàn bộ token family.
  - `DV-013` (FE Auth vertical slice): E2E login/logout trên Staging, kiểm tra DevTools không có token trong `localStorage`.
  - `DV-058` (User Banned) & `DV-065` (CSRF hardening): Test thu hồi phiên khi ban qua `security_stamp` và từ chối cross-site `Origin`/`Sec-Fetch-Site` trên endpoint cookie.

