import 'package:drift/drift.dart';

import '../app_database.dart';
import '../tables/books_table.dart';
import '../tables/document_jobs_table.dart';

part 'books_dao.g.dart';

@DriftAccessor(tables: [BooksTable, DocumentJobsTable])
class BooksDao extends DatabaseAccessor<AppDatabase> with _$BooksDaoMixin {
  BooksDao(super.db);

  Stream<List<BookEntity>> watchAllBooks() {
    return (select(booksTable)..orderBy([
          (t) =>
              OrderingTerm(expression: t.importedAt, mode: OrderingMode.desc),
        ]))
        .watch();
  }

  Future<List<BookEntity>> getAllBooks() {
    return select(booksTable).get();
  }

  Future<BookEntity?> getBookById(String id) {
    return (select(
      booksTable,
    )..where((t) => t.id.equals(id))).getSingleOrNull();
  }

  Future<BookEntity?> findDuplicateBook(
    String originalFileName,
    int sizeBytes,
  ) {
    return (select(booksTable)..where(
          (t) =>
              t.originalFileName.equals(originalFileName) &
              t.fileSizeBytes.equals(sizeBytes),
        ))
        .getSingleOrNull();
  }

  Future<void> insertBook(BookEntity book) {
    return into(booksTable).insert(book);
  }

  Future<void> updateBook(BookEntity book) {
    return update(booksTable).replace(book);
  }

  Future<void> patchBook(String id, BooksTableCompanion changes) {
    return (update(booksTable)..where((t) => t.id.equals(id))).write(changes);
  }

  Stream<BookEntity?> watchBookById(String id) {
    return (select(booksTable)..where((t) => t.id.equals(id))).watchSingleOrNull();
  }

  Future<void> setFavorite(String bookId, bool isFavorite) {
    return (update(booksTable)..where((t) => t.id.equals(bookId))).write(
      BooksTableCompanion(isFavorite: Value(isFavorite)),
    );
  }

  Future<void> deleteBook(String id) {
    return (delete(booksTable)..where((t) => t.id.equals(id))).go();
  }
}
