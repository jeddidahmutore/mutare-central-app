import 'package:ezc_app/app.dart';
import 'package:ezc_app/data/demo_repository.dart';
import 'package:ezc_app/data/models.dart';
import 'package:ezc_app/data/sample_data.dart';
import 'package:ezc_app/screens/home_screen.dart';
import 'package:ezc_app/services/hymnal_service.dart';
import 'package:ezc_app/widgets/church_nav_bar.dart';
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
    await tester.runAsync(() => HymnalService.book('sdah'));
    await tester.pumpWidget(EzcApp(repository: DemoRepository()));
    await tester.pumpAndSettle();
  }

  Future<void> open(WidgetTester tester, String route) async {
    tester.state<NavigatorState>(find.byType(Navigator).first).pushNamed(route);
    await tester.pumpAndSettle();
  }

  testWidgets('home shows header, quick links and bottom navigation', (
    tester,
  ) async {
    await pumpApp(tester);
    expect(find.text('Lusaka Central'), findsOneWidget);
    expect(find.text('VERSE OF THE DAY'), findsOneWidget);
    expect(find.text('Demo'), findsOneWidget);
    for (final label in ['Quarterly', 'Giving', 'Shop', 'Pathfinders']) {
      expect(find.text(label), findsOneWidget);
    }
    expect(find.text('News'), findsNothing);
    expect(find.byType(ChurchNavBar), findsOneWidget);
  });

  testWidgets('bottom navigation switches to the hymnal', (tester) async {
    await pumpApp(tester);
    await tester.tap(
      find.descendant(
        of: find.byType(ChurchNavBar),
        matching: find.text('Hymnal'),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('Search 695 hymns'), findsOneWidget);
    await tester.tap(find.byTooltip('More hymns'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Search 1170 hymns'), findsOneWidget);
  });

  testWidgets('hymnbook slider switches books by tap and swipe', (
    tester,
  ) async {
    await pumpApp(tester);
    await tester.runAsync(() => HymnalService.book('cis'));
    await open(tester, '/hymns');
    expect(find.textContaining('Search 695 hymns'), findsOneWidget);
    await tester.tap(find.text('Christ in Song'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Search 947 hymns'), findsOneWidget);
    await tester.fling(find.text('Christ in Song'), const Offset(-200, 0), 800);
    await tester.pumpAndSettle();
    expect(find.textContaining('Search 695 hymns'), findsOneWidget);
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
    await tester.tap(find.byTooltip('More hymns'));
    await tester.pumpAndSettle();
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
    expect(find.text(sampleQuarterly.title), findsOneWidget);
    expect(find.textContaining('Week '), findsWidgets);
    expect(find.text('Sabbath'), findsWidgets);
  });

  testWidgets('notes can be created and listed', (tester) async {
    await pumpApp(tester);
    await open(tester, '/notes');
    await tester.tap(find.text('New note').last);
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byType(TextField).at(find.byType(TextField).evaluate().length - 2),
      'Sabbath sermon',
    );
    await tester.enterText(find.byType(TextField).last, 'Psalm 23 reflections');
    await tester.tap(find.byTooltip('Save'));
    await tester.pumpAndSettle();
    expect(find.text('Sabbath sermon'), findsWidgets);
  });

  testWidgets('every section screen opens without errors', (tester) async {
    await pumpApp(tester);
    for (final route in [
      '/bible',
      '/announcements',
      '/giving',
      '/projects',
      '/jobs',
      '/videos',
      '/quarterly',
      '/hymns',
      '/notes',
      '/shop',
      '/pathfinders',
      '/egw',
    ]) {
      await open(tester, route);
      expect(tester.takeException(), isNull, reason: route);
      tester.state<NavigatorState>(find.byType(Navigator).first).pop();
      await tester.pumpAndSettle();
    }
  });

  testWidgets('bank transfer shows the bank details', (tester) async {
    await pumpApp(tester);
    await open(tester, '/giving');
    expect(find.text('Bank transfer details'), findsNothing);
    await tester.scrollUntilVisible(
      find.text('Bank transfer'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Bank transfer'));
    await tester.pumpAndSettle();
    expect(find.text('Bank transfer details'), findsOneWidget);
  });

  testWidgets('tithe and offering are given together with one total', (
    tester,
  ) async {
    await pumpApp(tester);
    await open(tester, '/giving');
    await tester.enterText(find.byKey(const ValueKey('amount-Tithe')), '300');
    await tester.scrollUntilVisible(
      find.text('Offering'),
      150,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Offering'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const ValueKey('amount-Offering')));
    await tester.enterText(
      find.byKey(const ValueKey('amount-Offering')),
      '100',
    );
    await tester.pumpAndSettle();
    final total = tester.widget<Text>(find.byKey(const ValueKey('give-total')));
    expect(total.data, contains('400'));
    expect(find.textContaining('merchant code'), findsNothing);
  });

  testWidgets('shop order can be placed for next Sabbath', (tester) async {
    await pumpApp(tester);
    await open(tester, '/shop');
    expect(find.textContaining('collect at church on Sabbath'), findsOneWidget);
    await tester.tap(find.text('Add to order').first);
    await tester.pumpAndSettle();
    expect(find.textContaining('1 in order'), findsOneWidget);
    await tester.tap(find.text('Review order'));
    await tester.pumpAndSettle();
    expect(find.text('Collect next Sabbath'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.textContaining('Place order'),
      200,
      scrollable: find
          .descendant(
            of: find.byType(ListView).last,
            matching: find.byType(Scrollable),
          )
          .first,
    );
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Full name'),
      'Mwila Banda',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Phone number'),
      '0971234567',
    );
    await tester.pumpAndSettle();
    await tester.tap(find.textContaining('Place order'));
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pumpAndSettle();
    expect(find.text('Order placed'), findsOneWidget);
  });

  test('next Sabbath is always a future Saturday', () {
    expect(
      nextSabbath(DateTime(2026, 12, 12)),
      DateTime(2026, 12, 19),
    ); // Saturday -> next week
    expect(
      nextSabbath(DateTime(2026, 12, 13)),
      DateTime(2026, 12, 19),
    ); // Sunday
    expect(
      nextSabbath(DateTime(2026, 12, 18)),
      DateTime(2026, 12, 19),
    ); // Friday
  });
}
