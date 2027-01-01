import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../church_config.dart';
import '../data/church_repository.dart';
import '../data/models.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'admin_screen.dart' show AdminStat;

final _day = DateFormat('d MMM y');
final _sabbath = DateFormat('EEEE d MMMM y');

// ---------------------------------------------------------------------------
// Register

/// The church register: search, filter and open each person's record.
class MembersPage extends StatefulWidget {
  const MembersPage({super.key});

  @override
  State<MembersPage> createState() => _MembersPageState();
}

class _MembersPageState extends State<MembersPage> {
  late final _members = context.repo.members();
  late final _attendance = context.repo.attendance();
  final _search = TextEditingController();
  String _filter = 'member';

  static const _filters = {
    'member': 'Members',
    'visitor': 'Visitors',
    'inactive': 'Inactive',
    'transferred': 'Transferred',
    'all': 'Everyone',
  };

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _open([Member? m]) =>
      Navigator.of(context)
          .push(MaterialPageRoute(builder: (_) => MemberEditor(member: m)));

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Register')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _open,
        icon: const Icon(Icons.person_add_alt_1_rounded),
        label: const Text('Add person'),
      ),
      body: StreamBuilder<List<Member>>(
        stream: _members,
        builder: (context, snap) {
          if (snap.hasError) {
            return MessageView(
              icon: Icons.lock_rounded,
              text: 'Could not load the register: ${snap.error}',
            );
          }
          if (!snap.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final all = snap.data!;
          final q = _search.text.trim().toLowerCase();
          final shown = all.where((m) {
            if (_filter != 'all' && m.status != _filter) return false;
            if (q.isEmpty) return true;
            return m.name.toLowerCase().contains(q) ||
                m.phone.contains(q) ||
                m.group.toLowerCase().contains(q);
          }).toList();
          return StreamBuilder<List<AttendanceRecord>>(
            stream: _attendance,
            builder: (context, att) {
              final summaries = {
                for (final s in summarizeAttendance(all, att.data ?? const []))
                  s.member.id: s,
              };
              return ListView(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 96),
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: AdminStat(
                          label: 'Members',
                          value:
                              '${all.where((m) => m.status == 'member').length}',
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: AdminStat(
                          label: 'Baptised',
                          value:
                              '${all.where((m) => m.status == 'member' && m.baptised).length}',
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: AdminStat(
                          label: 'Visitors',
                          value:
                              '${all.where((m) => m.status == 'visitor').length}',
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  TextField(
                    key: const Key('member-search'),
                    controller: _search,
                    onChanged: (_) => setState(() {}),
                    decoration: const InputDecoration(
                      hintText: 'Search name, phone or class',
                      prefixIcon: Icon(Icons.search_rounded),
                    ),
                  ),
                  const SizedBox(height: 10),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        for (final f in _filters.entries)
                          Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: ChoiceChip(
                              label: Text(f.value),
                              selected: _filter == f.key,
                              onSelected: (_) =>
                                  setState(() => _filter = f.key),
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  if (shown.isEmpty)
                    const Padding(
                      padding: EdgeInsets.only(top: 40),
                      child: MessageView(
                        icon: Icons.person_search_rounded,
                        text: 'Nobody here. Tap "Add person" to add someone.',
                      ),
                    ),
                  for (final m in shown)
                    _MemberTile(
                      member: m,
                      summary: summaries[m.id],
                      onTap: () => _open(m),
                    ),
                ],
              );
            },
          );
        },
      ),
    );
  }
}

class _Avatar extends StatelessWidget {
  const _Avatar(this.member);
  final Member member;

  @override
  Widget build(BuildContext context) {
    return CircleAvatar(
      backgroundColor: Brand.blue,
      foregroundColor: Brand.gold,
      child: Text(
        member.initials,
        style: const TextStyle(fontWeight: FontWeight.w800),
      ),
    );
  }
}

