import 'package:ezc_app/app.dart';
import 'package:ezc_app/data/demo_repository.dart';
import 'package:ezc_app/data/models.dart';
import 'package:ezc_app/screens/admin_screen.dart';
import 'package:ezc_app/screens/home_screen.dart';
import 'package:ezc_app/services/hymnal_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  group('youtubeIdFrom', () {
    const id = 'dQw4w9WgXcQ';
    for (final link in [
      id,
      'https://youtu.be/$id',
      'https://youtu.be/$id?si=AbCdEf123',
      'https://www.youtube.com/watch?v=$id',
      'https://www.youtube.com/watch?v=$id&t=120s&list=PL123',
      'https://m.youtube.com/watch?v=$id',
      'https://music.youtube.com/watch?v=$id',
      'https://www.youtube.com/shorts/$id',
      'https://www.youtube.com/live/$id?feature=share',
      'https://www.youtube.com/embed/$id',
      'youtube.com/watch?v=$id',
      '  https://youtu.be/$id  ',
    ]) {
      test('reads "$link"', () => expect(youtubeIdFrom(link), id));
    }

    for (final bad in [
      '',
      'hello',
      'https://vimeo.com/123456',
      'https://www.youtube.com/',
      'https://www.youtube.com/@LusakaCentral',
      'https://www.youtube.com/watch?v=short',
      'https://example.com/watch?v=$id',
    ]) {
      test('rejects "$bad"', () => expect(youtubeIdFrom(bad), isNull));
    }
  });

  group('PlacedOrder', () {
    final order = ShopOrder(
      lines: const [
        OrderLine(
          item: ShopItem(
            id: 'u1',
            name: 'Pathfinder scarf',
            category: 'Uniforms',
            price: 4,
          ),
          quantity: 2,
          size: 'M',
        ),
      ],
      name: 'Tendai',
      phone: '0970000000',
      payment: 'Cash on collection',
      collectOn: DateTime(2026, 12, 19),
    );

    test('reads back what the shop writes', () {
      final p = PlacedOrder.fromMap('abcdefghijk', order.toMap());
      expect(p.name, 'Tendai');
      expect(p.total, 8);
      expect(p.status, 'received');
      expect(p.reference, 'ABCDEFGH');
      expect(p.lines.single.size, 'M');
      expect(p.lines.single.quantity, 2);
      expect(p.collectOn, DateTime(2026, 12, 19));
    });

    test('moves New, Paid, Ready, Collected', () {
      var p = PlacedOrder.fromMap('x', order.toMap());
      final seen = <String>[p.status];
      while (p.nextStatus != null) {
        p = p.withStatus(p.nextStatus!);
        seen.add(p.status);
      }
      expect(seen, ['received', 'paid', 'ready', 'collected']);
      expect(p.isOpen, isFalse);
      expect(p.withStatus('cancelled').nextStatus, isNull);
    });
  });

  group('ShopItem', () {
    test('round-trips through a map', () {
      const item = ShopItem(
        id: 'b1',
        name: 'Steps to Christ',
        category: 'Books',
        price: 5.5,
        sizes: ['A5'],
        inStock: false,
      );
      final back = ShopItem.fromMap('b1', item.toMap());
      expect(back.name, item.name);
      expect(back.price, 5.5);
      expect(back.sizes, ['A5']);
      expect(back.inStock, isFalse);
    });
  });

  group('demo repository admin', () {
    test('sign-in needs the right password', () async {
      final repo = DemoRepository();
      expect(await repo.adminSignIn('pastor@demo', 'nope'), isNotNull);
      expect((await repo.access().first).signedIn, isFalse);
      expect(
        await repo.adminSignIn(
          DemoRepository.demoAdminEmail,
          DemoRepository.demoAdminPassword,
        ),
        isNull,
      );
      expect((await repo.access().first).signedIn, isTrue);
      await repo.adminSignOut();
      expect((await repo.access().first).signedIn, isFalse);
    });

    test('hidden items leave the shop but stay in admin', () async {
      final repo = DemoRepository();
      final first = (await repo.allShopItems().first).first;
      await repo.saveShopItem(first.copyWith(inStock: false));
      expect(
        (await repo.shopItems().first).map((i) => i.id),
        isNot(contains(first.id)),
      );
      expect(
        (await repo.allShopItems().first).map((i) => i.id),
        contains(first.id),
      );
    });

    test('orders show up for the admin', () async {
      final repo = DemoRepository();
      final ref = await repo.placeOrder(
        ShopOrder(
          lines: const [],
          name: 'Rudo',
          phone: '',
          payment: 'MTN MoMo',
          collectOn: DateTime(2026, 12, 19),
        ),
      );
      final orders = await repo.orders().first;
      expect(orders.single.reference, ref);
      await repo.setOrderStatus(orders.single.id, 'paid');
      expect((await repo.orders().first).single.status, 'paid');
    });
  });

  // ---- Screens ----

  Future<DemoRepository> pumpApp(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    carouselAutoAdvance = false;
    youtubeTitleLookup = (_) async => 'Looked-up sermon title';
    await tester.runAsync(HymnalService.load);
    await tester.runAsync(() => HymnalService.book('sdah'));
    final repo = DemoRepository();
    await tester.pumpWidget(EzcApp(repository: repo));
    await tester.pumpAndSettle();
    return repo;
  }

  Future<void> open(WidgetTester tester, String route) async {
    tester.state<NavigatorState>(find.byType(Navigator).first).pushNamed(route);
    await tester.pumpAndSettle();
  }

  // Scrolls the widget into view first: forms grow when errors show.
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

  Future<void> signIn(
    WidgetTester tester, {
    String? password,
    String role = 'pastor',
  }) async {
    await tester.enterText(find.byKey(const Key('admin-email')), '$role@demo');
    await tester.enterText(
      find.byKey(const Key('admin-password')),
      password ?? DemoRepository.demoAdminPassword,
    );
    await tapOn(tester, find.text('Sign in'));
  }

  testWidgets('home links to church admin sign-in', (tester) async {
    await pumpApp(tester);
    final link = find.text('Church admin sign in');
    await tester.scrollUntilVisible(
      link,
      300,
      scrollable: find
          .descendant(
            of: find.byType(CustomScrollView),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    await tester.tap(link);
    await tester.pumpAndSettle();
    expect(
      find.text('For the pastor, clerk, treasurer and media team'),
      findsOneWidget,
    );
  });

  testWidgets('wrong password is refused, right one opens admin', (
    tester,
  ) async {
    await pumpApp(tester);
    await open(tester, '/admin');
    await signIn(tester, password: 'wrong');
    expect(find.text('Wrong email or password.'), findsOneWidget);
    await signIn(tester);
    expect(find.text('Signed in as Pastor'), findsOneWidget);
    for (final tile in [
      'Register',
      'Attendance',
      'Announcements',
      'Orders',
      'Shop items',
      'Videos',
    ]) {
      expect(find.text(tile), findsOneWidget);
    }
  });

  testWidgets('admin moves a member order through to collected', (
    tester,
  ) async {
    final repo = await pumpApp(tester);
    await tester.runAsync(
      () => repo.placeOrder(
        ShopOrder(
          lines: [OrderLine(item: sampleItem, quantity: 3, size: 'L')],
          name: 'Farai Moyo',
          phone: '0971234567',
          payment: 'Cash on collection',
          collectOn: DateTime(2026, 12, 19),
        ),
      ),
    );
    await open(tester, '/admin');
    await signIn(tester);
    await tapOn(tester, find.text('Orders'));

    expect(find.text('Farai Moyo'), findsOneWidget);
    expect(find.text('K30.00'), findsWidgets); // 3 × $10, and not yet paid
    for (final step in ['Mark paid', 'Mark ready']) {
      await tester.tap(find.text(step));
      await tester.pumpAndSettle();
    }
    await tester.tap(find.text('Mark collected'));
    await tester.pumpAndSettle();
    // Collected orders leave the "To do" list.
    expect(find.text('Farai Moyo'), findsNothing);
    await tapOn(tester, find.widgetWithText(ChoiceChip, 'Collected'));
    expect(find.text('Farai Moyo'), findsOneWidget);
  });

  testWidgets('admin adds a shop item and members see it', (tester) async {
    final repo = await pumpApp(tester);
    await open(tester, '/admin');
    await signIn(tester);
    await tapOn(tester, find.text('Shop items'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Add item'));
    await tester.pumpAndSettle();

    await tapOn(tester, find.byKey(const Key('item-save')));
    expect(find.text('Give the item a name'), findsOneWidget);

    await tester.enterText(
      find.byKey(const Key('item-name')),
      'Pathfinder sash',
    );
    await tester.tap(find.text('Uniforms'));
    await tester.enterText(find.byKey(const Key('item-price')), '7.50');
    await tester.enterText(find.byKey(const Key('item-sizes')), 'S, M, L');
    await tapOn(tester, find.byKey(const Key('item-save')));

    await tester.scrollUntilVisible(
      find.text('Pathfinder sash'),
      200,
      scrollable: pageList(),
    );
    expect(find.text('Pathfinder sash'), findsOneWidget);
    expect(find.text('K7.50 · Sizes S, M, L'), findsOneWidget);

    // Members see it in the shop straight away.
    final shop = await tester.runAsync(() => repo.shopItems().first);
    final sash = shop!.singleWhere((i) => i.name == 'Pathfinder sash');
    expect(sash.category, 'Uniforms');
    expect(sash.price, 7.5);
    expect(sash.sizes, ['S', 'M', 'L']);
  });

  testWidgets('admin pastes a YouTube link and the video appears', (
    tester,
  ) async {
    await pumpApp(tester);
    await open(tester, '/admin');
    await signIn(tester);
    await tapOn(tester, find.text('Videos'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Add video'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byKey(const Key('video-link')), 'not a link');
    await tapOn(tester, find.byKey(const Key('video-save')));
    expect(find.text('Paste a YouTube video link'), findsOneWidget);

    await tester.enterText(
      find.byKey(const Key('video-link')),
      'https://youtu.be/dQw4w9WgXcQ?si=share',
    );
    await tester.pumpAndSettle();
    // Title is filled in from YouTube.
    expect(find.text('Looked-up sermon title'), findsOneWidget);
    await tapOn(tester, find.byKey(const Key('video-save')));
    expect(find.text('Looked-up sermon title'), findsOneWidget);

    tester.state<NavigatorState>(find.byType(Navigator).first).pop();
    await tester.pumpAndSettle();
    await open(tester, '/videos');
    expect(find.text('Looked-up sermon title'), findsOneWidget);
  });
}

const sampleItem = ShopItem(
  id: 'u9',
  name: 'Pathfinder T-shirt',
  category: 'Uniforms',
  price: 10,
  sizes: ['M', 'L'],
);
