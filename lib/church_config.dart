import 'package:intl/intl.dart';

/// Everything that makes this app belong to one church. To set the app up
/// for another congregation, change the values here (and the website text in
/// site/index.html); the rest of the app reads from this file.
class Church {
  static const name = 'Lusaka Central';
  static const fullName = 'Lusaka Central Seventh-day Adventist Church';
  static const shortName = 'Lusaka Central SDA';
  static const place = 'Lusaka, Zambia';

  /// Main currency first. Prices in the shop use the first one.
  static const currencies = ['ZMW', 'USD'];
  static const currencySymbols = {'ZMW': 'K', 'USD': r'$'};
  static String get currency => currencies.first;

  /// Quick-pick amounts on the giving screen, per currency.
  static const quickAmounts = {
    'ZMW': [50, 100, 200, 500, 1000],
    'USD': [5, 10, 20, 50, 100],
  };

  /// Mobile money services members can give or pay with.
  static const mobileMoney = ['MTN MoMo', 'Airtel Money', 'Zamtel Kwacha'];

  /// Sample phone prefix for demo data.
  static const phoneHint = 'e.g. 0971 234 567';
}

/// K1,250.00 for kwacha, $12.00 for dollars.
String money(num amount, {String? currency, int decimals = 2}) =>
    NumberFormat.currency(
      symbol: Church.currencySymbols[currency ?? Church.currency] ?? '',
      decimalDigits: decimals,
    ).format(amount);
