import 'dart:io';
import 'dart:typed_data';

import 'package:pdfrx/pdfrx.dart';

import '../../domain/extraction/pdf_extraction_adapter.dart';

class PdfrxExtractionAdapter implements PdfExtractionAdapter {
  PdfDocument? _document;

  @override
  Future<String?> Function()? askPassword;

  @override
  Future<void> openDocument(File file) async {
    _document = await PdfDocument.openFile(file.path, passwordProvider: askPassword);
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
        final r = fragment.bounds.toRect(page: page); // top-left origin, rotation applied
        spans.add(PdfTextSpan(text: fragment.text, left: r.left, top: r.top, right: r.right, bottom: r.bottom));
      }
    }
    return spans;
  }

  @override
  Future<({Uint8List pixels, int width, int height})?> renderPageToImage(
    int pageNumber, {
    required double scale,
  }) async {
    if (_document == null) throw Exception("Document not opened");
    final page = _document!.pages[pageNumber - 1];
    final image = await page.render(
      fullWidth: page.width * scale,
      fullHeight: page.height * scale,
    );
    if (image == null) return null;
    final result = (pixels: Uint8List.fromList(image.pixels), width: image.width, height: image.height);
    image.dispose();
    return result;
  }

  @override
  Future<void> closeDocument() async {
    _document?.dispose();
    _document = null;
  }
}
