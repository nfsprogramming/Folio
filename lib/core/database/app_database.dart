import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;

import 'tables/books_table.dart';
import 'tables/document_jobs_table.dart';
import 'tables/reader_settings_table.dart';
import 'daos/books_dao.dart';
import 'daos/reader_settings_dao.dart';

import 'tables/bookmarks_table.dart';
import 'daos/bookmarks_dao.dart';

part 'app_database.g.dart';

@DriftDatabase(
  tables: [BooksTable, DocumentJobsTable, ReaderSettingsTable, BookmarksTable],
  daos: [BooksDao, ReaderSettingsDao, BookmarksDao],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase({QueryExecutor? e}) : super(e ?? _openConnection());

  @override
  int get schemaVersion => 4;

  @override
  MigrationStrategy get migration {
    return MigrationStrategy(
      onCreate: (Migrator m) async {
        await m.createAll();
      },
      onUpgrade: (Migrator m, int from, int to) async {
        if (from == 1) {
          await m.addColumn(booksTable, booksTable.preferredReadingMode);
          await m.addColumn(booksTable, booksTable.reflowPositionNodeId);
          await m.addColumn(booksTable, booksTable.originalPdfPage);
        }
        if (from < 3) {
          await m.createTable(readerSettingsTable);
        }
        if (from < 4) {
          await m.createTable(bookmarksTable);
        }
      },
      beforeOpen: (details) async {
        await customStatement('PRAGMA foreign_keys = ON');
        // A job killed mid-run must not stay "processing" for ever.
        if (!details.wasCreated) {
          await customStatement(
            "UPDATE books_table SET processing_status = 'failed', processing_error = 'Import was interrupted.' "
            "WHERE processing_status IN ('processing', 'queued')",
          );
        }
        try {
          await customStatement(
            'ALTER TABLE books_table ADD COLUMN is_favorite INTEGER NOT NULL DEFAULT 0',
          );
        } catch (_) {}
        await customStatement(
          'UPDATE books_table SET is_favorite = 0 WHERE is_favorite IS NULL',
        );
        // Data integrity: clamp any reading_progress values outside [0.0, 1.0].
        // Caused by a bug where extraction-pipeline step progress was written into
        // this column (e.g., page 24 of 1 → 24.0). Safe to repair since real
        // reading progress is always in [0.0, 1.0].
        await customStatement(
          'UPDATE books_table SET reading_progress = MIN(1.0, MAX(0.0, reading_progress)) '
          'WHERE reading_progress < 0.0 OR reading_progress > 1.0',
        );
      },
    );
  }
}

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final dbFolder = await getApplicationDocumentsDirectory();
    final file = File(p.join(dbFolder.path, 'folio', 'folio_db.sqlite'));
    return NativeDatabase.createInBackground(file);
  });
}
