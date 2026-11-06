import 'package:flutter_test/flutter_test.dart';
import 'package:folio/features/library/domain/extraction/extraction_pipeline.dart';
import 'package:folio/features/library/domain/extraction/pdf_extraction_adapter.dart';
import 'package:folio/features/library/domain/extraction/ocr_engine.dart';
import 'package:folio/core/database/daos/books_dao.dart';
import 'package:folio/core/storage/file_storage_service.dart';

class DummyBooksDao implements BooksDao {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class DummyFileStorageService implements FileStorageService {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class DummyPdfAdapter implements PdfExtractionAdapter {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class DummyOcrEngine implements OcrEngine {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  group('OCR Decision Logic', () {
    late ExtractionPipeline pipeline;

    setUp(() {
      pipeline = ExtractionPipeline(
        DummyBooksDao(),
        DummyFileStorageService(),
        DummyPdfAdapter(),
        DummyOcrEngine(),
      );
    });

    final mockPageInfo = PdfPageInfo(pageNumber: 1, width: 800, height: 600);

    test('Triggers OCR on empty text spans', () {
      final needsOcr = pipeline.evaluateOcrNeed([], mockPageInfo);
      expect(needsOcr, isTrue);
    });

    test('Triggers OCR when text contains only whitespace', () {
      final needsOcr = pipeline.evaluateOcrNeed([
        PdfTextSpan(text: '   ', left: 0, top: 0, right: 10, bottom: 10),
        PdfTextSpan(text: '\n\t', left: 0, top: 10, right: 10, bottom: 20),
      ], mockPageInfo);
      expect(needsOcr, isTrue);
    });

    test('Does NOT trigger OCR on valid native extraction', () {
      final needsOcr = pipeline.evaluateOcrNeed([
        PdfTextSpan(
          text: 'Valid text.',
          left: 0,
          top: 0,
          right: 100,
          bottom: 10,
        ),
        PdfTextSpan(
          text: 'தமிழ் உரையும் செல்லுபடியாகும்',
          left: 0,
          top: 10,
          right: 100,
          bottom: 20,
        ),
      ], mockPageInfo);
      expect(needsOcr, isFalse); // Should preserve valid Tamil/native text
    });

    test('Triggers OCR when replacement character threshold is exceeded', () {
      // 4 visible characters: 'H', 'e', '\uFFFD', '\uFFFD'
      // Threshold is > 20%. Here it is 50% replacement characters.
      final needsOcr = pipeline.evaluateOcrNeed([
        PdfTextSpan(
          text: 'He\uFFFD\uFFFD',
          left: 0,
          top: 0,
          right: 100,
          bottom: 10,
        ),
      ], mockPageInfo);
      expect(needsOcr, isTrue);
    });

    test('Does NOT trigger OCR if replacement character ratio is low', () {
      // 10 characters, 1 replacement => 10%
      final needsOcr = pipeline.evaluateOcrNeed([
        PdfTextSpan(
          text: 'HelloWorl\uFFFD',
          left: 0,
          top: 0,
          right: 100,
          bottom: 10,
        ),
      ], mockPageInfo);
      expect(needsOcr, isFalse);
    });
  });
}
