import 'package:docviet_frontend/app/app.dart';
import 'package:docviet_frontend/app/router/skeleton_pages.dart';
import 'package:docviet_frontend/core/widgets/liquid_glass_surface.dart';
import 'package:docviet_frontend/core/widgets/spatial_platter.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets(
    'DocVietApp boots in Dark Liquid Glass mode without nesting glass blurs',
    (tester) async {
      await tester.pumpWidget(const ProviderScope(child: DocVietApp()));
      await tester.pumpAndSettle();

      final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
      expect(app.themeMode, equals(ThemeMode.dark));
      expect(find.byType(HomeSkeletonPage), findsOneWidget);
      expect(find.byType(LiquidGlassSurface), findsWidgets);
      expect(find.byType(SpatialPlatter), findsWidgets);

      // Apple HIG & Web perf budget: at most 3 outer BackdropFilters
      // (Top ornament + Side/Bottom ornament + Main window).
      final blurCount =
          tester.widgetList<BackdropFilter>(find.byType(BackdropFilter)).length;
      expect(blurCount, lessThanOrEqualTo(3));
    },
  );
}
