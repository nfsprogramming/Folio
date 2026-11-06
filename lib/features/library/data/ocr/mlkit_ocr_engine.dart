import 'dart:typed_data';
import 'dart:ui';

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

    final inputImage = InputImage.fromBytes(
      bytes: pixels,
      metadata: InputImageMetadata(
        size: Size(width.toDouble(), height.toDouble()),
        rotation: InputImageRotation.rotation0deg,
        format: InputImageFormat.bgra8888,
        bytesPerRow: width * 4,
      ),
    );

    try {
      final recognizedText = await recognizer.processImage(inputImage);

      final blocks = recognizedText.blocks.map((block) {
        return OcrTextBlock(
          text: block.text,
          left: block.boundingBox.left,
          top: block.boundingBox.top,
          right: block.boundingBox.right,
          bottom: block.boundingBox.bottom,
          confidence: null,
        );
      }).toList();

      return OcrPageResult(blocks: blocks);
    } catch (e) {
      // If bgra8888 fails on some Android devices, record limitation and return empty
      return const OcrPageResult(blocks: []);
    }
  }

  @override
  Future<void> dispose() async {
    await _englishRecognizer?.close();
  }
}
