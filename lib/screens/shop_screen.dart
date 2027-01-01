import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../church_config.dart';
import '../data/church_repository.dart';
import '../data/models.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/payment.dart';

const shopCategories = ['Books', 'Pathfinder badges', 'Uniforms'];
final _price = NumberFormat.currency(
  symbol: Church.currencySymbols[Church.currency],
  decimalDigits: 2,
);
final _sabbathFormat = DateFormat('d MMMM');

String _key(ShopItem item, String? size) =>
    size == null ? item.id : '${item.id}|$size';

/// Order books, Pathfinder badges and uniforms to collect next Sabbath.
class ShopScreen extends StatefulWidget {
  const ShopScreen({super.key, this.initialCategory = 'Books'});
  final String initialCategory;

  @override
  State<ShopScreen> createState() => _ShopScreenState();
}

class _ShopScreenState extends State<ShopScreen> {
  late final Stream<List<ShopItem>> _items = context.repo.shopItems();
  final _cart = <String, OrderLine>{};

  int get _count => _cart.values.fold(0, (n, l) => n + l.quantity);
  double get _total => _cart.values.fold(0, (s, l) => s + l.total);

  void _change(ShopItem item, String? size, int delta) {
    final key = _key(item, size);
    final q = (_cart[key]?.quantity ?? 0) + delta;
    setState(() {
      if (q <= 0) {
        _cart.remove(key);
      } else {
        _cart[key] = OrderLine(item: item, quantity: q, size: size);
      }
    });
  }

