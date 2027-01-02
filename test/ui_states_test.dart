import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'dart:async';

import 'package:folio/core/widgets/liquid.dart';
import 'package:folio/features/library/presentation/library_screen.dart';
import 'package:folio/features/library/domain/book_repository.dart';
import 'package:folio/core/database/app_database.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:folio/core/theme/theme_provider.dart';

void main() {
  testWidgets('Library empty state renders correctly', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    // Set a narrow mobile viewport
    tester.view.physicalSize = const Size(1080, 1920);
    tester.view.devicePixelRatio = 3.0;

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          allBooksProvider.overrideWith((ref) => Stream.value([])),
          sharedPreferencesProvider.overrideWithValue(
            await SharedPreferences.getInstance(),
          ),
        ],
        child: const MaterialApp(home: LibraryScreen()),
      ),
    );

    await tester.pump(const Duration(seconds: 1));

    expect(find.text('Your reading space starts here.'), findsWidgets);

    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 100));
  });

  testWidgets('Library populated state renders correctly', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    tester.view.physicalSize = const Size(1080, 1920);
    tester.view.devicePixelRatio = 3.0;

    final mockBook = BookEntity(
      id: '1',
      title: 'Test Book',
      originalFileName: 'test.pdf',
      originalRelativePath: 'test.pdf',
      fileSizeBytes: 100,
      importedAt: DateTime.now(),
      updatedAt: DateTime.now(),
      isFavorite: false,
      processingStatus: 'queued',
      readingProgress: 0.0,
      preferredReadingMode: 'reflow',
      originalPdfPage: 1,
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          allBooksProvider.overrideWith((ref) => Stream.value([mockBook])),
          sharedPreferencesProvider.overrideWithValue(
            await SharedPreferences.getInstance(),
          ),
        ],
        child: const MaterialApp(home: Scaffold(body: LibraryScreen())),
      ),
    );

    await tester.pump(const Duration(seconds: 1));

    expect(find.text('Test Book'), findsOneWidget);

    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 100));
  });

  testWidgets('Library loading state renders correctly', (
    WidgetTester tester,
  ) async {
    final controller = StreamController<List<BookEntity>>();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [allBooksProvider.overrideWith((ref) => controller.stream)],
        child: const MaterialApp(home: Scaffold(body: LibraryScreen())),
      ),
    );

    await tester.pump();

    expect(find.byType(BookLoader), findsOneWidget);
    controller.close();

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 100));
  });

  testWidgets('Library error state renders correctly', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({});

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          allBooksProvider.overrideWithValue(
            const AsyncError('Test error', StackTrace.empty),
          ),
          sharedPreferencesProvider.overrideWithValue(
            await SharedPreferences.getInstance(),
          ),
        ],
        child: const MaterialApp(home: Scaffold(body: LibraryScreen())),
      ),
    );

    await tester.pump(const Duration(milliseconds: 100));

    expect(find.textContaining('Test error'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 100));
  });
}
