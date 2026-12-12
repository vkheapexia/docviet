import 'package:docviet_frontend/app/theme/app_theme.dart';
import 'package:docviet_frontend/core/widgets/glass_button.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('GlassButton', () {
    testWidgets('uses capsule shape, meets 44x44 target, and fires tap', (
      tester,
    ) async {
      var tapped = false;

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.dark(),
          home: Scaffold(
            body: Center(
              child: GlassButton(
                label: 'Continue',
                onPressed: () => tapped = true,
              ),
            ),
          ),
        ),
      );

      final size = tester.getSize(find.byType(GlassButton));
      expect(size.width, greaterThanOrEqualTo(44));
      expect(size.height, greaterThanOrEqualTo(44));

      final container = tester.widget<AnimatedContainer>(
        find.byType(AnimatedContainer),
      );
      final decoration = container.decoration! as ShapeDecoration;
      expect(decoration.shape, isA<StadiumBorder>());

      await tester.tap(find.byType(GlassButton));
      await tester.pump();
      expect(tapped, isTrue);
    });

    testWidgets('ignores taps when disabled', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.dark(),
          home: const Scaffold(
            body: Center(
              child: GlassButton(label: 'Unavailable', onPressed: null),
            ),
          ),
        ),
      );

      await tester.tap(find.byType(GlassButton));
      await tester.pump();
      expect(find.text('Unavailable'), findsOneWidget);
    });
  });

  group('GlassIconButton', () {
    testWidgets('renders circular 46x46 target with active monochrome state', (
      tester,
    ) async {
      var pressed = false;

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.dark(),
          home: Scaffold(
            body: Center(
              child: GlassIconButton(
                icon: Icons.grid_view_rounded,
                tooltip: 'Home',
                isActive: true,
                onPressed: () => pressed = true,
              ),
            ),
          ),
        ),
      );

      final size = tester.getSize(find.byType(GlassIconButton));
      expect(size.width, greaterThanOrEqualTo(44));
      expect(size.height, greaterThanOrEqualTo(44));

      final container = tester.widget<AnimatedContainer>(
        find.byType(AnimatedContainer),
      );
      final decoration = container.decoration! as ShapeDecoration;
      expect(decoration.shape, isA<CircleBorder>());

      await tester.tap(find.byType(GlassIconButton));
      await tester.pump();
      expect(pressed, isTrue);
    });
  });
}
