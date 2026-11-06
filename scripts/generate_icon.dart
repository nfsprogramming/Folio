import 'dart:io';
import 'package:image/image.dart';

void main() {
  final image = Image(width: 1024, height: 1024);
  
  // Paper & Ink palette
  final canvasColor = ColorRgb8(247, 244, 237); // #F7F4ED
  final inkColor = ColorRgb8(41, 40, 32);       // #292820
  
  // Fill background
  fill(image, color: canvasColor);

  // Draw a simple elegant geometric book motif (two overlapping rectangles)
  // Left page
  fillRect(image, x1: 256, y1: 256, x2: 500, y2: 768, color: inkColor);
  // Right page
  fillRect(image, x1: 524, y1: 256, x2: 768, y2: 768, color: inkColor);
  // Bookmark accent (olive: #817D68 -> 129, 125, 104)
  final oliveColor = ColorRgb8(129, 125, 104);
  fillRect(image, x1: 450, y1: 256, x2: 480, y2: 400, color: oliveColor);

  final assetsDir = Directory('assets');
  if (!assetsDir.existsSync()) {
    assetsDir.createSync();
  }
  
  File('assets/icon.png').writeAsBytesSync(encodePng(image));
  stdout.writeln('Icon generated at assets/icon.png');
}
