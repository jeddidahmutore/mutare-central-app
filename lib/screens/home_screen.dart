import 'package:material_ui/material_ui.dart';

import '../data/church_repository.dart';
import '../data/models.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'announcements_screen.dart';
import 'bible_screen.dart';
import 'giving_screen.dart';
import 'hymns_screen.dart';
import 'jobs_screen.dart';
import 'notes_screen.dart';
import 'projects_screen.dart';
import 'videos_screen.dart';

class _Section {
  const _Section(this.route, this.label, this.icon, this.builder);
  final String route;
  final String label;
  final IconData icon;
  final WidgetBuilder builder;
}

final _sections = <_Section>[
  _Section('/hymns', 'Hymnal', Icons.music_note_rounded, (_) => const HymnsScreen()),
  _Section('/bible', 'Bible', Icons.menu_book_rounded, (_) => const BibleScreen()),
  _Section('/notes', 'Notes', Icons.edit_note_rounded, (_) => const NotesScreen()),
  _Section('/announcements', 'News', Icons.campaign_rounded, (_) => const AnnouncementsScreen()),
  _Section('/giving', 'Giving', Icons.volunteer_activism_rounded, (_) => const GivingScreen()),
  _Section('/projects', 'Projects', Icons.church_rounded, (_) => const ProjectsScreen()),
  _Section('/jobs', 'Jobs', Icons.work_rounded, (_) => const JobsScreen()),
  _Section('/videos', 'Videos', Icons.play_circle_fill_rounded, (_) => const VideosScreen()),
];

/// Named routes, so each section has its own link on the web build.
final Map<String, WidgetBuilder> sectionRoutes = {for (final s in _sections) s.route: s.builder};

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
    VideosScreen(),
    NotesScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _index, children: _tabs),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home_rounded), label: 'Home'),
          NavigationDestination(icon: Icon(Icons.music_note_outlined), selectedIcon: Icon(Icons.music_note_rounded), label: 'Hymnal'),
          NavigationDestination(icon: Icon(Icons.menu_book_outlined), selectedIcon: Icon(Icons.menu_book_rounded), label: 'Bible'),
          NavigationDestination(icon: Icon(Icons.play_circle_outline), selectedIcon: Icon(Icons.play_circle_fill_rounded), label: 'Videos'),
          NavigationDestination(icon: Icon(Icons.edit_note_outlined), selectedIcon: Icon(Icons.edit_note_rounded), label: 'Notes'),
        ],
      ),
    );
  }
}

