import 'dart:typed_data';

enum OcrLanguage { english, tamil }

class OcrTextBlock {
  final String text;
  final double left;
  final double top;
  final double right;
  final double bottom;
  final double? confidence;

  const OcrTextBlock({
    required this.text,
    required this.left,
    required this.top,
    required this.right,
    required this.bottom,
    this.confidence,
  });
}

class OcrPageResult {
  final List<OcrTextBlock> blocks;

  const OcrPageResult({required this.blocks});
}

abstract class OcrEngine {
  Future<void> initialize();
  Future<OcrPageResult> processImage({
    required Uint8List pixels,
    required int width,
    required int height,
    required OcrLanguage language,
  });
  Future<void> dispose();
}
