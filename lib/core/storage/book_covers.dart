import 'dart:io';
import 'dart:typed_data';

import 'package:path_provider/path_provider.dart';

/// Real cover pictures, one file per book.
abstract final class BookCovers {
  static String? _folder;

  static Future<void> init() async {
    try {
      final dir = Directory('${(await getApplicationDocumentsDirectory()).path}/folio/covers');
      await dir.create(recursive: true);
      _folder = dir.path;
    } catch (_) {
      // Without it, drawn covers are shown.
    }
  }

  static File? find(String? bookId) {
    if (_folder == null || bookId == null) return null;
    final file = File('$_folder/$bookId.img');
    return file.existsSync() ? file : null;
  }

  static Future<void> save(String bookId, Uint8List bytes) async {
    if (_folder != null) await File('$_folder/$bookId.img').writeAsBytes(bytes);
  }

  static Future<void> delete(String bookId) async {
    final file = find(bookId);
    if (file != null) await file.delete();
  }
}
