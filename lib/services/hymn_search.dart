import '../data/models.dart';

/// Forgiving hymn search: finds hymns by number, title, author or any line,
/// in any word order, ignoring punctuation, small words ("the", "on", "to"),
/// plurals and one-letter typos. "im pressing on to upward grounds" finds
/// "Higher Ground" ("I'm pressing on the upward way").
List<Hymn> searchHymns(List<Hymn> hymns, String query) {
  final q = normalizeForSearch(query);
  if (q.isEmpty) return hymns;
  final number = int.tryParse(q);
  final all = q.split(' ');
  var tokens = all.where((w) => !_stop.contains(w)).toList();
  if (tokens.isEmpty) tokens = all;
  final need = tokens.length <= 2
      ? tokens.length
      : (tokens.length * 0.67).ceil();

  final scored = <(Hymn, double)>[];
  for (final h in hymns) {
    if (number != null && h.number == number) {
      scored.add((h, 10000));
      continue;
    }
    final ix = _index[h] ??= _HymnIndex(h);
    final hitsAll = tokens.where((t) => _has(ix.all, t)).length;
    if (hitsAll < need) continue;
    final hitsTitle = tokens.where((t) => _has(ix.title, t)).length;
    final hitsFirst = tokens.where((t) => _has(ix.first, t)).length;
    var score =
        100.0 * hitsTitle / tokens.length +
        60.0 * hitsFirst / tokens.length +
        40.0 * hitsAll / tokens.length;
    if (ix.titleText.contains(q)) score += 200;
    if (ix.allText.contains(q)) score += 80;
    scored.add((h, score));
  }
  scored.sort((a, b) {
    final c = b.$2.compareTo(a.$2);
    return c != 0 ? c : a.$1.number.compareTo(b.$1.number);
  });
  return [for (final s in scored) s.$1];
}

String normalizeForSearch(String s) => s
    .toLowerCase()
    .replaceAll(RegExp(r"[’'`]"), '')
    .replaceAll('&', ' and ')
    .replaceAll(RegExp(r'[^a-z0-9]+'), ' ')
    .trim();

const _stop = {
  'the',
  'a',
  'an',
  'to',
  'on',
  'of',
  'and',
  'in',
  'im',
  'i',
  'my',
  'is',
  'be',
  'for',
  'me',
  'we',
  'our',
  'o',
  'oh',
  'thy',
  'thee',
  'at',
  'it',
  'its',
};

final _index = Expando<_HymnIndex>();

class _HymnIndex {
  _HymnIndex(Hymn h)
    : titleText = normalizeForSearch(h.title),
      allText = normalizeForSearch(
        [h.title, h.author, ...h.verses, h.chorus ?? ''].join(' '),
      ) {
    title = titleText.split(' ').toSet();
    first = normalizeForSearch(
      [h.verses.isEmpty ? '' : h.verses.first, h.chorus ?? ''].join(' '),
    ).split(' ').toSet();
    all = allText.split(' ').toSet();
  }

  final String titleText;
  final String allText;
  late final Set<String> title;
  late final Set<String> first;
  late final Set<String> all;
}

bool _has(Set<String> words, String t) {
  if (words.contains(t)) return true;
  for (final w in words) {
    if (t.length >= 3 && w.startsWith(t)) return true;
    if (t.length >= 4 && _near(t, w)) return true;
  }
  return false;
}

/// True when [a] and [b] differ by at most one letter (added, removed or
/// changed) and start with the same letter.
bool _near(String a, String b) {
  if (a[0] != b[0] || (a.length - b.length).abs() > 1) return false;
  var i = 0, j = 0, edits = 0;
  while (i < a.length && j < b.length) {
    if (a[i] == b[j]) {
      i++;
      j++;
      continue;
    }
    if (++edits > 1) return false;
    if (a.length > b.length) {
      i++;
    } else if (b.length > a.length) {
      j++;
    } else {
      i++;
      j++;
    }
  }
  return edits + (a.length - i) + (b.length - j) <= 1;
}
