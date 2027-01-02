import 'dart:convert';
import 'dart:isolate';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:drift/drift.dart';
import 'package:image/image.dart' as img;

import '../../../../core/database/app_database.dart';
import '../../../../core/database/daos/books_dao.dart';
import '../../../../core/storage/file_storage_service.dart';
import '../book_repository.dart';
import '../document_model.dart';
import '../document_node.dart';
import '../../data/extraction/layout_detector.dart';
import '../../data/extraction/png.dart';
import 'epub_parser.dart';
import 'layout_analyzer.dart';
import 'pdf_extraction_adapter.dart';
import 'ocr_engine.dart';
import '../../data/extraction/pdfrx_extraction_adapter.dart';
import '../../data/ocr/mlkit_ocr_engine.dart';

/// Top-level so the isolate captures only the pages.
Future<List<DocumentNode>> _analyzeInBackground(List<PageText> pages) => Isolate.run(() => analyzeLayout(pages));

final extractionPipelineProvider = Provider<ExtractionPipeline>((ref) {
  return ExtractionPipeline(
    ref.watch(booksDaoProvider),
    ref.watch(fileStorageServiceProvider),
    PdfrxExtractionAdapter(),
    MlKitOcrEngine(),
  );
});

class ExtractionPipeline {
  final BooksDao _booksDao;
  final FileStorageService _storageService;
  final PdfExtractionAdapter _pdfAdapter;
  final OcrEngine _ocrEngine;

  ExtractionPipeline(
    this._booksDao,
    this._storageService,
    this._pdfAdapter,
    this._ocrEngine,
  );

  final _layout = LayoutDetector();
  Future<void> _queue = Future.value();

  /// Jobs share one PDF adapter and OCR engine, so run them one at a time.
  Future<void> processBook(String bookId, {Future<String?> Function()? askPassword}) {
    return _queue = _queue.catchError((_) {}).then((_) => _process(bookId, askPassword));
  }

