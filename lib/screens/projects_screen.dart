import 'package:material_ui/material_ui.dart';

import '../data/church_repository.dart';
import '../data/models.dart';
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
        itemBuilder: (context, p) => Card(
          child: InkWell(
            onTap: () => Navigator.of(context)
                .push(MaterialPageRoute(builder: (_) => ProjectDetailScreen(project: p))),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  Expanded(child: Text(p.title, style: Theme.of(context).textTheme.titleMedium)),
                  _StatusChip(p.status),
                ]),
                const SizedBox(height: 4),
                Text(p.description, maxLines: 2, overflow: TextOverflow.ellipsis),
                const SizedBox(height: 12),
                _ProgressRow(p),
              ]),
            ),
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
  Widget build(BuildContext context) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        LinearProgressIndicator(value: p.progress, minHeight: 8, borderRadius: BorderRadius.circular(4)),
        const SizedBox(height: 4),
        Text('${moneyFormat.format(p.raised)} raised of ${moneyFormat.format(p.goal)} '
            '(${(p.progress * 100).round()}%)'),
      ]);
}

class _StatusChip extends StatelessWidget {
  const _StatusChip(this.status);
  final String status;

  @override
  Widget build(BuildContext context) => Chip(
        label: Text(status[0].toUpperCase() + status.substring(1)),
        visualDensity: VisualDensity.compact,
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
      body: ListView(padding: const EdgeInsets.all(16), children: [
        if (p.imageUrl != null && p.imageUrl!.isNotEmpty)
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Image.network(p.imageUrl!, height: 200, fit: BoxFit.cover,
                errorBuilder: (_, _, _) => const SizedBox.shrink()),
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
            ListTile(leading: const Icon(Icons.check_circle_outline), title: Text(u)),
        ],
        if (p.status != 'completed') ...[
          const SizedBox(height: 24),
          FilledButton.icon(
            onPressed: () => Navigator.of(context)
                .push(MaterialPageRoute(builder: (_) => const GivingScreen())),
            icon: const Icon(Icons.volunteer_activism),
            label: const Text('Support this project'),
          ),
        ],
      ]),
    );
  }
}
