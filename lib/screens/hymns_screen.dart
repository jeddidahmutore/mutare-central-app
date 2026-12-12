import 'package:material_ui/material_ui.dart';

import '../data/church_repository.dart';
import '../data/models.dart';
import '../widgets/common.dart';

class HymnsScreen extends StatefulWidget {
  const HymnsScreen({super.key});

  @override
  State<HymnsScreen> createState() => _HymnsScreenState();
}

class _HymnsScreenState extends State<HymnsScreen> {
  String _query = '';
  late final Stream<List<Hymn>> _hymns = context.repo.hymns();

  bool _matches(Hymn h) {
    final q = _query.trim().toLowerCase();
    if (q.isEmpty) return true;
    return h.number.toString() == q ||
        h.title.toLowerCase().contains(q) ||
        h.verses.any((v) => v.toLowerCase().contains(q));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Hymnal')),
      body: Column(children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
          child: SearchBar(
            hintText: 'Search by number, title or words',
            leading: const Icon(Icons.search),
            onChanged: (v) => setState(() => _query = v),
          ),
        ),
        Expanded(
          child: StreamListView<Hymn>(
            stream: _hymns,
            filter: _matches,
            emptyMessage: 'No hymns found.',
            itemBuilder: (context, h) => Card(
              child: ListTile(
                leading: CircleAvatar(child: Text('${h.number}')),
                title: Text(h.title),
                subtitle: h.category.isEmpty ? null : Text(h.category),
                onTap: () => Navigator.of(context)
                    .push(MaterialPageRoute(builder: (_) => HymnDetailScreen(hymn: h))),
              ),
            ),
          ),
        ),
      ]),
    );
  }
}

class HymnDetailScreen extends StatefulWidget {
  const HymnDetailScreen({super.key, required this.hymn});
  final Hymn hymn;

  @override
  State<HymnDetailScreen> createState() => _HymnDetailScreenState();
}

class _HymnDetailScreenState extends State<HymnDetailScreen> {
  double _fontSize = 20;

  @override
  Widget build(BuildContext context) {
    final h = widget.hymn;
    final style = TextStyle(fontSize: _fontSize, height: 1.5);
    return Scaffold(
      appBar: AppBar(
        title: Text('${h.number}. ${h.title}'),
        actions: [
          IconButton(
            tooltip: 'Smaller text',
            icon: const Icon(Icons.text_decrease),
            onPressed: () => setState(() => _fontSize = (_fontSize - 2).clamp(14, 36)),
          ),
          IconButton(
            tooltip: 'Larger text',
            icon: const Icon(Icons.text_increase),
            onPressed: () => setState(() => _fontSize = (_fontSize + 2).clamp(14, 36)),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          for (var i = 0; i < h.verses.length; i++) ...[
            Text('${i + 1}', style: Theme.of(context).textTheme.labelLarge),
            Text(h.verses[i], style: style),
            if (h.chorus != null) ...[
              const SizedBox(height: 12),
              Padding(
                padding: const EdgeInsets.only(left: 24),
                child: Text(h.chorus!, style: style.copyWith(fontStyle: FontStyle.italic)),
              ),
            ],
            const SizedBox(height: 24),
          ],
        ],
      ),
    );
  }
}
