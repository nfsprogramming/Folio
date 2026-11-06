// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'books_dao.dart';

// ignore_for_file: type=lint
mixin _$BooksDaoMixin on DatabaseAccessor<AppDatabase> {
  $BooksTableTable get booksTable => attachedDatabase.booksTable;
  $DocumentJobsTableTable get documentJobsTable =>
      attachedDatabase.documentJobsTable;
  BooksDaoManager get managers => BooksDaoManager(this);
}

class BooksDaoManager {
  final _$BooksDaoMixin _db;
  BooksDaoManager(this._db);
  $$BooksTableTableTableManager get booksTable =>
      $$BooksTableTableTableManager(_db.attachedDatabase, _db.booksTable);
  $$DocumentJobsTableTableTableManager get documentJobsTable =>
      $$DocumentJobsTableTableTableManager(
        _db.attachedDatabase,
        _db.documentJobsTable,
      );
}
