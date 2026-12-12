import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

import '../data/church_repository.dart';
import '../data/models.dart';
import '../theme.dart';
import '../widgets/common.dart';

const _days = [
  'Sabbath',
  'Sunday',
  'Monday',
  'Tuesday',
  'Wednesday',
  'Thursday',
  'Friday',
];

/// Sabbath School quarterly: swipe between weeks and tick off daily study.
class QuarterlyScreen extends StatefulWidget {
  const QuarterlyScreen({super.key});

  @override
  State<QuarterlyScreen> createState() => _QuarterlyScreenState();
}

class _QuarterlyScreenState extends State<QuarterlyScreen> {
  late final Future<Quarterly> _quarterly = context.repo.quarterly();
  final Future<SharedPreferences> _prefs = SharedPreferences.getInstance();
  PageController? _pages;
  final _chips = ScrollController();
  static const _chipWidth = 96.0;
  int _week = 0;

  @override
  void dispose() {
    _pages?.dispose();
    _chips.dispose();
    super.dispose();
  }

  void _goTo(int i) => _pages?.animateToPage(
    i,
    duration: const Duration(milliseconds: 380),
    curve: Curves.easeOutCubic,
  );

  /// Keeps the selected week chip in view.
  void _revealChip(int i, {bool animate = true}) {
    if (!_chips.hasClients) return;
    final target = (i * (_chipWidth + 8) - 120).clamp(
      0.0,
      _chips.position.maxScrollExtent,
    );
    animate
        ? _chips.animateTo(
            target,
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeOutCubic,
          )
        : _chips.jumpTo(target);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Sabbath School')),
      body: FutureBuilder(
        future: Future.wait([_quarterly, _prefs]),
        builder: (context, snap) {
          if (snap.hasError) {
            return MessageView(
              icon: Icons.wifi_off_rounded,
              text: '${snap.error}',
            );
          }
          if (!snap.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final q = snap.data![0] as Quarterly;
          final prefs = snap.data![1] as SharedPreferences;
          if (q.weeks.isEmpty) {
            return const MessageView(
              icon: Icons.menu_book_rounded,
              text: 'No quarterly yet.',
            );
          }
          if (_pages == null) {
            _week = q.weekIndexFor(DateTime.now());
            _pages = PageController(initialPage: _week, viewportFraction: 0.9);
            WidgetsBinding.instance.addPostFrameCallback(
              (_) => _revealChip(_week, animate: false),
            );
          }
          return Column(
            children: [
              _QuarterHeader(quarterly: q),
              SizedBox(
                height: 52,
                child: ListView.separated(
                  controller: _chips,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  scrollDirection: Axis.horizontal,
                  itemCount: q.weeks.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 8),
                  itemBuilder: (context, i) => SizedBox(
                    width: _chipWidth,
                    child: ChoiceChip(
                      label: SizedBox(
                        width: double.infinity,
                        child: Text(
                          'Week ${q.weeks[i].number}',
                          textAlign: TextAlign.center,
                        ),
                      ),
                      selected: i == _week,
                      showCheckmark: false,
                      onSelected: (_) => _goTo(i),
                    ),
                  ),
                ),
              ),
              Expanded(
                child: PageView.builder(
                  controller: _pages,
                  itemCount: q.weeks.length,
                  onPageChanged: (i) {
                    setState(() => _week = i);
                    _revealChip(i);
                  },
                  itemBuilder: (context, i) => Padding(
                    padding: const EdgeInsets.fromLTRB(6, 8, 6, 20),
                    child: _WeekCard(
                      quarterly: q,
                      week: q.weeks[i],
                      prefs: prefs,
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: PageDots(count: q.weeks.length, index: _week),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _QuarterHeader extends StatelessWidget {
  const _QuarterHeader({required this.quarterly});
  final Quarterly quarterly;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
    decoration: const BoxDecoration(
      color: Brand.blue,
      borderRadius: BorderRadius.vertical(bottom: Radius.circular(28)),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'ADULT BIBLE STUDY GUIDE',
          style: TextStyle(
            color: Brand.gold,
            fontSize: 12,
            fontWeight: FontWeight.w800,
            letterSpacing: 1.2,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          quarterly.title,
          style: const TextStyle(
            fontFamily: Brand.lineFont,
            color: Brand.white,
            fontSize: 26,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          quarterly.period,
          style: TextStyle(
            color: Brand.whiteA(0.75),
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    ),
  );
}

class _WeekCard extends StatefulWidget {
  const _WeekCard({
    required this.quarterly,
    required this.week,
    required this.prefs,
  });
  final Quarterly quarterly;
  final LessonWeek week;
  final SharedPreferences prefs;

  @override
  State<_WeekCard> createState() => _WeekCardState();
}

class _WeekCardState extends State<_WeekCard> {
  String _key(int day) =>
      'qtr_${widget.quarterly.title}_${widget.week.number}_$day';

  bool _done(int day) => widget.prefs.getBool(_key(day)) ?? false;

  Future<void> _toggle(int day) async {
    await widget.prefs.setBool(_key(day), !_done(day));
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final w = widget.week;
    final t = Theme.of(context).textTheme;
    final done = List.generate(7, _done).where((d) => d).length;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    return Card(
      elevation: 3,
      child: ListView(
        padding: const EdgeInsets.all(20),
        physics: const BouncingScrollPhysics(),
        children: [
          Row(
            children: [
              IconBadge(label: '${w.number}', size: 52),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${shortDate.format(w.start)} – ${shortDate.format(w.end)}',
                      style: t.labelLarge?.copyWith(color: t.bodySmall?.color),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      w.title,
                      style: t.titleLarge?.copyWith(
                        fontFamily: Brand.lineFont,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: LinearProgressIndicator(value: done / 7, minHeight: 8),
                ),
              ),
              const SizedBox(width: 12),
              Text('$done of 7 days', style: t.labelLarge),
            ],
          ),
          const SizedBox(height: 12),
          for (var d = 0; d < 7; d++)
            _DayTile(
              day: _days[d],
              date: w.start.add(Duration(days: d)),
              isToday: w.start.add(Duration(days: d)) == today,
              done: _done(d),
              onTap: () => _toggle(d),
            ),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: () => launchUrl(
              Uri.parse(w.url),
              mode: LaunchMode.externalApplication,
            ),
            icon: const Icon(Icons.menu_book_rounded),
            label: const Text("Read this week's lesson"),
          ),
        ],
      ),
    );
  }
}

class _DayTile extends StatelessWidget {
  const _DayTile({
    required this.day,
    required this.date,
    required this.isToday,
    required this.done,
    required this.onTap,
  });
  final String day;
  final DateTime date;
  final bool isToday;
  final bool done;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final fg = Theme.of(context).colorScheme.onSurface;
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        margin: const EdgeInsets.symmetric(vertical: 3),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
        decoration: BoxDecoration(
          color: isToday
              ? Brand.gold.withValues(alpha: 0.16)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 26,
              height: 26,
              decoration: BoxDecoration(
                color: done ? Brand.blue : Colors.transparent,
                shape: BoxShape.circle,
                border: Border.all(
                  color: done ? Brand.blue : fg.withValues(alpha: 0.25),
                  width: 2,
                ),
              ),
              child: done
                  ? const Icon(Icons.check_rounded, size: 16, color: Brand.gold)
                  : null,
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                day,
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  decoration: done ? TextDecoration.lineThrough : null,
                  color: done ? fg.withValues(alpha: 0.5) : fg,
                ),
              ),
            ),
            if (isToday) const Pill('Today', gold: true),
            const SizedBox(width: 8),
            Text(
              shortDate.format(date),
              style: TextStyle(
                color: fg.withValues(alpha: 0.55),
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
