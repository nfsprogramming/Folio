import 'package:drift/drift.dart';

import 'books_table.dart';

@DataClassName('BookmarkEntity')
class BookmarksTable extends Table {
  TextColumn get id => text()();
  TextColumn get bookId =>
      text().references(BooksTable, #id, onDelete: KeyAction.cascade)();
  TextColumn get readerMode => text()(); // 'reflow' or 'original'
  TextColumn get locationId =>
      text()(); // node ID for reflow, page number (as string) for original
  TextColumn get locationLabel =>
      text().nullable()(); // E.g. "Chapter 1" or "Page 12"
  TextColumn get excerpt => text().nullable()(); // Short preview text
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}
