import 'package:material_ui/material_ui.dart';

import '../data/church_repository.dart';
import '../data/models.dart';
import '../theme.dart';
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
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
          child: SearchBar(
            elevation: const WidgetStatePropertyAll(1),
            backgroundColor: WidgetStatePropertyAll(Theme.of(context).colorScheme.surface),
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
                contentPadding: const EdgeInsets.fromLTRB(12, 6, 12, 6),
                leading: Container(
                  width: 46,
                  height: 46,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(gradient: Brand.headerGradient, borderRadius: BorderRadius.circular(14)),
                  child: Text('${h.number}',
                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 16)),
                ),
                title: Text(h.title, style: const TextStyle(fontWeight: FontWeight.w600)),
                trailing: const Icon(Icons.chevron_right_rounded),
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
            Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Container(
                width: 30,
                height: 30,
                margin: const EdgeInsets.only(right: 14, top: 2),
                alignment: Alignment.center,
                decoration: const BoxDecoration(color: Brand.gold, shape: BoxShape.circle),
                child: Text('${i + 1}',
                    style: const TextStyle(color: Brand.navy, fontWeight: FontWeight.w800)),
              ),
              Expanded(child: Text(h.verses[i], style: style)),
            ]),
            if (h.chorus != null) ...[
              const SizedBox(height: 12),
              Padding(
                padding: const EdgeInsets.only(left: 44),
                child: Container(
                  padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
                  decoration: const BoxDecoration(
                    border: Border(left: BorderSide(color: Brand.royal, width: 3)),
                  ),
                  child: Text(h.chorus!, style: style.copyWith(fontStyle: FontStyle.italic)),
                ),
              ),
            ],
            const SizedBox(height: 24),
          ],
        ],
      ),
    );
  }
}
