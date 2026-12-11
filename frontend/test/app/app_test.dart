import 'package:docviet_frontend/app/app.dart';
import 'package:docviet_frontend/app/router/skeleton_pages.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets(
    'DocVietApp boots in Dark mode on Home with zero rounded clip widgets',
    (tester) async {
      await tester.pumpWidget(const ProviderScope(child: DocVietApp()));
      await tester.pumpAndSettle();

      final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
      expect(app.themeMode, equals(ThemeMode.dark));
      expect(find.byType(HomeSkeletonPage), findsOneWidget);
      expect(find.byType(ClipRRect), findsNothing);
      expect(find.byType(CircleAvatar), findsNothing);
    },
  );
}
