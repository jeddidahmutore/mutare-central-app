import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../church_config.dart';
import '../data/church_repository.dart';
import '../data/demo_repository.dart';
import '../data/models.dart';
import '../theme.dart';
import '../widgets/common.dart';
import 'announcements_admin.dart';
import 'register_screens.dart';

final _price = NumberFormat.currency(
  symbol: Church.currencySymbols[Church.currency],
  decimalDigits: 2,
);
final _day = DateFormat('EEE d MMM');

/// Church admin area: orders from the shop, the shop's items, and videos.
/// Only people signed in with an admin account see it.
class AdminScreen extends StatefulWidget {
  const AdminScreen({super.key});

  @override
  State<AdminScreen> createState() => _AdminScreenState();
}

class _AdminScreenState extends State<AdminScreen> {
  late final Stream<AdminAccess> _access = context.repo.access();

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<AdminAccess>(
      stream: _access,
      builder: (context, snap) {
        if (!snap.hasData) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        return AnimatedSwitcher(
          duration: const Duration(milliseconds: 250),
          child: snap.data!.signedIn
              ? AdminHome(access: snap.data!)
              : const _AdminSignIn(),
        );
      },
    );
  }
}

// ---------------------------------------------------------------------------
// Sign in

class _AdminSignIn extends StatefulWidget {
  const _AdminSignIn();

  @override
  State<_AdminSignIn> createState() => _AdminSignInState();
}

