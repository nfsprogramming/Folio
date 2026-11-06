import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:folio/app/app.dart';
import 'package:folio/core/database/app_database.dart';
import 'package:folio/features/library/domain/book_repository.dart';
import 'package:drift/native.dart' as drift;
import 'package:folio/features/home/home_screen.dart';
import 'package:folio/features/library/presentation/library_screen.dart';
import 'package:folio/features/favorites/favorites_screen.dart';
import 'package:folio/features/settings/settings_screen.dart';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:folio/core/theme/theme_provider.dart';

void main() {
  testWidgets('App launch and navigation shell test', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({'has_completed_onboarding': true});

    // Set a predictable size for testing
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3.0;

    final db = AppDatabase(e: drift.NativeDatabase.memory());

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          allBooksProvider.overrideWith((ref) => Stream.value([])),
          sharedPreferencesProvider.overrideWithValue(
            await SharedPreferences.getInstance(),
          ),
        ],
        child: const FolioApp(),
      ),
    );
    for (int i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 500));
    }

    // Verify initial route is Home
    expect(find.byType(HomeScreen), findsOneWidget);

    // Tap Library tab
    await tester.tap(find.text('Library').last);
    await tester.pump(const Duration(seconds: 1));
    expect(find.byType(LibraryScreen), findsOneWidget);
    // expect(find.text('Your library is empty'), findsOneWidget);

    // Tap Favorites tab
    await tester.tap(find.text('Favorite').last);
    await tester.pump(const Duration(seconds: 1));
    expect(find.byType(FavoritesScreen), findsOneWidget);

    // Tap Settings tab
    await tester.tap(find.text('Settings').last);
    await tester.pump(const Duration(seconds: 1));
    expect(find.byType(SettingsScreen), findsOneWidget);

    // Reset size
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();

    // Clean up widget tree and drift timers
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 100));
  });
}
