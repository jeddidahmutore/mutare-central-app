import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../church_config.dart';
import '../theme.dart';

final dateFormat = DateFormat('d MMM yyyy');
final shortDate = DateFormat('d MMM');
final moneyFormat = NumberFormat.currency(
  symbol: Church.currencySymbols[Church.currency],
  decimalDigits: 0,
);

/// Builds a list from a stream with loading, error and empty states.
class StreamListView<T> extends StatelessWidget {
  const StreamListView({
    super.key,
    required this.stream,
    required this.itemBuilder,
    this.emptyMessage = 'Nothing here yet.',
    this.filter,
    this.padding = const EdgeInsets.fromLTRB(16, 16, 16, 24),
    this.spacing = 12,
  });

  final Stream<List<T>> stream;
  final Widget Function(BuildContext, T) itemBuilder;
  final String emptyMessage;
  final bool Function(T)? filter;
  final EdgeInsets padding;
  final double spacing;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<T>>(
      stream: stream,
      builder: (context, snap) {
        if (snap.hasError) {
          return MessageView(
            icon: Icons.error_outline_rounded,
            text: '${snap.error}',
          );
        }
        if (!snap.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        final items = filter == null
            ? snap.data!
            : snap.data!.where(filter!).toList();
        if (items.isEmpty) {
          return MessageView(icon: Icons.inbox_rounded, text: emptyMessage);
        }
        return ListView.separated(
          padding: padding,
          physics: const BouncingScrollPhysics(
            parent: AlwaysScrollableScrollPhysics(),
          ),
          itemCount: items.length,
          separatorBuilder: (_, _) => SizedBox(height: spacing),
          itemBuilder: (context, i) => itemBuilder(context, items[i]),
        );
      },
    );
  }
}

class MessageView extends StatelessWidget {
  const MessageView({super.key, required this.icon, required this.text});
  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              color: Brand.gold.withValues(alpha: 0.18),
              shape: BoxShape.circle,
            ),
            child: Icon(
              icon,
              size: 34,
              color: Theme.of(context).colorScheme.primary,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            text,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyLarge,
          ),
        ],
      ),
    ),
  );
}

void showSnack(BuildContext context, String text, {SnackBarAction? action}) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(text), action: action));
}

/// Section heading with optional "See all" action.
class SectionHeader extends StatelessWidget {
  const SectionHeader(this.title, {super.key, this.onMore});
  final String title;
  final VoidCallback? onMore;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(20, 28, 8, 12),
    child: Row(
      children: [
        Container(
          width: 4,
          height: 20,
          decoration: BoxDecoration(
            color: Brand.gold,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(title, style: Theme.of(context).textTheme.titleLarge),
        ),
        if (onMore != null)
          TextButton(
            onPressed: onMore,
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('See all'),
                SizedBox(width: 2),
                Icon(Icons.arrow_forward_rounded, size: 18),
              ],
            ),
          ),
      ],
    ),
  );
}

/// Square deep blue badge with a gold icon or label.
class IconBadge extends StatelessWidget {
  const IconBadge({super.key, this.icon, this.label, this.size = 48});
  final IconData? icon;
  final String? label;
  final double size;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    alignment: Alignment.center,
    decoration: BoxDecoration(
      color: Brand.blue,
      borderRadius: BorderRadius.circular(size * 0.32),
    ),
    child: icon != null
        ? Icon(icon, color: Brand.gold, size: size * 0.5)
        : Text(
            label ?? '',
            style: TextStyle(
              color: Brand.white,
              fontWeight: FontWeight.w800,
              fontSize: size * 0.34,
            ),
          ),
  );
}

/// Shrinks slightly while pressed, for a tactile feel.
class Pressable extends StatefulWidget {
  const Pressable({
    super.key,
    required this.child,
    required this.onTap,
    this.radius = 20,
  });
  final Widget child;
  final VoidCallback? onTap;
  final double radius;

  @override
  State<Pressable> createState() => _PressableState();
}

class _PressableState extends State<Pressable> {
  bool _down = false;

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTapDown: (_) => setState(() => _down = true),
    onTapUp: (_) => setState(() => _down = false),
    onTapCancel: () => setState(() => _down = false),
    onTap: widget.onTap,
    child: AnimatedScale(
      scale: _down ? 0.96 : 1,
      duration: const Duration(milliseconds: 120),
      curve: Curves.easeOut,
      child: widget.child,
    ),
  );
}

/// Dots under a swipeable PageView.
class PageDots extends StatelessWidget {
  const PageDots({
    super.key,
    required this.count,
    required this.index,
    this.onDark = false,
  });
  final int count;
  final int index;
  final bool onDark;

  @override
  Widget build(BuildContext context) {
    final idle = onDark
        ? Brand.whiteA(0.35)
        : Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.2);
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (var i = 0; i < count; i++)
          AnimatedContainer(
            duration: const Duration(milliseconds: 250),
            curve: Curves.easeOut,
            margin: const EdgeInsets.symmetric(horizontal: 3),
            width: i == index ? 22 : 7,
            height: 7,
            decoration: BoxDecoration(
              color: i == index ? Brand.gold : idle,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
      ],
    );
  }
}

/// YouTube thumbnail that falls back to a deep blue panel when offline.
class VideoThumb extends StatelessWidget {
  const VideoThumb({super.key, required this.url, this.playSize = 58});
  final String url;
  final double playSize;

  @override
  Widget build(BuildContext context) {
    final fallback = ColoredBox(
      color: Brand.blue,
      child: Align(
        alignment: Alignment.topRight,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Icon(
            Icons.church_rounded,
            color: Brand.whiteA(0.15),
            size: 64,
          ),
        ),
      ),
    );
    return AspectRatio(
      aspectRatio: 16 / 9,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Image.network(
            url,
            fit: BoxFit.cover,
            errorBuilder: (_, _, _) => fallback,
          ),
          Center(
            child: Container(
              width: playSize,
              height: playSize,
              decoration: const BoxDecoration(
                color: Brand.gold,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.play_arrow_rounded,
                size: playSize * 0.62,
                color: Brand.blue,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Small rounded label, e.g. a category or status.
class Pill extends StatelessWidget {
  const Pill(this.text, {super.key, this.gold = false});
  final String text;
  final bool gold;

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: gold ? Brand.gold : primary.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: gold ? Brand.blue : primary,
          fontSize: 12,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}
