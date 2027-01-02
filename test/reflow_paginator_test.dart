import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:folio/features/library/domain/document_node.dart';
import 'package:folio/features/library/domain/reflow/reflow_paginator.dart';

/// Every line holds [width] characters and is 10 high.
List<LineBox> fixed(DocumentNode n, [int width = 20]) {
  final text = textOf(n);
  if (n is ImageNode) return [(height: 60, end: 0)];
  return [for (var i = 0; i < text.length; i += width) (height: 10.0, end: min(i + width, text.length))];
}

ReflowPaginator paginator(List<DocumentNode> nodes, [double height = 100, int width = 20]) => ReflowPaginator(
    nodes: nodes,
    pageHeight: height,
    measure: (n) => fixed(n, width),
    spaceBefore: (n) => n is HeadingNode ? 10 : 0,
    spaceAfter: (_) => 5);

ParagraphNode para(String id, int length) =>
    ParagraphNode(id: id, text: List.generate(length, (i) => '${i % 10}').join());

void main() {
  test('no text is lost or repeated, no page overflows', () {
    final random = Random(1);
    for (var round = 0; round < 200; round++) {
      final nodes = <DocumentNode>[
        for (var i = 0; i < 30; i++)
          switch (random.nextInt(8)) {
            0 => HeadingNode(id: 'h$i', text: 'Chapter $i', level: 1 + random.nextInt(3)),
            1 => ImageNode(id: 'i$i', assetPath: 'x'),
            _ => para('p$i', 1 + random.nextInt(600)),
          }
      ];
      final height = 70.0 + random.nextInt(300);
      final pages = paginator(nodes, height).run();
      final seen = <int, int>{};
      for (final page in pages) {
        expect(page.slices, isNotEmpty);
        expect(page.slices.fold(0.0, (h, s) => h + s.height) <= height + 0.001, isTrue);
        for (final s in page.slices) {
          expect(s.start, seen[s.node] ?? 0);
          seen[s.node] = s.end;
        }
      }
      for (var i = 0; i < nodes.length; i++) {
        expect(seen[i], textOf(nodes[i]).length);
      }
    }
  });

  test('a long paragraph keeps the reading place after the size changes', () {
    final nodes = [para('long', 2000)];
    final small = paginator(nodes, 100, 20).run();
    final position = (node: 0, offset: small[6].slices.first.start);
    final big = paginator(nodes, 100, 12).run();
    final slice = big[pageOf(big, position)].slices.first;
    expect(slice.start <= position.offset && position.offset < slice.end, isTrue);
  });

  test('a heading is not left alone at the foot of a page', () {
    final pages = paginator([para('a', 140), const HeadingNode(id: 'h', text: 'Next', level: 2), para('b', 200)]).run();
    expect(pages.first.slices.map((s) => s.node), [0]);
  });

  test('a chapter starts on a new page', () {
    final pages = paginator([para('a', 20), const HeadingNode(id: 'h', text: 'Chapter 2', level: 1), para('b', 20)]).run();
    expect(pages.length, 2);
    expect(pages[1].section, 'Chapter 2');
  });

  test('saved places round trip, including the old format', () {
    final nodes = [para('n_1_0', 50), para('n_1_1', 50)];
    expect(decodePosition(nodes, encodePosition(nodes, (node: 1, offset: 20))), (node: 1, offset: 20));
    expect(decodePosition(nodes, 'n_1_1_part2'), (node: 1, offset: 0));
    expect(decodePosition(nodes, 'gone'), null);
  });
}
