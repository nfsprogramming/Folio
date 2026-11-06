import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:drift/drift.dart';

import '../../../../core/database/daos/books_dao.dart';
import '../../../../core/storage/file_storage_service.dart';
import '../book_repository.dart';
import '../document_model.dart';
import '../document_node.dart';
import 'pdf_extraction_adapter.dart';
import 'ocr_engine.dart';
import '../../data/extraction/pdfrx_extraction_adapter.dart';
import '../../data/ocr/mlkit_ocr_engine.dart';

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

  Future<void> processBook(String bookId) async {
    final book = await _booksDao.getBookById(bookId);
    if (book == null) return;

    await _booksDao.updateBook(book.copyWith(processingStatus: 'processing'));

    try {
      final file = await _storageService.getFileFromRelativePath(
        book.originalRelativePath,
      );
      await _pdfAdapter.openDocument(file);
      await _ocrEngine.initialize();

      final pageCount = _pdfAdapter.pageCount;
      final nodes = <DocumentNode>[];

      for (int i = 1; i <= pageCount; i++) {
        final pageInfo = await _pdfAdapter.getPageInfo(i);
        var spans = await _pdfAdapter.extractText(i);

        bool needsOcr = evaluateOcrNeed(spans, pageInfo);

        if (needsOcr) {
          final pixels = await _pdfAdapter.renderPageToImage(i, scale: 2.0);
          if (pixels != null) {
            final ocrResult = await _ocrEngine.processImage(
              pixels: pixels,
              width: (pageInfo.width * 2.0).toInt(),
              height: (pageInfo.height * 2.0).toInt(),
              language: OcrLanguage.english,
            );

            spans = ocrResult.blocks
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
          }
        }

        spans.sort((a, b) {
          if ((a.top - b.top).abs() < 10) {
            return a.left.compareTo(b.left);
          }
          return a.top.compareTo(b.top);
        });

        String currentParagraph = '';
        double? lastTop;
        double? lastBottom;
        int paragraphIndex = 0;

        for (int j = 0; j < spans.length; j++) {
          final span = spans[j];
          final text = span.text.trim();
          if (text.isEmpty) continue;

          if (currentParagraph.isEmpty) {
            currentParagraph = text;
            lastTop = span.top;
            lastBottom = span.bottom;
          } else {
            final double fontSize = (lastBottom! - lastTop!).abs();
            final double adjustedFontSize = fontSize < 5 ? 12.0 : fontSize;

            final double topDiff = span.top - lastTop;

            bool sameLine = topDiff.abs() < (adjustedFontSize * 0.5);
            bool sameParagraph = sameLine || topDiff < (adjustedFontSize * 2.5);

            if (sameParagraph) {
              if (currentParagraph.endsWith('-')) {
                currentParagraph =
                    currentParagraph.substring(0, currentParagraph.length - 1) +
                    text;
              } else {
                currentParagraph += ' $text';
              }
              if (!sameLine) {
                lastTop = span.top;
                lastBottom = span.bottom;
              }
            } else {
              nodes.add(
                ParagraphNode(
                  id: 'p_${i}_$paragraphIndex',
                  sourcePageNumber: i,
                  text: currentParagraph,
                ),
              );
              paragraphIndex++;
              currentParagraph = text;
              lastTop = span.top;
              lastBottom = span.bottom;
            }
          }
        }

        if (currentParagraph.isNotEmpty) {
          nodes.add(
            ParagraphNode(
              id: 'p_${i}_$paragraphIndex',
              sourcePageNumber: i,
              text: currentParagraph,
            ),
          );
        }

        // Note: readingProgress is reserved for actual user reading position (0.0–1.0).
        // Processing progress is tracked via processingStatus only — do NOT write here.
      }

      final document = DocumentModel(
        metadata: DocumentMetadata(
          schemaVersion: 1,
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

      await _booksDao.updateBook(book.copyWith(processingStatus: 'completed'));
    } catch (e) {
      await _booksDao.updateBook(
        book.copyWith(
          processingStatus: 'failed',
          processingError: Value(e.toString()),
        ),
      );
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
