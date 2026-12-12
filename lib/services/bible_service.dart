import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class BibleBook {
  const BibleBook(this.name, this.chapters, {this.oldTestament = true});
  final String name;
  final int chapters;
  final bool oldTestament;
}

class BibleVerse {
  const BibleVerse(this.number, this.text);
  final int number;
  final String text;
}

/// Fetches chapters from bible-api.com (public-domain translations such as
/// KJV and WEB) and caches each chapter on the device for offline reading.
///
/// To use a different translation (e.g. a licensed Shona or Ndebele Bible),
/// implement [fetchChapter] against that source.
class BibleService {
  BibleService({this.translation = 'kjv', http.Client? client})
    : _client = client ?? http.Client();

  final String translation;
  final http.Client _client;

  static const translations = {
    'kjv': 'King James Version',
    'web': 'World English Bible',
  };

  Future<List<BibleVerse>> fetchChapter(BibleBook book, int chapter) async {
    final key = 'bible_${translation}_${book.name}_$chapter';
    final prefs = await SharedPreferences.getInstance();
    var body = prefs.getString(key);
    if (body == null) {
      final uri = Uri.parse(
        'https://bible-api.com/${Uri.encodeComponent('${book.name} $chapter')}?translation=$translation',
      );
      final res = await _client.get(uri);
      if (res.statusCode != 200) {
        throw Exception(
          'Could not load ${book.name} $chapter (HTTP ${res.statusCode})',
        );
      }
      body = res.body;
      await prefs.setString(key, body);
    }
    final verses = (jsonDecode(body) as Map<String, dynamic>)['verses'] as List;
    return verses
        .map(
          (v) => BibleVerse(
            (v['verse'] as num).toInt(),
            (v['text'] as String).trim(),
          ),
        )
        .toList();
  }

  static const books = <BibleBook>[
    BibleBook('Genesis', 50),
    BibleBook('Exodus', 40),
    BibleBook('Leviticus', 27),
    BibleBook('Numbers', 36),
    BibleBook('Deuteronomy', 34),
    BibleBook('Joshua', 24),
    BibleBook('Judges', 21),
    BibleBook('Ruth', 4),
    BibleBook('1 Samuel', 31),
    BibleBook('2 Samuel', 24),
    BibleBook('1 Kings', 22),
    BibleBook('2 Kings', 25),
    BibleBook('1 Chronicles', 29),
    BibleBook('2 Chronicles', 36),
    BibleBook('Ezra', 10),
    BibleBook('Nehemiah', 13),
    BibleBook('Esther', 10),
    BibleBook('Job', 42),
    BibleBook('Psalms', 150),
    BibleBook('Proverbs', 31),
    BibleBook('Ecclesiastes', 12),
    BibleBook('Song of Solomon', 8),
    BibleBook('Isaiah', 66),
    BibleBook('Jeremiah', 52),
    BibleBook('Lamentations', 5),
    BibleBook('Ezekiel', 48),
    BibleBook('Daniel', 12),
    BibleBook('Hosea', 14),
    BibleBook('Joel', 3),
    BibleBook('Amos', 9),
    BibleBook('Obadiah', 1),
    BibleBook('Jonah', 4),
    BibleBook('Micah', 7),
    BibleBook('Nahum', 3),
    BibleBook('Habakkuk', 3),
    BibleBook('Zephaniah', 3),
    BibleBook('Haggai', 2),
    BibleBook('Zechariah', 14),
    BibleBook('Malachi', 4),
    BibleBook('Matthew', 28, oldTestament: false),
    BibleBook('Mark', 16, oldTestament: false),
    BibleBook('Luke', 24, oldTestament: false),
    BibleBook('John', 21, oldTestament: false),
    BibleBook('Acts', 28, oldTestament: false),
    BibleBook('Romans', 16, oldTestament: false),
    BibleBook('1 Corinthians', 16, oldTestament: false),
    BibleBook('2 Corinthians', 13, oldTestament: false),
    BibleBook('Galatians', 6, oldTestament: false),
    BibleBook('Ephesians', 6, oldTestament: false),
    BibleBook('Philippians', 4, oldTestament: false),
    BibleBook('Colossians', 4, oldTestament: false),
    BibleBook('1 Thessalonians', 5, oldTestament: false),
    BibleBook('2 Thessalonians', 3, oldTestament: false),
    BibleBook('1 Timothy', 6, oldTestament: false),
    BibleBook('2 Timothy', 4, oldTestament: false),
    BibleBook('Titus', 3, oldTestament: false),
    BibleBook('Philemon', 1, oldTestament: false),
    BibleBook('Hebrews', 13, oldTestament: false),
    BibleBook('James', 5, oldTestament: false),
    BibleBook('1 Peter', 5, oldTestament: false),
    BibleBook('2 Peter', 3, oldTestament: false),
    BibleBook('1 John', 5, oldTestament: false),
    BibleBook('2 John', 1, oldTestament: false),
    BibleBook('3 John', 1, oldTestament: false),
    BibleBook('Jude', 1, oldTestament: false),
    BibleBook('Revelation', 22, oldTestament: false),
  ];
}