const _verses = [
  ('This is the day which the LORD hath made; we will rejoice and be glad in it.', 'Psalm 118:24'),
  ('Trust in the LORD with all thine heart; and lean not unto thine own understanding.', 'Proverbs 3:5'),
  ('God is our refuge and strength, a very present help in trouble.', 'Psalm 46:1'),
  ('I can do all things through Christ which strengtheneth me.', 'Philippians 4:13'),
  ('Come unto me, all ye that labour and are heavy laden, and I will give you rest.', 'Matthew 11:28'),
  ('But they that wait upon the LORD shall renew their strength; they shall mount up with wings as eagles.', 'Isaiah 40:31'),
  ('Peace I leave with you, my peace I give unto you. Let not your heart be troubled.', 'John 14:27'),
];

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  String _greeting() {
    final h = DateTime.now().hour;
    return h < 12 ? 'Good morning' : (h < 17 ? 'Good afternoon' : 'Good evening');
  }

  @override
  Widget build(BuildContext context) {
    final repo = context.repo;
    final now = DateTime.now();
    final verse = _verses[now.difference(DateTime(now.year)).inDays % _verses.length];
    final t = Theme.of(context).textTheme;
    void open(String route) => Navigator.of(context).pushNamed(route);

    return CustomScrollView(slivers: [
      SliverToBoxAdapter(
        child: Stack(children: [
          // Deep blue header
          Container(
            height: 250,
            decoration: const BoxDecoration(
              gradient: Brand.headerGradient,
              borderRadius: BorderRadius.vertical(bottom: Radius.circular(32)),
            ),
            padding: EdgeInsets.fromLTRB(22, MediaQuery.paddingOf(context).top + 20, 22, 0),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: Colors.white24),
                  ),
                  child: const Icon(Icons.church_rounded, color: Brand.gold),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(_greeting(), style: const TextStyle(color: Colors.white70, fontSize: 14)),
                    const Text('Mutare Central',
                        style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w700)),
                  ]),
                ),
                if (repo.isDemo) const _DemoBadge(),
              ]),
              const SizedBox(height: 6),
              const Text('East Zimbabwe Conference',
                  style: TextStyle(color: Brand.gold, fontSize: 13, fontWeight: FontWeight.w600, letterSpacing: 0.3)),
            ]),
          ),
          // Verse of the day overlapping the header
          Padding(
            padding: EdgeInsets.fromLTRB(16, MediaQuery.paddingOf(context).top + 130, 16, 0),
            child: Material(
              elevation: 8,
              shadowColor: Brand.navy.withValues(alpha: 0.25),
              borderRadius: BorderRadius.circular(22),
              color: Theme.of(context).colorScheme.surface,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Row(children: [
                    const Icon(Icons.auto_awesome_rounded, size: 18, color: Brand.gold),
                    const SizedBox(width: 6),
                    Text('Verse of the day',
                        style: t.labelLarge?.copyWith(color: Brand.gold, fontWeight: FontWeight.w700)),
                  ]),
                  const SizedBox(height: 10),
                  Text('"${verse.$1}"', style: t.titleMedium?.copyWith(height: 1.4, fontWeight: FontWeight.w500)),
                  const SizedBox(height: 8),
                  Text(verse.$2,
                      style: t.labelLarge?.copyWith(
                          color: Theme.of(context).colorScheme.primary, fontWeight: FontWeight.w700)),
                ]),
              ),
            ),
          ),
        ]),
      ),
      const SliverToBoxAdapter(child: SectionHeader('Explore')),
      SliverPadding(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        sliver: SliverGrid.count(
          crossAxisCount: 4,
          mainAxisSpacing: 4,
          childAspectRatio: 1.0,
          children: [
            for (var i = 0; i < _sections.length; i++)
              _QuickLink(section: _sections[i], color: Brand.sectionColors[i], onTap: () => open(_sections[i].route)),
          ],
        ),
      ),
      SliverToBoxAdapter(child: SectionHeader('Latest news', onMore: () => open('/announcements'))),
      SliverToBoxAdapter(
        child: _First<Announcement>(
          stream: repo.announcements(),
          builder: (a) => Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: AnnouncementCard(announcement: a, compact: true),
          ),
        ),
      ),
      SliverToBoxAdapter(child: SectionHeader('Watch', onMore: () => open('/videos'))),
      SliverToBoxAdapter(
        child: _First<ChurchVideo>(
          stream: repo.videos(),
          builder: (v) => Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: VideoCard(video: v),
          ),
        ),
      ),
      SliverToBoxAdapter(child: SectionHeader('Church projects', onMore: () => open('/projects'))),
      SliverToBoxAdapter(
        child: _First<ChurchProject>(
          stream: repo.projects(),
          builder: (p) => Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: ProjectCard(project: p),
          ),
        ),
      ),
      const SliverToBoxAdapter(child: SizedBox(height: 28)),
    ]);
  }
}

class _DemoBadge extends StatelessWidget {
  const _DemoBadge();

  @override
  Widget build(BuildContext context) => Tooltip(
        message: 'Showing sample content. Connect Firebase to load live data.',
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          decoration: BoxDecoration(
            color: Brand.gold.withValues(alpha: 0.18),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Brand.gold.withValues(alpha: 0.6)),
          ),
          child: const Text('Demo', style: TextStyle(color: Brand.gold, fontSize: 12, fontWeight: FontWeight.w700)),
        ),
      );
}

class _QuickLink extends StatelessWidget {
  const _QuickLink({required this.section, required this.color, required this.onTap});
  final _Section section;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(18),
            ),
            child: Icon(section.icon, color: color, size: 28),
          ),
          const SizedBox(height: 8),
          Text(section.label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.labelMedium?.copyWith(fontWeight: FontWeight.w600)),
        ]),
      );
}

/// Shows the first item of a stream, or nothing while loading / empty.
class _First<T> extends StatelessWidget {
  const _First({required this.stream, required this.builder});
  final Stream<List<T>> stream;
  final Widget Function(T) builder;

  @override
  Widget build(BuildContext context) => StreamBuilder<List<T>>(
        stream: stream,
        builder: (context, snap) {
          final items = snap.data;
          if (items == null || items.isEmpty) return const SizedBox.shrink();
          return builder(items.first);
        },
      );
}
