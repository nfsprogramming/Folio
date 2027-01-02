import 'package:flutter_test/flutter_test.dart';
import 'package:folio/features/discover/catalog_ranking.dart';

CatalogEntry e(String title, String author,
        {String source = 'Project Gutenberg', int pop = 100, bool free = true, String? cover, String lang = 'en'}) =>
    CatalogEntry(
        title: title,
        author: authorName(author),
        source: source,
        popularity: pop,
        coverUrl: cover,
        language: lang,
        downloads: free ? ['https://x/$title$pop'] : const []);

void main() {
  final many = [
    for (var i = 0; i < 12; i++) e('Wuthering Heights', 'Brontë, Emily', pop: 100 + i),
    e('Wuthering Heights: A Novel', 'Emily Brontë', source: 'Open Library', free: false, cover: 'ol.jpg', pop: 2000),
    e('Wuthering Heights (Summary and Study Guide)', 'Some Person', pop: 900000),
    e('The Key to Wuthering Heights', 'Other Person'),
    e('Agnes Grey', 'Brontë, Anne'),
    e('Poems', 'Brontë, Emily', pop: 50),
    e('Jane Eyre', 'Brontë, Charlotte'),
  ];

  test('twenty duplicates become one best book with a cover', () {
    final r = rank('wuthering heights', many);
    expect(r.best!.title, 'Wuthering Heights');
    expect(r.best!.author, 'Emily Brontë');
    expect(r.best!.coverUrl, 'ol.jpg');
    expect(r.best!.downloads.length, 12);
    expect(merge(many).where((b) => b.key.startsWith('wuthering heights|bronte')).length, 1);
  });

  test('suggestions are the same author only, never the same book', () {
    final titles = rank('wuthering heights', many).sameAuthor.map((b) => b.title).toList();
    expect(titles.contains('Wuthering Heights'), isFalse);
    expect(titles.contains('Poems'), isTrue);
  });

  test('a half-typed title already finds the book', () {
    expect(rank('wutheri', many).best!.title, 'Wuthering Heights');
  });

  test('an unrelated query has no best match', () {
    expect(rank('quantum gardening', many).best, null);
  });

  test('tapping a suggestion features it', () {
    final key = rank('wuthering heights', many).sameAuthor.first.key;
    expect(rank('wuthering heights', many, chosen: key).best!.key, key);
  });

  test('names and titles are normalised', () {
    expect(authorName('Brontë, Emily, 1818-1848'), 'Emily Brontë');
    expect(titleKey("The Time Machine; or, An Invention"), 'time machine');
    expect(titleKey('Alice’s Adventures'), titleKey("Alice's Adventures"));
  });

  test('pieces of words find a book', () {
    expect(matchesPieces('wut hei', 'Wuthering Heights', 'Emily Brontë'), true);
    expect(matchesPieces('bront', 'Wuthering Heights', 'Emily Brontë'), true);
    expect(matchesPieces('dracula', 'Wuthering Heights', 'Emily Brontë'), false);
  });
}
