import 'package:docviet_frontend/app/theme/app_theme.dart';
import 'package:docviet_frontend/core/widgets/neon_button.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('NeonButton', () {
    testWidgets('meets 44x44 tap target, 0px radius, and triggers callback', (
      tester,
    ) async {
      var tapped = false;

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.dark(),
          home: Scaffold(
            body: Center(
              child: NeonButton(
                label: 'Action',
                onPressed: () => tapped = true,
              ),
            ),
          ),
        ),
      );

      final buttonSize = tester.getSize(find.byType(NeonButton));
      expect(buttonSize.width, greaterThanOrEqualTo(44));
      expect(buttonSize.height, greaterThanOrEqualTo(44));
      expect(find.byType(ClipRRect), findsNothing);

      final container = tester.widget<AnimatedContainer>(
        find.byType(AnimatedContainer),
      );
      final decoration = container.decoration! as BoxDecoration;
      expect(decoration.borderRadius, equals(BorderRadius.zero));

      await tester.tap(find.byType(NeonButton));
      await tester.pump();
      expect(tapped, isTrue);
    });

    testWidgets('does not invoke callback when disabled', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.dark(),
          home: const Scaffold(
            body: Center(child: NeonButton(label: 'Disabled', onPressed: null)),
          ),
        ),
      );

      await tester.tap(find.byType(NeonButton));
      await tester.pump();
      expect(find.text('Disabled'), findsOneWidget);
    });
  });
}
