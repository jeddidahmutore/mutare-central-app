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
  final _amount = TextEditingController();
  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _church = TextEditingController();
  late final Future<GivingInfo> _info = context.repo.givingInfo();
  String? _fund;
  String _currency = Church.currency;
  late String _method = widget.initialMethod;
  bool _busy = false;

  static const _methods = [...Church.mobileMoney, 'Bank transfer', 'Card'];

  Future<void> _submit(GivingInfo info) async {
    if (!_form.currentState!.validate()) return;
    setState(() => _busy = true);
    try {
      final ref = await context.repo.recordOffering(
        Offering(
          fund: _fund ?? info.funds.first,
          amount: double.parse(_amount.text),
          currency: _currency,
          method: _method,
          name: _name.text.trim(),
          phone: _phone.text.trim(),
          church: _church.text.trim(),
        ),
      );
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
      );
      _amount.clear();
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
    for (final c in [_amount, _name, _phone, _church]) {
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
                _label(context, 'Fund'),
                _chips(
                  info.funds,
                  _fund ?? info.funds.first,
                  (v) => setState(() => _fund = v),
                ),
                const SizedBox(height: 18),
                _label(context, 'Amount'),
                Row(
                  children: [
                    SegmentedButton<String>(
                      segments: [
                        for (final c in Church.currencies)
                          ButtonSegment(value: c, label: Text(c)),
                      ],
                      selected: {_currency},
                      showSelectedIcon: false,
                      style: SegmentedButton.styleFrom(
                        selectedBackgroundColor: Brand.blue,
                        selectedForegroundColor: Brand.gold,
                        minimumSize: const Size(0, 54),
                        textStyle: const TextStyle(
                          fontFamily: 'Jakarta',
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      onSelectionChanged: (v) =>
                          setState(() => _currency = v.first),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextFormField(
                        controller: _amount,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                        ),
                        decoration: const InputDecoration(hintText: '0.00'),
                        validator: (v) {
                          final n = double.tryParse(v ?? '');
                          return n == null || n <= 0 ? 'Enter an amount' : null;
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final a
                        in Church.quickAmounts[_currency] ?? const <int>[])
                      ActionChip(
                        label: Text(money(a, currency: _currency, decimals: 0)),
                        onPressed: () => setState(() => _amount.text = '$a'),
                      ),
                  ],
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
                const SizedBox(height: 20),
                FilledButton.icon(
                  onPressed: _busy ? null : () => _submit(info),
                  icon: _busy
                      ? const SizedBox.square(
                          dimension: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.volunteer_activism),
                  label: const Text('Continue to give'),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
