import 'dart:convert';
import 'dart:io';

import 'package:archive/archive_io.dart';

/// A backup is one zip: the app's `folio` folder, the avatar pictures and the
/// saved settings. Nothing here needs an account or the internet.
const _manifest = 'folio-backup.json';
const _staging = 'restore_pending';
const _ready = 'ready';

/// Writes [out]. [database] is a consistent copy of the live database.
Future<void> writeBackup({
  required Directory documents,
  required File database,
  required Map<String, Object> settings,
  required File out,
}) async {
  final zip = ZipFileEncoder();
  zip.create(out.path);
  zip.addArchiveFile(ArchiveFile.string(_manifest, jsonEncode({'version': 1, 'settings': settings})));
  await zip.addFile(database, 'folio/folio_db.sqlite');

  final folio = Directory('${documents.path}/folio');
  if (await folio.exists()) {
    await for (final e in folio.list(recursive: true, followLinks: false)) {
      if (e is! File) continue;
      final name = e.path.substring(documents.path.length + 1).replaceAll('\\', '/');
      if (name.startsWith('folio/folio_db.sqlite')) continue;
      await zip.addFile(e, name);
    }
  }
  await for (final e in documents.list(followLinks: false)) {
    final name = e.uri.pathSegments.last;
    if (e is File && name.startsWith('avatar_')) await zip.addFile(e, name);
  }
  await zip.close();
}

bool _safe(String name) =>
    (name.startsWith('folio/') || (name.startsWith('avatar_') && !name.contains('/'))) &&
    !name.split('/').contains('..') &&
    !name.contains('\\');

/// Unpacks [backup] beside the library. It takes effect at the next start, so
/// the open database is never overwritten. Throws [FormatException] if the
/// file is not a Folio backup.
Future<void> stageRestore(File backup, Directory documents) async {
  final staging = Directory('${documents.path}/$_staging');
  if (await staging.exists()) await staging.delete(recursive: true);

  final input = InputFileStream(backup.path);
  try {
    final Archive archive;
    try {
      archive = ZipDecoder().decodeStream(input);
    } catch (_) {
      throw const FormatException('not a backup');
    }
    final manifest = archive.findFile(_manifest);
    if (manifest == null || archive.findFile('folio/folio_db.sqlite') == null) {
      throw const FormatException('not a backup');
    }
    await staging.create(recursive: true);
    await File('${staging.path}/$_manifest').writeAsBytes(manifest.content as List<int>);
    for (final file in archive.files) {
      if (!file.isFile || !_safe(file.name)) continue;
      final out = File('${staging.path}/${file.name}');
      await out.parent.create(recursive: true);
      await out.writeAsBytes(file.content as List<int>);
      file.clear();
    }
    // Written last: a half-unpacked backup is never applied.
    await File('${staging.path}/$_ready').writeAsString('ok');
  } finally {
    await input.close();
  }
}

/// Puts a staged backup in place. Call before anything opens the library.
/// Returns the saved settings, or null when there was nothing to restore.
Future<Map<String, Object?>?> applyRestore(Directory documents) async {
  final staging = Directory('${documents.path}/$_staging');
  if (!await staging.exists()) return null;
  if (!await File('${staging.path}/$_ready').exists()) {
    await staging.delete(recursive: true);
    return null;
  }
  final restored = Directory('${staging.path}/folio');
  final current = Directory('${documents.path}/folio');
  final old = Directory('${documents.path}/folio_before_restore');
  // If a past attempt stopped half way, the move has already happened.
  if (await restored.exists()) {
    if (await current.exists()) {
      if (await old.exists()) await old.delete(recursive: true);
      await current.rename(old.path);
    }
    await restored.rename(current.path);
  }
  await for (final e in staging.list()) {
    final name = e.uri.pathSegments.where((s) => s.isNotEmpty).last;
    if (e is File && name.startsWith('avatar_')) await e.copy('${documents.path}/$name');
  }
  final manifest = jsonDecode(await File('${staging.path}/$_manifest').readAsString()) as Map<String, dynamic>;
  if (await old.exists()) await old.delete(recursive: true);
  await staging.delete(recursive: true);
  return (manifest['settings'] as Map<String, dynamic>?) ?? {};
}