  Future<void> _checkout() async {
    final placed = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => CheckoutScreen(lines: _cart.values.toList()),
      ),
    );
    if (placed == true) setState(_cart.clear);
  }

  @override
  Widget build(BuildContext context) {
    final sabbath = nextSabbath(DateTime.now());
    return DefaultTabController(
      length: shopCategories.length,
      initialIndex: shopCategories
          .indexOf(widget.initialCategory)
          .clamp(0, shopCategories.length - 1),
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Church shop'),
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(96),
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.event_available_rounded,
                        color: Brand.gold,
                        size: 18,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Order now, collect at church on Sabbath, ${_sabbathFormat.format(sabbath)}',
                          style: TextStyle(
                            color: Brand.whiteA(0.85),
                            fontWeight: FontWeight.w600,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(4, 0, 4, 12),
                  child: TabBar(
                    isScrollable: true,
                    tabAlignment: TabAlignment.start,
                    tabs: [for (final c in shopCategories) Tab(text: c)],
                  ),
                ),
              ],
            ),
          ),
        ),
        body: StreamBuilder<List<ShopItem>>(
          stream: _items,
          builder: (context, snap) {
            if (!snap.hasData) {
              return const Center(child: CircularProgressIndicator());
            }
            return TabBarView(
              children: [
                for (final c in shopCategories)
                  Builder(
                    builder: (context) {
                      final items = snap.data!
                          .where((i) => i.category == c)
                          .toList();
                      if (items.isEmpty) {
                        return const MessageView(
                          icon: Icons.inventory_2_rounded,
                          text: 'Nothing in stock here yet.',
                        );
                      }
                      return ListView.separated(
                        padding: const EdgeInsets.fromLTRB(16, 16, 16, 120),
                        physics: const BouncingScrollPhysics(),
                        itemCount: items.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 12),
                        itemBuilder: (context, i) => _ItemCard(
                          item: items[i],
                          quantityOf: (size) =>
                              _cart[_key(items[i], size)]?.quantity ?? 0,
                          onChange: (size, delta) =>
                              _change(items[i], size, delta),
                        ),
                      );
                    },
                  ),
              ],
            );
          },
        ),
        floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
        floatingActionButton: AnimatedSlide(
          offset: _count == 0 ? const Offset(0, 2) : Offset.zero,
          duration: const Duration(milliseconds: 280),
          curve: Curves.easeOutCubic,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: _count == 0 ? null : _checkout,
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Brand.blue,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        '$_count',
                        style: const TextStyle(
                          color: Brand.gold,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    const Expanded(child: Text('Review order')),
                    Text(_price.format(_total)),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ItemCard extends StatefulWidget {
  const _ItemCard({
    required this.item,
    required this.quantityOf,
    required this.onChange,
  });
  final ShopItem item;
  final int Function(String? size) quantityOf;
  final void Function(String? size, int delta) onChange;

  @override
  State<_ItemCard> createState() => _ItemCardState();
}

class _ItemCardState extends State<_ItemCard> {
  late String? _size = widget.item.sizes.isEmpty
      ? null
      : widget.item.sizes.first;

  IconData get _icon => switch (widget.item.category) {
    'Pathfinder badges' => Icons.military_tech_rounded,
    'Uniforms' => Icons.checkroom_rounded,
    _ => Icons.auto_stories_rounded,
  };

  @override
  Widget build(BuildContext context) {
    final item = widget.item;
    final t = Theme.of(context).textTheme;
    final qty = widget.quantityOf(_size);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                IconBadge(icon: _icon, size: 52),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(item.name, style: t.titleMedium),
                      if (item.description.isNotEmpty) ...[
                        const SizedBox(height: 2),
                        Text(item.description, style: t.bodySmall),
                      ],
                      const SizedBox(height: 6),
                      Text(
                        _price.format(item.price),
                        style: t.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            if (item.sizes.isNotEmpty) ...[
              const SizedBox(height: 12),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  for (final s in item.sizes)
                    ChoiceChip(
                      label: Text(s),
                      selected: _size == s,
                      showCheckmark: false,
                      visualDensity: VisualDensity.compact,
                      onSelected: (_) => setState(() => _size = s),
                    ),
                ],
              ),
            ],
            const SizedBox(height: 12),
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 200),
              child: qty == 0
                  ? SizedBox(
                      key: const ValueKey('add'),
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: () => widget.onChange(_size, 1),
                        icon: const Icon(Icons.add_rounded),
                        label: Text(
                          _size == null ? 'Add to order' : 'Add size $_size',
                        ),
                      ),
                    )
                  : Container(
                      key: const ValueKey('stepper'),
                      height: 50,
                      decoration: BoxDecoration(
                        color: Brand.blue,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Row(
                        children: [
                          IconButton(
                            tooltip: 'Remove one',
                            onPressed: () => widget.onChange(_size, -1),
                            icon: const Icon(
                              Icons.remove_rounded,
                              color: Brand.gold,
                            ),
                          ),
                          Expanded(
                            child: Text(
                              '$qty in order${_size == null ? '' : ' · $_size'}',
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                color: Brand.white,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          IconButton(
                            tooltip: 'Add one',
                            onPressed: () => widget.onChange(_size, 1),
                            icon: const Icon(
                              Icons.add_rounded,
                              color: Brand.gold,
                            ),
                          ),
                        ],
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key, required this.lines});
  final List<OrderLine> lines;

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _phone = TextEditingController();
  late final Future<GivingInfo> _info = context.repo.givingInfo();
  String _payment = 'Cash on collection';
  bool _busy = false;

  static const _payments = [
    'Cash on collection',
    ...Church.mobileMoney,
    'Bank transfer',
  ];

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    super.dispose();
  }

  Future<void> _place(GivingInfo info, DateTime sabbath) async {
    if (!_form.currentState!.validate()) return;
    setState(() => _busy = true);
    try {
      final order = ShopOrder(
        lines: widget.lines,
        name: _name.text.trim(),
        phone: _phone.text.trim(),
        payment: _payment,
        collectOn: sabbath,
      );
      final ref = await context.repo.placeOrder(order);
      if (!mounted) return;
      setState(() => _busy = false);
      await showPaymentDone(
        context,
        title: 'Order placed',
        message:
            'Collect it at church on Sabbath, ${_sabbathFormat.format(sabbath)}. '
            '${_payment == 'Cash on collection' ? 'Pay ${_price.format(order.total)} when you collect.' : 'Total ${_price.format(order.total)}.'}',
        reference: ref,
        method: _payment,
        info: info,
        currency: Church.currency,
      );
      if (mounted) Navigator.of(context).pop(true);
    } catch (e) {
      if (mounted) showSnack(context, 'Could not place the order: $e');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final sabbath = nextSabbath(DateTime.now());
    final total = widget.lines.fold<double>(0, (s, l) => s + l.total);
    final t = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Your order')),
      body: FutureBuilder<GivingInfo>(
        future: _info,
        builder: (context, snap) {
          if (!snap.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final info = snap.data!;
          return Form(
            key: _form,
            child: ListView(
              padding: const EdgeInsets.all(16),
              physics: const BouncingScrollPhysics(),
              children: [
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: Brand.gold,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.event_available_rounded,
                        color: Brand.blue,
                        size: 32,
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Collect next Sabbath',
                              style: TextStyle(
                                color: Brand.blue,
                                fontWeight: FontWeight.w800,
                                fontSize: 16,
                              ),
                            ),
                            Text(
                              '${_sabbathFormat.format(sabbath)}, at ${Church.name}',
                              style: const TextStyle(
                                color: Brand.blue,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        for (final l in widget.lines)
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 6),
                            child: Row(
                              children: [
                                Text('${l.quantity} ×', style: t.titleSmall),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    l.size == null
                                        ? l.item.name
                                        : '${l.item.name} (${l.size})',
                                  ),
                                ),
                                Text(
                                  _price.format(l.total),
                                  style: t.titleSmall,
                                ),
                              ],
                            ),
                          ),
                        const Divider(height: 24),
                        Row(
                          children: [
                            Expanded(
                              child: Text('Total', style: t.titleMedium),
                            ),
                            Text(_price.format(total), style: t.titleLarge),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Text('Pay with', style: t.titleSmall),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final p in _payments)
                      ChoiceChip(
                        label: Text(p),
                        selected: _payment == p,
                        onSelected: (_) => setState(() => _payment = p),
                      ),
                  ],
                ),
                AnimatedSize(
                  duration: const Duration(milliseconds: 250),
                  curve: Curves.easeOutCubic,
                  child: _payment == 'Bank transfer'
                      ? Padding(
                          padding: const EdgeInsets.only(top: 14),
                          child: BankDetailsCard(
                            banks: info.banks,
                            currency: Church.currency,
                          ),
                        )
                      : const SizedBox(width: double.infinity),
                ),
                const SizedBox(height: 20),
                Text('Your details', style: t.titleSmall),
                const SizedBox(height: 10),
                TextFormField(
                  controller: _name,
                  decoration: const InputDecoration(labelText: 'Full name'),
                  validator: (v) =>
                      (v ?? '').trim().isEmpty ? 'Enter your name' : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _phone,
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(labelText: 'Phone number'),
                  validator: (v) => (v ?? '').trim().length < 9
                      ? 'Enter a valid phone number'
                      : null,
                ),
                const SizedBox(height: 24),
                FilledButton.icon(
                  onPressed: _busy ? null : () => _place(info, sabbath),
                  icon: _busy
                      ? const SizedBox.square(
                          dimension: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Brand.blue,
                          ),
                        )
                      : const Icon(Icons.check_rounded),
                  label: Text('Place order · ${_price.format(total)}'),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
