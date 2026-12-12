---
name: docviet-ui-design
description: >-
  Use this skill when designing or implementing any Flutter UI, ThemeData,
  shared design-system widgets, pages, dialogs, or reader HUD in DocViet.
  Enforces Apple HIG Liquid Glass & adaptive web layout standards: full-bleed
  edge-to-edge content canvas, Liquid Glass strictly on floating navigation
  and controls, Pure White Monochrome active accents, concentric superellipse
  geometry, directional specular rim lighting, and No Glass-on-Glass. Kích hoạt
  khi thiết kế giao diện, theme, component hoặc màn hình Flutter cho DocViet.
---

# DocViet UI Design System (Apple Liquid Glass · Edge-to-Edge Spatial Web · Pure White Monochrome)

Quy chuẩn giao diện bắt buộc cho toàn bộ `frontend/` (Flutter Web/PWA & Mobile), xây dựng theo **Apple Human Interface Guidelines — Adopting Liquid Glass & Adaptive Layout**. Mọi widget dùng chung đặt tại `lib/core/widgets/`, cấu hình theme đặt tại `lib/app/theme/`.

## 1. Sáu nguyên tắc bất biến

1. **Full-Bleed Edge-to-Edge Content Canvas (Nội dung tràn màn hình, không đóng hộp):**
   - Ứng dụng Web/Mobile chiếm **100% viewport**, tuyệt đối **không** bọc cả trang web vào một cửa sổ nổi chừa khoảng trống lớn hai bên, và **không** vẽ thanh địa chỉ trình duyệt giả.
   - Các vùng giàu hình ảnh (Hero Banner, danh sách bìa truyện Discovery/Home/All-Stories) tràn mượt sang hai bên và **trải rộng ngay bên dưới** lớp điều hướng Liquid Glass nổi để tạo hiệu ứng khúc xạ kính thật khi cuộn.
   - Lưới thẻ truyện tự thích ứng số cột theo chiều rộng màn hình (`maxCrossAxisExtent`), tránh khoảng trống chết trên màn hình `1440px`–`1920px+`. Chỉ các khối văn bản dài, form đăng nhập, cài đặt mới giới hạn theo **Readable Content Width** (`560–720px`).
2. **Liquid Glass CHỈ dành cho lớp Điều hướng & Điều khiển nổi (Functional Layer):**
   - Áp dụng `LiquidGlassSurface` (`BackdropFilter` + Directional Specular Rim) duy nhất cho tầng kiểm soát nổi phía trên nội dung:
     - **Desktop Web (`>= 900px`):** **Floating Liquid Glass Sidebar** bám sát mép trái (`16px` inset, rộng `236px` có nhãn đầy đủ và nút thu gọn thành rail `76px`) + **Floating Top Glass Controls** (tìm kiếm/hành động nổi gọn phía trên bên phải).
     - **Mobile Web / PWA (`< 900px`):** Top Glass Bar gọn + **Bottom Floating Pill Dock** tôn trọng `SafeArea`.
     - **Chapter Reader & Modals:** Floating Reader HUD (tự ẩn khi chạm) và Modal Dialog / Sheet.
   - **Cấm "Glass on Glass":** Không bao giờ đặt `BackdropFilter` bên trong các thẻ truyện, `ListView`, `GridView`, hoặc lồng kính mờ trong kính mờ. Mọi khối nội dung dùng **`SpatialPlatter`** (`elevated` / `recessed`, không blur) để giữ rõ phân cấp thị giác và đạt 60fps trên Web.
3. **Dark Smoked Glass & Pure White Monochrome (visionOS thuần):**
   - Nền mặc định `ThemeMode.dark` (`#0B0A09` warm obsidian).
   - Chữ và icon trên kính dùng thang trắng độ tương phản cao (`white @ 95%`, `white @ 64%`, `white @ 42%`, WCAG AA `>= 4.5:1`).
   - Trạng thái active, tab đang chọn và CTA chính dùng **Pure White Monochrome** (`#FFFFFF` với chữ/icon đen `#0E0D0C` và bóng sáng trắng mềm) để **ảnh bìa truyện và tranh minh họa** luôn là tâm điểm màu sắc.
   - Màu ngữ nghĩa (`success`, `warning`, `danger`) chỉ dùng cho trạng thái hệ thống, báo lỗi và nhãn `Mature18Plus`.
