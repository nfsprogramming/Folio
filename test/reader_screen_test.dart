import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:folio/features/library/domain/book_repository.dart';
import 'package:folio/features/library/presentation/reader_screen.dart';
import 'package:folio/core/database/app_database.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:drift/native.dart' as drift;

void main() {
  testWidgets('ReaderScreen toggles mode', (WidgetTester tester) async {
    final book = BookEntity(
      id: 'test-1',
      title: 'Test Book',
      originalFileName: 'test.pdf',
      originalRelativePath: 'test.pdf',
      fileSizeBytes: 1024,
      importedAt: DateTime.now(),
      updatedAt: DateTime.now(),
      isFavorite: false,
      processingStatus: 'completed',
      readingProgress: 0.0,
      preferredReadingMode: 'reflow',
      originalPdfPage: 1,
    );

    final db = AppDatabase(e: drift.NativeDatabase.memory());

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          bookByIdProvider('test-1').overrideWith((ref) => Stream.value(book)),
          documentModelProvider('test-1')
              .overrideWith((ref) => Future.value(null)),
        ],
        child: const MaterialApp(
          home: Scaffold(body: ReaderScreen(bookId: 'test-1')),
        ),
      ),
    );

    // Initial render might be loading
    await tester.pump(const Duration(milliseconds: 500));

    // Verify title
    expect(find.text('Test Book'), findsOneWidget); // Title

    // Tap to open more options
    await tester.tap(find.byIcon(Icons.more_vert));
    await tester.pumpAndSettle();

    // Verify option to switch to Original PDF exists because the mock starts in reflow
    expect(find.text('Switch to Original PDF'), findsOneWidget);

    // Tap it
    await tester.tap(find.text('Switch to Original PDF'));
    await tester.pumpAndSettle();

    await db.close();
    await tester.pump();
  });
}