class _MemberTile extends StatelessWidget {
  const _MemberTile({required this.member, this.summary, required this.onTap});
  final Member member;
  final AttendanceSummary? summary;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final s = summary;
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 4),
      leading: _Avatar(member),
      title: Text(
        member.name,
        style: const TextStyle(fontWeight: FontWeight.w700),
      ),
      subtitle: Text(
        [
          if (member.group.isNotEmpty) member.group,
          if (s != null && s.recorded > 0)
            '${s.attended}/${s.recorded} Sabbaths',
          if (member.status != 'member') Member.statusLabels[member.status]!,
        ].join(' · '),
      ),
      trailing: s != null && s.member.status == 'member' && s.missedInRow >= 3
          ? const Pill('Missing', gold: true)
          : const Icon(Icons.chevron_right_rounded),
      onTap: onTap,
    );
  }
}

/// Add or edit one person in the register.
class MemberEditor extends StatefulWidget {
  const MemberEditor({super.key, this.member});
  final Member? member;

  @override
  State<MemberEditor> createState() => _MemberEditorState();
}

class _MemberEditorState extends State<MemberEditor> {
  final _form = GlobalKey<FormState>();
  late final Member? _m = widget.member;
  late final _name = TextEditingController(text: _m?.name);
  late final _phone = TextEditingController(text: _m?.phone);
  late final _group = TextEditingController(text: _m?.group);
  late final _address = TextEditingController(text: _m?.address);
  late final _notes = TextEditingController(text: _m?.notes);
  late String _gender = _m?.gender ?? '';
  late String _status = _m?.status ?? 'member';
  late bool _baptised = _m?.baptised ?? false;
  late DateTime? _birth = _m?.birthDate;
  late DateTime? _joined = _m?.joinedOn ?? (_m == null ? DateTime.now() : null);
  bool _busy = false;

  @override
  void dispose() {
    for (final c in [_name, _phone, _group, _address, _notes]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _pick(bool birth) async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: (birth ? _birth : _joined) ?? (birth ? DateTime(1990) : now),
      firstDate: DateTime(1920),
      lastDate: now,
    );
    if (picked == null) return;
    setState(() => birth ? _birth = picked : _joined = picked);
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _busy = true);
    final m = Member(
      id: _m?.id ?? '',
      name: _name.text.trim(),
      phone: _phone.text.trim(),
      gender: _gender,
      status: _status,
      baptised: _baptised,
      group: _group.text.trim(),
      address: _address.text.trim(),
      birthDate: _birth,
      joinedOn: _joined,
      notes: _notes.text.trim(),
    );
    await context.repo.saveMember(m);
    if (!mounted) return;
    Navigator.of(context).pop();
    showSnack(context, 'Saved ${m.name}');
  }

  Future<void> _delete() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Remove from the register?'),
        content: const Text(
          'To keep their history, you can set them to Inactive or '
          'Transferred out instead.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Keep'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Remove'),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    await context.repo.deleteMember(_m!.id);
    if (!mounted) return;
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final editing = _m != null;
    final labelStyle = Theme.of(context).textTheme.labelLarge;
    return Scaffold(
      appBar: AppBar(
        title: Text(editing ? _m.name : 'Add to register'),
        actions: [
          if (editing && _m.phone.isNotEmpty)
            IconButton(
              tooltip: 'Call',
              icon: const Icon(Icons.call_rounded),
              onPressed: () => launchUrl(Uri(scheme: 'tel', path: _m.phone)),
            ),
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
            if (editing) ...[
              _AttendanceHistory(member: _m),
              const SizedBox(height: 16),
            ],
            TextFormField(
              key: const Key('member-name'),
              controller: _name,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(labelText: 'Full name'),
              validator: (v) =>
                  (v ?? '').trim().length < 2 ? 'Enter their name' : null,
            ),
            const SizedBox(height: 14),
            TextFormField(
              key: const Key('member-phone'),
              controller: _phone,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(labelText: 'Phone'),
            ),
            const SizedBox(height: 14),
            Text('Status', style: labelStyle),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final s in Member.statuses)
                  ChoiceChip(
                    label: Text(Member.statusLabels[s]!),
                    selected: _status == s,
                    onSelected: (_) => setState(() => _status = s),
                  ),
              ],
            ),
            const SizedBox(height: 14),
            Text('Gender', style: labelStyle),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: [
                for (final g in const {'F': 'Female', 'M': 'Male'}.entries)
                  ChoiceChip(
                    label: Text(g.value),
                    selected: _gender == g.key,
                    onSelected: (on) =>
                        setState(() => _gender = on ? g.key : ''),
                  ),
              ],
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Baptised'),
              value: _baptised,
              onChanged: (v) => setState(() => _baptised = v),
            ),
            TextFormField(
              key: const Key('member-group'),
              controller: _group,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Sabbath School class or ministry',
                hintText: 'e.g. Youth, Adult class A, Pathfinders',
              ),
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _address,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(labelText: 'Address or area'),
            ),
            const SizedBox(height: 6),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.cake_rounded),
              title: const Text('Date of birth'),
              subtitle: Text(_birth == null ? 'Not set' : _day.format(_birth!)),
              onTap: () => _pick(true),
            ),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.event_available_rounded),
              title: const Text('Joined ${Church.name}'),
              subtitle: Text(
                _joined == null ? 'Not set' : _day.format(_joined!),
              ),
              onTap: () => _pick(false),
            ),
            TextFormField(
              controller: _notes,
              minLines: 2,
              maxLines: 5,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Notes (only admins see these)',
              ),
            ),
            const SizedBox(height: 20),
            FilledButton.icon(
              key: const Key('member-save'),
              onPressed: _busy ? null : _save,
              icon: const Icon(Icons.check_rounded),
              label: Text(editing ? 'Save changes' : 'Add to register'),
            ),
          ],
        ),
      ),
    );
  }
}