4. **Concentricity & Continuous Curvature (Đường cong đồng tâm & Capsule):**
   - Sử dụng `ClipRSuperellipse` / `RoundedSuperellipseBorder` theo công thức đồng tâm $R_{\text{inner}} = \max(8, R_{\text{outer}} - \text{padding})$:
     - Floating Sidebar / Modal (`Window/Panel`): `24–28px`
     - Platter / Banner (`Platter`): `20px`
     - Story Card / Sub-card (`Card`): `16px`
     - Input / Compact Control (`Control`): `14px`
     - Pill Toolbar, Buttons, Chips, Badges (`Pill`): `999px` (`StadiumBorder` / `CircleBorder`)
5. **Directional Specular Rim Lighting (Viền ánh sáng khúc xạ tinh tế):**
   - Lớp `LiquidGlassSurface` vẽ viền mảnh `1–1.15px` bằng `CustomPainter` gradient định hướng (sáng nhẹ góc trên-trái `white @ 36%`, tan mượt qua thân kính `white @ 8%`, hồi nhẹ góc dưới-phải `white @ 18%`), kết hợp bóng đổ mềm.
   - Nút trên thanh điều hướng tĩnh là dạng borderless; hover/focus nâng luminance mượt trong `180ms` (`Curves.easeOutCubic`).
6. **Accessibility & Bảo vệ trải nghiệm Đọc truyện (`features/reader/`):**
   - Tôn trọng `MediaQuery.disableAnimationsOf(context)` (Reduce Motion) và hỗ trợ `reduceTransparency` (chuyển sang bề mặt tối đặc độ tương phản cao).
   - Tap target tối thiểu `44×44`.
   - **Chapter Reader:** Canvas đọc trang truyện dùng nền tối trung tính thuần (`#0A0A0B`) để không làm sai màu tranh hoặc ảnh hưởng bộ lọc B&W; thanh điều khiển đọc dùng Floating Liquid Glass HUD và ẩn/hiện khi chạm.

## 2. Quy trình áp dụng khi tạo UI / Feature

1. **Kiểm tra Theme & Tokens:** Đọc [design-tokens.md](./references/design-tokens.md); luôn dùng `context.dvColors` và `context.dvGlass`, không hardcode màu trong widget.
2. **Tái sử dụng Primitives tại `lib/core/widgets/`:**
   - Lớp điều hướng nổi (blur): `LiquidGlassSurface`.
   - Lớp nội dung bên dưới (no blur): `SpatialPlatter` (`elevated` / `recessed`).
   - Điều khiển tương tác: `GlassButton`, `GlassIconButton`, `GlassTextField`, `GlassDialog`.
   - Khung ứng dụng: `AppShellScaffold` (Full-bleed scrollable canvas bên dưới + Floating Glass Sidebar / Top Bar / Bottom Dock nổi phía trên).
3. **Hiệu năng Web/PWA:** Tối đa 2–3 `BackdropFilter` đang hiển thị đồng thời; không đặt `BackdropFilter` trong item của grid/list.

## 3. Checklist kiểm tra trước khi hoàn tất UI

- [ ] Nội dung tràn full-viewport hợp lý, không tạo hộp nổi chừa khoảng trống thừa hai bên trên màn hình 1440px–1920px; text/form tuân thủ `readableContentGuide`.
- [ ] `LiquidGlassSurface` chỉ xuất hiện trên thanh điều hướng nổi, toolbar nổi, reader HUD hoặc modal — không có *Glass on Glass*.
- [ ] Active/CTA theo chuẩn Pure White Monochrome; hình học đồng tâm Superellipse/Capsule.
- [ ] Kiểm thử hiển thị không overflow ở cả Desktop rộng (`1920×1080`), Laptop (`1280×800`) và Mobile (`390×844`).
- [ ] `dart format`, `flutter analyze` và `flutter test` đều xanh.
