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
          bottom: const PreferredSize(
            preferredSize: Size.fromHeight(56),
            child: Padding(
              padding: EdgeInsets.fromLTRB(12, 0, 12, 12),
              child: TabBar(
                tabs: [
                  Tab(text: 'Old Testament'),
                  Tab(text: 'New Testament'),
                ],
              ),
            ),
          ),
        ),
        body: TabBarView(
          children: [
            for (final ot in [true, false])
              ListView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.symmetric(vertical: 8),
                children: [
                  for (final b in books.where((b) => b.oldTestament == ot))
                    ListTile(
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 2,
                      ),
                      leading: IconBadge(
                        label: b.name
                            .replaceAll(' ', '')
                            .substring(0, 2)
                            .toUpperCase(),
                        size: 42,
                      ),
                      title: Text(
                        b.name,
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      subtitle: Text(
                        '${b.chapters} chapter${b.chapters == 1 ? '' : 's'}',
                      ),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () => _pickChapter(b),
                    ),
                ],
              ),
          ],
        ),
      ),
    );
  }

  void _pickChapter(BibleBook book) {
    if (book.chapters == 1) return _open(book, 1);
    showModalBottomSheet(
      context: context,
      showDragHandle: true,
      builder: (ctx) => GridView.count(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
        crossAxisCount: 6,
        mainAxisSpacing: 8,
        crossAxisSpacing: 8,
        children: [
          for (var c = 1; c <= book.chapters; c++)
            OutlinedButton(
              style: OutlinedButton.styleFrom(
                padding: EdgeInsets.zero,
                minimumSize: const Size(44, 44),
              ),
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

  void _open(BibleBook book, int chapter) => Navigator.of(context).push(
    MaterialPageRoute(
      builder: (_) => ChapterScreen(
        book: book,
        chapter: chapter,
        service: BibleService(translation: _translation),
      ),
    ),
  );
}

/// Swipe left and right to move between chapters.
class ChapterScreen extends StatefulWidget {
  const ChapterScreen({
    super.key,
    required this.book,
    required this.chapter,
    required this.service,
  });
  final BibleBook book;
  final int chapter;
  final BibleService service;

  @override
  State<ChapterScreen> createState() => _ChapterScreenState();
}

class _ChapterScreenState extends State<ChapterScreen> {
  late final PageController _pages = PageController(
    initialPage: widget.chapter - 1,
  );
  late int _chapter = widget.chapter;
  final _cache = <int, Future<List<BibleVerse>>>{};

  Future<List<BibleVerse>> _load(int c) =>
      _cache[c] ??= widget.service.fetchChapter(widget.book, c);

  void _go(int delta) => _pages.animateToPage(
    _chapter - 1 + delta,
    duration: const Duration(milliseconds: 320),
    curve: Curves.easeOutCubic,
  );

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('${widget.book.name} $_chapter')),
      body: PageView.builder(
        controller: _pages,
        itemCount: widget.book.chapters,
        onPageChanged: (i) => setState(() => _chapter = i + 1),
        itemBuilder: (context, i) => FutureBuilder<List<BibleVerse>>(
          future: _load(i + 1),
          builder: (context, snap) {
            if (snap.hasError) {
              return MessageView(
                icon: Icons.wifi_off_rounded,
                text: 'Could not load this chapter. Check your connection and try again.',
              );
            }
            if (!snap.hasData) {
              return const Center(child: CircularProgressIndicator());
            }
            final fg = Theme.of(context).colorScheme.onSurface;
            return ListView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(22, 24, 22, 32),
              children: [
                Text(
                  '${widget.book.name} ${i + 1}',
                  style: TextStyle(
                    fontFamily: Brand.lineFont,
                    fontSize: 28,
                    fontWeight: FontWeight.w600,
                    color: fg,
                  ),
                ),
                const SizedBox(height: 18),
                for (final v in snap.data!)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Text.rich(
                      TextSpan(
                        children: [
                          TextSpan(
                            text: '${v.number}  ',
                            style: const TextStyle(
                              fontFamily: 'Jakarta',
                              fontSize: 13,
                              fontWeight: FontWeight.w800,
                              color: Brand.gold,
                            ),
                          ),
                          TextSpan(text: v.text),
                        ],
                      ),
                      style: TextStyle(
                        fontFamily: Brand.lineFont,
                        fontSize: 19,
                        height: 1.65,
                        color: fg,
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _chapter > 1 ? () => _go(-1) : null,
                  icon: const Icon(Icons.chevron_left_rounded),
                  label: const Text('Previous'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton.icon(
                  onPressed: _chapter < widget.book.chapters
                      ? () => _go(1)
                      : null,
                  iconAlignment: IconAlignment.end,
                  icon: const Icon(Icons.chevron_right_rounded),
                  label: const Text('Next'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
