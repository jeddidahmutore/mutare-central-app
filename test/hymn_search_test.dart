import 'dart:convert';
import 'dart:io';

import 'package:ezc_app/data/models.dart';
import 'package:ezc_app/services/hymn_search.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final raw =
      jsonDecode(File('assets/data/hymns.json').readAsStringSync()) as List;
  final hymns = [
    for (final (i, m) in raw.indexed)
      Hymn(
        id: '${i + 1}',
        number: i + 1,
        title: m['title'] as String,
        verses: List<String>.from(m['verses'] as List),
        chorus: m['chorus'] as String?,
        author: m['author'] as String? ?? '',
      ),
  ];
  String top(String q) => searchHymns(hymns, q).first.title;

  test('finds a hymn from a first line typed from memory', () {
    expect(top("I'm pressing on to upward grounds"), 'Higher Ground');
  });
  test('ignores punctuation and word order', () {
    expect(top('holy holy holy'), 'Holy, Holy, Holy');
    expect(top('grace amazing'), 'Amazing Grace');
    expect(top('its well with my soul'), 'It Is Well With My Soul');
  });
  test('forgives one-letter typos', () {
    expect(top('blesed assurance'), 'Blessed Assurance');
  });
  test('finds by number', () {
    expect(searchHymns(hymns, '18').first.number, 18);
  });
}
