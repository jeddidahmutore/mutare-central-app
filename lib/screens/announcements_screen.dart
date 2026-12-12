import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../data/church_repository.dart';
import '../data/models.dart';
import '../theme.dart';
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
        itemBuilder: (context, a) => AnnouncementCard(announcement: a),
      ),
    );
  }
}

class AnnouncementCard extends StatelessWidget {
  const AnnouncementCard({
    super.key,
    required this.announcement,
    this.compact = false,
  });
  final Announcement announcement;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final a = announcement;
    final t = Theme.of(context).textTheme;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (!compact && a.imageUrl != null && a.imageUrl!.isNotEmpty)
            Image.network(
              a.imageUrl!,
              height: 170,
              width: double.infinity,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => const SizedBox.shrink(),
            ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Calendar-style date badge
                Container(
                  width: 54,
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  decoration: BoxDecoration(
                    color: Brand.blue,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    children: [
                      Text(
                        DateFormat('d').format(a.date),
                        style: const TextStyle(
                          color: Brand.white,
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Text(
                        DateFormat('MMM').format(a.date).toUpperCase(),
                        style: const TextStyle(
                          color: Brand.gold,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (a.pinned) ...[
                        const Pill('Pinned', gold: true),
                        const SizedBox(height: 6),
                      ],
                      Text(a.title, style: t.titleMedium),
                      const SizedBox(height: 4),
                      Text(
                        a.body,
                        maxLines: compact ? 2 : null,
                        overflow: compact ? TextOverflow.ellipsis : null,
                        style: t.bodyMedium?.copyWith(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
