import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;

import '../data/models.dart';

/// The hymnal ships with the app (assets/data/hymns.json) so it works offline.
/// The bundled collection is 282 public-domain hymns from the Open Hymnal
/// Project. Add the church's licensed hymnal to the same file format.
class HymnalService {
  static Future<List<Hymn>>? _cache;

  static List<Hymn>? _loaded;

  static Future<List<Hymn>> load() => _cache ??= _read();

  /// Emits at once when the hymnal is already in memory.
  static Stream<List<Hymn>> stream() {
    final loaded = _loaded;
    return loaded != null ? Stream.value(loaded) : Stream.fromFuture(load());
  }

  static Future<List<Hymn>> _read() async {
    final raw = jsonDecode(
      await rootBundle.loadString('assets/data/hymns.json'),
    ) as List;
    return _loaded = [
      for (final h in raw)
        Hymn.fromMap('${(h as Map)['number']}', Map<String, dynamic>.from(h)),
    ];
  }
}
