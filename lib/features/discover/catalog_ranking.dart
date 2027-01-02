import 'dart:math' as math;

/// One record from one catalog.
class CatalogEntry {
  final String title, author, source, language;
  final String? coverUrl;

  /// Where the book can be downloaded free, best first. May be empty.
  final List<String> downloads;
  final int popularity;

  const CatalogEntry({
    required this.title,
    required this.author,
    required this.source,
    this.language = 'en',
    this.coverUrl,
    this.downloads = const [],
    this.popularity = 0,
  });
}

/// One book, with every duplicate record merged into it.
class Book {
  final String key, title, author, source, language;
  final String? coverUrl;
  final List<String> downloads;
  final int popularity;

  const Book(this.key, this.title, this.author, this.source, this.language, this.coverUrl, this.downloads,
      this.popularity);

  bool get free => downloads.isNotEmpty;
}

typedef SearchOutcome = ({Book? best, List<Book> sameAuthor});

const _accents = 'àáâãäåçèéêëìíîïñòóôõöùúûüýÿ';
const _plain = 'aaaaaaceeeeiiiinooooouuuuyy';

String fold(String s) {
  final out = StringBuffer();
  for (final c in s.toLowerCase().split('')) {
    final i = _accents.indexOf(c);
    out.write(i < 0 ? c : _plain[i]);
  }
  return out.toString().replaceAll(RegExp(r"['’]"), '').replaceAll(RegExp(r'[^\p{L}\p{N}]+', unicode: true), ' ').trim();
}

/// The title without subtitle, edition notes or leading article.
String titleKey(String title) {
  var t = title.split(RegExp(r'[:;(\[]|\s[-–—]\s|,\s*or[,\s]', caseSensitive: false)).first;
  t = fold(t).replaceFirst(RegExp(r'^(the|a|an) '), '');
  return t.isEmpty ? fold(title) : t;
}

/// "Brontë, Emily, 1818-1848" and "Emily Brontë" both read as "Emily Brontë".
String authorName(String raw) {
  final parts = raw.split(',').map((p) => p.trim()).where((p) => p.isNotEmpty && !RegExp(r'\d').hasMatch(p)).toList();
  if (parts.length < 2) return parts.isEmpty ? '' : parts.first;
  final given = parts[1].replaceAll(RegExp(r'\s*\(.*?\)'), '');
  return '$given ${parts.first}'.trim();
}

String surname(String author) {
  final words = fold(author).split(' ').where((w) => w.length > 1 && w != 'jr' && w != 'sr').toList();
  return words.isEmpty ? '' : words.last;
}

final _notTheBook = RegExp(
    r'\b(summary|study guide|notes|analysis|workbook|companion|volume|vol|part|index|audio|adaptation|retold|sequel|quiz|criticism)\b');

List<Book> merge(Iterable<CatalogEntry> entries) {
  final groups = <String, List<CatalogEntry>>{};
  for (final e in entries) {
    if (titleKey(e.title).isEmpty) continue;
    (groups['${titleKey(e.title)}|${surname(e.author)}'] ??= []).add(e);
  }
  return [
    for (final g in groups.entries) _one(g.key, g.value..sort((a, b) => b.popularity.compareTo(a.popularity)))
  ];
}

Book _one(String key, List<CatalogEntry> g) {
  final main = g.firstWhere((e) => e.downloads.isNotEmpty, orElse: () => g.first);
  // The shortest title carries the least edition clutter.
  final title = g.map((e) => e.title).reduce((a, b) => b.length < a.length ? b : a);
  String? cover;
  for (final source in ['Open Library', 'Project Gutenberg', 'Internet Archive']) {
    cover ??= g.where((e) => e.source == source).map((e) => e.coverUrl).nonNulls.firstOrNull;
  }
  return Book(
    key,
    title.split(RegExp(r'\s[:;]\s|: |; ')).first.trim(),
    g.map((e) => e.author).firstWhere((a) => a.isNotEmpty, orElse: () => ''),
    main.source,
    main.language,
    cover,
    {for (final e in g) ...e.downloads}.toList(),
    g.fold(0, (m, e) => math.max(m, e.popularity)),
  );
}

double score(Book b, String query) {
  final q = titleKey(query), full = fold(query);
  final t = titleKey(b.title), a = fold(b.author);
  final words = full.split(' ').where((w) => w.isNotEmpty).toList();
  final everything = '$t $a';
  var s = 0.0;
  if (t == q) {
    s += 100;
  } else if (t.startsWith(q)) {
    s += 60;
  } else if (words.every(everything.contains)) {
    s += 40;
  } else {
    s += 20 * words.where(everything.contains).length / math.max(1, words.length);
  }
  if (a.isNotEmpty && words.every(a.contains)) s += 30;
  if (b.free) s += 35;
  if (b.coverUrl != null) s += 5;
  if (b.language == 'en') s += 8;
  s += 5 * math.log(1 + b.popularity) / math.ln10;
  if (_notTheBook.hasMatch(fold(b.title)) && !_notTheBook.hasMatch(full)) s -= 45;
  return s;
}

bool _mentions(Book b, String query) {
  final text = '${fold(b.title)} ${fold(b.author)}';
  final words = fold(query).split(' ').where((w) => w.length > 1);
  return words.any(text.contains);
}

/// The single best book for [query], plus other books by its author.
SearchOutcome rank(String query, Iterable<CatalogEntry> entries, {String? chosen, int suggestions = 10}) {
  final books = merge(entries);
  if (books.isEmpty) return (best: null, sameAuthor: const <Book>[]);
  final scores = {for (final b in books) b: score(b, query)};
  books.sort((a, b) => scores[b]!.compareTo(scores[a]!));
  final best = books.where((b) => b.key == chosen).firstOrNull ??
      // A book sharing no word with the query is not a match, however popular.
      books.where((b) => _mentions(b, query)).firstOrNull;
  if (best == null) return (best: null, sameAuthor: const <Book>[]);
  final name = surname(best.author);
  final others = name.isEmpty
      ? <Book>[]
      : books
          .where((b) =>
              b.key != best.key &&
              b.free &&
              surname(b.author) == name &&
              titleKey(b.title) != titleKey(best.title) &&
              !_notTheBook.hasMatch(fold(b.title)))
          .toList()
    ..sort((a, b) => b.popularity.compareTo(a.popularity));
  return (best: best, sameAuthor: others.take(suggestions).toList());
}

/// Whether every typed piece starts some word of the title or author, so
/// "wut hei" or "bront" find Wuthering Heights.
bool matchesPieces(String query, String title, String author) {
  final words = '${fold(title)} ${fold(author)}'.split(' ');
  final pieces = fold(query).split(' ').where((p) => p.isNotEmpty);
  return pieces.isNotEmpty && pieces.every((p) => words.any((w) => w.startsWith(p)));
}
