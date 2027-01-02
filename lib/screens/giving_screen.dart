import 'package:material_ui/material_ui.dart';

import '../church_config.dart';
import '../data/church_repository.dart';
import '../data/models.dart';
import '../theme.dart';
import '../widgets/payment.dart';

/// Records a giving intent in Firestore and shows payment instructions.
///
/// Mobile-money / card checkout is not wired in yet: once the conference
/// chooses a provider (e.g. a mobile money aggregator for MTN MoMo / Airtel Money), start the payment
/// from a Cloud Function triggered by the new `offerings` document and update
/// its `status`, so no merchant keys ship inside the app.
class GivingScreen extends StatefulWidget {
  const GivingScreen({super.key, this.initialMethod = 'MTN MoMo'});

  /// Payment method selected when the screen opens.
  final String initialMethod;

  @override
  State<GivingScreen> createState() => _GivingScreenState();
}

class _GivingScreenState extends State<GivingScreen> {
  final _form = GlobalKey<FormState>();

  /// Funds the member ticked, each with its own amount box.
  final _amounts = <String, TextEditingController>{};
  bool _started = false;
  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _church = TextEditingController();
  late final Future<GivingInfo> _info = context.repo.givingInfo();
  String _currency = Church.currency;
  late String _method = widget.initialMethod;
  bool _busy = false;

  static const _methods = [...Church.mobileMoney, 'Bank transfer', 'Card'];

  Map<String, double> get _split => {
    for (final e in _amounts.entries)
      if ((double.tryParse(e.value.text) ?? 0) > 0)
        e.key: double.parse(e.value.text),
  };

  double get _total => _split.values.fold(0.0, (a, b) => a + b);

  void _toggle(String fund) => setState(() {
    final c = _amounts.remove(fund);
    if (c != null) {
      c.dispose();
    } else {
      _amounts[fund] = TextEditingController();
    }
  });

