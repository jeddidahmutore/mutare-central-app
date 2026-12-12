import 'package:material_ui/material_ui.dart';

import '../data/church_repository.dart';
import '../data/models.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'giving_screen.dart';

class ProjectsScreen extends StatelessWidget {
  const ProjectsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Church projects')),
      body: StreamListView<ChurchProject>(
        stream: context.repo.projects(),
        emptyMessage: 'No projects listed yet.',
        itemBuilder: (context, p) => ProjectCard(project: p),
      ),
    );
  }
}

class ProjectCard extends StatelessWidget {
  const ProjectCard({super.key, required this.project});
  final ChurchProject project;

  @override
  Widget build(BuildContext context) {
    final p = project;
    return Pressable(
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => ProjectDetailScreen(project: p)),
      ),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const IconBadge(icon: Icons.church_rounded, size: 44),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      p.title,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ),
                  _StatusChip(p.status),
                ],
              ),
              const SizedBox(height: 10),
              Text(p.description, maxLines: 2, overflow: TextOverflow.ellipsis),
              const SizedBox(height: 14),
              _ProgressRow(p),
            ],
          ),
        ),
      ),
    );
  }
}

class _ProgressRow extends StatelessWidget {
  const _ProgressRow(this.p);
  final ChurchProject p;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text.rich(
                TextSpan(
                  children: [
                    TextSpan(
                      text: moneyFormat.format(p.raised),
                      style: Theme.of(context).textTheme.titleMedium
                          ?.copyWith(fontWeight: FontWeight.w800),
                    ),
                    TextSpan(
                      text: '  of ${moneyFormat.format(p.goal)}',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            Text(
              '${(p.progress * 100).round()}%',
              style: TextStyle(
                fontWeight: FontWeight.w800,
                color: Theme.of(context).colorScheme.primary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: LinearProgressIndicator(
            value: p.progress,
            minHeight: 10,
            color: Brand.gold,
          ),
        ),
      ],
    );
  }
}

class _StatusChip extends StatelessWidget {
  const _StatusChip(this.status);
  final String status;

  @override
  Widget build(BuildContext context) => Pill(
    status == 'completed'
        ? 'Completed ✓'
        : status[0].toUpperCase() + status.substring(1),
    gold: status == 'completed',
  );
}

class ProjectDetailScreen extends StatelessWidget {
  const ProjectDetailScreen({super.key, required this.project});
  final ChurchProject project;

  @override
  Widget build(BuildContext context) {
    final p = project;
    return Scaffold(
      appBar: AppBar(title: Text(p.title)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (p.imageUrl != null && p.imageUrl!.isNotEmpty)
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.network(
                p.imageUrl!,
                height: 200,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => const SizedBox.shrink(),
              ),
            ),
          const SizedBox(height: 12),
          _StatusChip(p.status),
          const SizedBox(height: 8),
          Text(p.description, style: Theme.of(context).textTheme.bodyLarge),
          const SizedBox(height: 16),
          _ProgressRow(p),
          if (p.updates.isNotEmpty) ...[
            const SizedBox(height: 24),
            Text('Updates', style: Theme.of(context).textTheme.titleMedium),
            for (final u in p.updates)
              ListTile(
                leading: const Icon(Icons.check_circle_outline),
                title: Text(u),
              ),
          ],
          if (p.status != 'completed') ...[
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: () => Navigator.of(
                context,
              ).push(MaterialPageRoute(builder: (_) => const GivingScreen())),
              icon: const Icon(Icons.volunteer_activism),
              label: const Text('Support this project'),
            ),
          ],
        ],
      ),
    );
  }
}
