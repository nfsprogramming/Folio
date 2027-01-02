import 'dart:convert';

import 'package:archive/archive.dart';
import 'package:path/path.dart' as p;
import 'package:xml/xml.dart';

import '../document_node.dart';

const _blocks = {'p', 'li', 'h1', 'h2', 'h3', 'h4', 'h5', 'h6', 'pre', 'blockquote', 'div', 'tr', 'dt', 'dd'};

/// Reads a DRM-free EPUB into headings and paragraphs, in spine order.
List<DocumentNode> parseEpub(List<int> bytes, {Map<String, List<int>>? images, String folder = ''}) {
  final zip = ZipDecoder().decodeBytes(bytes);
  XmlDocument read(String path) {
    final f = zip.findFile(path);
    if (f == null) throw FormatException('EPUB is missing $path');
    return XmlDocument.parse(utf8.decode(f.content as List<int>, allowMalformed: true),
        entityMapping: const XmlDefaultEntityMapping.html5());
  }

  Iterable<XmlElement> tags(XmlNode n, String name) =>
      n.descendants.whereType<XmlElement>().where((e) => e.name.local == name);

  final opfPath = tags(read('META-INF/container.xml'), 'rootfile').first.getAttribute('full-path')!;
  final opf = read(opfPath);
  final manifest = {for (final i in tags(opf, 'item')) i.getAttribute('id'): i.getAttribute('href')};

  final out = <DocumentNode>[];
  final buf = StringBuffer();
  void flush(int chapter, int level) {
    final text = buf.toString().replaceAll(RegExp(r'\s+'), ' ').trim();
    buf.clear();
    if (text.isEmpty || text == '•') return;
    final id = 'e_${chapter}_${out.length}';
    out.add(level == 0
        ? ParagraphNode(id: id, sourcePageNumber: chapter, text: text)
        : HeadingNode(id: id, sourcePageNumber: chapter, text: text, level: level));
  }

  void walk(XmlNode node, int chapter, int level, String base) {
    for (final c in node.children) {
      if (c is XmlText) {
        buf.write(c.value);
      } else if (c is XmlCDATA) {
        buf.write(c.value);
      } else if (c is XmlElement) {
        final name = c.name.local.toLowerCase();
        if (name == 'script' || name == 'style' || name == 'nav') continue;
        // Printed page numbers and publisher notices are not the book.
        final marks = c.getAttribute('class') ?? '';
        if (marks.contains('pagenum') || marks.contains('pg-boilerplate')) continue;
        if (name == 'br') buf.write(' ');
        if (name == 'img' || name == 'image') {
          final src = c.getAttribute('src') ?? c.getAttribute('xlink:href') ?? c.getAttribute('href');
          final path = src == null ? null : p.posix.normalize(p.posix.join(base, Uri.decodeFull(src)));
          final f = path == null ? null : zip.findFile(path);
          final ext = p.posix.extension(path ?? '').toLowerCase();
          if (f != null && images != null && const {'.png', '.jpg', '.jpeg', '.gif', '.webp'}.contains(ext)) {
            flush(chapter, level);
            final file = 'img_${images.length}$ext';
            images[file] = f.content as List<int>;
            out.add(ImageNode(id: 'e_${chapter}_${out.length}', sourcePageNumber: chapter, assetPath: '$folder/$file'));
          }
          continue;
        }
        final block = _blocks.contains(name);
        final h = RegExp(r'^h([1-6])$').firstMatch(name);
        final next = h == null ? level : int.parse(h[1]!).clamp(1, 3);
        if (block) flush(chapter, level);
        if (name == 'pre') {
          out.add(ParagraphNode(id: 'e_${chapter}_${out.length}', sourcePageNumber: chapter, text: c.innerText.trimRight()));
          continue;
        }
        if (name == 'li') buf.write('• ');
        walk(c, chapter, next, base);
        if (block) flush(chapter, next);
      }
    }
  }

  var chapter = 0;
  for (final ref in tags(opf, 'itemref')) {
    final href = manifest[ref.getAttribute('idref')];
    if (href == null) continue;
    chapter++;
    final path = p.posix.normalize(p.posix.join(p.posix.dirname(opfPath), Uri.decodeFull(href)));
    for (final body in tags(read(path), 'body')) {
      walk(body, chapter, 0, p.posix.dirname(path));
      flush(chapter, 0);
    }
  }
  return out;
}
