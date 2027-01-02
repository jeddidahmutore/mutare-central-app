import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../church_config.dart';
import '../data/models.dart';
import '../theme.dart';
import 'common.dart';

/// The church's bank accounts, each detail with a copy button.
class BankDetailsCard extends StatelessWidget {
  const BankDetailsCard({
    super.key,
    required this.banks,
    this.reference,
    this.currency,
  });
  final List<BankAccount> banks;
  final String? reference;
  final String? currency;

  @override
  Widget build(BuildContext context) {
    final shown = currency == null
        ? banks
        : banks.where((b) => b.currency == currency).toList();
    final list = shown.isEmpty ? banks : shown;
    if (list.isEmpty) {
      return const Text('The treasurer has not added bank details yet.');
    }
    return Container(
      decoration: BoxDecoration(
        color: Brand.blue,
        borderRadius: BorderRadius.circular(20),
      ),
      padding: const EdgeInsets.fromLTRB(18, 16, 10, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.account_balance_rounded, color: Brand.gold, size: 20),
              SizedBox(width: 8),
              Flexible(
                child: Text(
                  'Bank transfer details',
                  style: TextStyle(
                    color: Brand.gold,
                    fontWeight: FontWeight.w800,
                    fontSize: 14,
                  ),
                ),
              ),
            ],
          ),
          for (final b in list) ...[
            const SizedBox(height: 10),
            _Row('Bank', b.branch.isEmpty ? b.bank : '${b.bank}, ${b.branch}'),
            _Row('Account name', b.accountName),
            _Row('Account (${b.currency})', b.accountNumber, copy: true),
            if (b.swift.isNotEmpty) _Row('SWIFT', b.swift, copy: true),
          ],
          if (reference != null) ...[
            Divider(color: Brand.whiteA(0.15), height: 20),
            _Row('Reference', reference!, copy: true, highlight: true),
          ],
          const SizedBox(height: 4),
          Text(
            reference == null
                ? 'You will get a reference number to use when you pay.'
                : 'Use this reference so the treasurer can match your payment.',
            style: TextStyle(color: Brand.whiteA(0.7), fontSize: 12.5),
          ),
        ],
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row(
    this.label,
    this.value, {
    this.copy = false,
    this.highlight = false,
  });
  final String label;
  final String value;
  final bool copy;
  final bool highlight;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 40,
    child: Row(
      children: [
        SizedBox(
          width: 118,
          child: Text(
            label,
            style: TextStyle(
              color: Brand.whiteA(0.7),
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        Expanded(
          child: Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: highlight ? Brand.gold : Brand.white,
              fontWeight: FontWeight.w800,
              fontSize: highlight ? 16 : 14,
            ),
          ),
        ),
        if (copy)
          IconButton(
            tooltip: 'Copy $label',
            visualDensity: VisualDensity.compact,
            icon: const Icon(Icons.copy_rounded, color: Brand.gold, size: 18),
            onPressed: () {
              Clipboard.setData(ClipboardData(text: value.replaceAll(' ', '')));
              showSnack(context, '$label copied');
            },
          ),
      ],
    ),
  );
}

/// Bottom sheet confirming a payment or order, with bank details when needed.
Future<void> showPaymentDone(
  BuildContext context, {
  required String title,
  required String message,
  required String reference,
  required String method,
  required GivingInfo info,
  String? currency,
  List<(String, String)> lines = const [],
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (ctx) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 64,
                height: 64,
                decoration: const BoxDecoration(
                  color: Brand.gold,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.check_rounded,
                  color: Brand.blue,
                  size: 36,
                ),
              ),
            ),
            const SizedBox(height: 14),
            Text(
              title,
              textAlign: TextAlign.center,
              style: Theme.of(ctx).textTheme.titleLarge,
            ),
            const SizedBox(height: 6),
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 18),
            if (lines.isNotEmpty) ...[
              for (final (label, value) in lines)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 5),
                  child: Row(
                    children: [
                      Expanded(child: Text(label)),
                      Text(
                        value,
                        style: const TextStyle(fontWeight: FontWeight.w800),
                      ),
                    ],
                  ),
                ),
              const SizedBox(height: 12),
            ],
            if (method == 'Bank transfer')
              BankDetailsCard(
                banks: info.banks,
                reference: reference,
                currency: currency,
              )
            else
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Brand.gold.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  children: [
                    const Text(
                      'Your reference',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 4),
                    SelectableText(
                      reference,
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    // The merchant code stays in the system: the payment
                    // request is sent for the member, who only approves it.
                    if (Church.mobileMoney.contains(method)) ...[
                      const SizedBox(height: 8),
                      Text(
                        'Approve the $method prompt on your phone with your '
                        'PIN. Never type your PIN into an app or website.',
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ],
                ),
              ),
            const SizedBox(height: 18),
            FilledButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Done'),
            ),
          ],
        ),
      ),
    ),
  );
}
