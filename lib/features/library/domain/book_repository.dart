import 'dart:typed_data';
import 'package:folio/core/storage/book_covers.dart';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import 'package:path/path.dart' as p;

import '../../../core/database/app_database.dart';
import '../../../core/database/daos/books_dao.dart';
import '../../../core/storage/file_storage_service.dart';

final appDatabaseProvider = Provider<AppDatabase>((ref) {
  return AppDatabase();
});

final booksDaoProvider = Provider<BooksDao>((ref) {
  return ref.watch(appDatabaseProvider).booksDao;
});

final fileStorageServiceProvider = Provider<FileStorageService>((ref) {
  return FileStorageService();
});

final bookRepositoryProvider = Provider<BookRepository>((ref) {
  return BookRepository(
    ref.watch(booksDaoProvider),
    ref.watch(fileStorageServiceProvider),
  );
});

final allBooksProvider = StreamProvider<List<BookEntity>>((ref) {
  final repo = ref.watch(bookRepositoryProvider);
  return repo.watchAllBooks();
});

final bookByIdProvider = StreamProvider.autoDispose.family<BookEntity?, String>((ref, id) {
  return ref.watch(booksDaoProvider).watchBookById(id);
});

class BookRepository {
  final BooksDao _booksDao;
  final FileStorageService _fileStorage;
  final Uuid _uuid = const Uuid();

  BookRepository(this._booksDao, this._fileStorage);

  Stream<List<BookEntity>> watchAllBooks() {
    return _booksDao.watchAllBooks();
  }

  /// [author] is shown under the title; files without one keep their name.
  Future<String> importBook(File file, {String? title, String? author, Uint8List? cover}) async {
    final originalName = author != null && author.isNotEmpty ? author : p.basename(file.path);
    final size = await file.length();
    // Allow duplicate books per user request
    final bookId = _uuid.v4();
    final relativePath = await _fileStorage.saveImportedFile(file, bookId);

    try {
      final book = BookEntity(
        id: bookId,
        title: title ?? p.basenameWithoutExtension(file.path),
        originalFileName: originalName,
        originalRelativePath: relativePath,
        fileSizeBytes: size,
        importedAt: DateTime.now(),
        updatedAt: DateTime.now(),
        isFavorite: false,
        processingStatus: 'queued',
        readingProgress: 0.0,
        preferredReadingMode: 'reflow',
        originalPdfPage: 1,
      );

      await _booksDao.insertBook(book);
      if (cover != null) await BookCovers.save(bookId, cover);
      return bookId;
    } catch (e) {
      // Clean up orphaned file on db write failure
      await _fileStorage.deleteFileFromRelativePath(relativePath);
      rethrow;
    }
  }

  Future<void> toggleFavorite(String bookId, bool isFavorite) async {
    await _booksDao.setFavorite(bookId, isFavorite);
  }

  Future<void> renameBook(String bookId, String newTitle) async {
    final book = await _booksDao.getBookById(bookId);
    if (book != null) {
      await _booksDao.updateBook(book.copyWith(title: newTitle));
    }
  }

  Future<void> deleteBook(String bookId) async {
    await BookCovers.delete(bookId);
    final book = await _booksDao.getBookById(bookId);
    if (book != null) {
      await _fileStorage.deleteFileFromRelativePath(book.originalRelativePath);
      if (book.coverRelativePath != null) {
        await _fileStorage.deleteFileFromRelativePath(book.coverRelativePath!);
      }
      await _fileStorage.deleteDerivedDocument(bookId);
      await _booksDao.deleteBook(bookId);
    }
  }
}
