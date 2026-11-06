import 'package:drift/drift.dart';

import '../app_database.dart';
import '../tables/bookmarks_table.dart';
import '../tables/books_table.dart';

part 'bookmarks_dao.g.dart';

@DriftAccessor(tables: [BookmarksTable, BooksTable])
class BookmarksDao extends DatabaseAccessor<AppDatabase>
    with _$BookmarksDaoMixin {
  BookmarksDao(super.db);

  Stream<List<BookmarkEntity>> watchBookmarksForBook(String bookId) {
    return (select(bookmarksTable)
          ..where((t) => t.bookId.equals(bookId))
          ..orderBy([(t) => OrderingTerm.desc(t.createdAt)]))
        .watch();
  }

  Stream<List<BookmarkEntity>> watchAllBookmarks() {
    return (select(
      bookmarksTable,
    )..orderBy([(t) => OrderingTerm.desc(t.createdAt)])).watch();
  }

  Future<List<BookmarkEntity>> getBookmarksForBook(String bookId) {
    return (select(bookmarksTable)
          ..where((t) => t.bookId.equals(bookId))
          ..orderBy([(t) => OrderingTerm.desc(t.createdAt)]))
        .get();
  }

  Future<BookmarkEntity?> getBookmark(String bookId, String locationId) {
    return (select(bookmarksTable)
          ..where((t) => t.bookId.equals(bookId))
          ..where((t) => t.locationId.equals(locationId)))
        .getSingleOrNull();
  }

  Future<int> insertBookmark(BookmarksTableCompanion bookmark) {
    return into(bookmarksTable).insert(bookmark, mode: InsertMode.replace);
  }

  Future<int> deleteBookmark(String bookId, String locationId) {
    return (delete(bookmarksTable)
          ..where((t) => t.bookId.equals(bookId))
          ..where((t) => t.locationId.equals(locationId)))
        .go();
  }
}
