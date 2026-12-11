import 'package:docviet_frontend/app/theme/app_theme.dart';
import 'package:docviet_frontend/core/widgets/glass_panel.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('GlassPanel', () {
    testWidgets('uses ClipRect + BackdropFilter with 0px border radius', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.dark(),
          home: const Scaffold(
            body: GlassPanel(isActive: true, child: Text('Glass Content')),
          ),
        ),
      );

      expect(find.text('Glass Content'), findsOneWidget);
      expect(find.byType(BackdropFilter), findsOneWidget);
      expect(find.byType(ClipRect), findsOneWidget);
      expect(find.byType(ClipRRect), findsNothing);

      final decoratedBox =
          tester.widgetList<DecoratedBox>(find.byType(DecoratedBox)).first;
      final decoration = decoratedBox.decoration as BoxDecoration;
      expect(decoration.borderRadius, equals(BorderRadius.zero));
      expect(decoration.boxShadow, isNotEmpty);
    });

    testWidgets('omits BackdropFilter when enableBlur is false', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.dark(),
          home: const Scaffold(
            body: GlassPanel(enableBlur: false, child: Text('List Card')),
          ),
        ),
      );

      expect(find.byType(BackdropFilter), findsNothing);
      expect(find.byType(ClipRRect), findsNothing);
    });
  });
}
