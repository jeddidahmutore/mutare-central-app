import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../data/church_repository.dart';
import '../data/models.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'admin_screen.dart';
import 'announcements_screen.dart';
import 'bible_screen.dart';
import 'egw_screen.dart';
import 'giving_screen.dart';
import 'hymns_screen.dart';
import 'jobs_screen.dart';
import 'notes_screen.dart';
import 'projects_screen.dart';
import 'quarterly_screen.dart';
import 'shop_screen.dart';
import 'videos_screen.dart';

class _Section {
  const _Section(this.route, this.label, this.icon, this.builder);
  final String route;
  final String label;
  final IconData icon;
  final WidgetBuilder builder;
}

final _sections = <_Section>[
  _Section(
    '/hymns',
    'Hymnal',
    Icons.music_note_rounded,
    (_) => const HymnsScreen(),
  ),
  _Section(
    '/bible',
    'Bible',
    Icons.auto_stories_rounded,
    (_) => const BibleScreen(),
  ),
  _Section(
    '/quarterly',
    'Quarterly',
    Icons.menu_book_rounded,
    (_) => const QuarterlyScreen(),
  ),
  _Section(
    '/announcements',
    'Announcements',
    Icons.campaign_rounded,
    (_) => const AnnouncementsScreen(),
  ),
  _Section(
    '/videos',
    'Sermons',
    Icons.play_circle_rounded,
    (_) => const VideosScreen(),
  ),
  _Section(
    '/giving',
    'Giving',
    Icons.volunteer_activism_rounded,
    (_) => const GivingScreen(),
  ),
  _Section(
    '/shop',
    'Shop',
    Icons.shopping_bag_rounded,
    (_) => const ShopScreen(),
  ),
  _Section(
    '/pathfinders',
    'Pathfinders',
    Icons.military_tech_rounded,
    (_) => const ShopScreen(initialCategory: 'Pathfinder badges'),
  ),
  _Section(
    '/egw',
    'Ellen G. White',
    Icons.history_edu_rounded,
    (_) => const EgwScreen(),
  ),
  _Section(
    '/projects',
    'Projects',
    Icons.church_rounded,
    (_) => const ProjectsScreen(),
  ),
  _Section(
    '/notes',
    'Notes',
    Icons.edit_note_rounded,
    (_) => const NotesScreen(),
  ),
  _Section('/jobs', 'Jobs', Icons.work_rounded, (_) => const JobsScreen()),
];

/// Named routes, so each section has its own link on the web build.
final Map<String, WidgetBuilder> sectionRoutes = {
  '/giving/bank': (_) => const GivingScreen(initialMethod: 'Bank transfer'),
  '/admin': (_) => const AdminScreen(),
  for (final s in _sections) s.route: s.builder,
};

/// App frame with the bottom navigation bar.
class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _index = 0;

  static const _tabs = <Widget>[
    HomeScreen(),
    HymnsScreen(),
    BibleScreen(),
    QuarterlyScreen(),
    VideosScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _index, children: _tabs),
      bottomNavigationBar: DecoratedBox(
        decoration: BoxDecoration(
          boxShadow: [
            BoxShadow(
              color: Brand.blueA(0.08),
              blurRadius: 16,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: NavigationBar(
          selectedIndex: _index,
          onDestinationSelected: (i) => setState(() => _index = i),
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home_rounded),
              label: 'Home',
            ),
            NavigationDestination(
              icon: Icon(Icons.music_note_outlined),
              selectedIcon: Icon(Icons.music_note_rounded),
              label: 'Hymnal',
            ),
            NavigationDestination(
              icon: Icon(Icons.auto_stories_outlined),
              selectedIcon: Icon(Icons.auto_stories_rounded),
              label: 'Bible',
            ),
            NavigationDestination(
              icon: Icon(Icons.menu_book_outlined),
              selectedIcon: Icon(Icons.menu_book_rounded),
              label: 'Lesson',
            ),
            NavigationDestination(
              icon: Icon(Icons.play_circle_outline_rounded),
              selectedIcon: Icon(Icons.play_circle_rounded),
              label: 'Sermons',
            ),
          ],
        ),
      ),
    );
  }
}

