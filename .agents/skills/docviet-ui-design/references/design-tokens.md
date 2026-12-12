# DocViet Design Tokens & Flutter Patterns (Apple Liquid Glass · visionOS Spatial UI)

Tài liệu tham khảo nhanh cho `lib/app/theme/` và `lib/core/widgets/`.

## 1. Bảng màu chuẩn (Dark Smoked Glass · Pure White Monochrome)

| Nhóm | Token | Giá trị | Dùng cho |
| :--- | :--- | :--- | :--- |
| Canvas | `bgCanvas` | `#0B0A09` | Nền gốc toàn app (obsidian ấm sâu) |
| Reader Canvas | `bgReaderCanvas` | `#0A0A0B` | Nền đọc truyện trung tính (không lệch màu tranh/B&W) |
| Ambient Warm | `ambientWarm` | `#D48C4E` @ `26%` | Quầng sáng ấm phía trên-giữa để kính khúc xạ |
| Ambient Amber | `ambientAmber` | `#8F5528` @ `22%` | Quầng sáng ấm góc dưới-trái |
| Ambient Cool | `ambientCool` | `#233348` @ `24%` | Chiều sâu bóng tối lạnh cân bằng góc đối diện |
| Primary Accent | `accentPrimary` | `#FFFFFF` | Pure White Monochrome: CTA chính, active pill, focus ring |
| On Primary Accent | `onAccentPrimary` | `#0E0D0C` | Chữ / icon đặt trên nền Pure White |
| Platter Elevated | `platterElevated` | `#FFFFFF` @ `9%` | Thẻ / KPI strip nổi nhẹ bên trong cửa sổ (no blur) |
| Platter Recessed | `platterRecessed` | `#000000` @ `28%` | Vùng nội dung lõm, biểu đồ, ô input (no blur) |
| Control Fill | `controlFill` | `#FFFFFF` @ `13%` | Nút tròn / capsule glass ở trạng thái tĩnh |
| Control Hover | `controlHover` | `#FFFFFF` @ `22%` | Hover / focus trên kính |
| Hairline Border | `borderSubtle` | `#FFFFFF` @ `11%` | Viền phân tách siêu mảnh cho platter |
| Text Primary | `textPrimary` | `#FFFFFF` @ `95%` | Tiêu đề, nội dung chính (vibrancy cao) |
| Text Secondary | `textSecondary` | `#FFFFFF` @ `64%` | Mô tả, metadata, nhãn phụ |
| Text Muted | `textMuted` | `#FFFFFF` @ `42%` | Placeholder, timestamp |
| Semantic Success | `semanticSuccess` | `#4ADE80` | Trạng thái Published / Online |
| Semantic Warning | `semanticWarning` | `#FBBF24` | Trạng thái Draft / Cảnh báo nhẹ |
| Semantic Danger | `semanticDanger` | `#FF5C77` | Lỗi, Ban, cảnh báo `Mature18Plus` |

## 2. Hệ hình học đồng tâm (Concentric Superellipse & Capsule)

Công thức chuẩn Apple HIG: $R_{\text{inner}} = \max(8, R_{\text{outer}} - \text{padding})$.

| Tầng | Token | Bán kính (`px`) | Hình dạng Flutter |
| :--- | :--- | :---: | :--- |
| Primary Spatial Window / Modal | `radiusWindow` | `28` | `ClipRSuperellipse` / `RoundedSuperellipseBorder` |
| Inner Platter (KPI / Card lớn) | `radiusPlatter` | `20` | `RoundedSuperellipseBorder` |
| Sub-card / Story Card | `radiusCard` | `16` | `RoundedSuperellipseBorder` |
| Input / Compact Control | `radiusControl` | `14` | `RoundedSuperellipseBorder` |
| Ornaments, Buttons, Chips, Badges | `radiusPill` | `999` | `StadiumBorder` / `CircleBorder` |

## 3. Token vật lý kính (`DocVietGlass`)

| Token | Giá trị | Ghi chú |
| :--- | :--- | :--- |
| `windowBlurSigma` | `28.0` | Độ mờ Gaussian cho Primary Window & Modal |
| `ornamentBlurSigma` | `24.0` | Độ mờ cho Top / Side / Bottom Floating Ornaments |
| `windowTintTop` | `#2B2724` @ `54%` | Lớp smoked glass phía trên bắt ánh sáng ấm |
| `windowTintBottom` | `#161413` @ `66%` | Lớp smoked glass phía dưới đầm mắt |
| `ornamentTint` | `#24211F` @ `62%` | Lớp kính nổi cho thanh công cụ rời |
| `specularTopLeft` | `#FFFFFF` @ `38%` | Viền ánh sáng mạnh nhất góc trên-trái |
| `specularMid` | `#FFFFFF` @ `8%` | Chuyển mượt quanh thân kính |
| `specularBottomRight` | `#FFFFFF` @ `18%` | Ánh sáng phản xạ phụ góc đối diện |
| `solidFallback` | `#1C1A19` | Nền đặc khi bật `reduceTransparency` |

## 4. Mẫu kiến trúc `LiquidGlassSurface` + Directional Specular Rim

```dart
class LiquidGlassSurface extends StatelessWidget {
  const LiquidGlassSurface({
    required this.child,
    super.key,
    this.borderRadius = 28,
    this.blurSigma = 28,
    this.padding = const EdgeInsets.all(20),
    this.reduceTransparency = false,
  });

  final Widget child;
  final double borderRadius;
  final double blurSigma;
  final EdgeInsetsGeometry padding;
  final bool reduceTransparency;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(borderRadius);
    final body = CustomPaint(
      foregroundPainter: _SpecularRimPainter(borderRadius: borderRadius),
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: radius,
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: reduceTransparency
                ? const [Color(0xFF1F1D1C), Color(0xFF171514)]
                : const [Color(0x8A2B2724), Color(0xA8161413)],
          ),
        ),
        child: Padding(padding: padding, child: child),
      ),
    );

    if (reduceTransparency) {
      return ClipRSuperellipse(borderRadius: radius, child: body);
    }

    return Container(
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: const [
          BoxShadow(
            color: Color(0x66000000),
            blurRadius: 40,
            offset: Offset(0, 20),
          ),
        ],
      ),
      child: ClipRSuperellipse(
        borderRadius: radius,
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: blurSigma, sigmaY: blurSigma),
          child: body,
        ),
      ),
    );
  }
}
```

## 5. Mẫu `SpatialPlatter` (Container bên trong Window — Không Blur)

Dùng cho mọi card, danh sách, KPI bar, biểu đồ bên trong `LiquidGlassSurface` để tránh xếp kính chồng kính (*No Glass on Glass*):

```dart
enum SpatialPlatterTone { elevated, recessed }

// elevated: white @ 9%, hairline white @ 11%
// recessed: black @ 28%, hairline white @ 7%
```
