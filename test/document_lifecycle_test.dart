import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:folio/features/library/domain/book_repository.dart';
import 'package:folio/core/database/daos/books_dao.dart';
import 'package:folio/core/storage/file_storage_service.dart';
import 'package:folio/core/database/app_database.dart';

class TestFileStorageService extends FileStorageService {
  final List<String> deletedRelativePaths = [];
  final List<String> deletedDerivedDocuments = [];

  @override
  Future<void> deleteFileFromRelativePath(String relativePath) async {
    deletedRelativePaths.add(relativePath);
  }

  @override
  Future<void> deleteDerivedDocument(String bookId) async {
    deletedDerivedDocuments.add(bookId);
  }
}

void main() {
  group('Document Lifecycle and Cleanup', () {
    late AppDatabase db;
    late BooksDao dao;
    late TestFileStorageService storage;
    late BookRepository repo;

    setUp(() {
      db = AppDatabase(e: NativeDatabase.memory());
      dao = db.booksDao;
      storage = TestFileStorageService();
      repo = BookRepository(dao, storage);
    });

    tearDown(() async {
      await db.close();
    });

    test(
      'deleteBook deletes original file, cover, derived data, and DB row',
      () async {
        final book = BookEntity(
          id: 'test_book_1',
          title: 'Test Book',
          originalFileName: 'test.pdf',
          originalRelativePath: 'books/test_book_1/test.pdf',
          fileSizeBytes: 1024,
          importedAt: DateTime.now(),
          updatedAt: DateTime.now(),
          isFavorite: false,
          processingStatus: 'completed',
          readingProgress: 0,
          preferredReadingMode: 'original',
          originalPdfPage: 1,
          coverRelativePath: 'books/test_book_1/cover.png',
        );

        await dao.insertBook(book);

        await repo.deleteBook(book.id);

        expect(
          storage.deletedRelativePaths,
          contains('books/test_book_1/test.pdf'),
        );
        expect(
          storage.deletedRelativePaths,
          contains('books/test_book_1/cover.png'),
        );
        expect(storage.deletedDerivedDocuments, contains('test_book_1'));

        final deletedBook = await dao.getBookById('test_book_1');
        expect(deletedBook, null);
      },
    );
  });
}
