import 'package:material_ui/material_ui.dart';

import '../data/church_repository.dart';
import '../data/models.dart';
import '../widgets/common.dart';

class AnnouncementsScreen extends StatelessWidget {
  const AnnouncementsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Announcements')),
      body: StreamListView<Announcement>(
        stream: context.repo.announcements(),
        emptyMessage: 'No announcements right now.',
        itemBuilder: (context, a) => Card(
          clipBehavior: Clip.antiAlias,
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            if (a.imageUrl != null && a.imageUrl!.isNotEmpty)
              Image.network(a.imageUrl!, height: 160, width: double.infinity, fit: BoxFit.cover,
                  errorBuilder: (_, _, _) => const SizedBox.shrink()),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  if (a.pinned) ...[
                    Icon(Icons.push_pin, size: 16, color: Theme.of(context).colorScheme.primary),
                    const SizedBox(width: 4),
                  ],
                  Text(dateFormat.format(a.date), style: Theme.of(context).textTheme.labelMedium),
                ]),
                const SizedBox(height: 4),
                Text(a.title, style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 8),
                Text(a.body),
              ]),
            ),
          ]),
        ),
      ),
    );
  }
}
