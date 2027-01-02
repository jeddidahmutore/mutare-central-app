import 'package:ezc_app/app.dart';
import 'package:ezc_app/data/demo_repository.dart';
import 'package:ezc_app/data/models.dart';
import 'package:ezc_app/data/sample_data.dart';
import 'package:ezc_app/screens/home_screen.dart';
import 'package:ezc_app/services/hymnal_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  // ---- Pure logic ----

  group('lastSabbath', () {
    test('a Saturday is its own Sabbath', () {
      expect(lastSabbath(DateTime(2027, 1, 2, 15)), DateTime(2027, 1, 2));
    });
    test('mid-week goes back to the Saturday before', () {
      expect(lastSabbath(DateTime(2027, 1, 6)), DateTime(2027, 1, 2));
      expect(lastSabbath(DateTime(2027, 1, 1)), DateTime(2026, 12, 26));
    });
  });

  group('attendance summaries', () {
    const a = Member(id: 'a', name: 'Anesu');
    const b = Member(id: 'b', name: 'Batsirai');
    const v = Member(id: 'v', name: 'Guest', status: 'visitor');
    const gone = Member(id: 'g', name: 'Gone', status: 'transferred');
    AttendanceRecord day(int d, Set<String> ids) =>
        AttendanceRecord(date: DateTime(2027, 1, d), present: ids);
    // Four Sabbaths, given out of order on purpose.
    final records = [
      day(16, {'a'}),
      day(2, {'a', 'b', 'v'}),
      day(23, {'a'}),
      day(9, {'a'}),
    ];

    test('counts Sabbaths attended and the current absence', () {
      final s = {
        for (final x in summarizeAttendance([a, b, v, gone], records))
          x.member.id: x,
      };
      expect(s.keys, unorderedEquals(['a', 'b', 'v'])); // transferred left out
      expect(s['a']!.attended, 4);
      expect(s['a']!.missedInRow, 0);
      expect(s['b']!.attended, 1);
      expect(s['b']!.missedInRow, 3);
      expect(s['b']!.lastSeen, DateTime(2027, 1, 2));
    });

    test('missing lists members away 3+ weeks, not visitors', () {
      final missing = missingMembers([a, b, v], records);
      expect(missing.map((s) => s.member.id), ['b']);
      expect(missingMembers([a, b, v], records, weeks: 4), isEmpty);
    });

    test('Sabbaths before someone joined do not count against them', () {
      final newcomer = Member(
        id: 'n',
        name: 'New',
        joinedOn: DateTime(2027, 1, 20),
      );
      final s = summarizeAttendance([newcomer], records).single;
      expect(s.missedInRow, 1); // only 23 January
    });
  });

  group('records and roles', () {
    test('attendance record round-trips by date', () {
      final r = AttendanceRecord(
        date: DateTime(2027, 1, 2),
        present: {'m2', 'm1'},
        visitors: 3,
      );
      expect(r.id, '2027-01-02');
      expect(r.total, 5);
      final back = AttendanceRecord.fromMap(r.id, r.toMap());
      expect(back.present, {'m1', 'm2'});
      expect(back.visitors, 3);
      expect(back.date, DateTime(2027, 1, 2));
    });

    test('member round-trips and makes initials', () {
      final m = Member(
        id: 'x',
        name: 'Rumbidzai  Chitepo',
        phone: '0972000000',
        gender: 'F',
        baptised: true,
        birthDate: DateTime(1990, 5, 4),
      );
      final back = Member.fromMap('x', m.toMap());
      expect(back.name, m.name);
      expect(back.baptised, isTrue);
      expect(back.birthDate, DateTime(1990, 5, 4));
      expect(m.initials, 'RC');
    });

    test('each role opens only its own parts', () {
      expect(AdminAccess.forRole('pastor').areas, AdminArea.values.toSet());
      final clerk = AdminAccess.forRole('clerk');
      expect(clerk.can(AdminArea.register), isTrue);
      expect(clerk.can(AdminArea.shop), isFalse);
      final treasurer = AdminAccess.forRole('treasurer');
      expect(treasurer.can(AdminArea.register), isFalse);
      expect(treasurer.can(AdminArea.shop), isTrue);
      expect(AdminAccess.forRole('media').can(AdminArea.videos), isTrue);
      expect(AdminAccess.forRole('someone').signedIn, isFalse);
    });
  });

  group('quarterly', () {
    test('picks the quarter for the date', () {
      expect(quarterlyFor(DateTime(2026, 11, 1)).title, 'The Gift of Prophecy');
      expect(
        quarterlyFor(DateTime(2027, 1, 1)).title,
        'Great Apocalyptic Prophecies',
      );
      final q = quarterlyFor(DateTime(2027, 2, 10));
      expect(q.weeks, hasLength(13));
      expect(q.weeks[q.weekIndexFor(DateTime(2027, 2, 10))].number, 7);
      expect(
        q.weeks.first.url,
        'https://www.ssnet.org/lessons/27a/27aless01.html',
      );
    });
  });

  // ---- Screens ----

  Future<DemoRepository> pumpApp(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    carouselAutoAdvance = false;
    await tester.runAsync(HymnalService.load);
    await tester.runAsync(() => HymnalService.book('sdah'));
    final repo = DemoRepository();
    await tester.pumpWidget(EzcApp(repository: repo));
    await tester.pumpAndSettle();
    return repo;
  }

  Finder pageList() => find
      .descendant(
        of: find.byType(ListView).last,
        matching: find.byType(Scrollable),
      )
      .first;

  Future<void> tapOn(WidgetTester tester, Finder finder) async {
    await tester.scrollUntilVisible(finder, 200, scrollable: pageList());
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Future<void> signInAs(WidgetTester tester, String role) async {
    tester
        .state<NavigatorState>(find.byType(Navigator).first)
        .pushNamed('/admin');
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('admin-email')), '$role@demo');
    await tester.enterText(
      find.byKey(const Key('admin-password')),
      DemoRepository.demoAdminPassword,
    );
    await tapOn(tester, find.text('Sign in'));
  }

  testWidgets('treasurer does not see the register', (tester) async {
    await pumpApp(tester);
    await signInAs(tester, 'treasurer');
    expect(find.text('Signed in as Treasurer'), findsOneWidget);
    expect(find.text('Orders'), findsOneWidget);
    expect(find.text('Register'), findsNothing);
    expect(find.text('Attendance'), findsNothing);
    expect(find.text('Videos'), findsNothing);
  });

  testWidgets('clerk adds a member to the register', (tester) async {
    final repo = await pumpApp(tester);
    await signInAs(tester, 'clerk');
    expect(find.text('Orders'), findsNothing);
    await tapOn(tester, find.text('Register'));
    expect(find.text('Chanda Phiri'), findsOneWidget);

    await tester.tap(find.text('Add person'));
    await tester.pumpAndSettle();
    await tapOn(tester, find.byKey(const Key('member-save')));
    await tester.scrollUntilVisible(
      find.text('Enter their name'),
      -300,
      scrollable: pageList(),
    );
    expect(find.text('Enter their name'), findsOneWidget);

    await tester.enterText(
      find.byKey(const Key('member-name')),
      'Anotida Kuwana',
    );
    await tester.enterText(find.byKey(const Key('member-phone')), '0979111222');
    await tester.enterText(find.byKey(const Key('member-group')), 'Youth');
    await tapOn(tester, find.byKey(const Key('member-save')));

    final members = await tester.runAsync(() => repo.members().first);
    final added = members!.singleWhere((m) => m.name == 'Anotida Kuwana');
    expect(added.phone, '0979111222');
    expect(added.group, 'Youth');
    expect(added.status, 'member');

    await tester.enterText(find.byKey(const Key('member-search')), 'anotida');
    await tester.pumpAndSettle();
    expect(find.text('Anotida Kuwana'), findsOneWidget);
    expect(find.text('Chanda Phiri'), findsNothing);
  });

  testWidgets('clerk marks attendance for Sabbath', (tester) async {
    final repo = await pumpApp(tester);
    await signInAs(tester, 'clerk');
    await tapOn(tester, find.text('Attendance'));

    // The latest sample Sabbath is already saved: tick everyone, clear
    // everyone, then tick two people and add a visitor.
    await tapOn(tester, find.text('Tick all'));
    await tapOn(tester, find.text('Clear all'));
    await tapOn(tester, find.text('Bwalya Mwansa'));
    await tapOn(tester, find.text('Chanda Phiri'));
    await tester.scrollUntilVisible(
      find.byTooltip('One more visitor'),
      -200,
      scrollable: pageList(),
    );
    await tester.tap(find.byTooltip('One more visitor'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('attendance-save')));
    await tester.pumpAndSettle();

    final saved = (await tester.runAsync(() => repo.attendance().first))!.first;
    expect(saved.date, lastSabbath(DateTime.now()));
    expect(saved.present, {'m3', 'm4'});
    expect(saved.visitors, 3); // 2 already recorded, plus one
    expect(find.text('Attendance saved'), findsOneWidget);
  });

  testWidgets('missing tab lists members who have been away', (tester) async {
    await pumpApp(tester);
    await signInAs(tester, 'clerk');
    await tapOn(tester, find.text('Attendance'));
    await tester.tap(find.text('Missing'));
    await tester.pumpAndSettle();
    expect(find.text('Mutale Chisenga'), findsOneWidget);
    expect(find.text('Mapalo Sakala'), findsOneWidget);
    expect(find.textContaining('Missed 4 Sabbaths'), findsOneWidget);
    expect(find.text('Mwila Banda'), findsNothing);

    await tester.tap(find.text('History'));
    await tester.pumpAndSettle();
    expect(find.text('Average (13 weeks)'), findsOneWidget);
  });

  testWidgets('media team posts an announcement members can read', (
    tester,
  ) async {
    await pumpApp(tester);
    await signInAs(tester, 'media');
    expect(find.text('Register'), findsNothing);
    await tapOn(tester, find.text('Announcements'));
    await tester.tap(find.text('New announcement'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const Key('ann-title')),
      'Choir practice moved',
    );
    await tester.enterText(
      find.byKey(const Key('ann-body')),
      'Choir practice is on Friday at 5 pm this week.',
    );
    await tester.tap(find.text('Pin to the top'));
    await tapOn(tester, find.byKey(const Key('ann-save')));
    expect(find.text('Choir practice moved'), findsOneWidget);

    // Leave admin; members see it first on the Announcements page.
    final nav = tester.state<NavigatorState>(find.byType(Navigator).first);
    nav.popUntil((r) => r.isFirst);
    await tester.pumpAndSettle();
    nav.pushNamed('/announcements');
    await tester.pumpAndSettle();
    expect(find.text('Choir practice moved'), findsOneWidget);
  });
}
