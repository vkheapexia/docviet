---
name: docviet-ui-design
description: >-
  Use this skill when designing or implementing any Flutter UI, ThemeData,
  shared design-system widgets, pages, dialogs, or reader HUD in DocViet.
  Enforces default Dark theme, Liquid Glass / Spatial UI depth, sharp Neon
  border accents, and strict zero border-radius (BorderRadius.zero). Kích hoạt
  khi thiết kế giao diện, theme, component hoặc màn hình Flutter cho DocViet.
---

# DocViet UI Design System (Dark · Liquid Glass · Spatial · Neon · Sharp 0px)

Quy chuẩn giao diện bắt buộc cho toàn bộ `frontend/` (Flutter Web/PWA & Mobile). Mọi widget dùng chung đặt tại `lib/core/widgets/`, cấu hình theme đặt tại `lib/app/theme/`.

## 1. Năm nguyên tắc bất biến

1. **Mặc định tông Dark (`ThemeMode.dark`):**
   - Nền canvas tối sâu (Obsidian/Void `#06070B` – `#0A0C14`), kết hợp các điểm sáng ambient mờ rất nhẹ phía sau để lớp kính có chiều sâu khúc xạ.
   - Chữ giữ độ tương phản cao (WCAG AA `>= 4.5:1`), không dùng chữ xám quá chìm trên nền kính.
2. **Strict `No border-radius` (`BorderRadius.zero`):**
   - **Mọi thành phần đều góc vuông sắc nét (`0px`)**: `Card`, `Dialog`, `BottomSheet`, `Button`, `TextField`, `Chip`, `SnackBar`, `PopupMenu`, `Tooltip`, ảnh bìa, avatar, badge, skeleton loader.
   - Dùng `ClipRect` (tuyệt đối **không** dùng `ClipRRect`), `BoxShape.rectangle` với `BorderRadius.zero`, và override toàn bộ Material 3 shape trong `ThemeData` về `RoundedRectangleBorder(borderRadius: BorderRadius.zero)`.
3. **Liquid Glass (Kính lỏng):**
   - Bề mặt nổi dùng `ClipRect` + `BackdropFilter(filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16))` kết hợp nền bán trong suốt (`alpha: 0.06–0.14`) và gradient phản quang nhẹ ở cạnh trên/trái (`specular highlight`).
   - **Giới hạn hiệu năng Web/PWA:** Không đặt `BackdropFilter` bên trong các danh sách cuộn dày đặc (`GridView` truyện, list comment). Chỉ dùng `BackdropFilter` cho **AppBar/SideRail, Reader HUD nổi, Modal/Dialog, Toast, và Hero Card** (tối đa ~2–3 lớp blur đồng thời trên màn hình). Các card trong danh sách cuộn dùng bề mặt dark bán trong suốt giả kính (gradient + viền mảnh, không blur).
4. **Spatial UI (Không gian đa lớp):**
   - Phân tầng độ sâu rõ ràng trên trục Z: `Canvas` → `Base Surface` → `Elevated Glass Panel` → `Floating HUD / Modal`.
   - Khoảng thở rộng (padding thoáng, grid rõ ràng), thanh điều hướng và thanh công cụ đọc truyện lơ lửng phía trên nội dung.
5. **Neon Edge Accents (Viền Neon tiết chế):**
   - Dùng viền sắc `1px`–`1.5px` kết hợp phát sáng (`BoxShadow` blur `10–16`, alpha `0.25–0.45`, `spreadRadius: 0`) cho **trạng thái active, focus, hover, CTA chính và cảnh báo** (`neonPrimary`, `neonSecondary`, `neonDanger`).
   - Trạng thái tĩnh/không active chỉ dùng viền hairline tối mờ (`white` alpha `0.10–0.16`) để tránh rối mắt và giữ sự tập trung vào nội dung truyện.

## 2. Quy trình áp dụng khi tạo UI / Feature

1. **Kiểm tra Theme & Tokens trước:**
   - Đọc mẫu token và cấu hình `ThemeData` tại [design-tokens.md](./references/design-tokens.md).
   - Dùng semantic token từ `ThemeExtension` (`DocVietColors`, `DocVietGlass`) thay vì hardcode mã màu trong page/widget.
2. **Tái sử dụng Primitives ở `lib/core/widgets/`:**
   - Mọi khung kính, nút neon, ô nhập, dialog góc vuông đều phải dùng component chung (`GlassPanel`, `NeonButton`, `SharpTextField`, `SharpDialog`). Nếu chưa có, tạo mới ở `lib/core/widgets/` trước rồi mới dùng trong `features/`.
3. **Bảo vệ trải nghiệm Đọc truyện (`features/reader/`):**
   - Khung đọc trang truyện (`PageView` ảnh/text/embed) giữ nền tối thuần trung tính để **không làm sai màu tranh** hoặc ảnh hưởng bộ lọc B&W.
   - Các điều khiển đọc (thanh chuyển chương, nút B&W, nhạc nền, bình luận) thiết kế dạng **Spatial Floating Glass HUD** có viền neon mảnh và hỗ trợ ẩn/hiện khi chạm.
4. **Hỗ trợ Desktop Web + Mobile Web:**
   - Hỗ trợ trạng thái hover/focus bằng `MouseRegion` / `Focus` (tăng độ sáng viền neon mượt trong `150–200ms`, `Curves.easeOutCubic`).
   - Đảm bảo tap target tối thiểu `44x44` trên mobile web và tôn trọng `MediaQuery.padding` (safe area).

## 3. Checklist kiểm tra trước khi hoàn tất UI

- [ ] Toàn bộ widget mới/sửa đều không có góc bo tròn (`BorderRadius.zero`, không dùng `ClipRRect`, `CircleAvatar`, `StadiumBorder`).
- [ ] Giao diện mặc định hiển thị ở Dark mode; text và icon đọc rõ trên nền kính.
- [ ] Không lạm dụng `BackdropFilter` trong item của `ListView`/`GridView` dài.
- [ ] Viền neon chỉ nhấn vào interactive/active state, không làm chói toàn màn hình.
- [ ] Chạy `flutter analyze` và `flutter test` (kèm golden/widget test cho component mới) đều xanh.

