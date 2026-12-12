import 'package:ezc_app/app.dart';
import 'package:ezc_app/data/demo_repository.dart';
import 'package:ezc_app/screens/home_screen.dart';
import 'package:ezc_app/services/hymnal_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  // Phone-sized screen (360 x 800).
  Future<void> pumpApp(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    carouselAutoAdvance = false;
    await tester.runAsync(HymnalService.load);
    await tester.pumpWidget(EzcApp(repository: DemoRepository()));
    await tester.pumpAndSettle();
  }

  Future<void> open(WidgetTester tester, String route) async {
    tester.state<NavigatorState>(find.byType(Navigator).first).pushNamed(route);
    await tester.pumpAndSettle();
  }

  testWidgets('home shows header, quick links and bottom navigation', (tester) async {
    await pumpApp(tester);
    expect(find.text('Mutare Central'), findsOneWidget);
    expect(find.text('VERSE OF THE DAY'), findsOneWidget);
    expect(find.text('Demo'), findsOneWidget);
    for (final label in ['Quarterly', 'Giving', 'Projects', 'Jobs']) {
      expect(find.text(label), findsOneWidget);
    }
    expect(find.text('News'), findsNothing);
    expect(find.byType(NavigationBar), findsOneWidget);
  });

  testWidgets('bottom navigation switches to the hymnal', (tester) async {
    await pumpApp(tester);
    await tester.tap(find.descendant(of: find.byType(NavigationBar), matching: find.text('Hymnal')));
    await tester.pumpAndSettle();
    expect(find.textContaining('Search 282 hymns'), findsOneWidget);
  });

  testWidgets('hymn search filters by title', (tester) async {
    await pumpApp(tester);
    await open(tester, '/hymns');
    await tester.enterText(find.byType(TextField).last, 'amazing grace');
    await tester.pumpAndSettle();
    expect(find.text('Amazing Grace'), findsOneWidget);
    expect(find.text('Abide With Me'), findsNothing);
  });

  testWidgets('swiping moves to the next hymn', (tester) async {
    await pumpApp(tester);
    await open(tester, '/hymns');
    await tester.enterText(find.byType(TextField).last, 'abide');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Abide, O Dearest Jesus'));
    await tester.pumpAndSettle();
    expect(find.text('Abide, O Dearest Jesus'), findsWidgets);
    final current = find.byType(PageView);
    await tester.fling(current, const Offset(-300, 0), 1500);
    await tester.pumpAndSettle();
    expect(find.text('Abide With Me'), findsWidgets);
    expect(find.text('Hymn 6'), findsOneWidget);
  });

  testWidgets('quarterly shows this quarter and weeks', (tester) async {
    await pumpApp(tester);
    await open(tester, '/quarterly');
    expect(find.text('The Gift of Prophecy'), findsOneWidget);
    expect(find.textContaining('Week '), findsWidgets);
    expect(find.text('Sabbath'), findsWidgets);
  });

  testWidgets('notes can be created and listed', (tester) async {
    await pumpApp(tester);
    await open(tester, '/notes');
    await tester.tap(find.text('New note').last);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).at(find.byType(TextField).evaluate().length - 2), 'Sabbath sermon');
    await tester.enterText(find.byType(TextField).last, 'Psalm 23 reflections');
    await tester.tap(find.byTooltip('Save'));
    await tester.pumpAndSettle();
    expect(find.text('Sabbath sermon'), findsWidgets);
  });

  testWidgets('every section screen opens without errors', (tester) async {
    await pumpApp(tester);
    for (final route in ['/bible', '/announcements', '/giving', '/projects', '/jobs', '/videos', '/quarterly', '/hymns', '/notes']) {
      await open(tester, route);
      expect(tester.takeException(), isNull, reason: route);
      tester.state<NavigatorState>(find.byType(Navigator).first).pop();
      await tester.pumpAndSettle();
    }
  });
}
