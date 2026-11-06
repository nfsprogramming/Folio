import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:drift/drift.dart' as drift;

import '../../../core/database/app_database.dart';
import '../../../core/database/daos/bookmarks_dao.dart';
import 'book_repository.dart';

final bookmarksDaoProvider = Provider<BookmarksDao>((ref) {
  final db = ref.watch(appDatabaseProvider);
  return db.bookmarksDao;
});

final bookBookmarksProvider =
    StreamProvider.family<List<BookmarkEntity>, String>((ref, bookId) {
      final dao = ref.watch(bookmarksDaoProvider);
      return dao.watchBookmarksForBook(bookId);
    });

final allBookmarksProvider = StreamProvider<List<BookmarkEntity>>((ref) {
  final dao = ref.watch(bookmarksDaoProvider);
  return dao.watchAllBookmarks();
});

class BookmarksRepository {
  final BookmarksDao _bookmarksDao;

  BookmarksRepository(this._bookmarksDao);

  Future<void> addBookmark({
    required String bookId,
    required String readerMode,
    required String locationId,
    String? locationLabel,
    String? excerpt,
  }) async {
    await _bookmarksDao.insertBookmark(
      BookmarksTableCompanion.insert(
        id: '${bookId}_${readerMode}_$locationId',
        bookId: bookId,
        readerMode: readerMode,
        locationId: locationId,
        locationLabel: drift.Value(locationLabel),
        excerpt: drift.Value(excerpt),
        createdAt: DateTime.now(),
      ),
    );
  }

  Future<void> removeBookmark(String bookId, String locationId) async {
    await _bookmarksDao.deleteBookmark(bookId, locationId);
  }

  Future<bool> isBookmarked(String bookId, String locationId) async {
    final bookmark = await _bookmarksDao.getBookmark(bookId, locationId);
    return bookmark != null;
  }
}

final bookmarksRepositoryProvider = Provider<BookmarksRepository>((ref) {
  final dao = ref.watch(bookmarksDaoProvider);
  return BookmarksRepository(dao);
});
