import 'package:material_ui/material_ui.dart';

import '../data/church_repository.dart';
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
  _Section('/hymns', 'Hymnal', Icons.music_note, (_) => const HymnsScreen()),
  _Section('/bible', 'Bible', Icons.menu_book, (_) => const BibleScreen()),
  _Section('/notes', 'Notes', Icons.edit_note, (_) => const NotesScreen()),
  _Section('/announcements', 'Announcements', Icons.campaign, (_) => const AnnouncementsScreen()),
  _Section('/giving', 'Giving', Icons.volunteer_activism, (_) => const GivingScreen()),
  _Section('/projects', 'Projects', Icons.construction, (_) => const ProjectsScreen()),
  _Section('/jobs', 'Jobs', Icons.work_outline, (_) => const JobsScreen()),
  _Section('/videos', 'Videos', Icons.play_circle_outline, (_) => const VideosScreen()),
];

/// Named routes, so each section has its own link on the web build.
final Map<String, WidgetBuilder> sectionRoutes = {for (final s in _sections) s.route: s.builder};

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: const Text('East Zimbabwe Conference')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (context.repo.isDemo)
            Card(
              color: scheme.tertiaryContainer,
              child: const ListTile(
                leading: Icon(Icons.info_outline),
                title: Text('Demo mode'),
                subtitle: Text('Showing sample content. Connect Firebase to load live data.'),
              ),
            ),
          const SizedBox(height: 8),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 1.3,
            children: [
              for (final s in _sections)
                Card(
                  clipBehavior: Clip.antiAlias,
                  color: scheme.primaryContainer,
                  child: InkWell(
                    onTap: () => Navigator.of(context).pushNamed(s.route),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(s.icon, size: 40, color: scheme.onPrimaryContainer),
                        const SizedBox(height: 8),
                        Text(s.label,
                            style: Theme.of(context)
                                .textTheme
                                .titleMedium
                                ?.copyWith(color: scheme.onPrimaryContainer)),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
