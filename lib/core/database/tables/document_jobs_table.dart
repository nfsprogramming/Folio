import 'package:drift/drift.dart';

import 'books_table.dart';

@DataClassName('DocumentJobEntity')
class DocumentJobsTable extends Table {
  TextColumn get id => text()();
  TextColumn get bookId =>
      text().references(BooksTable, #id, onDelete: KeyAction.cascade)();
  TextColumn get jobType => text()();
  TextColumn get jobStatus => text()();
  RealColumn get progressValue => real().withDefault(const Constant(0.0))();
  TextColumn get currentStage => text().nullable()();
  TextColumn get lastSuccessfulCheckpoint => text().nullable()();
  IntColumn get attemptCount => integer().withDefault(const Constant(0))();
  TextColumn get safeErrorCode => text().nullable()();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}
