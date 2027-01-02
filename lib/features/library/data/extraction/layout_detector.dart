import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_doclayout_kit/flutter_doclayout_kit.dart';
import 'package:image/image.dart' as img;
import 'package:path_provider/path_provider.dart';

import '../../domain/extraction/pdf_extraction_adapter.dart';
import 'png.dart';

const _furniture = {3, 13, 15, 20, 21}; // page number, header, footer
const _pictures = {1, 8, 18}; // image, table, chart

typedef PageLayout = ({List<PdfTextSpan> spans, List<List<int>> figures});

/// Optional AI pass. If the model can't load, the page is returned unchanged.
class LayoutDetector {
  bool _failed = false;

  /// False once the model has failed to load, so pages need not be rendered.
  bool get available => !_failed;

  Future<void> _init() async {
    if (DocLayoutKit.isInitialized) return;
    final data = await rootBundle.load('assets/models/pp_doclayout_m.onnx');
    final dir = await getApplicationSupportDirectory();
    final file = File('${dir.path}/pp_doclayout_m.onnx');
    await file.writeAsBytes(data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes), flush: true);
    DocLayoutKit.init(file.path);
  }

  /// [page] is the rendered page; [scale] is image pixels per PDF point.
  Future<PageLayout> analyze(img.Image page, double scale, List<PdfTextSpan> spans) async {
    final unchanged = (spans: spans, figures: <List<int>>[]);
    if (_failed) return unchanged;
    Directory? dir;
    try {
      await _init();
      dir = await Directory.systemTemp.createTemp('folio_layout');
      final file = await File('${dir.path}/page.png').writeAsBytes(await encodePngInBackground(page));
      final result = DocLayoutKit.detectFromFile(file.path, confThreshold: 0.5);
      if (!result.isSuccess) return unchanged;

      final drop = result.detections
          .where((d) => _furniture.contains(d.classId) || _pictures.contains(d.classId))
          .toList();
      bool inside(PdfTextSpan s) {
        final x = (s.left + s.right) / 2 * scale, y = (s.top + s.bottom) / 2 * scale;
        return drop.any((d) => x >= d.x1 && x <= d.x2 && y >= d.y1 && y <= d.y2);
      }

      return (
        spans: spans.where((s) => !inside(s)).toList(),
        figures: [
          for (final d in drop)
            if (_pictures.contains(d.classId))
              [d.x1.floor(), d.y1.floor(), (d.x2 - d.x1).ceil(), (d.y2 - d.y1).ceil()]
        ],
      );
    } catch (e) {
      _failed = true;
      debugPrint('Layout model unavailable: $e');
      return unchanged;
    } finally {
      await dir?.delete(recursive: true);
    }
  }
}