  Future<void> _process(String bookId, Future<String?> Function()? askPassword) async {
    final book = await _booksDao.getBookById(bookId);
    if (book == null) return;

    await _booksDao.patchBook(bookId, const BooksTableCompanion(
      processingStatus: Value('processing'), processingError: Value(null)));

    try {
      final file = await _storageService.getFileFromRelativePath(
        book.originalRelativePath,
      );
      if (file.path.toLowerCase().endsWith('.epub')) {
        final images = <String, List<int>>{};
        final nodes = parseEpub(await file.readAsBytes(), images: images, folder: 'derived/$bookId');
        for (final e in images.entries) {
          await _storageService.saveDerivedImage(bookId, e.key, e.value);
        }
        if (nodes.isEmpty) throw Exception('No readable text in this EPUB (it may be DRM-protected).');
        final now = DateTime.now();
        await _storageService.saveDerivedDocument(bookId, jsonEncode(DocumentModel(
          metadata: DocumentMetadata(schemaVersion: 2, bookId: bookId, title: book.title, createdAt: now, updatedAt: now),
          chapters: [Chapter(id: 'ch_1', title: book.title, nodes: nodes)],
        ).toJson()));
        await _booksDao.patchBook(bookId, const BooksTableCompanion(processingStatus: Value('completed')));
        return;
      }

      _pdfAdapter.askPassword = askPassword;
      await _pdfAdapter.openDocument(file);
      await _ocrEngine.initialize();

      final pageCount = _pdfAdapter.pageCount;
      final pages = <PageText>[];
      final figures = <ImageNode>[];

      for (int i = 1; i <= pageCount; i++) {
        final pageInfo = await _pdfAdapter.getPageInfo(i);
        var spans = await _pdfAdapter.extractText(i);

        bool needsOcr = evaluateOcrNeed(spans, pageInfo);

        int chars(List<PdfTextSpan> s) => s.fold(0, (n, e) => n + e.text.trim().length);
        // A page OCR cannot read keeps whatever text the PDF itself has.
        if (needsOcr || chars(spans) < 40) {
          try {
          final bitmap = await _pdfAdapter.renderPageToImage(i, scale: 2.0);
          if (bitmap != null) {
            final ocrResult = await _ocrEngine.processImage(
              pixels: bitmap.pixels,
              width: bitmap.width,
              height: bitmap.height,
              language: OcrLanguage.english,
            );

            final scanned = ocrResult.blocks
                .map(
                  (b) => PdfTextSpan(
                    text: b.text,
                    left: b.left / 2.0,
                    top: b.top / 2.0,
                    right: b.right / 2.0,
                    bottom: b.bottom / 2.0,
                  ),
                )
                .toList();
            if (needsOcr || chars(scanned) > chars(spans)) spans = scanned;
          }
          } catch (_) {}
        }

        // Rendering is slow: only when the layout model can use it, or the
        // page has no text and may be a picture.
        const scale = 1.5;
        final bmp = _layout.available || chars(spans) == 0
            ? await _pdfAdapter.renderPageToImage(i, scale: scale)
            : null;
        if (bmp != null) {
          final page = img.Image.fromBytes(width: bmp.width, height: bmp.height,
              bytes: bmp.pixels.buffer, order: img.ChannelOrder.bgra);
          final layout = await _layout.analyze(page, scale, spans);
          spans = layout.spans;
          var crops = [for (final f in layout.figures) img.copyCrop(page, x: f[0], y: f[1], width: f[2], height: f[3])];
          // A page with pictures but no text at all is kept whole.
          if (crops.isEmpty && chars(spans) == 0 && bmp.pixels.any((v) => v < 200)) crops = [page];
          for (var k = 0; k < crops.length; k++) {
            final name = 'fig_${i}_$k.png';
            await _storageService.saveDerivedImage(bookId, name, await encodePngInBackground(crops[k]));
            figures.add(ImageNode(id: 'fig_${i}_$k', sourcePageNumber: i, assetPath: 'derived/$bookId/$name'));
          }
        }
        pages.add(PageText(pageInfo, spans));
      }

      final nodes = [...await _analyzeInBackground(pages)];
      for (final figure in figures) {
        final at = nodes.indexWhere((n) => (n.sourcePageNumber ?? 0) > figure.sourcePageNumber!);
        nodes.insert(at < 0 ? nodes.length : at, figure);
      }
      if (nodes.isEmpty) {
        throw Exception('No readable text was found in this PDF.');
      }

      final document = DocumentModel(
        metadata: DocumentMetadata(
          schemaVersion: 2,
          bookId: book.id,
          title: book.title,
          originalPageCount: pageCount,
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        ),
        chapters: [
          Chapter(
            id: 'ch_1',
            title: book.title,
            nodes: nodes,
            startPage: 1,
            endPage: pageCount,
          ),
        ],
      );

      final jsonOutput = jsonEncode(document.toJson());
      await _storageService.saveDerivedDocument(bookId, jsonOutput);

      await _booksDao.patchBook(bookId, const BooksTableCompanion(processingStatus: Value('completed')));
    } catch (e) {
      await _booksDao.patchBook(bookId, BooksTableCompanion(
        processingStatus: const Value('failed'), processingError: Value(e.toString().toLowerCase().contains('password')
          ? 'This PDF is password-protected. Remove the password and import it again.'
          : e.toString())));
    } finally {
      await _pdfAdapter.closeDocument();
      await _ocrEngine.dispose();
    }
  }

  bool evaluateOcrNeed(List<PdfTextSpan> spans, PdfPageInfo pageInfo) {
    if (spans.isEmpty) return true;

    int replacementCharCount = 0;
    int totalNonWhitespaceChars = 0;

    for (final span in spans) {
      final text = span.text;
      final nonWhitespaceText = text.replaceAll(RegExp(r'\s+'), '');
      totalNonWhitespaceChars += nonWhitespaceText.length;
      replacementCharCount += text.split('\uFFFD').length - 1;
    }

    // If there are no actual visible characters, native extraction failed or page is empty/scanned
    if (totalNonWhitespaceChars == 0) return true;

    if (replacementCharCount / totalNonWhitespaceChars > 0.2) return true;

    return false;
  }
}
