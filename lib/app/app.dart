import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:folio/core/widgets/smooth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:folio/core/theme/folio_theme.dart';
import 'package:folio/core/theme/folio_ui.dart';
import 'package:folio/app/router.dart';
import 'package:folio/core/database/app_database.dart';
import 'package:folio/core/platform/folio_native.dart';
import 'package:folio/core/storage/book_covers.dart';
import 'package:folio/features/library/domain/book_repository.dart';

class FolioApp extends ConsumerWidget {
  const FolioApp({super.key});

  /// Shows the book read most recently on the home screen widget.
  void _syncWidget(List<BookEntity> books) {
    if (books.isEmpty) {
      FolioNative.sync();
      return;
    }
    DateTime used(BookEntity b) => b.lastOpenedAt ?? b.importedAt;
    final book = books.reduce((a, b) => used(b).isAfter(used(a)) ? b : a);
    FolioNative.sync(
      bookId: book.id,
      title: book.title,
      author: authorLabel(book.originalFileName),
      progress: (book.readingProgress * 100).round().clamp(0, 100),
      coverPath: BookCovers.find(book.id)?.path,
      detail: _detail(book),
    );
  }

  static String _detail(BookEntity b) {
    final percent = (b.readingProgress * 100).round().clamp(0, 100);
    final pages = b.pageCount ?? 0;
    return pages > 0 ? 'Page ${b.originalPdfPage.clamp(1, pages)} of $pages · $percent%' : '$percent% read';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listen(allBooksProvider, (_, next) {
      final books = next.value;
      if (books != null) _syncWidget(books);
    });

    return MaterialApp.router(
      scrollBehavior: const SmoothScrollBehavior(),
      title: 'Folio',
      theme: FolioTheme.lightTheme,
      // The app is light only; reading pages have their own night themes.
      themeMode: ThemeMode.light,
      routerConfig: goRouter,
      // Dark status bar icons everywhere, unless a screen asks for light ones.
      builder: (context, child) => AnnotatedRegion<SystemUiOverlayStyle>(value: darkStatusIcons, child: child!),
      debugShowCheckedModeBanner: false,
    );
  }
}
