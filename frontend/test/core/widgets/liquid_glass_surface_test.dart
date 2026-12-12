import 'package:docviet_frontend/app/theme/app_theme.dart';
import 'package:docviet_frontend/core/widgets/liquid_glass_surface.dart';
import 'package:docviet_frontend/core/widgets/spatial_platter.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('LiquidGlassSurface', () {
    testWidgets('uses ClipRSuperellipse and BackdropFilter by default', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.dark(),
          home: const Scaffold(
            body: LiquidGlassSurface(child: Text('Spatial Window')),
          ),
        ),
      );

      expect(find.text('Spatial Window'), findsOneWidget);
      expect(find.byType(ClipRSuperellipse), findsOneWidget);
      expect(find.byType(BackdropFilter), findsOneWidget);
    });

    testWidgets('omits BackdropFilter when reduceTransparency is enabled', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.dark(),
          home: const Scaffold(
            body: LiquidGlassSurface.pill(
              reduceTransparency: true,
              child: Text('Accessible Pill'),
            ),
          ),
        ),
      );

      expect(find.text('Accessible Pill'), findsOneWidget);
      expect(find.byType(ClipRSuperellipse), findsOneWidget);
      expect(find.byType(BackdropFilter), findsNothing);
    });
  });

  group('SpatialPlatter', () {
    testWidgets('never uses BackdropFilter (No Glass on Glass)', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.dark(),
          home: const Scaffold(
            body: Column(
              children: <Widget>[
                SpatialPlatter(child: Text('Elevated')),
                SpatialPlatter(
                  tone: SpatialPlatterTone.recessed,
                  child: Text('Recessed'),
                ),
              ],
            ),
          ),
        ),
      );

      expect(find.text('Elevated'), findsOneWidget);
      expect(find.text('Recessed'), findsOneWidget);
      expect(find.byType(BackdropFilter), findsNothing);
    });
  });
}
