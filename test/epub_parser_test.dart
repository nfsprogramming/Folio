import 'dart:convert';

import 'package:archive/archive.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:folio/features/library/domain/document_node.dart';
import 'package:folio/features/library/domain/extraction/epub_parser.dart';

void main() {
  test('reads headings and paragraphs in spine order', () {
    final zip = Archive();
    void add(String name, String text) {
      final b = utf8.encode(text);
      zip.addFile(ArchiveFile(name, b.length, b));
    }

    add('META-INF/container.xml', '<container><rootfiles><rootfile full-path="O/c.opf"/></rootfiles></container>');
    add('O/c.opf', '<package><manifest><item id="a" href="a.xhtml"/></manifest><spine><itemref idref="a"/></spine></package>');
    add('O/a.xhtml', '<html><body><h1>One</h1><div><p>Hello <i>there</i>.</p></div></body></html>');

    final nodes = parseEpub(ZipEncoder().encode(zip));
    expect(nodes.length, 2);
    expect((nodes[0] as HeadingNode).text, 'One');
    expect((nodes[1] as ParagraphNode).text, 'Hello there.');
  });
}