const _verses = [
  (
    'This is the day which the LORD hath made; we will rejoice and be glad in it.',
    'Psalm 118:24',
  ),
  (
    'Trust in the LORD with all thine heart; and lean not unto thine own understanding.',
    'Proverbs 3:5',
  ),
  (
    'God is our refuge and strength, a very present help in trouble.',
    'Psalm 46:1',
  ),
  (
    'I can do all things through Christ which strengtheneth me.',
    'Philippians 4:13',
  ),
  (
    'Come unto me, all ye that labour and are heavy laden, and I will give you rest.',
    'Matthew 11:28',
  ),
  (
    'But they that wait upon the LORD shall renew their strength; they shall mount up with wings as eagles.',
    'Isaiah 40:31',
  ),
  (
    'Peace I leave with you, my peace I give unto you. Let not your heart be troubled.',
    'John 14:27',
  ),
];

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  String _greeting() {
    final h = DateTime.now().hour;
    return h < 12
        ? 'Good morning'
        : (h < 17 ? 'Good afternoon' : 'Good evening');
  }

  @override
  Widget build(BuildContext context) {
    final repo = context.repo;
    final top = MediaQuery.paddingOf(context).top;
    void open(String route) => Navigator.of(context).pushNamed(route);

    return CustomScrollView(
      physics: const BouncingScrollPhysics(
        parent: AlwaysScrollableScrollPhysics(),
      ),
      slivers: [
        SliverToBoxAdapter(
          child: Container(
            decoration: const BoxDecoration(
              color: Brand.blue,
              borderRadius: BorderRadius.vertical(bottom: Radius.circular(32)),
            ),
            padding: EdgeInsets.fromLTRB(0, top + 18, 0, 22),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 22),
                  child: Row(
                    children: [
                      Container(
                        width: 46,
                        height: 46,
                        decoration: BoxDecoration(
                          color: Brand.gold,
                          borderRadius: BorderRadius.circular(15),
                        ),
                        child: const Icon(
                          Icons.church_rounded,
                          color: Brand.blue,
                          size: 26,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _greeting(),
                              style: TextStyle(
                                color: Brand.whiteA(0.75),
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const Text(
                              'Mutare Central',
                              style: TextStyle(
                                color: Brand.white,
                                fontSize: 25,
                                fontWeight: FontWeight.w800,
                                letterSpacing: -0.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (repo.isDemo)
                        Tooltip(
                          message: 'Showing sample content. Connect Firebase to load live data.',
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(color: Brand.gold),
                            ),
                            child: const Text(
                              'Demo',
                              style: TextStyle(
                                color: Brand.gold,
                                fontSize: 12,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                _FeatureCarousel(onOpen: open),
              ],
            ),
          ),
        ),
        const SliverToBoxAdapter(child: SectionHeader('Explore')),
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          sliver: SliverGrid.count(
            crossAxisCount: 3,
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 1.05,
            children: [
              for (final s in _sections)
                _QuickLink(section: s, onTap: () => open(s.route)),
            ],
          ),
        ),
        SliverToBoxAdapter(
          child: SectionHeader(
            'Announcements',
            onMore: () => open('/announcements'),
          ),
        ),
        SliverToBoxAdapter(
          child: _FirstN<Announcement>(
            stream: repo.announcements(),
            count: 2,
            builder: (a) => Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
              child: AnnouncementCard(announcement: a, compact: true),
            ),
          ),
        ),
        SliverToBoxAdapter(
          child: SectionHeader('Latest sermon', onMore: () => open('/videos')),
        ),
        SliverToBoxAdapter(
          child: _FirstN<ChurchVideo>(
            stream: repo.videos(),
            builder: (v) => Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: VideoCard(video: v),
            ),
          ),
        ),
        SliverToBoxAdapter(
          child: SectionHeader(
            'Church projects',
            onMore: () => open('/projects'),
          ),
        ),
        SliverToBoxAdapter(
          child: _FirstN<ChurchProject>(
            stream: repo.projects(),
            builder: (p) => Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: ProjectCard(project: p),
            ),
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 24, 16, 32),
            child: Center(
              child: TextButton.icon(
                onPressed: () => open('/admin'),
                icon: const Icon(Icons.admin_panel_settings_rounded),
                label: const Text('Church admin sign in'),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Swipeable cards in the header: verse of the day, this week's lesson, giving.
/// Set to false in widget tests so the screen can settle.
bool carouselAutoAdvance = true;

class _FeatureCarousel extends StatefulWidget {
  const _FeatureCarousel({required this.onOpen});
  final void Function(String route) onOpen;

  @override
  State<_FeatureCarousel> createState() => _FeatureCarouselState();
}

class _FeatureCarouselState extends State<_FeatureCarousel> {
  final _controller = PageController(viewportFraction: 0.88);
  late final Future<Quarterly> _quarterly = context.repo.quarterly();
  Timer? _timer;
  int _page = 0;
  static const _count = 3;

  @override
  void initState() {
    super.initState();
    // Gentle auto-advance; stops once the person swipes.
    if (!carouselAutoAdvance) return;
    _timer = Timer.periodic(const Duration(seconds: 7), (_) {
      if (!mounted || !_controller.hasClients) return;
      _controller.animateToPage(
        (_page + 1) % _count,
        duration: const Duration(milliseconds: 550),
        curve: Curves.easeInOutCubic,
      );
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final verse =
        _verses[now.difference(DateTime(now.year)).inDays % _verses.length];
    final cards = <Widget>[
      _FeatureCard(
        kicker: 'Verse of the day',
        icon: Icons.auto_awesome_rounded,
        title: '"${verse.$1}"',
        serif: true,
        footer: verse.$2,
        onTap: () => widget.onOpen('/bible'),
      ),
      FutureBuilder<Quarterly>(
        future: _quarterly,
        builder: (context, snap) {
          final q = snap.data;
          final w = q == null || q.weeks.isEmpty
              ? null
              : q.weeks[q.weekIndexFor(now)];
          return _FeatureCard(
            kicker: "This week's lesson",
            icon: Icons.menu_book_rounded,
            title: w?.title ?? 'Sabbath School',
            serif: true,
            footer: w == null ? '' : 'Week ${w.number} · ${q!.title}',
            gold: true,
            onTap: () => widget.onOpen('/quarterly'),
          );
        },
      ),
      _FeatureCard(
        kicker: 'Tithes & offerings',
        icon: Icons.volunteer_activism_rounded,
        title: 'Give faithfully, from anywhere',
        footer: 'EcoCash · OneMoney · Bank',
        onTap: () => widget.onOpen('/giving'),
      ),
    ];
    return Column(
      children: [
        SizedBox(
          height: 186,
          child: NotificationListener<ScrollStartNotification>(
            onNotification: (n) {
              if (n.dragDetails != null) {
                _timer?.cancel();
              }
              return false;
            },
            child: PageView(
              controller: _controller,
              onPageChanged: (i) => setState(() => _page = i),
              children: [
                for (final c in cards)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    child: c,
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),
        PageDots(count: _count, index: _page, onDark: true),
      ],
    );
  }
}

class _FeatureCard extends StatelessWidget {
  const _FeatureCard({
    required this.kicker,
    required this.icon,
    required this.title,
    required this.footer,
    required this.onTap,
    this.gold = false,
    this.serif = false,
  });

  final String kicker;
  final IconData icon;
  final String title;
  final String footer;
  final VoidCallback onTap;
  final bool gold;
  final bool serif;

  @override
  Widget build(BuildContext context) {
    final bg = gold ? Brand.gold : Brand.white;
    const fg = Brand.blue;
    return Pressable(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(24),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, size: 18, color: gold ? fg : Brand.gold),
                const SizedBox(width: 6),
                Text(
                  kicker.toUpperCase(),
                  style: TextStyle(
                    color: gold ? fg : Brand.gold,
                    fontSize: 11.5,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Expanded(
              child: Text(
                title,
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: fg,
                  fontFamily: serif ? Brand.lineFont : null,
                  fontSize: serif ? 18 : 20,
                  height: 1.35,
                  fontWeight: serif ? FontWeight.w600 : FontWeight.w800,
                ),
              ),
            ),
            Row(
              children: [
                Expanded(
                  child: Text(
                    footer,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: fg.withValues(alpha: 0.7),
                      fontWeight: FontWeight.w700,
                      fontSize: 13,
                    ),
                  ),
                ),
                Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    color: gold ? Brand.blue : Brand.gold,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.arrow_forward_rounded,
                    size: 18,
                    color: gold ? Brand.gold : Brand.blue,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _QuickLink extends StatelessWidget {
  const _QuickLink({required this.section, required this.onTap});
  final _Section section;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Pressable(
    onTap: onTap,
    child: Card(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          IconBadge(icon: section.icon, size: 48),
          const SizedBox(height: 10),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Text(
              section.label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.labelLarge
                  ?.copyWith(fontSize: 13),
            ),
          ),
        ],
      ),
    ),
  );
}

/// Shows the first [count] items of a stream, or nothing while loading / empty.
class _FirstN<T> extends StatelessWidget {
  const _FirstN({required this.stream, required this.builder, this.count = 1});
  final Stream<List<T>> stream;
  final Widget Function(T) builder;
  final int count;

  @override
  Widget build(BuildContext context) => StreamBuilder<List<T>>(
    stream: stream,
    builder: (context, snap) {
      final items = snap.data;
      if (items == null || items.isEmpty) return const SizedBox.shrink();
      return Column(children: [for (final i in items.take(count)) builder(i)]);
    },
  );
}
