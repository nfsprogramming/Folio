import 'dart:isolate';
import 'dart:typed_data';

import 'package:image/image.dart' as img;

/// Top-level so the isolate captures only the image.
Future<Uint8List> encodePngInBackground(img.Image image) => Isolate.run(() => img.encodePng(image));
