import 'dart:io';
import 'dart:typed_data';

import 'package:image/image.dart' as img;

import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';

import '../../domain/extraction/ocr_engine.dart';

class MlKitOcrEngine implements OcrEngine {
  TextRecognizer? _englishRecognizer;

  @override
  Future<void> initialize() async {
    _englishRecognizer = TextRecognizer(script: TextRecognitionScript.latin);
  }

  @override
  Future<OcrPageResult> processImage({
    required Uint8List pixels,
    required int width,
    required int height,
    required OcrLanguage language,
  }) async {
    if (language == OcrLanguage.tamil) {
      throw UnsupportedError(
        'Tamil OCR is not supported by the current ML Kit script configuration.',
      );
    }

    final recognizer = _englishRecognizer!;

    final png = img.encodePng(img.Image.fromBytes(
      width: width, height: height, bytes: pixels.buffer, order: img.ChannelOrder.bgra));
    final dir = await Directory.systemTemp.createTemp('folio_ocr');
    try {
      final file = await File('${dir.path}/page.png').writeAsBytes(png);
      final text = await recognizer.processImage(InputImage.fromFilePath(file.path));
      return OcrPageResult(blocks: [
        for (final block in text.blocks)
          for (final b in block.lines)
            OcrTextBlock(text: b.text, left: b.boundingBox.left, top: b.boundingBox.top,
              right: b.boundingBox.right, bottom: b.boundingBox.bottom),
      ]);
    } finally {
      await dir.delete(recursive: true);
    }
  }

  @override
  Future<void> dispose() async {
    await _englishRecognizer?.close();
  }
}