class _AttendanceHistory extends StatefulWidget {
  const _AttendanceHistory({required this.member});
  final Member member;

  @override
  State<_AttendanceHistory> createState() => _AttendanceHistoryState();
}

class _AttendanceHistoryState extends State<_AttendanceHistory> {
  late final _attendance = context.repo.attendance();

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<AttendanceRecord>>(
      stream: _attendance,
      builder: (context, snap) {
        final records = (snap.data ?? const <AttendanceRecord>[])
            .take(13)
            .toList();
        if (records.isEmpty) return const SizedBox.shrink();
        final s = summarizeAttendance([
          widget.member.status == 'member' || widget.member.status == 'visitor'
              ? widget.member
              : Member(id: widget.member.id, name: widget.member.name),
        ], records).single;
        return Card(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Came ${s.attended} of the last ${s.recorded} Sabbaths',
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 4),
                Text(
                  s.lastSeen == null
                      ? 'Not marked present yet'
                      : 'Last seen ${_day.format(s.lastSeen!)}',
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 5,
                  runSpacing: 5,
                  children: [
                    for (final r in records.reversed)
                      Tooltip(
                        message: _day.format(r.date),
                        child: Container(
                          width: 18,
                          height: 18,
                          decoration: BoxDecoration(
                            color: r.present.contains(widget.member.id)
                                ? Brand.gold
                                : Brand.blueA(0.12),
                            borderRadius: BorderRadius.circular(5),
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

// ---------------------------------------------------------------------------
// Attendance

/// Mark who came on Sabbath, see who has been missing, and past Sabbaths.
class AttendancePage extends StatelessWidget {
  const AttendancePage({super.key, this.initialTab = 0});
  final int initialTab;

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      initialIndex: initialTab,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Attendance'),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Mark'),
              Tab(text: 'Missing'),
              Tab(text: 'History'),
            ],
          ),
        ),
        body: const TabBarView(
          children: [_MarkTab(), _MissingTab(), _HistoryTab()],
        ),
      ),
    );
  }
}

class _MarkTab extends StatefulWidget {
  const _MarkTab();