  Future<void> _submit(GivingInfo info) async {
    if (!_form.currentState!.validate()) return;
    final split = _split;
    if (split.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Type an amount for at least one fund')),
      );
      return;
    }
    setState(() => _busy = true);
    try {
      final ref = await context.repo.recordOffering(
        Offering.split(
          split: split,
          currency: _currency,
          method: _method,
          name: _name.text.trim(),
          phone: _phone.text.trim(),
          church: _church.text.trim(),
        ),
      );
      final total = split.values.fold(0.0, (a, b) => a + b);
      if (!mounted) return;
      setState(() => _busy = false);
      await showPaymentDone(
        context,
        title: 'Thank you for giving',
        message: _method == 'Bank transfer'
            ? 'Please make the transfer from your bank using the details below.'
            : 'Your gift has been recorded.',
        reference: ref,
        method: _method,
        info: info,
        currency: _currency,
        lines: [
          for (final e in split.entries)
            (e.key, money(e.value, currency: _currency)),
          if (split.length > 1) ('Total', money(total, currency: _currency)),
        ],
      );
      if (mounted) {
        setState(() {
          for (final c in _amounts.values) {
            c.clear();
          }
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Could not submit: $e')));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  void dispose() {
    for (final c in [..._amounts.values, _name, _phone, _church]) {
      c.dispose();
    }
    super.dispose();
  }

  Widget _label(BuildContext context, String text) => Padding(
    padding: const EdgeInsets.only(left: 4, bottom: 10),
    child: Text(text, style: Theme.of(context).textTheme.titleSmall),
  );

  Widget _chips(
    List<String> options,
    String selected,
    ValueChanged<String> onSelect,
  ) => Wrap(
    spacing: 8,
    runSpacing: 8,
    children: [
      for (final o in options)
        ChoiceChip(
          label: Text(o),
          selected: o == selected,
          onSelected: (_) => onSelect(o),
        ),
    ],
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Tithes & offerings')),
      bottomNavigationBar: FutureBuilder<GivingInfo>(
        future: _info,
        builder: (context, snap) => !snap.hasData
            ? const SizedBox.shrink()
            : SafeArea(
                minimum: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                child: _TotalBar(
                  total: money(_total, currency: _currency),
                  busy: _busy,
                  onPressed: _total > 0 && !_busy
                      ? () => _submit(snap.data!)
                      : null,
                ),
              ),
      ),
      body: FutureBuilder<GivingInfo>(
        future: _info,
        builder: (context, snap) {
          if (!snap.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final info = snap.data!;
          if (!_started) {
            _started = true;
            _amounts[info.funds.first] = TextEditingController();
          }
          return Form(
            key: _form,
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Brand.blue,
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: const Row(
                    children: [
                      Icon(
                        Icons.volunteer_activism_rounded,
                        color: Brand.gold,
                        size: 40,
                      ),
                      SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Return your tithe and offerings',
                              style: TextStyle(
                                color: Brand.white,
                                fontSize: 17,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            SizedBox(height: 6),
                            Text(
                              '"God loveth a cheerful giver." 2 Corinthians 9:7',
                              style: TextStyle(
                                color: Color(0xCCFFFFFF),
                                fontFamily: Brand.lineFont,
                                fontStyle: FontStyle.italic,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                _label(context, 'What are you giving?'),
                Padding(
                  padding: const EdgeInsets.only(left: 4, bottom: 12),
                  child: Text(
                    'Tick each fund and type how much. Pay for all of them at once.',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ),
                SegmentedButton<String>(
                  segments: [
                    for (final c in Church.currencies)
                      ButtonSegment(value: c, label: Text(c)),
                  ],
                  selected: {_currency},
                  showSelectedIcon: false,
                  style: SegmentedButton.styleFrom(
                    selectedBackgroundColor: Brand.blue,
                    selectedForegroundColor: Brand.white,
                    textStyle: const TextStyle(
                      fontFamily: 'Jakarta',
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  onSelectionChanged: (v) =>
                      setState(() => _currency = v.first),
                ),
                const SizedBox(height: 12),
                for (final f in info.funds)
                  _FundTile(
                    fund: f,
                    controller: _amounts[f],
                    currency: _currency,
                    onToggle: () => _toggle(f),
                    onChanged: () => setState(() {}),
                  ),
                const SizedBox(height: 18),
                _label(context, 'Pay with'),
                _chips(_methods, _method, (v) => setState(() => _method = v)),
                AnimatedSize(
                  duration: const Duration(milliseconds: 250),
                  curve: Curves.easeOutCubic,
                  child: _method == 'Bank transfer'
                      ? Padding(
                          padding: const EdgeInsets.only(top: 14),
                          child: BankDetailsCard(
                            banks: info.banks,
                            currency: _currency,
                          ),
                        )
                      : const SizedBox(width: double.infinity),
                ),
                const SizedBox(height: 18),
                _label(context, 'Your details'),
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
                const SizedBox(height: 12),
                TextFormField(
                  controller: _church,
                  decoration: const InputDecoration(
                    labelText: 'Local church (optional)',
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _FundTile extends StatelessWidget {
  const _FundTile({
    required this.fund,
    required this.controller,
    required this.currency,
    required this.onToggle,
    required this.onChanged,
  });

  final String fund;
  final TextEditingController? controller;
  final String currency;
  final VoidCallback onToggle;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    final on = controller != null;
    final amount = double.tryParse(controller?.text ?? '') ?? 0;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: Brand.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: on ? Brand.blue : const Color(0xFFDFE7E2),
          width: on ? 1.6 : 1,
        ),
      ),
      child: Column(
        children: [
          InkWell(
            borderRadius: BorderRadius.circular(18),
            onTap: onToggle,
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  Checkbox(value: on, onChanged: (_) => onToggle()),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      fund,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  if (on && amount > 0)
                    Text(
                      money(amount, currency: currency, decimals: 0),
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        color: Brand.blue,
                      ),
                    ),
                ],
              ),
            ),
          ),
          AnimatedSize(
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOutCubic,
            child: !on
                ? const SizedBox(width: double.infinity)
                : Padding(
                    padding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        TextField(
                          key: ValueKey('amount-$fund'),
                          controller: controller,
                          autofocus: true,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                          ),
                          decoration: InputDecoration(
                            hintText: 'How much for $fund?',
                            prefixText:
                                '${Church.currencySymbols[currency] ?? ''} ',
                          ),
                          onChanged: (_) => onChanged(),
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            for (final a
                                in Church.quickAmounts[currency] ??
                                    const <int>[])
                              ActionChip(
                                label: Text(
                                  money(a, currency: currency, decimals: 0),
                                ),
                                onPressed: () {
                                  controller!.text = '$a';
                                  onChanged();
                                },
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

class _TotalBar extends StatelessWidget {
  const _TotalBar({
    required this.total,
    required this.busy,
    required this.onPressed,
  });

  final String total;
  final bool busy;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(18, 12, 12, 12),
      decoration: BoxDecoration(
        color: Brand.blue,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Total',
                  style: TextStyle(
                    color: Color(0xB3FFFFFF),
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  total,
                  key: const ValueKey('give-total'),
                  style: const TextStyle(
                    color: Brand.white,
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Brand.white,
              foregroundColor: Brand.blue,
              disabledBackgroundColor: const Color(0x33FFFFFF),
              disabledForegroundColor: const Color(0xB3FFFFFF),
            ),
            onPressed: onPressed,
            child: busy
                ? const SizedBox.square(
                    dimension: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Text('Give now'),
          ),
        ],
      ),
    );
  }
}
