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
