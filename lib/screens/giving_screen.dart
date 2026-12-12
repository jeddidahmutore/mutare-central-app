import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../data/church_repository.dart';
import '../data/models.dart';
import '../theme.dart';

/// Records a giving intent in Firestore and shows payment instructions.
///
/// Mobile-money / card checkout is not wired in yet: once the conference
/// chooses a provider (e.g. Paynow for EcoCash/OneMoney), start the payment
/// from a Cloud Function triggered by the new `offerings` document and update
/// its `status`, so no merchant keys ship inside the app.
class GivingScreen extends StatefulWidget {
  const GivingScreen({super.key});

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
  String _currency = 'USD';
  String _method = 'EcoCash';
  bool _busy = false;

  static const _methods = ['EcoCash', 'OneMoney', 'InnBucks', 'Bank transfer', 'Card'];

  Future<void> _submit(GivingInfo info) async {
    if (!_form.currentState!.validate()) return;
    setState(() => _busy = true);
    try {
      final ref = await context.repo.recordOffering(Offering(
        fund: _fund ?? info.funds.first,
        amount: double.parse(_amount.text),
        currency: _currency,
        method: _method,
        name: _name.text.trim(),
        phone: _phone.text.trim(),
        church: _church.text.trim(),
      ));
      if (!mounted) return;
      await showDialog<void>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Thank you'),
          content: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Your reference number is $ref.'),
            const SizedBox(height: 12),
            Text(info.instructions),
          ]),
          actions: [
            TextButton(
              onPressed: () => Clipboard.setData(ClipboardData(text: ref)),
              child: const Text('Copy reference'),
            ),
            FilledButton(onPressed: () => Navigator.pop(ctx), child: const Text('Done')),
          ],
        ),
      );
      _amount.clear();
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Could not submit: $e')));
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Tithes & offerings')),
      body: FutureBuilder<GivingInfo>(
        future: _info,
        builder: (context, snap) {
          if (!snap.hasData) return const Center(child: CircularProgressIndicator());
          final info = snap.data!;
          return Form(
            key: _form,
            child: ListView(padding: const EdgeInsets.all(16), children: [
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(gradient: Brand.headerGradient, borderRadius: BorderRadius.circular(22)),
                child: const Row(children: [
                  Icon(Icons.volunteer_activism_rounded, color: Brand.gold, size: 40),
                  SizedBox(width: 16),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text('Return your tithe and offerings',
                          style: TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w700)),
                      SizedBox(height: 6),
                      Text('"God loveth a cheerful giver." 2 Corinthians 9:7',
                          style: TextStyle(color: Colors.white70, fontStyle: FontStyle.italic)),
                    ]),
                  ),
                ]),
              ),
              const SizedBox(height: 20),
              DropdownButtonFormField<String>(
                initialValue: _fund ?? info.funds.first,
                decoration: const InputDecoration(labelText: 'Fund'),
                items: [for (final f in info.funds) DropdownMenuItem(value: f, child: Text(f))],
                onChanged: (v) => setState(() => _fund = v),
              ),
              const SizedBox(height: 12),
              Row(children: [
                SizedBox(
                  width: 110,
                  child: DropdownButtonFormField<String>(
                    initialValue: _currency,
                    decoration: const InputDecoration(labelText: 'Currency'),
                    items: const [
                      DropdownMenuItem(value: 'USD', child: Text('USD')),
                      DropdownMenuItem(value: 'ZWG', child: Text('ZWG')),
                    ],
                    onChanged: (v) => setState(() => _currency = v!),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    controller: _amount,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    decoration: const InputDecoration(labelText: 'Amount'),
                    validator: (v) {
                      final n = double.tryParse(v ?? '');
                      return n == null || n <= 0 ? 'Enter an amount' : null;
                    },
                  ),
                ),
              ]),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: _method,
                decoration: const InputDecoration(labelText: 'Payment method'),
                items: [for (final m in _methods) DropdownMenuItem(value: m, child: Text(m))],
                onChanged: (v) => setState(() => _method = v!),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _name,
                decoration: const InputDecoration(labelText: 'Full name'),
                validator: (v) => (v ?? '').trim().isEmpty ? 'Enter your name' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _phone,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(labelText: 'Phone number'),
                validator: (v) => (v ?? '').trim().length < 9 ? 'Enter a valid phone number' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _church,
                decoration: const InputDecoration(labelText: 'Local church (optional)'),
              ),
              const SizedBox(height: 20),
              FilledButton.icon(
                onPressed: _busy ? null : () => _submit(info),
                icon: _busy
                    ? const SizedBox.square(dimension: 18, child: CircularProgressIndicator(strokeWidth: 2))
                    : const Icon(Icons.volunteer_activism),
                label: const Text('Give'),
              ),
            ]),
          );
        },
      ),
    );
  }
}
