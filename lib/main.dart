import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:pdfrx/pdfrx.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:folio/app/app.dart';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:folio/core/theme/theme_provider.dart';
import 'package:folio/core/storage/book_covers.dart';
import 'package:folio/core/backup/backup_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  LicenseRegistry.addLicense(_fontLicenses);
  await pdfrxFlutterInitialize();
  final prefs = await SharedPreferences.getInstance();
  // A restored backup is put in place before anything opens the library.
  try {
    await finishRestore(prefs);
  } catch (e) {
    debugPrint('Restore failed: $e');
  }
  await BookCovers.init();

  runApp(
    ProviderScope(
      overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      child: const FolioApp(),
    ),
  );
}

/// The bundled fonts ship with their licence, which the licences page lists.
Stream<LicenseEntry> _fontLicenses() async* {
  const families = [
    'AtkinsonHyperlegible', 'CrimsonPro', 'EBGaramond', 'Inter', 'Lexend',
    'Literata', 'Lora', 'Merriweather', 'PlusJakartaSans', 'SourceSerif4',
    'Caveat', 'IMFellEnglish',
  ];
  for (final family in families) {
    final text = await rootBundle.loadString('assets/fonts/OFL-$family.txt');
    yield LicenseEntryWithLineBreaks(['$family font'], text);
  }
  final apache = await rootBundle.loadString('assets/fonts/Apache-SpecialElite.txt');
  yield LicenseEntryWithLineBreaks(['SpecialElite font'], apache);
}
