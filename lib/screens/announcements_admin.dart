import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../data/church_repository.dart';
import '../data/models.dart';
import '../widgets/common.dart';

final _day = DateFormat('EEE d MMM y');

/// Post, pin, edit and remove announcements.
class AnnouncementsAdminPage extends StatefulWidget {
  const AnnouncementsAdminPage({super.key});

  @override
  State<AnnouncementsAdminPage> createState() => _AnnouncementsAdminPageState();
}

class _AnnouncementsAdminPageState extends State<AnnouncementsAdminPage> {
  late final _items = context.repo.announcements();

  void _open([Announcement? a]) => Navigator.of(context).push(
    MaterialPageRoute(builder: (_) => AnnouncementEditor(announcement: a)),
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Announcements')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _open,
        icon: const Icon(Icons.campaign_rounded),
        label: const Text('New announcement'),
      ),
      body: StreamListView<Announcement>(
        stream: _items,
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
        emptyMessage: 'No announcements yet.',
        itemBuilder: (context, a) => Card(
          child: ListTile(
            contentPadding: const EdgeInsets.fromLTRB(16, 8, 8, 8),
            leading: Icon(
              a.pinned ? Icons.push_pin_rounded : Icons.campaign_outlined,
            ),
            title: Text(
              a.title,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            subtitle: Text(
              '${_day.format(a.date)}${a.notify ? ' · Phone alert sent' : ''}',
            ),
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: () => _open(a),
          ),
        ),
      ),
    );
  }
}

/// Write a new announcement or change an old one.
class AnnouncementEditor extends StatefulWidget {
  const AnnouncementEditor({super.key, this.announcement});
  final Announcement? announcement;

  @override
  State<AnnouncementEditor> createState() => _AnnouncementEditorState();
}

class _AnnouncementEditorState extends State<AnnouncementEditor> {
  final _form = GlobalKey<FormState>();
  late final Announcement? _a = widget.announcement;
  late final _title = TextEditingController(text: _a?.title);
  late final _body = TextEditingController(text: _a?.body);
  late bool _pinned = _a?.pinned ?? false;
  // Alerts go out once, when an announcement is first posted.
  late bool _notify = _a == null;
  bool _busy = false;

  @override
  void dispose() {
    _title.dispose();
    _body.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _busy = true);
    final a = Announcement(
      id: _a?.id ?? '',
      title: _title.text.trim(),
      body: _body.text.trim(),
      date: _a?.date ?? DateTime.now(),
      imageUrl: _a?.imageUrl,
      pinned: _pinned,
      notify: _a?.notify ?? _notify,
    );
    await context.repo.saveAnnouncement(a);
    if (!mounted) return;
    Navigator.of(context).pop();
    showSnack(
      context,
      _a == null && _notify && !context.repo.isDemo
          ? 'Posted. Members are getting a phone alert.'
          : 'Announcement saved',
    );
  }

  Future<void> _delete() async {
    await context.repo.deleteAnnouncement(_a!.id);
    if (!mounted) return;
    Navigator.of(context).pop();
    showSnack(context, 'Announcement removed');
  }

  @override
  Widget build(BuildContext context) {
    final editing = _a != null;
    return Scaffold(
      appBar: AppBar(
        title: Text(editing ? 'Edit announcement' : 'New announcement'),
        actions: [
          if (editing)
            IconButton(
              tooltip: 'Remove',
              icon: const Icon(Icons.delete_outline_rounded),
              onPressed: _delete,
            ),
        ],
      ),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
          children: [
            TextFormField(
              key: const Key('ann-title'),
              controller: _title,
              textCapitalization: TextCapitalization.sentences,
              maxLength: 80,
              decoration: const InputDecoration(labelText: 'Heading'),
              validator: (v) =>
                  (v ?? '').trim().isEmpty ? 'Write a short heading' : null,
            ),
            const SizedBox(height: 8),
            TextFormField(
              key: const Key('ann-body'),
              controller: _body,
              minLines: 4,
              maxLines: 12,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Message',
                alignLabelWithHint: true,
              ),
              validator: (v) =>
                  (v ?? '').trim().isEmpty ? 'Write the message' : null,
            ),
            const SizedBox(height: 8),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Pin to the top'),
              subtitle: const Text('Keeps it first until you unpin it'),
              value: _pinned,
              onChanged: (v) => setState(() => _pinned = v),
            ),
            if (!editing)
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Send a phone alert'),
                subtitle: const Text(
                  'Every member with the app gets a notification',
                ),
                value: _notify,
                onChanged: (v) => setState(() => _notify = v),
              ),
            const SizedBox(height: 16),
            FilledButton.icon(
              key: const Key('ann-save'),
              onPressed: _busy ? null : _save,
              icon: const Icon(Icons.send_rounded),
              label: Text(editing ? 'Save changes' : 'Post announcement'),
            ),
          ],
        ),
      ),
    );
  }
}
