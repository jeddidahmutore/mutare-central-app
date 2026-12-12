import 'package:material_ui/material_ui.dart';

import '../services/bible_service.dart';
import '../theme.dart';
import '../widgets/common.dart';

class BibleScreen extends StatefulWidget {
  const BibleScreen({super.key});

  @override
  State<BibleScreen> createState() => _BibleScreenState();
}

class _BibleScreenState extends State<BibleScreen> {
  String _translation = 'kjv';

  @override
  Widget build(BuildContext context) {
    final books = BibleService.books;
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Bible'),
          actions: [
            PopupMenuButton<String>(
              tooltip: 'Translation',
              icon: const Icon(Icons.translate),
              initialValue: _translation,
              onSelected: (v) => setState(() => _translation = v),
              itemBuilder: (_) => [
                for (final e in BibleService.translations.entries)
                  PopupMenuItem(value: e.key, child: Text(e.value)),
              ],
            ),
          ],
          bottom: const TabBar(tabs: [Tab(text: 'Old Testament'), Tab(text: 'New Testament')]),
        ),
        body: TabBarView(children: [
          for (final ot in [true, false])
            ListView(children: [
              for (final b in books.where((b) => b.oldTestament == ot))
                ListTile(
                  leading: Container(
                    width: 40,
                    height: 40,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: Brand.royal.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(b.name.replaceAll(' ', '').substring(0, 2).toUpperCase(),
                        style: const TextStyle(color: Brand.royal, fontWeight: FontWeight.w800, fontSize: 13)),
                  ),
                  title: Text(b.name, style: const TextStyle(fontWeight: FontWeight.w600)),
                  subtitle: Text('${b.chapters} chapter${b.chapters == 1 ? '' : 's'}'),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => _pickChapter(b),
                ),
            ]),
        ]),
      ),
    );
  }

  void _pickChapter(BibleBook book) {
    if (book.chapters == 1) return _open(book, 1);
    showModalBottomSheet(
      context: context,
      builder: (ctx) => GridView.count(
        padding: const EdgeInsets.all(16),
        crossAxisCount: 6,
        mainAxisSpacing: 8,
        crossAxisSpacing: 8,
        children: [
          for (var c = 1; c <= book.chapters; c++)
            OutlinedButton(
              style: OutlinedButton.styleFrom(padding: EdgeInsets.zero),
              onPressed: () {
                Navigator.pop(ctx);
                _open(book, c);
              },
              child: Text('$c'),
            ),
        ],
      ),
    );
  }

  void _open(BibleBook book, int chapter) => Navigator.of(context).push(MaterialPageRoute(
      builder: (_) => ChapterScreen(
          book: book, chapter: chapter, service: BibleService(translation: _translation))));
}

class ChapterScreen extends StatefulWidget {
  const ChapterScreen({super.key, required this.book, required this.chapter, required this.service});
  final BibleBook book;
  final int chapter;
  final BibleService service;

  @override
  State<ChapterScreen> createState() => _ChapterScreenState();
}

class _ChapterScreenState extends State<ChapterScreen> {
  late int _chapter = widget.chapter;
  late Future<List<BibleVerse>> _verses = _load();

  Future<List<BibleVerse>> _load() => widget.service.fetchChapter(widget.book, _chapter);

  void _go(int delta) => setState(() {
        _chapter += delta;
        _verses = _load();
      });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('${widget.book.name} $_chapter')),
      body: FutureBuilder<List<BibleVerse>>(
        future: _verses,
        builder: (context, snap) {
          if (snap.hasError) {
            return MessageView(
                icon: Icons.wifi_off,
                text: 'Could not load this chapter. Check your connection.\n${snap.error}');
          }
          if (!snap.hasData) return const Center(child: CircularProgressIndicator());
          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              for (final v in snap.data!)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Text.rich(TextSpan(children: [
                    TextSpan(
                        text: '${v.number} ',
                        style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Theme.of(context).colorScheme.primary)),
                    TextSpan(text: v.text),
                  ]), style: const TextStyle(fontSize: 18, height: 1.5)),
                ),
            ],
          );
        },
      ),
      bottomNavigationBar: BottomAppBar(
        child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          TextButton.icon(
            onPressed: _chapter > 1 ? () => _go(-1) : null,
            icon: const Icon(Icons.chevron_left),
            label: const Text('Previous'),
          ),
          TextButton.icon(
            onPressed: _chapter < widget.book.chapters ? () => _go(1) : null,
            icon: const Icon(Icons.chevron_right),
            label: const Text('Next'),
          ),
        ]),
      ),
    );
  }
}
