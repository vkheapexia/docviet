---
name: docviet-ui-design
description: >-
  Use this skill when designing or implementing any Flutter UI, ThemeData,
  shared design-system widgets, pages, dialogs, or reader HUD in DocViet.
  Enforces Apple HIG Liquid Glass & visionOS Spatial UI standards: Dark smoked
  glass, Pure White Monochrome interactive accents, concentric superellipse
  geometry, detached pill ornaments, directional specular rim lighting, and
  strict separation between glass chrome and content platters. Kích hoạt khi
  thiết kế giao diện, theme, component hoặc màn hình Flutter cho DocViet.
---

# DocViet UI Design System (Apple Liquid Glass · visionOS Spatial UI · Pure White Monochrome)

Quy chuẩn giao diện bắt buộc cho toàn bộ `frontend/` (Flutter Web/PWA & Mobile), xây dựng theo **Apple Human Interface Guidelines — Liquid Glass & visionOS Spatial Design**. Mọi widget dùng chung đặt tại `lib/core/widgets/`, cấu hình theme đặt tại `lib/app/theme/`.

## 1. Sáu nguyên tắc cốt lõi

1. **Dark Smoked Glass & Pure White Monochrome (visionOS thuần):**
   - Giao diện mặc định ở tông Dark (`ThemeMode.dark`) trên nền **Ambient Warm Obsidian Backdrop** có quầng sáng ấm khuếch tán mềm phía sau để lớp kính mờ có nguồn sáng thật để khúc xạ.
   - Chữ và icon trên kính dùng thang trắng độ tương phản cao (`white @ 95%`, `white @ 64%`, `white @ 42%`, đảm bảo WCAG AA `>= 4.5:1`).
   - Trạng thái active, CTA chính và tab đang chọn trên ornament dùng **Pure White Monochrome** (nền trắng thuần `#FFFFFF` kết hợp chữ/icon đen obsidian `#0E0D0C` và quầng sáng trắng mềm) thay vì màu neon sặc sỡ. Nhờ chrome kính trung tính, **ảnh bìa truyện và tranh minh họa** luôn là điểm nhấn màu sắc rực rỡ nhất.
   - Màu ngữ nghĩa (`success`, `warning`, `danger`) chỉ dùng tiết chế cho trạng thái hệ thống, cảnh báo `Mature18Plus` hoặc báo lỗi.
2. **Concentricity & Continuous Curvature (Đường cong đồng tâm & Capsule):**
   - Toàn bộ bề mặt dùng đường cong liên tục (**Superellipse / Squircle** qua `ClipRSuperellipse` / `RoundedSuperellipseBorder`) và **Capsule (`StadiumBorder`) / Circle** cho nút bấm, thanh công cụ nổi, avatar, chip.
   - Áp dụng quy luật bán kính đồng tâm: $R_{\text{inner}} = \max(8, R_{\text{outer}} - \text{padding})$:
     - Cửa sổ chính (`Window`): `28px`
     - Platter bên trong (`Platter`): `20px`
     - Thẻ con (`Card`): `16px`
     - Ô nhập / điều khiển nhỏ (`Control`): `12px` – `14px`
     - Thanh ornament, nút bấm chính, badge, chip (`Pill`): `999px` (capsule / hình tròn)
3. **Spatial Layout & Detached Ornaments (Không gian đa lớp & Thanh nổi tách rời):**
   - Phân tầng trục Z rõ ràng: `Ambient Backdrop` → `Primary Liquid Glass Window` → `Inner Tonal Platters` → `Detached Floating Pill Ornaments` → `Modal Glass Dialog / Sheet`.
   - **Desktop Web (`>= 840px`):** Thanh **Top Floating Pill Ornament** lơ lửng phía trên và thanh **Left Floating Vertical Pill Ornament** (gồm các nút icon tròn không viền) tách rời bên trái cửa sổ kính trung tâm.
   - **Mobile Web / PWA (`< 840px`):** Top Glass Bar gọn nhẹ + **Bottom Floating Pill Ornament** tôn trọng `MediaQuery.padding` (safe area).
