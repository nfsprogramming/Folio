import 'package:flutter_test/flutter_test.dart';
import 'package:folio/features/library/domain/document_node.dart';
import 'package:folio/features/library/domain/extraction/layout_analyzer.dart';
import 'package:folio/features/library/domain/extraction/pdf_extraction_adapter.dart';

PdfTextSpan s(String t, double x, double y, {double w = 300, double h = 10}) =>
    PdfTextSpan(text: t, left: x, top: y, right: x + w, bottom: y + h);

List<String> run(List<PdfTextSpan> spans) => analyzeLayout([
      PageText(const PdfPageInfo(pageNumber: 1, width: 400, height: 600), spans)
    ]).map((n) => n is HeadingNode ? '# ${n.text}' : (n as ParagraphNode).text).toList();

void main() {
  test('headings and indented paragraphs', () {
    expect(
      run([
        s('Chapter 1', 50, 80, w: 100, h: 18),
        s('The first paragraph starts here and', 62, 120, w: 288),
        s('ends on this line.', 50, 134, w: 100),
        s('The second one is indented.', 62, 148, w: 200),
      ]),
      ['# Chapter 1', 'The first paragraph starts here and ends on this line.', 'The second one is indented.'],
    );
  });

  test('two columns read left first', () {
    final text = run([
      for (var i = 0; i < 6; i++) ...[
        s('left$i', 20, 100 + i * 14, w: 160),
        s('right$i', 220, 100 + i * 14, w: 160),
      ]
    ]).join(' ');
    expect(text.indexOf('left5') < text.indexOf('right0'), isTrue);
  });

  test('table rows stay separate', () {
    expect(
      run([
        for (var i = 0; i < 2; i++)
          for (var c = 0; c < 3; c++) s('r$i$c', 50 + c * 100, 100 + i * 14, w: 30),
      ]),
      ['r00 | r01 | r02', 'r10 | r11 | r12'],
    );
  });

  test('hyphenation', () {
    expect(run([s('a well-known infor-', 50, 100), s('mation source, well-', 50, 114), s('known to all.', 50, 128)]),
        ['a well-known information source, well-known to all.']);
  });

  test('ligatures and PDFium hyphen marks are repaired', () {
    expect(run([s('The \uFB01rst o\uFB03ce infor\u0002', 50, 100), s('mation was \uFB02at.', 50, 114)]),
        ['The first office information was flat.']);
  });

  test('footnotes are kept, after the paragraph', () {
    final out = run([
      for (var i = 0; i < 6; i++) s('Body text of the page number$i which goes on', 50, 100 + i * 14),
      s('and stops here.', 50, 184, w: 100),
      s('1 A note that must not be lost.', 50, 520, w: 150, h: 7),
    ]);
    expect(out.last, '1 A note that must not be lost.');
  });

  test('a running chapter header is removed from a long book', () {
    final pages = [
      for (var p = 1; p <= 40; p++)
        PageText(PdfPageInfo(pageNumber: p, width: 400, height: 600), [
          s(p <= 4 ? 'The Moors' : 'Page title $p only', 150, 30, w: 100),
          s('Words on page $p that fill the line well', 50, 200),
          s('$p', 195, 570, w: 10),
        ])
    ];
    final text = analyzeLayout(pages).map((n) => (n as dynamic).text as String).join(' ');
    expect(text.contains('The Moors'), isFalse);
  });

  test('text drawn twice is read once', () {
    expect(run([s('Bold words', 50, 100), s('Bold words', 50, 100)]), ['Bold words']);
  });
}
