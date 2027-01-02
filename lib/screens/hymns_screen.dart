import 'package:material_ui/material_ui.dart';

import '../data/church_repository.dart';
import '../data/models.dart';
import '../services/hymn_search.dart';
import '../services/hymnal_service.dart';
import '../theme.dart';
import '../widgets/common.dart';

class HymnsScreen extends StatefulWidget {
  const HymnsScreen({super.key});

  @override
  State<HymnsScreen> createState() => _HymnsScreenState();
}

class _HymnsScreenState extends State<HymnsScreen> {
  String _query = '';
  String? _category;
  String _book = 'sdah';
  String _language = 'English';
  late Stream<List<Hymn>> _hymns = _streamFor();

  Stream<List<Hymn>> _streamFor() => _book == 'more'
      ? context.repo.hymns()
      : HymnalService.bookStream(_book, _language);

  void _pickBook(String id) => setState(() {
    _book = id;
    _category = null;
    _hymns = _streamFor();
  });

  List<Hymn> _filter(List<Hymn> all) => searchHymns([
    for (final h in all)
      if (_category == null || h.category == _category) h,
  ], _query);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Hymnal'),
        actions: [
          IconButton(
            tooltip: 'More hymns',
            isSelected: _book == 'more',
            icon: const Icon(Icons.library_music_outlined),
            selectedIcon: const Icon(Icons.library_music_rounded),
            onPressed: () => _pickBook(_book == 'more' ? 'sdah' : 'more'),
          ),
          PopupMenuButton<String>(
            tooltip: 'Language',
            initialValue: _language,
            onSelected: (v) => setState(() {
              _language = v;
              _hymns = _streamFor();
            }),
            itemBuilder: (_) => [
              for (final l
                  in hymnbooks.firstWhere((b) => b.id == _book).languages)
                PopupMenuItem(value: l, child: Text(l)),
              const PopupMenuItem(
                enabled: false,
                child: Text(
                  'More languages can be added once the church '
                  'has permission for those hymnbooks.',
                ),
              ),
            ],
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Row(
                children: [
                  const Icon(
                    Icons.translate_rounded,
                    color: Brand.gold,
                    size: 20,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    _language,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 12),
        ],
      ),
      body: StreamBuilder<List<Hymn>>(
        stream: _hymns,
        builder: (context, snap) {
          if (!snap.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final all = snap.data!;
          // The most-used topics, so the chips stay a short list.
          final counts = <String, int>{};
          for (final h in all) {
            if (h.category.isNotEmpty) {
              counts[h.category] = (counts[h.category] ?? 0) + 1;
            }
          }
          final categories =
              (counts.keys.toList()
                    ..sort((a, b) => counts[b]!.compareTo(counts[a]!)))
                  .take(12)
                  .toList()
                ..sort();
          final hymns = _filter(all);
          return Column(
            children: [
              Container(
                color: Brand.blue,
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                child: _BookSlider(
                  books: hymnbooks.where((b) => b.id != 'more').toList(),
                  selected: _book,
                  onChanged: _pickBook,
                ),
              ),
              Container(
                color: Brand.blue,
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                child: TextField(
                  onChanged: (v) => setState(() => _query = v),
                  style: const TextStyle(fontWeight: FontWeight.w600),
                  decoration: InputDecoration(
                    hintText: 'Search ${all.length} hymns',
                    prefixIcon: const Icon(Icons.search_rounded),
                    contentPadding: const EdgeInsets.symmetric(vertical: 14),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
              ),
              if (categories.isNotEmpty)
                SizedBox(
                  height: 56,
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(16, 10, 16, 6),
                    scrollDirection: Axis.horizontal,
                    physics: const BouncingScrollPhysics(),
                    children: [
                      for (final c in [null, ...categories])
                        Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: ChoiceChip(
                            label: Text(c ?? 'All'),
                            selected: _category == c,
                            showCheckmark: false,
                            onSelected: (_) => setState(() => _category = c),
                          ),
                        ),
                    ],
                  ),
                ),
              Expanded(
                child: GestureDetector(
                  behavior: HitTestBehavior.translucent,
                  onHorizontalDragEnd: (d) {
                    final v = d.primaryVelocity ?? 0;
                    if (v.abs() < 300) return;
                    final order = hymnbooks.map((b) => b.id).toList();
                    final next = order.indexOf(_book) + (v < 0 ? 1 : -1);
                    if (next >= 0 && next < order.length) {
                      _pickBook(order[next]);
                    }
                  },
                  child: hymns.isEmpty
                      ? const MessageView(
                          icon: Icons.music_off_rounded,
                          text: 'No hymns match your search.',
                        )
                      : ListView.separated(
                          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                          physics: const BouncingScrollPhysics(
                            parent: AlwaysScrollableScrollPhysics(),
                          ),
                          itemCount: hymns.length,
                          separatorBuilder: (_, _) =>
                              const SizedBox(height: 10),
                          itemBuilder: (context, i) => _HymnTile(
                            hymn: hymns[i],
                            onTap: () => Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => HymnDetailScreen(
                                  hymns: hymns,
                                  initialIndex: i,
                                ),
                              ),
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

class _HymnTile extends StatelessWidget {
  const _HymnTile({required this.hymn, required this.onTap});
  final Hymn hymn;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Pressable(
      onTap: onTap,
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              IconBadge(label: '${hymn.number}', size: 48),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(hymn.title, style: t.titleMedium),
                    const SizedBox(height: 2),
                    Text(
                      [
                        if (hymn.author.isNotEmpty) hymn.author,
                        hymn.verses.isEmpty
                            ? 'Title only'
                            : '${hymn.verses.length} verses',
                      ].join(' · '),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: t.bodySmall?.copyWith(fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.chevron_right_rounded,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Swipe left and right to move between hymns.
class HymnDetailScreen extends StatefulWidget {
  const HymnDetailScreen({
    super.key,
    required this.hymns,
    required this.initialIndex,
  });
  final List<Hymn> hymns;
  final int initialIndex;

  @override
  State<HymnDetailScreen> createState() => _HymnDetailScreenState();
}

class _HymnDetailScreenState extends State<HymnDetailScreen> {
  late final PageController _pages = PageController(
    initialPage: widget.initialIndex,
  );
  late int _index = widget.initialIndex;
  double _fontSize = 18;

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  void _step(int delta) => _pages.animateToPage(
    _index + delta,
    duration: const Duration(milliseconds: 320),
    curve: Curves.easeOutCubic,
  );

  @override
  Widget build(BuildContext context) {
    final h = widget.hymns[_index];
    return Scaffold(
      appBar: AppBar(
        title: Text('Hymn ${h.number}'),
        actions: [
          IconButton(
            tooltip: 'Smaller text',
            icon: const Icon(Icons.text_decrease_rounded),
            onPressed: () =>
                setState(() => _fontSize = (_fontSize - 2).clamp(14, 34)),
          ),
          IconButton(
            tooltip: 'Larger text',
            icon: const Icon(Icons.text_increase_rounded),
            onPressed: () =>
                setState(() => _fontSize = (_fontSize + 2).clamp(14, 34)),
          ),
        ],
      ),
      body: PageView.builder(
        controller: _pages,
        itemCount: widget.hymns.length,
        onPageChanged: (i) => setState(() => _index = i),
        itemBuilder: (context, i) =>
            _HymnPage(hymn: widget.hymns[i], fontSize: _fontSize),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _index > 0 ? () => _step(-1) : null,
                  icon: const Icon(Icons.chevron_left_rounded),
                  label: const Text('Previous'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton.icon(
                  onPressed: _index < widget.hymns.length - 1
                      ? () => _step(1)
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

class _HymnPage extends StatelessWidget {
  const _HymnPage({required this.hymn, required this.fontSize});
  final Hymn hymn;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    final h = hymn;
    final fg = Theme.of(context).colorScheme.onSurface;
    final style = TextStyle(
      fontFamily: Brand.lineFont,
      fontSize: fontSize,
      height: 1.6,
      color: fg,
    );
    return ListView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(22, 24, 22, 32),
      children: [
        Text(
          h.title,
          style: TextStyle(
            fontFamily: Brand.lineFont,
            fontSize: 28,
            fontWeight: FontWeight.w600,
            color: fg,
            height: 1.2,
          ),
        ),
        if (h.author.isNotEmpty) ...[
          const SizedBox(height: 6),
          Text(
            h.author,
            style: TextStyle(
              color: fg.withValues(alpha: 0.6),
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          children: [
            if (h.category.isNotEmpty) Pill(h.category),
            if (h.verses.isNotEmpty) Pill('${h.verses.length} verses'),
          ],
        ),
        const SizedBox(height: 24),
        if (h.verses.isEmpty)
          Text(
            'The words of this hymn are under copyright, so they can\'t be '
            'shown here. Sing it from your SDA Hymnal, number ${h.number}.',
            style: style,
          ),
        for (var i = 0; i < h.verses.length; i++) ...[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 30,
                height: 30,
                margin: const EdgeInsets.only(right: 14, top: 4),
                alignment: Alignment.center,
                decoration: const BoxDecoration(
                  color: Brand.gold,
                  shape: BoxShape.circle,
                ),
                child: Text(
                  '${i + 1}',
                  style: const TextStyle(
                    color: Brand.blue,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              Expanded(child: Text(h.verses[i], style: style)),
            ],
          ),
          if (h.chorus != null && i == 0) ...[
            const SizedBox(height: 14),
            Container(
              margin: const EdgeInsets.only(left: 44),
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
              decoration: BoxDecoration(
                color: Brand.gold.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'REFRAIN',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.2,
                      color: Brand.blue,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    h.chorus!,
                    style: style.copyWith(fontStyle: FontStyle.italic),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 22),
        ],
        Center(
          child: Text(
            'Swipe for the next hymn',
            style: TextStyle(
              color: fg.withValues(alpha: 0.4),
              fontWeight: FontWeight.w600,
              fontSize: 12,
            ),
          ),
        ),
      ],
    );
  }
}

/// Two-sided switch between hymnbooks. Tap a side, or slide left or right.
class _BookSlider extends StatelessWidget {
  const _BookSlider({
    required this.books,
    required this.selected,
    required this.onChanged,
  });
  final List<Hymnbook> books;
  final String selected;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final i = books.indexWhere((b) => b.id == selected);
    return GestureDetector(
      onHorizontalDragEnd: (d) {
        final v = d.primaryVelocity ?? 0;
        if (v.abs() < 100) return;
        final next = (i < 0 ? 0 : i) + (v > 0 ? 1 : -1);
        if (next >= 0 && next < books.length) onChanged(books[next].id);
      },
      child: Container(
        height: 48,
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(24),
        ),
        child: Stack(
          children: [
            if (i >= 0)
              AnimatedAlign(
                duration: const Duration(milliseconds: 320),
                curve: Curves.easeOutCubic,
                alignment: Alignment(
                  books.length == 1 ? 0 : -1 + 2 * i / (books.length - 1),
                  0,
                ),
                child: FractionallySizedBox(
                  widthFactor: 1 / books.length,
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                    ),
                  ),
                ),
              ),
            Row(
              children: [
                for (final b in books)
                  Expanded(
                    child: Semantics(
                      button: true,
                      selected: b.id == selected,
                      child: InkWell(
                        borderRadius: BorderRadius.circular(20),
                        onTap: () => onChanged(b.id),
                        child: Center(
                          child: AnimatedDefaultTextStyle(
                            duration: const Duration(milliseconds: 240),
                            style: TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 15,
                              color: b.id == selected
                                  ? Brand.blue
                                  : Colors.white.withValues(alpha: 0.8),
                            ),
                            child: Text(b.name),
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
