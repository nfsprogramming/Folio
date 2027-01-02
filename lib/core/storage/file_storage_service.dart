import 'dart:io';

import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;

class FileStorageService {
  Future<Directory> get _folioDir async {
    final appDocDir = await getApplicationDocumentsDirectory();
    final dir = Directory(p.join(appDocDir.path, 'folio'));
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    return dir;
  }

  Future<String> saveImportedFile(File sourceFile, String bookId) async {
    final baseDir = await _folioDir;
    final booksDir = Directory(p.join(baseDir.path, 'books'));
    if (!await booksDir.exists()) await booksDir.create(recursive: true);

    final extension = p.extension(sourceFile.path);
    final relativePath = p.join('books', '$bookId$extension');
    final absolutePath = p.join(baseDir.path, relativePath);

    await sourceFile.copy(absolutePath);
    return relativePath;
  }

  Future<File> getFileFromRelativePath(String relativePath) async {
    final baseDir = await _folioDir;
    return File(p.join(baseDir.path, relativePath));
  }

  Future<void> deleteFileFromRelativePath(String relativePath) async {
    final file = await getFileFromRelativePath(relativePath);
    if (await file.exists()) {
      await file.delete();
    }
  }

  Future<void> deleteDerivedDocument(String bookId) async {
    final baseDir = await _folioDir;
    final derivedDir = Directory(p.join(baseDir.path, 'derived', bookId));
    if (await derivedDir.exists()) {
      await derivedDir.delete(recursive: true);
    }
  }

  Future<void> saveDerivedImage(String bookId, String name, List<int> bytes) async {
    final baseDir = await _folioDir;
    final file = File(p.join(baseDir.path, 'derived', bookId, name));
    await file.parent.create(recursive: true);
    await file.writeAsBytes(bytes);
  }

  Future<String> saveDerivedDocument(String bookId, String jsonContent) async {
    final baseDir = await _folioDir;
    final derivedDir = Directory(p.join(baseDir.path, 'derived', bookId));
    if (!await derivedDir.exists()) await derivedDir.create(recursive: true);

    final file = File(p.join(derivedDir.path, 'document.json'));
    await file.writeAsString(jsonContent);

    return p.join('derived', bookId, 'document.json');
  }
}
