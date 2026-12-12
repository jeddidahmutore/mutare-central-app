import 'package:ezc_app/app.dart';
import 'package:ezc_app/data/demo_repository.dart';
import 'package:ezc_app/screens/hymns_screen.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  // Phone-sized screen (360 x 800) so every home tile is visible.
  Future<void> pumpApp(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(EzcApp(repository: DemoRepository()));
  }

  testWidgets('home shows all sections in demo mode', (tester) async {
    await pumpApp(tester);
    for (final label in ['Hymnal', 'Bible', 'Notes', 'Announcements', 'Giving', 'Projects', 'Jobs', 'Videos']) {
      expect(find.text(label), findsOneWidget);
    }
    expect(find.text('Demo mode'), findsOneWidget);
  });

  testWidgets('hymn search filters by title', (tester) async {
    await pumpApp(tester);
    await tester.tap(find.text('Hymnal'));
    await tester.pumpAndSettle();
    expect(find.text('Amazing Grace'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'blessed');
    await tester.pumpAndSettle();
    expect(find.text('Blessed Assurance'), findsOneWidget);
    expect(find.text('Amazing Grace'), findsNothing);
    expect(find.byType(HymnsScreen), findsOneWidget);
  });

  testWidgets('notes can be created and listed', (tester) async {
    await pumpApp(tester);
    await tester.tap(find.text('Notes'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('New note'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, 'Sabbath sermon');
    await tester.enterText(find.byType(TextField).last, 'Psalm 23 reflections');
    await tester.tap(find.byTooltip('Save'));
    await tester.pumpAndSettle();
    expect(find.text('Sabbath sermon'), findsOneWidget);
  });

  testWidgets('every section screen opens without errors', (tester) async {
    await pumpApp(tester);
    for (final label in ['Bible', 'Announcements', 'Giving', 'Projects', 'Jobs', 'Videos']) {
      await tester.tap(find.text(label));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      tester.state<NavigatorState>(find.byType(Navigator)).pop();
      await tester.pumpAndSettle();
    }
  });
}
