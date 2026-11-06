import 'dart:io';
import 'dart:typed_data';

import 'package:pdfrx/pdfrx.dart';

import '../../domain/extraction/pdf_extraction_adapter.dart';

class PdfrxExtractionAdapter implements PdfExtractionAdapter {
  PdfDocument? _document;

  @override
  Future<void> openDocument(File file) async {
    _document = await PdfDocument.openFile(file.path);
  }

  @override
  int get pageCount => _document?.pages.length ?? 0;

  @override
  Future<PdfPageInfo> getPageInfo(int pageNumber) async {
    if (_document == null) throw Exception("Document not opened");
    final page = _document!.pages[pageNumber - 1];
    return PdfPageInfo(
      pageNumber: pageNumber,
      width: page.width,
      height: page.height,
    );
  }

  @override
  Future<List<PdfTextSpan>> extractText(int pageNumber) async {
    if (_document == null) throw Exception("Document not opened");
    final page = _document!.pages[pageNumber - 1];
    final pdfText = await page.loadStructuredText();

    final spans = <PdfTextSpan>[];
    if (pdfText.fragments.isNotEmpty) {
      for (final fragment in pdfText.fragments) {
        if (fragment.text.trim().isEmpty) continue;
        spans.add(
          PdfTextSpan(
            text: fragment.text,
            left: fragment.bounds.left,
            top: fragment.bounds.top,
            right: fragment.bounds.right,
            bottom: fragment.bounds.bottom,
          ),
        );
      }
    }
    return spans;
  }

  @override
  Future<Uint8List?> renderPageToImage(
    int pageNumber, {
    required double scale,
  }) async {
    if (_document == null) throw Exception("Document not opened");
    final page = _document!.pages[pageNumber - 1];
    final image = await page.render(
      fullWidth: page.width * scale,
      fullHeight: page.height * scale,
    );
    return image?.pixels;
  }

  @override
  Future<void> closeDocument() async {
    _document?.dispose();
    _document = null;
  }
}
