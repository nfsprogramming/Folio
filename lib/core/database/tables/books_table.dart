import 'package:drift/drift.dart';

@DataClassName('BookEntity')
class BooksTable extends Table {
  TextColumn get id => text()();
  TextColumn get title => text()();
  TextColumn get originalFileName => text()();
  TextColumn get originalRelativePath => text()();
  IntColumn get fileSizeBytes => integer()();
  TextColumn get contentHash => text().nullable()();
  IntColumn get pageCount => integer().nullable()();
  TextColumn get languageCode => text().nullable()();
  DateTimeColumn get importedAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
  DateTimeColumn get lastOpenedAt => dateTime().nullable()();
  RealColumn get readingProgress => real().withDefault(const Constant(0.0))();
  BoolColumn get isFavorite => boolean().withDefault(const Constant(false))();
  TextColumn get processingStatus =>
      text().withDefault(const Constant('queued'))();
  TextColumn get processingError => text().nullable()();
  TextColumn get coverRelativePath => text().nullable()();

  // Reader state
  TextColumn get preferredReadingMode =>
      text().withDefault(const Constant('reflow'))(); // 'reflow' or 'original'
  TextColumn get reflowPositionNodeId => text().nullable()();
  IntColumn get originalPdfPage => integer().withDefault(const Constant(1))();

  @override
  Set<Column> get primaryKey => {id};
}
