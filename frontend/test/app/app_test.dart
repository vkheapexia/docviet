import 'package:docviet_frontend/app/app.dart';
import 'package:docviet_frontend/app/router/skeleton_pages.dart';
import 'package:docviet_frontend/core/widgets/app_shell_scaffold.dart';
import 'package:docviet_frontend/core/widgets/liquid_glass_surface.dart';
import 'package:docviet_frontend/core/widgets/spatial_platter.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('DocVietApp edge-to-edge Liquid Glass layout', () {
    testWidgets(
      'fills 1920x1080 desktop viewport edge-to-edge with left-anchored glass sidebar',
      (tester) async {
        tester.view.physicalSize = const Size(1920, 1080);
        tester.view.devicePixelRatio = 1;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        await tester.pumpWidget(const ProviderScope(child: DocVietApp()));
        await tester.pumpAndSettle();

        final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
        expect(app.themeMode, equals(ThemeMode.dark));
        expect(find.byType(HomeSkeletonPage), findsOneWidget);
        expect(find.byType(SpatialPlatter), findsWidgets);

        // Content fills full 1920px width edge-to-edge (no dead side voids).
        final homeRect = tester.getRect(find.byType(HomeSkeletonPage));
        expect(homeRect.left, equals(0));
        expect(homeRect.width, equals(1920));

        // Floating glass sidebar is anchored cleanly near left viewport edge.
        final sidebarRect = tester.getRect(
          find.byType(LiquidGlassSurface).first,
        );
        expect(sidebarRect.left, equals(AppShellScaffold.sidebarOuterInset));
        expect(
          sidebarRect.width,
          equals(AppShellScaffold.expandedSidebarWidth),
        );

        // Live EN <-> VI switching updates sidebar & page strings cleanly.
        expect(find.text('Home'), findsOneWidget);
        expect(find.text('Top Weekly'), findsOneWidget);
        await tester.tap(find.byKey(const Key('locale_option_vi')));
        await tester.pumpAndSettle();
        expect(find.text('Trang chủ'), findsOneWidget);
        expect(find.text('Nổi bật tuần này'), findsOneWidget);

        await tester.tap(find.byKey(const Key('locale_option_en')));
        await tester.pumpAndSettle();
        expect(find.text('Home'), findsOneWidget);

        // Collapse toggle shrinks sidebar cleanly to compact icon rail.
        await tester.tap(find.byIcon(Icons.chevron_left_rounded));
        await tester.pumpAndSettle();
        final collapsedRect = tester.getRect(
          find.byType(LiquidGlassSurface).first,
        );
        expect(
          collapsedRect.width,
          equals(AppShellScaffold.collapsedSidebarWidth),
        );

        // Apple HIG & Web perf budget: max 3 floating Liquid Glass blurs.
        final blurCount = tester
            .widgetList<BackdropFilter>(find.byType(BackdropFilter))
            .length;
        expect(blurCount, lessThanOrEqualTo(3));
      },
    );

    testWidgets(
      'renders 390x844 mobile layout cleanly with max 2 floating glass bars',
      (tester) async {
        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        await tester.pumpWidget(const ProviderScope(child: DocVietApp()));
        await tester.pumpAndSettle();

        expect(find.byType(HomeSkeletonPage), findsOneWidget);
        final homeRect = tester.getRect(find.byType(HomeSkeletonPage));
        expect(homeRect.width, equals(390));

        final blurCount = tester
            .widgetList<BackdropFilter>(find.byType(BackdropFilter))
            .length;
        expect(blurCount, lessThanOrEqualTo(2));

        // Compact mobile language toggle switches EN <-> VI with zero overflow.
        expect(find.text('EN'), findsOneWidget);
        await tester.tap(find.byKey(const Key('locale_switcher_compact')));
        await tester.pumpAndSettle();
        expect(find.text('VI'), findsOneWidget);
        expect(find.text('Nổi bật tuần này'), findsOneWidget);
      },
    );
  });
}
