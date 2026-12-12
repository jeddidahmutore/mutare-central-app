import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

final dateFormat = DateFormat('d MMM yyyy');
final moneyFormat = NumberFormat.currency(symbol: r'$', decimalDigits: 0);

/// Builds a list from a stream with loading, error and empty states.
class StreamListView<T> extends StatelessWidget {
  const StreamListView({
    super.key,
    required this.stream,
    required this.itemBuilder,
    this.emptyMessage = 'Nothing here yet.',
    this.filter,
    this.padding = const EdgeInsets.all(12),
  });

  final Stream<List<T>> stream;
  final Widget Function(BuildContext, T) itemBuilder;
  final String emptyMessage;
  final bool Function(T)? filter;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<T>>(
      stream: stream,
      builder: (context, snap) {
        if (snap.hasError) return MessageView(icon: Icons.error_outline, text: '${snap.error}');
        if (!snap.hasData) return const Center(child: CircularProgressIndicator());
        final items = filter == null ? snap.data! : snap.data!.where(filter!).toList();
        if (items.isEmpty) return MessageView(icon: Icons.inbox_outlined, text: emptyMessage);
        return ListView.separated(
          padding: padding,
          itemCount: items.length,
          separatorBuilder: (_, _) => const SizedBox(height: 8),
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
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Icon(icon, size: 48, color: Theme.of(context).colorScheme.outline),
            const SizedBox(height: 12),
            Text(text, textAlign: TextAlign.center),
          ]),
        ),
      );
}

void showSnack(BuildContext context, String text) =>
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));

/// Section heading with optional "See all" action.
class SectionHeader extends StatelessWidget {
  const SectionHeader(this.title, {super.key, this.onMore});
  final String title;
  final VoidCallback? onMore;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 24, 12, 10),
        child: Row(children: [
          Expanded(
            child: Text(title,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
          ),
          if (onMore != null) TextButton(onPressed: onMore, child: const Text('See all')),
        ]),
      );
}

/// YouTube thumbnail that falls back to a deep blue panel when offline.
class VideoThumb extends StatelessWidget {
  const VideoThumb({super.key, required this.url, this.label, this.playSize = 56});
  final String url;
  final String? label;
  final double playSize;

  @override
  Widget build(BuildContext context) {
    final fallback = DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF0A1F44), Color(0xFF1A56C4)],
        ),
      ),
      child: Align(
        alignment: Alignment.bottomLeft,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Text(label ?? '',
              maxLines: 2,
              style: const TextStyle(color: Colors.white70, fontSize: 13, fontWeight: FontWeight.w600)),
        ),
      ),
    );
    return AspectRatio(
      aspectRatio: 16 / 9,
      child: Stack(fit: StackFit.expand, children: [
        Image.network(url, fit: BoxFit.cover, errorBuilder: (_, _, _) => fallback),
        Center(
          child: Container(
            width: playSize,
            height: playSize,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.92),
              shape: BoxShape.circle,
              boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 12)],
            ),
            child: Icon(Icons.play_arrow_rounded, size: playSize * 0.6, color: const Color(0xFF0D3B8C)),
          ),
        ),
      ]),
    );
  }
}

/// Small rounded label, e.g. a category or status.
class Pill extends StatelessWidget {
  const Pill(this.text, {super.key, this.color});
  final String text;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final c = color ?? Theme.of(context).colorScheme.primary;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(color: c.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(20)),
      child: Text(text, style: TextStyle(color: c, fontSize: 12, fontWeight: FontWeight.w700)),
    );
  }
}