class _AdminSignInState extends State<_AdminSignIn> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _busy = false;
  bool _hide = true;
  String? _error;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _signIn() async {
    if (_email.text.trim().isEmpty || _password.text.isEmpty) {
      setState(() => _error = 'Enter your email and password.');
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    final error = await context.repo.adminSignIn(_email.text, _password.text);
    if (!mounted) return;
    setState(() {
      _busy = false;
      _error = error;
    });
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final demo = context.repo.isDemo;
    return Scaffold(
      appBar: AppBar(title: const Text('Church admin')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
        children: [
          const Center(child: IconBadge(icon: Icons.lock_rounded, size: 64)),
          const SizedBox(height: 16),
          Text(
            'For the pastor, clerk, treasurer and media team',
            textAlign: TextAlign.center,
            style: t.titleMedium?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 6),
          Text(
            'Sign in to keep the register, mark attendance, post '
            'announcements, and run the shop and sermon videos.',
            textAlign: TextAlign.center,
            style: t.bodyMedium,
          ),
          const SizedBox(height: 24),
          if (demo)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Text(
                  'Demo mode: sign in as pastor@demo, clerk@demo, '
                  'treasurer@demo or media@demo, all with the password '
                  '${DemoRepository.demoAdminPassword}. Each role sees only '
                  'its own parts. Changes last until the app closes.',
                ),
              ),
            ),
          if (demo) const SizedBox(height: 16),
          TextField(
            key: const Key('admin-email'),
            controller: _email,
            keyboardType: TextInputType.emailAddress,
            autofillHints: const [AutofillHints.email],
            decoration: const InputDecoration(
              labelText: 'Email',
              prefixIcon: Icon(Icons.mail_rounded),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            key: const Key('admin-password'),
            controller: _password,
            obscureText: _hide,
            autofillHints: const [AutofillHints.password],
            onSubmitted: (_) => _signIn(),
            decoration: InputDecoration(
              labelText: 'Password',
              prefixIcon: const Icon(Icons.key_rounded),
              suffixIcon: IconButton(
                tooltip: _hide ? 'Show password' : 'Hide password',
                icon: Icon(
                  _hide
                      ? Icons.visibility_rounded
                      : Icons.visibility_off_rounded,
                ),
                onPressed: () => setState(() => _hide = !_hide),
              ),
            ),
          ),
          if (_error != null) ...[
            const SizedBox(height: 12),
            Text(
              _error!,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          ],
          const SizedBox(height: 20),
          FilledButton.icon(
            onPressed: _busy ? null : _signIn,
            icon: _busy
                ? const SizedBox.square(
                    dimension: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.login_rounded),
            label: const Text('Sign in'),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Admin home: a dashboard with the parts this person may open

class AdminHome extends StatelessWidget {
  const AdminHome({super.key, required this.access});
  final AdminAccess access;

  @override
  Widget build(BuildContext context) {
    final repo = context.repo;
    void go(Widget page) =>
        Navigator.of(context).push(MaterialPageRoute(builder: (_) => page));
    final tiles = <(String, IconData, AdminArea, Widget)>[
      (
        'Register',
        Icons.groups_rounded,
        AdminArea.register,
        const MembersPage(),
      ),
      (
        'Attendance',
        Icons.fact_check_rounded,
        AdminArea.register,
        const AttendancePage(),
      ),
      (
        'Announcements',
        Icons.campaign_rounded,
        AdminArea.announcements,
        const AnnouncementsAdminPage(),
      ),
      (
        'Orders',
        Icons.receipt_long_rounded,
        AdminArea.shop,
        const OrdersPage(),
      ),
      (
        'Shop items',
        Icons.storefront_rounded,
        AdminArea.shop,
        const ShopItemsPage(),
      ),
      (
        'Videos',
        Icons.smart_display_rounded,
        AdminArea.videos,
        const VideosAdminPage(),
      ),
    ].where((t) => access.can(t.$3)).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Church admin'),
        actions: [
          IconButton(
            tooltip: 'Sign out',
            icon: const Icon(Icons.logout_rounded),
            onPressed: () => repo.adminSignOut(),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
        children: [
          Text(
            'Signed in as ${access.label}',
            style: Theme.of(context).textTheme.titleMedium
                ?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 14),
          if (access.can(AdminArea.register)) ...[
            _RegisterStats(onOpen: go),
            const SizedBox(height: 12),
          ],
          if (access.can(AdminArea.shop)) ...[
            _ShopStats(onOpen: go),
            const SizedBox(height: 12),
          ],
          const SizedBox(height: 4),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 1.3,
            children: [
              for (final t in tiles)
                Pressable(
                  onTap: () => go(t.$4),
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          IconBadge(icon: t.$2, size: 40),
                          Text(
                            t.$1,
                            style: const TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 16,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _RegisterStats extends StatefulWidget {
  const _RegisterStats({required this.onOpen});
  final void Function(Widget page) onOpen;

  @override
  State<_RegisterStats> createState() => _RegisterStatsState();
}

class _RegisterStatsState extends State<_RegisterStats> {
  late final _members = context.repo.members();
  late final _attendance = context.repo.attendance();

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<Member>>(
      stream: _members,
      builder: (context, m) => StreamBuilder<List<AttendanceRecord>>(
        stream: _attendance,
        builder: (context, a) {
          final members = m.data ?? const <Member>[];
          final records = a.data ?? const <AttendanceRecord>[];
          final last = records.isEmpty ? null : records.first;
          final missing = missingMembers(members, records).length;
          return Row(
            children: [
              Expanded(
                child: AdminStat(
                  label: 'Members',
                  value: '${members.where((x) => x.status == 'member').length}',
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: AdminStat(
                  label: last == null
                      ? 'Last Sabbath'
                      : 'Sabbath ${DateFormat('d MMM').format(last.date)}',
                  value: last == null ? '-' : '${last.total}',
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Pressable(
                  onTap: () =>
                      widget.onOpen(const AttendancePage(initialTab: 1)),
                  child: AdminStat(label: 'Missing 3+', value: '$missing'),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _ShopStats extends StatefulWidget {
  const _ShopStats({required this.onOpen});
  final void Function(Widget page) onOpen;

  @override
  State<_ShopStats> createState() => _ShopStatsState();
}

class _ShopStatsState extends State<_ShopStats> {
  late final _orders = context.repo.orders();

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<PlacedOrder>>(
      stream: _orders,
      builder: (context, snap) {
        final open = (snap.data ?? const <PlacedOrder>[])
            .where((o) => o.isOpen)
            .toList();
        final owed = open
            .where((o) => o.status == 'received')
            .fold<double>(0, (s, o) => s + o.total);
        return Pressable(
          onTap: () => widget.onOpen(const OrdersPage()),
          child: Row(
            children: [
              Expanded(
                child: AdminStat(
                  label: 'Orders to do',
                  value: '${open.length}',
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: AdminStat(
                  label: 'Not yet paid',
                  value: _price.format(owed),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

// ---------------------------------------------------------------------------
// Orders

class OrdersPage extends StatefulWidget {
  const OrdersPage({super.key});

  @override
  State<OrdersPage> createState() => _OrdersPageState();
}

class _OrdersPageState extends State<OrdersPage> {
  late final Stream<List<PlacedOrder>> _orders = context.repo.orders();
  String _filter = 'open';

  static const _filters = {
    'open': 'To do',
    'received': 'New',
    'paid': 'Paid',
    'ready': 'Ready',
    'collected': 'Collected',
    'all': 'All',
  };

  bool _keep(PlacedOrder o) => switch (_filter) {
    'open' => o.isOpen,
    'all' => true,
    _ => o.status == _filter,
  };

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Orders')),
      body: _body(),
    );
  }

  Widget _body() {
    return StreamBuilder<List<PlacedOrder>>(
      stream: _orders,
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
        final all = snap.data!;
        final open = all.where((o) => o.isOpen).toList();
        final owed = open
            .where((o) => o.status == 'received')
            .fold<double>(0, (s, o) => s + o.total);
        final shown = all.where(_keep).toList();
        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
          children: [
            Row(
              children: [
                Expanded(
                  child: AdminStat(
                    label: 'Orders to do',
                    value: '${open.length}',
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: AdminStat(
                    label: 'Not yet paid',
                    value: _price.format(owed),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  for (final f in _filters.entries)
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text(f.value),
                        selected: _filter == f.key,
                        onSelected: (_) => setState(() => _filter = f.key),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            if (shown.isEmpty)
              const Padding(
                padding: EdgeInsets.only(top: 40),
                child: MessageView(
                  icon: Icons.inbox_rounded,
                  text:
                      'No orders here. New orders from the shop appear '
                      'straight away.',
                ),
              ),
            for (final o in shown)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: OrderCard(order: o),
              ),
          ],
        );
      },
    );
  }
}

class AdminStat extends StatelessWidget {
  const AdminStat({super.key, required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Brand.blue,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: Brand.whiteA(0.75),
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 4),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              style: const TextStyle(
                color: Brand.gold,
                fontSize: 22,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class OrderCard extends StatelessWidget {
  const OrderCard({super.key, required this.order});
  final PlacedOrder order;

  static const _actions = {
    'paid': ('Mark paid', Icons.payments_rounded),
    'ready': ('Mark ready', Icons.inventory_2_rounded),
    'collected': ('Mark collected', Icons.check_circle_rounded),
  };

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final next = order.nextStatus;
    final repo = context.repo;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    order.name,
                    style: t.titleMedium?.copyWith(fontWeight: FontWeight.w800),
                  ),
                ),
                Pill(
                  PlacedOrder.statusLabels[order.status] ?? order.status,
                  gold: order.isOpen,
                ),
              ],
            ),
            const SizedBox(height: 2),
            Text(
              'Ref ${order.reference} · ${order.payment} · '
              'collect ${_day.format(order.collectOn)}',
              style: t.bodySmall,
            ),
            const Divider(height: 22),
            for (final l in order.lines)
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        '${l.quantity} × ${l.name}'
                        '${l.size == null ? '' : ' (${l.size})'}',
                      ),
                    ),
                    Text(_price.format(l.price * l.quantity)),
                  ],
                ),
              ),
            const SizedBox(height: 4),
            Row(
              children: [
                const Expanded(
                  child: Text(
                    'Total',
                    style: TextStyle(fontWeight: FontWeight.w800),
                  ),
                ),
                Text(
                  _price.format(order.total),
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                if (next != null)
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: () => repo.setOrderStatus(order.id, next),
                      icon: Icon(_actions[next]!.$2),
                      label: Text(_actions[next]!.$1),
                    ),
                  )
                else
                  const Spacer(),
                const SizedBox(width: 8),
                if (order.phone.isNotEmpty)
                  IconButton.outlined(
                    tooltip: 'Call ${order.phone}',
                    onPressed: () =>
                        launchUrl(Uri(scheme: 'tel', path: order.phone)),
                    icon: const Icon(Icons.call_rounded),
                  ),
                PopupMenuButton<String>(
                  tooltip: 'More',
                  onSelected: (s) => repo.setOrderStatus(order.id, s),
                  itemBuilder: (_) => [
                    for (final s in PlacedOrder.statuses)
                      if (s != order.status)
                        PopupMenuItem(
                          value: s,
                          child: Text('Set to ${PlacedOrder.statusLabels[s]}'),
                        ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Shop items

class ShopItemsPage extends StatefulWidget {
  const ShopItemsPage({super.key});

  @override
  State<ShopItemsPage> createState() => _ShopItemsPageState();
}

class _ShopItemsPageState extends State<ShopItemsPage> {
  late final Stream<List<ShopItem>> _items = context.repo.allShopItems();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Shop items')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.of(context)
            .push(MaterialPageRoute(builder: (_) => const ShopItemEditor())),
        icon: const Icon(Icons.add_shopping_cart_rounded),
        label: const Text('Add item'),
      ),
      body: _body(),
    );
  }

  Widget _body() {
    return StreamBuilder<List<ShopItem>>(
      stream: _items,
      builder: (context, snap) {
        if (!snap.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        final items = snap.data!;
        if (items.isEmpty) {
          return const MessageView(
            icon: Icons.storefront_rounded,
            text: 'No items yet. Tap "Add item" to start selling.',
          );
        }
        return ListView(
          padding: const EdgeInsets.fromLTRB(0, 8, 0, 96),
          children: [
            for (final c in {
              ...ShopItem.categories,
              ...items.map((i) => i.category),
            })
              if (items.any((i) => i.category == c)) ...[
                SectionHeader(c),
                for (final i in items.where((i) => i.category == c))
                  _ShopItemTile(item: i),
              ],
          ],
        );
      },
    );
  }
}

class _ShopItemTile extends StatelessWidget {
  const _ShopItemTile({required this.item});
  final ShopItem item;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 20),
      title: Text(
        item.name,
        style: const TextStyle(fontWeight: FontWeight.w700),
      ),
      subtitle: Text(
        [
          _price.format(item.price),
          if (item.sizes.isNotEmpty) 'Sizes ${item.sizes.join(', ')}',
          if (!item.inStock) 'Hidden from shop',
        ].join(' · '),
      ),
      trailing: Switch(
        value: item.inStock,
        onChanged: (v) => context.repo.saveShopItem(item.copyWith(inStock: v)),
      ),
      onTap: () => Navigator.of(context)
          .push(MaterialPageRoute(builder: (_) => ShopItemEditor(item: item))),
    );
  }
}

/// Add or edit something the church sells.
class ShopItemEditor extends StatefulWidget {
  const ShopItemEditor({super.key, this.item});
  final ShopItem? item;

  @override
  State<ShopItemEditor> createState() => _ShopItemEditorState();
}

class _ShopItemEditorState extends State<ShopItemEditor> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.item?.name);
  late final _price = TextEditingController(
    text: widget.item == null ? '' : widget.item!.price.toStringAsFixed(2),
  );
  late final _description = TextEditingController(
    text: widget.item?.description,
  );
  late final _sizes = TextEditingController(
    text: widget.item?.sizes.join(', '),
  );
  late String _category = widget.item?.category ?? ShopItem.categories.first;
  late bool _inStock = widget.item?.inStock ?? true;
  bool _busy = false;

  @override
  void dispose() {
    for (final c in [_name, _price, _description, _sizes]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _busy = true);
    final item = ShopItem(
      id: widget.item?.id ?? '',
      name: _name.text.trim(),
      category: _category,
      price: double.parse(
        _price.text.trim().replaceAll(RegExp(r'[^0-9.]'), ''),
      ),
      description: _description.text.trim(),
      sizes: [
        for (final s in _sizes.text.split(','))
          if (s.trim().isNotEmpty) s.trim(),
      ],
      inStock: _inStock,
    );
    await context.repo.saveShopItem(item);
    if (!mounted) return;
    Navigator.of(context).pop();
    showSnack(context, 'Saved "${item.name}"');
  }

  Future<void> _delete() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete this item?'),
        content: const Text(
          'It disappears from the shop. Orders already placed stay.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Keep'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    await context.repo.deleteShopItem(widget.item!.id);
    if (!mounted) return;
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final editing = widget.item != null;
    return Scaffold(
      appBar: AppBar(
        title: Text(editing ? 'Edit item' : 'New shop item'),
        actions: [
          if (editing)
            IconButton(
              tooltip: 'Delete',
              icon: const Icon(Icons.delete_outline_rounded),
              onPressed: _delete,
            ),
        ],
      ),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
          children: [
            TextFormField(
              key: const Key('item-name'),
              controller: _name,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(labelText: 'Name'),
              validator: (v) =>
                  (v ?? '').trim().isEmpty ? 'Give the item a name' : null,
            ),
            const SizedBox(height: 16),
            Text('Category', style: Theme.of(context).textTheme.labelLarge),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final c in ShopItem.categories)
                  ChoiceChip(
                    label: Text(c),
                    selected: _category == c,
                    onSelected: (_) => setState(() => _category = c),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            TextFormField(
              key: const Key('item-price'),
              controller: _price,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: InputDecoration(
                labelText: 'Price (${Church.currency})',
                prefixText: '${Church.currencySymbols[Church.currency]} ',
              ),
              validator: (v) {
                final p = double.tryParse(
                  (v ?? '').trim().replaceAll(r'$', ''),
                );
                return p == null || p < 0 ? 'Enter a price, e.g. 12.50' : null;
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              key: const Key('item-sizes'),
              controller: _sizes,
              decoration: const InputDecoration(
                labelText: 'Sizes (optional)',
                helperText: 'Separate with commas, e.g. S, M, L, XL',
              ),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _description,
              minLines: 2,
              maxLines: 5,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Description (optional)',
              ),
            ),
            const SizedBox(height: 8),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Show in the shop'),
              subtitle: const Text('Turn off when it is sold out'),
              value: _inStock,
              onChanged: (v) => setState(() => _inStock = v),
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              key: const Key('item-save'),
              onPressed: _busy ? null : _save,
              icon: const Icon(Icons.check_rounded),
              label: Text(editing ? 'Save changes' : 'Add to shop'),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Videos

class VideosAdminPage extends StatefulWidget {
  const VideosAdminPage({super.key});

  @override
  State<VideosAdminPage> createState() => _VideosAdminPageState();
}

class _VideosAdminPageState extends State<VideosAdminPage> {
  late final Stream<List<ChurchVideo>> _videos = context.repo.videos();

  static const _labels = {
    'sermon': 'Sermon',
    'news': 'Church news',
    'live': 'Live',
  };

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Videos')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () =>
            Navigator.of(context)
                .push(MaterialPageRoute(builder: (_) => const VideoEditor())),
        icon: const Icon(Icons.video_call_rounded),
        label: const Text('Add video'),
      ),
      body: _body(),
    );
  }

  Widget _body() {
    return StreamListView<ChurchVideo>(
      stream: _videos,
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
      emptyMessage: 'No videos yet. Tap "Add video" and paste a YouTube link.',
      itemBuilder: (context, v) => Card(
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => Navigator.of(context)
              .push(MaterialPageRoute(builder: (_) => VideoEditor(video: v))),
          child: Row(
            children: [
              SizedBox(
                width: 132,
                child: VideoThumb(url: v.thumbnailUrl, playSize: 30),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        v.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${_labels[v.category] ?? v.category} · '
                        '${_day.format(v.publishedAt)}',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
              ),
              const Icon(Icons.chevron_right_rounded),
              const SizedBox(width: 8),
            ],
          ),
        ),
      ),
    );
  }
}

/// Looks up a YouTube video's title with YouTube's public oEmbed endpoint
/// (no API key needed). Tests replace it to stay offline.
Future<String?> Function(String youtubeId) youtubeTitleLookup = (id) async {
  try {
    final res = await http
        .get(
          Uri.https('www.youtube.com', '/oembed', {
            'url': 'https://www.youtube.com/watch?v=$id',
            'format': 'json',
          }),
        )
        .timeout(const Duration(seconds: 8));
    if (res.statusCode != 200) return null;
    return (jsonDecode(res.body) as Map<String, dynamic>)['title'] as String?;
  } catch (_) {
    return null;
  }
};

/// Add a sermon or church video by pasting its YouTube link.
class VideoEditor extends StatefulWidget {
  const VideoEditor({super.key, this.video});
  final ChurchVideo? video;

  @override
  State<VideoEditor> createState() => _VideoEditorState();
}

class _VideoEditorState extends State<VideoEditor> {
  final _form = GlobalKey<FormState>();
  late final _link = TextEditingController(
    text: widget.video == null
        ? ''
        : 'https://youtu.be/${widget.video!.youtubeId}',
  );
  late final _title = TextEditingController(text: widget.video?.title);
  late final _speaker = TextEditingController(text: widget.video?.speaker);
  late final _description = TextEditingController(
    text: widget.video?.description,
  );
  late String _category = widget.video?.category ?? 'sermon';
  late DateTime _date = widget.video?.publishedAt ?? DateTime.now();
  late String? _id = widget.video?.youtubeId;
  bool _busy = false;
  bool _lookingUp = false;

  @override
  void dispose() {
    for (final c in [_link, _title, _speaker, _description]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _linkChanged(String text) async {
    final id = youtubeIdFrom(text);
    setState(() => _id = id);
    if (id == null || _title.text.trim().isNotEmpty) return;
    setState(() => _lookingUp = true);
    final title = await youtubeTitleLookup(id);
    if (!mounted) return;
    setState(() => _lookingUp = false);
    if (title != null && _title.text.trim().isEmpty && _id == id) {
      _title.text = title;
    }
  }

  Future<void> _paste() async {
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    final text = data?.text?.trim() ?? '';
    if (text.isEmpty) return;
    _link.text = text;
    await _linkChanged(text);
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2000),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null) setState(() => _date = picked);
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _busy = true);
    final video = ChurchVideo(
      id: widget.video?.id ?? '',
      title: _title.text.trim(),
      youtubeId: _id!,
      category: _category,
      publishedAt: _date,
      speaker: _speaker.text.trim(),
      description: _description.text.trim(),
    );
    await context.repo.saveVideo(video);
    if (!mounted) return;
    Navigator.of(context).pop();
    showSnack(context, 'Video saved. Members can watch it now.');
  }

  Future<void> _delete() async {
    await context.repo.deleteVideo(widget.video!.id);
    if (!mounted) return;
    Navigator.of(context).pop();
    showSnack(context, 'Video removed');
  }

  @override
  Widget build(BuildContext context) {
    final editing = widget.video != null;
    return Scaffold(
      appBar: AppBar(
        title: Text(editing ? 'Edit video' : 'Add a video'),
        actions: [
          if (editing)
            IconButton(
              tooltip: 'Delete',
              icon: const Icon(Icons.delete_outline_rounded),
              onPressed: _delete,
            ),
        ],
      ),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
          children: [
            TextFormField(
              key: const Key('video-link'),
              controller: _link,
              keyboardType: TextInputType.url,
              onChanged: _linkChanged,
              decoration: InputDecoration(
                labelText: 'YouTube link',
                hintText: 'https://youtu.be/...',
                helperText: 'On YouTube tap Share, then Copy link',
                suffixIcon: IconButton(
                  tooltip: 'Paste',
                  icon: const Icon(Icons.content_paste_rounded),
                  onPressed: _paste,
                ),
              ),
              validator: (v) => youtubeIdFrom(v ?? '') == null
                  ? 'Paste a YouTube video link'
                  : null,
            ),
            const SizedBox(height: 14),
            AnimatedSize(
              duration: const Duration(milliseconds: 250),
              child: _id == null
                  ? const SizedBox(width: double.infinity)
                  : ClipRRect(
                      borderRadius: BorderRadius.circular(18),
                      child: VideoThumb(
                        url: 'https://img.youtube.com/vi/$_id/hqdefault.jpg',
                      ),
                    ),
            ),
            const SizedBox(height: 14),
            TextFormField(
              key: const Key('video-title'),
              controller: _title,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(
                labelText: 'Title',
                suffixIcon: _lookingUp
                    ? const Padding(
                        padding: EdgeInsets.all(14),
                        child: SizedBox.square(
                          dimension: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                      )
                    : null,
              ),
              validator: (v) =>
                  (v ?? '').trim().isEmpty ? 'Give the video a title' : null,
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              children: [
                for (final c in _VideosAdminPageState._labels.entries)
                  ChoiceChip(
                    label: Text(c.value),
                    selected: _category == c.key,
                    onSelected: (_) => setState(() => _category = c.key),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _speaker,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(
                labelText: 'Speaker (optional)',
              ),
            ),
            const SizedBox(height: 8),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.event_rounded),
              title: const Text('Date'),
              subtitle: Text(DateFormat('EEEE d MMMM y').format(_date)),
              onTap: _pickDate,
            ),
            TextFormField(
              controller: _description,
              minLines: 2,
              maxLines: 5,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Description (optional)',
              ),
            ),
            const SizedBox(height: 20),
            FilledButton.icon(
              key: const Key('video-save'),
              onPressed: _busy ? null : _save,
              icon: const Icon(Icons.check_rounded),
              label: Text(editing ? 'Save changes' : 'Publish video'),
            ),
          ],
        ),
      ),
    );
  }
}
