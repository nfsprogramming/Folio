import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../database/app_database.dart';
import 'backup_archive.dart';

/// Saves everything to one file the reader chooses a place for.
/// False when they closed the dialog without saving.
Future<bool> saveBackup(AppDatabase db, SharedPreferences prefs) async {
  final documents = await getApplicationDocumentsDirectory();
  final temp = await (await getTemporaryDirectory()).createTemp('backup');
  try {
    // A copy made by SQLite itself is complete even while the app is writing.
    final snapshot = File('${temp.path}/db.sqlite');
    await db.customStatement("VACUUM INTO '${snapshot.path.replaceAll("'", "''")}'");
    final zip = File('${temp.path}/folio.zip');
    await writeBackup(
      documents: documents,
      database: snapshot,
      settings: {for (final k in prefs.getKeys()) k: prefs.get(k)!},
      out: zip,
    );
    final now = DateTime.now();
    final saved = await FilePicker.saveFile(
      fileName: 'Folio backup ${now.year}-${'${now.month}'.padLeft(2, '0')}-${'${now.day}'.padLeft(2, '0')}.zip',
      bytes: await zip.readAsBytes(),
      mimeType: 'application/zip',
    );
    if (saved == null) return false;
    await prefs.setString('last_backup', now.toIso8601String());
    return true;
  } finally {
    await temp.delete(recursive: true);
  }
}

/// Reads a backup the reader picks. True when it is ready to be applied at the
/// next start, false when nothing was picked.
Future<bool> pickBackup() async {
  final picked = await FilePicker.pickFiles(type: FileType.any);
  final path = picked.firstOrNull?.path;
  if (path == null) return false;
  await stageRestore(File(path), await getApplicationDocumentsDirectory());
  return true;
}

/// Called before the app opens its database.
Future<void> finishRestore(SharedPreferences prefs) async {
  final settings = await applyRestore(await getApplicationDocumentsDirectory());
  if (settings == null) return;
  await prefs.clear();
  for (final entry in settings.entries) {
    switch (entry.value) {
      case final bool v:
        await prefs.setBool(entry.key, v);
      case final int v:
        await prefs.setInt(entry.key, v);
      case final double v:
        await prefs.setDouble(entry.key, v);
      case final String v:
        await prefs.setString(entry.key, v);
      case final List<dynamic> v:
        await prefs.setStringList(entry.key, v.cast<String>());
    }
  }
}