4. **No "Glass on Glass" (Không xếp kính blur chồng kính blur):**
   - Theo Apple HIG và giới hạn hiệu năng Flutter Web/PWA, chỉ tối đa **2–3 bề mặt nổi tầng ngoài** dùng `BackdropFilter(ImageFilter.blur)`: *Primary Spatial Window*, *Top Floating Ornament*, *Side/Bottom Floating Ornament* (và *Modal Dialog* khi mở).
   - Tuyệt đối **không đặt `BackdropFilter` bên trong các thẻ con, `ListView`, `GridView`** hay lồng kính mờ trong kính mờ. Mọi khối nội dung bên trong cửa sổ dùng **`SpatialPlatter`** bán trong suốt không blur:
     - `SpatialPlatterTone.elevated`: `white @ 8–10%` (khối thông tin, KPI, thẻ nổi nhẹ).
     - `SpatialPlatterTone.recessed`: `black @ 24–30%` (vùng biểu đồ, danh sách truyện, ô nhập liệu lõm sâu).
5. **Directional Specular Rim Lighting (Viền ánh sáng khúc xạ tự nhiên):**
   - Cửa sổ kính và các ornament sử dụng viền mảnh `1px–1.25px` vẽ bằng `CustomPainter` với gradient định hướng (sáng nhẹ góc trên-trái `white @ 36%`, dịu dần thân kính `white @ 8%`, hồi nhẹ góc dưới-phải `white @ 16%`) kèm bóng đổ ambient mềm, rộng.
   - Trên ornament, nút icon không cần viền cứng khi tĩnh (borderless); chỉ nâng luminance (`white @ 14–20%`) mượt trong `180ms` (`Curves.easeOutCubic`) khi hover/focus, hoặc chuyển sang **Pure White Pill** khi active.
6. **Accessibility & Bảo vệ trải nghiệm Đọc truyện (`features/reader/`):**
   - Hỗ trợ **Reduce Motion** (`MediaQuery.disableAnimationsOf(context)`) và **Reduce Transparency** (fallback sang bề mặt tối đặc độ tương phản cao).
   - Tap target tối thiểu `44×44` (khuyến nghị `48×48` cho nút tròn trên ornament).
   - **Chapter Reader:** Khung đọc trang truyện (`PageView` ảnh/text/embed) bắt buộc dùng nền tối trung tính thuần (`#0A0A0B`) để **không làm sai màu tranh** hoặc ảnh hưởng bộ lọc B&W; chỉ thanh điều khiển đọc nổi (*Floating Reader Ornament*) dùng `LiquidGlassSurface` và ẩn/hiện khi chạm.

## 2. Quy trình áp dụng khi tạo UI / Feature

1. **Kiểm tra Theme & Tokens trước:**
   - Đọc bảng màu, bán kính đồng tâm và code mẫu tại [design-tokens.md](./references/design-tokens.md).
   - Luôn dùng semantic token từ `ThemeExtension` (`context.dvColors`, `context.dvGlass`), không hardcode mã màu trong page/widget.
2. **Tái sử dụng Primitives tại `lib/core/widgets/`:**
   - Tầng ngoài (blur): `LiquidGlassSurface` (Window, Ornaments, Modal).
   - Tầng trong cửa sổ (no blur): `SpatialPlatter` (`elevated` / `recessed`).
   - Điều khiển tương tác: `GlassButton` (capsule `primary`/`glass`/`ghost`), `GlassIconButton` (tròn `44–48px`), `GlassTextField`, `GlassDialog`.
   - Khung ứng dụng: `AppShellScaffold` (Ambient backdrop + Detached Ornaments + Centered Glass Window).
3. **Hiệu năng Web/PWA:**
   - Bọc nền Ambient Backdrop trong `RepaintBoundary`.
   - Không tạo thêm `BackdropFilter` trong item của grid/list cuộn dài.

## 3. Checklist kiểm tra trước khi hoàn tất UI

- [ ] Giao diện tuân thủ Dark Smoked Glass & **Pure White Monochrome** cho active/CTA; không dùng viền neon gắt hay góc vuông `0px` cứng.
- [ ] Hình học đồng tâm (Superellipse `28 → 20 → 16 → 12`, Capsule/Circle cho nút & ornament).
- [ ] Không vi phạm **Glass on Glass**: không đặt `BackdropFilter` lồng trong `LiquidGlassSurface` hoặc trong item của `ListView`/`GridView`.
- [ ] Chữ trắng/xám đọc rõ trên kính (WCAG AA `>= 4.5:1`); tap target tối thiểu `44×44`; tôn trọng `SafeArea` và `disableAnimationsOf`.
- [ ] Chạy `dart format`, `flutter analyze` và `flutter test` đều xanh.
