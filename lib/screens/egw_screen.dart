import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../theme.dart';
import '../widgets/common.dart';

class _Link {
  const _Link(this.title, this.subtitle, this.icon, this.url);
  final String title;
  final String subtitle;
  final IconData icon;
  final String url;
}

const _links = [
  _Link(
    'EGW Writings',
    'Read all of Ellen G. White\'s books free online',
    Icons.menu_book_rounded,
    'https://egwwritings.org',
  ),
  _Link(
    'Ellen G. White Estate',
    'Her life, ministry and the official estate',
    Icons.account_balance_rounded,
    'https://whiteestate.org',
  ),
  _Link(
    'EGW Writings app for iPhone',
    'Read offline on iPhone and iPad',
    Icons.phone_iphone_rounded,
    'https://apps.apple.com/app/id374790551',
  ),
  _Link(
    'EGW Writings app for Android',
    'Find the app on Google Play',
    Icons.android_rounded,
    'https://play.google.com/store/search?q=EGW%20Writings&c=apps',
  ),
];

const _classics = [
  'Steps to Christ',
  'The Desire of Ages',
  'The Great Controversy',
  'Patriarchs and Prophets',
  'Christ\'s Object Lessons',
  'The Ministry of Healing',
];

/// Links to Ellen G. White's writings, and her best-known books to order.
class EgwScreen extends StatelessWidget {
  const EgwScreen({super.key});

  Future<void> _open(String url) =>
      launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Ellen G. White')),
      body: ListView(
        physics: const BouncingScrollPhysics(),
        padding: EdgeInsets.zero,
        children: [
          Container(
            padding: const EdgeInsets.fromLTRB(22, 8, 22, 26),
            decoration: const BoxDecoration(
              color: Brand.blue,
              borderRadius: BorderRadius.vertical(bottom: Radius.circular(28)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(
                  Icons.format_quote_rounded,
                  color: Brand.gold,
                  size: 36,
                ),
                const Text(
                  'We have nothing to fear for the future, except as we shall forget the way the Lord has led us, and His teaching in our past history.',
                  style: TextStyle(
                    fontFamily: Brand.lineFont,
                    color: Brand.white,
                    fontSize: 19,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  'Ellen G. White, Life Sketches, p. 196',
                  style: TextStyle(
                    color: Brand.whiteA(0.7),
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          const SectionHeader('Read and study'),
          for (final l in _links)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
              child: Pressable(
                onTap: () => _open(l.url),
                child: Card(
                  child: ListTile(
                    contentPadding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
                    leading: IconBadge(icon: l.icon, size: 46),
                    title: Text(l.title, style: t.titleMedium),
                    subtitle: Text(l.subtitle),
                    trailing: const Icon(Icons.open_in_new_rounded, size: 20),
                  ),
                ),
              ),
            ),
          SectionHeader(
            'Order her books',
            onMore: () => Navigator.of(context).pushNamed('/shop'),
          ),
          SizedBox(
            height: 168,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              itemCount: _classics.length,
              separatorBuilder: (_, _) => const SizedBox(width: 12),
              itemBuilder: (context, i) => Pressable(
                onTap: () => Navigator.of(context).pushNamed('/shop'),
                child: Container(
                  width: 118,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: i.isEven ? Brand.blue : Brand.gold,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        Icons.auto_stories_rounded,
                        color: i.isEven ? Brand.gold : Brand.blue,
                      ),
                      const Spacer(),
                      Text(
                        _classics[i],
                        style: TextStyle(
                          fontFamily: Brand.lineFont,
                          color: i.isEven ? Brand.white : Brand.blue,
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          height: 1.25,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'E. G. White',
                        style: TextStyle(
                          color: (i.isEven ? Brand.white : Brand.blue)
                              .withValues(alpha: 0.7),
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 32),
        ],
      ),
    );
  }
}
