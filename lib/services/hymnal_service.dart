import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;

import '../data/models.dart';

/// The hymnal ships with the app (assets/data/hymns.json) so it works offline.
/// The bundled collection is 1,170 public-domain hymns: the Open Hymnal
/// Project plus hymns marked Public Domain in Hymns for Worship.
///
/// Other hymnbooks (see [hymnbooks]) live in `assets/data/BOOK-LANG.json`,
/// built by tool/build_hymnals.py. Add a language by adding its file and
/// listing it in [Hymnbook.languages].
/// A hymnbook the member can switch to, and the languages it has.
class Hymnbook {
  const Hymnbook(this.id, this.name, {this.languages = const ['English']});
  final String id;
  final String name;
  final List<String> languages;
}

const hymnbooks = [
  Hymnbook('sdah', 'SDA Hymnal'),
  Hymnbook('cis', 'Christ in Song'),
  Hymnbook('more', 'More hymns'),
];

const _langCodes = {'English': 'en'};

class HymnalService {
  static final _books = <String, Future<List<Hymn>>>{};
  static final _loadedBooks = <String, List<Hymn>>{};

  /// Emits at once when the book is already in memory.
  static Stream<List<Hymn>> bookStream(
    String book, [
    String language = 'English',
  ]) {
    if (book == 'more') return stream();
    final ready = _loadedBooks['$book-$language'];
    return ready != null
        ? Stream.value(ready)
        : Stream.fromFuture(HymnalService.book(book, language));
  }

  /// Loads [book] in [language]. 'more' is the main public-domain library.
  static Future<List<Hymn>> book(String book, [String language = 'English']) {
    if (book == 'more') return load();
    final file = 'assets/data/$book-${_langCodes[language] ?? 'en'}.json';
    return _books[file] ??= rootBundle.loadString(file).then((s) {
      final raw = jsonDecode(s) as List;
      return _loadedBooks['$book-$language'] = [
        for (final h in raw)
          Hymn.fromMap(
            '$book-${(h as Map)['number']}',
            Map<String, dynamic>.from(h),
          ),
      ];
    });
  }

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
