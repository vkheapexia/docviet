# DocViet Design Tokens & Flutter Patterns

Tài liệu tham khảo nhanh cho `lib/app/theme/` và `lib/core/widgets/`.

## 1. Bảng màu chuẩn (Dark + Neon)

| Nhóm | Token | Giá trị gợi ý | Dùng cho |
| :--- | :--- | :--- | :--- |
| Canvas | `bgCanvas` | `#06070B` | Nền gốc toàn app, reader canvas |
| Surface | `bgSurface` | `#0D1018` | Nền card tĩnh trong grid/list |
| Glass | `glassTint` | `#FFFFFF` @ `7%`–`12%` | Lớp nền bán trong suốt cho Liquid Glass |
| Glass Specular | `glassSpecular` | `#FFFFFF` @ `18%` → `0%` | Gradient phản quang cạnh trên/trái |
| Border tĩnh | `borderSubtle` | `#FFFFFF` @ `12%` | Viền hairline mặc định |
| Neon chính | `neonPrimary` | `#00F0FF` (Electric Cyan) | Focus, active tab, CTA chính, progress |
| Neon phụ | `neonSecondary` | `#C04BFF` (Neon Violet) | Badge VIP/Creator, accent phụ, gradient viền |
| Neon cảnh báo | `neonDanger` | `#FF2E63` | Lỗi, báo cáo, cảnh báo `Mature18Plus` |
| Neon thành công | `neonSuccess` | `#00F59B` | Published, trạng thái xác nhận |
| Text chính | `textPrimary` | `#F4F6FB` | Tiêu đề, nội dung chính |
| Text phụ | `textSecondary` | `#94A0B8` | Metadata, mô tả, placeholder |

## 2. Khóa `BorderRadius.zero` trong `ThemeData`

Luôn đặt shape về vuông tuyệt đối trong `ThemeData` (`lib/app/theme/app_theme.dart`):

```dart
const sharpShape = RoundedRectangleBorder(borderRadius: BorderRadius.zero);

final darkTheme = ThemeData(
  brightness: Brightness.dark,
  useMaterial3: true,
  scaffoldBackgroundColor: const Color(0xFF06070B),
  cardTheme: const CardThemeData(shape: sharpShape, elevation: 0),
  dialogTheme: const DialogThemeData(shape: sharpShape),
  bottomSheetTheme: const BottomSheetThemeData(shape: sharpShape),
  chipTheme: const ChipThemeData(shape: sharpShape),
  snackBarTheme: const SnackBarThemeData(shape: sharpShape),
  popupMenuTheme: const PopupMenuThemeData(shape: sharpShape),
  tooltipTheme: const TooltipThemeData(
    decoration: BoxDecoration(
      color: Color(0xE60D1018),
      border: Border.fromBorderSide(BorderSide(color: Color(0x6600F0FF))),
      borderRadius: BorderRadius.zero,
    ),
  ),
  elevatedButtonTheme: ElevatedButtonThemeData(
    style: ElevatedButton.styleFrom(shape: sharpShape),
  ),
  outlinedButtonTheme: OutlinedButtonThemeData(
    style: OutlinedButton.styleFrom(shape: sharpShape),
  ),
  filledButtonTheme: FilledButtonThemeData(
    style: FilledButton.styleFrom(shape: sharpShape),
  ),
  inputDecorationTheme: const InputDecorationTheme(
    border: OutlineInputBorder(borderRadius: BorderRadius.zero),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.zero,
      borderSide: BorderSide(color: Color(0x1FFFFFFF)),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.zero,
      borderSide: BorderSide(color: Color(0xFF00F0FF), width: 1.5),
    ),
  ),
);
```

## 3. Mẫu Widget `GlassPanel` (Liquid Glass + Neon Edge, 0px Radius)

```dart
class GlassPanel extends StatelessWidget {
  const GlassPanel({
    required this.child,
    super.key,
    this.enableBlur = true,
    this.isActive = false,
    this.neonColor = const Color(0xFF00F0FF),
    this.padding = const EdgeInsets.all(16),
  });

  final Widget child;
  final bool enableBlur;
  final bool isActive;
  final Color neonColor;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final borderColor =
        isActive ? neonColor : Colors.white.withValues(alpha: 0.14);

    final content = Container(
      padding: padding,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.zero,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.white.withValues(alpha: 0.12),
            Colors.white.withValues(alpha: 0.04),
          ],
        ),
        border: Border.all(
          color: borderColor,
          width: isActive ? 1.5 : 1.0,
        ),
        boxShadow: isActive
            ? [
                BoxShadow(
                  color: neonColor.withValues(alpha: 0.28),
                  blurRadius: 14,
                  spreadRadius: 0,
                ),
              ]
            : null,
      ),
      child: child,
    );

    if (!enableBlur) return content;

    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
        child: content,
      ),
    );
  }
}
```