  @override
  State<_MarkTab> createState() => _MarkTabState();
}

class _MarkTabState extends State<_MarkTab> with AutomaticKeepAliveClientMixin {
  late final _members = context.repo.members();
  late final _attendance = context.repo.attendance();
  final _search = TextEditingController();
  DateTime _date = lastSabbath(DateTime.now());
  Set<String>? _present; // null until loaded for [_date]
  int _visitors = 0;
  bool _dirty = false;
  bool _busy = false;

  @override
  bool get wantKeepAlive => true;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _loadFrom(List<AttendanceRecord> records) {
    if (_present != null) return;
    final saved = records.where((r) => r.id == AttendanceRecord.dayKey(_date));
    _present = saved.isEmpty ? <String>{} : {...saved.first.present};
    _visitors = saved.isEmpty ? 0 : saved.first.visitors;
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      helpText: 'Which Sabbath?',
      selectableDayPredicate: (d) => d.weekday == DateTime.saturday,
    );
    if (picked == null) return;
    setState(() {
      _date = picked;
      _present = null;
      _dirty = false;
    });
  }

  Future<void> _save() async {
    setState(() => _busy = true);
    await context.repo.saveAttendance(
      AttendanceRecord(date: _date, present: _present!, visitors: _visitors),
    );
    if (!mounted) return;
    setState(() {
      _busy = false;
      _dirty = false;
    });
    showSnack(
      context,
      'Saved: ${_present!.length + _visitors} at church on '
      '${DateFormat('d MMMM').format(_date)}',
    );
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return StreamBuilder<List<Member>>(
      stream: _members,
      builder: (context, m) => StreamBuilder<List<AttendanceRecord>>(
        stream: _attendance,
        builder: (context, a) {
          if (!m.hasData || !a.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          _loadFrom(a.data!);
          final present = _present!;
          final q = _search.text.trim().toLowerCase();
          final people = m.data!
              .where((x) => x.expected)
              .where((x) => q.isEmpty || x.name.toLowerCase().contains(q))
              .toList();
          return Column(
            children: [
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                  children: [
                    Card(
                      child: ListTile(
                        leading: const Icon(Icons.event_rounded),
                        title: Text(_sabbath.format(_date)),
                        subtitle: const Text('Tap to choose another Sabbath'),
                        onTap: _pickDate,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: AdminStat(
                            label: 'Members present',
                            value: '${present.length}',
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: AdminStat(
                            label: 'Total with visitors',
                            value: '${present.length + _visitors}',
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 6,
                        ),
                        child: Row(
                          children: [
                            const Expanded(
                              child: Text(
                                'Visitors not in the register',
                                style: TextStyle(fontWeight: FontWeight.w700),
                              ),
                            ),
                            IconButton(
                              tooltip: 'One fewer visitor',
                              onPressed: _visitors == 0
                                  ? null
                                  : () => setState(() {
                                      _visitors--;
                                      _dirty = true;
                                    }),
                              icon: const Icon(Icons.remove_rounded),
                            ),
                            Text(
                              '$_visitors',
                              key: const Key('visitor-count'),
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            IconButton(
                              tooltip: 'One more visitor',
                              onPressed: () => setState(() {
                                _visitors++;
                                _dirty = true;
                              }),
                              icon: const Icon(Icons.add_rounded),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: _search,
                      onChanged: (_) => setState(() {}),
                      decoration: const InputDecoration(
                        hintText: 'Find a name',
                        prefixIcon: Icon(Icons.search_rounded),
                      ),
                    ),
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton(
                        onPressed: () => setState(() {
                          final ids = people.map((p) => p.id);
                          final all = ids.every(present.contains);
                          all ? present.removeAll(ids) : present.addAll(ids);
                          _dirty = true;
                        }),
                        child: Text(
                          people.every((p) => present.contains(p.id))
                              ? 'Clear all'
                              : 'Tick all',
                        ),
                      ),
                    ),
                    for (final p in people)
                      CheckboxListTile(
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 4,
                        ),
                        secondary: _Avatar(p),
                        title: Text(p.name),
                        subtitle: Text(
                          p.status == 'visitor'
                              ? 'Visitor'
                              : (p.group.isEmpty ? 'Member' : p.group),
                        ),
                        value: present.contains(p.id),
                        onChanged: (v) => setState(() {
                          v == true ? present.add(p.id) : present.remove(p.id);
                          _dirty = true;
                        }),
                      ),
                  ],
                ),
              ),
              SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
                  child: SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      key: const Key('attendance-save'),
                      onPressed: _busy || !_dirty ? null : _save,
                      icon: const Icon(Icons.save_rounded),
                      label: Text(
                        _dirty ? 'Save attendance' : 'Attendance saved',
                      ),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _MissingTab extends StatefulWidget {
  const _MissingTab();

  @override
  State<_MissingTab> createState() => _MissingTabState();
}

class _MissingTabState extends State<_MissingTab> {
  late final _members = context.repo.members();
  late final _attendance = context.repo.attendance();

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<Member>>(
      stream: _members,
      builder: (context, m) => StreamBuilder<List<AttendanceRecord>>(
        stream: _attendance,
        builder: (context, a) {
          if (!m.hasData || !a.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final missing = missingMembers(m.data!, a.data!);
          if (missing.isEmpty) {
            return const MessageView(
              icon: Icons.favorite_rounded,
              text: 'Nobody has missed three Sabbaths in a row.',
            );
          }
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
            children: [
              Text(
                'These members have missed 3 or more Sabbaths in a row. '
                'A call or visit from an elder or deaconess can help.',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 12),
              for (final s in missing)
                Card(
                  child: ListTile(
                    leading: _Avatar(s.member),
                    title: Text(
                      s.member.name,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    subtitle: Text(
                      'Missed ${s.missedInRow} Sabbaths · '
                      '${s.lastSeen == null ? 'not seen recently' : 'last seen ${_day.format(s.lastSeen!)}'}',
                    ),
                    trailing: s.member.phone.isEmpty
                        ? null
                        : IconButton.filledTonal(
                            tooltip: 'Call ${s.member.name}',
                            onPressed: () => launchUrl(
                              Uri(scheme: 'tel', path: s.member.phone),
                            ),
                            icon: const Icon(Icons.call_rounded),
                          ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _HistoryTab extends StatefulWidget {
  const _HistoryTab();

  @override
  State<_HistoryTab> createState() => _HistoryTabState();
}

class _HistoryTabState extends State<_HistoryTab> {
  late final _attendance = context.repo.attendance();

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<AttendanceRecord>>(
      stream: _attendance,
      builder: (context, snap) {
        if (!snap.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        final records = snap.data!;
        if (records.isEmpty) {
          return const MessageView(
            icon: Icons.fact_check_rounded,
            text: 'No attendance saved yet. Use the Mark tab on Sabbath.',
          );
        }
        final best = records
            .map((r) => r.total)
            .reduce((a, b) => a > b ? a : b);
        final avg =
            records.take(13).map((r) => r.total).reduce((a, b) => a + b) /
            records.take(13).length;
        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
          children: [
            Row(
              children: [
                Expanded(
                  child: AdminStat(
                    label: 'Average (13 weeks)',
                    value: avg.toStringAsFixed(0),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: AdminStat(label: 'Highest', value: '$best'),
                ),
              ],
            ),
            const SizedBox(height: 14),
            for (final r in records)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Row(
                  children: [
                    SizedBox(
                      width: 92,
                      child: Text(
                        DateFormat('d MMM y').format(r.date),
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                    Expanded(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(6),
                        child: LinearProgressIndicator(
                          value: best == 0 ? 0 : r.total / best,
                          minHeight: 14,
                          color: Brand.gold,
                          backgroundColor: Brand.blueA(0.1),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    SizedBox(
                      width: 64,
                      child: Text(
                        '${r.total}',
                        textAlign: TextAlign.right,
                        style: const TextStyle(fontWeight: FontWeight.w800),
                      ),
                    ),
                  ],
                ),
              ),
            Text(
              'Totals include visitors who are not in the register.',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        );
      },
    );
  }
}
