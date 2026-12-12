# DocViet Design Tokens & Flutter Patterns (Apple Liquid Glass · Edge-to-Edge Spatial Web)

Tài liệu tham khảo nhanh cho `lib/app/theme/` và `lib/core/widgets/`.

## 1. Bảng màu chuẩn (Dark Smoked Glass · Pure White Monochrome)

| Nhóm | Token | Giá trị | Dùng cho |
| :--- | :--- | :--- | :--- |
| Canvas | `bgCanvas` | `#0B0A09` | Nền gốc toàn app (obsidian ấm sâu) |
| Reader Canvas | `bgReaderCanvas` | `#0A0A0B` | Nền đọc truyện trung tính (không lệch màu tranh/B&W) |
| Ambient Warm | `ambientWarm` | `#D48C4E` @ `28%` | Ánh sáng ấm nền Hero để sidebar/topbar kính khúc xạ |
| Ambient Amber | `ambientAmber` | `#8F5528` @ `22%` | Tầng sáng phụ tạo chiều sâu |
| Ambient Cool | `ambientCool` | `#233348` @ `24%` | Bóng tối lạnh cân bằng tương phản |
| Primary Accent | `accentPrimary` | `#FFFFFF` | Pure White Monochrome: CTA chính, active pill, focus ring |
| On Primary Accent | `onAccentPrimary` | `#0E0D0C` | Chữ / icon đặt trên nền Pure White |
| Platter Elevated | `platterElevated` | `#FFFFFF` @ `8%` | Thẻ nội dung / card nổi nhẹ trên canvas (no blur) |
| Platter Recessed | `platterRecessed` | `#000000` @ `28%` | Khối nền lõm, thanh trạng thái, ô input (no blur) |
| Control Fill | `controlFill` | `#FFFFFF` @ `13%` | Nút tròn / capsule glass ở trạng thái tĩnh |
| Control Hover | `controlHover` | `#FFFFFF` @ `22%` | Hover / focus trên kính |
| Hairline Border | `borderSubtle` | `#FFFFFF` @ `11%` | Viền phân tách siêu mảnh cho platter |
| Text Primary | `textPrimary` | `#FFFFFF` @ `95%` | Tiêu đề, nội dung chính (vibrancy cao) |
| Text Secondary | `textSecondary` | `#FFFFFF` @ `64%` | Mô tả, metadata, nhãn phụ |
| Text Muted | `textMuted` | `#FFFFFF` @ `42%` | Placeholder, timestamp |
| Semantic Success | `semanticSuccess` | `#4ADE80` | Trạng thái Published / Online |
| Semantic Warning | `semanticWarning` | `#FBBF24` | Trạng thái Draft / Cảnh báo nhẹ |
| Semantic Danger | `semanticDanger` | `#FF5C77` | Lỗi, Ban, cảnh báo `Mature18Plus` |

## 2. Hệ hình học đồng tâm & Layout Breakpoints

Công thức Apple HIG: $R_{\text{inner}} = \max(8, R_{\text{outer}} - \text{padding})$.

| Tầng | Token | Giá trị | Hình dạng / Ghi chú |
| :--- | :--- | :---: | :--- |
| Floating Sidebar / Modal | `radiusWindow` | `24–28px` | `ClipRSuperellipse` / `RoundedSuperellipseBorder` |
| Hero / Large Platter | `radiusPlatter` | `20px` | `RoundedSuperellipseBorder` |
| Story Cover / Card | `radiusCard` | `16px` | `RoundedSuperellipseBorder` |
| Input / Compact Control | `radiusControl` | `14px` | `RoundedSuperellipseBorder` |
| Toolbars, Buttons, Chips, Docks | `radiusPill` | `999px` | `StadiumBorder` / `CircleBorder` |

### Adaptive Layout Rules (Apple HIG + Responsive Web)

| Viewport | Điều hướng (Floating Glass Layer) | Vùng nội dung (Content Layer) |
| :--- | :--- | :--- |
| **Desktop (`>= 900px`)** | Floating Left Sidebar bám mép trái (`16px` inset, rộng `236px` mở rộng / `76px` thu gọn) + Floating Top Controls (`top: 16px`) | Tràn **100% viewport** phía sau kính; nội dung lưới truyện giãn số cột tự động (`maxCrossAxisExtent: 230`), chỉ text/form giới hạn `readableContentGuide` (`560–720px`). |
| **Mobile / Compact (`< 900px`)** | Floating Top Compact Bar + Bottom Floating Pill Dock (`SafeArea`) | Tràn 100% chiều rộng, padding ngang `16px`, grid 2 cột. |

## 3. Token vật lý kính (`DocVietGlass`)

| Token | Giá trị | Ghi chú |
| :--- | :--- | :--- |
| `windowBlurSigma` | `28.0` | Độ mờ Gaussian cho Floating Sidebar & Modal |
| `ornamentBlurSigma` | `24.0` | Độ mờ cho Floating Top Bar, Bottom Dock & Reader HUD |
| `windowTintTop` | `#2B2724` @ `54%` | Lớp smoked glass phía trên |
| `windowTintBottom` | `#161413` @ `66%` | Lớp smoked glass phía dưới |
| `ornamentTintTop` | `#262321` @ `62%` | Lớp kính nổi cho toolbar/dock |
| `specularTopLeft` | `#FFFFFF` @ `38%` | Viền ánh sáng định hướng góc trên-trái |
| `specularMid` | `#FFFFFF` @ `8%` | Chuyển mượt quanh thân kính |
| `specularBottomRight` | `#FFFFFF` @ `18%` | Ánh sáng phản xạ phụ góc đối diện |
| `solidFallbackTop` | `#23201E` | Nền đặc khi bật `reduceTransparency` |
