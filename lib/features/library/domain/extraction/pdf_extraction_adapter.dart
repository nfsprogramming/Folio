import 'dart:io';
import 'dart:typed_data';

class PdfTextSpan {
  final String text;
  final double left;
  final double top;
  final double right;
  final double bottom;

  const PdfTextSpan({
    required this.text,
    required this.left,
    required this.top,
    required this.right,
    required this.bottom,
  });
}

class PdfPageInfo {
  final int pageNumber;
  final double width;
  final double height;

  const PdfPageInfo({
    required this.pageNumber,
    required this.width,
    required this.height,
  });
}

abstract class PdfExtractionAdapter {
  set askPassword(Future<String?> Function()? ask);
  Future<void> openDocument(File file);
  int get pageCount;
  Future<PdfPageInfo> getPageInfo(int pageNumber);
  Future<List<PdfTextSpan>> extractText(int pageNumber);
  Future<({Uint8List pixels, int width, int height})?> renderPageToImage(int pageNumber, {required double scale});
  Future<void> closeDocument();
}
