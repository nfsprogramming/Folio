import 'package:flutter_test/flutter_test.dart';
import 'package:folio/features/library/domain/document_node.dart';
import 'package:folio/features/library/domain/reflow/tidy.dart';

HeadingNode h(String id, String text) => HeadingNode(id: id, text: text, level: 2);

void main() {
  test('a byline is not a chapter and notices are dropped', () {
    final out = tidyNodes([
      h('a', 'The Project Gutenberg eBook of Wuthering Heights'),
      h('b', 'by Emily Brontë'),
      h('c', 'CHAPTER I'),
    ]);
    expect(out.map((n) => n.id).toList(), ['b', 'c']);
    expect(out.first is ParagraphNode, true);
  });

  test('a caption is split from the chapter heading', () {
    final out = tidyNodes([h('a', 'He rode a black horse. CHAPTER III.')]);
    expect(out.length, 2);
    expect((out[1] as HeadingNode).text, 'CHAPTER III.');
  });

  test('chapter titles are recognised', () {
    expect(isChapterTitle('CHAPTER IV'), true);
    expect(isChapterTitle('Part two'), true);
    expect(isChapterTitle('The moors'), false);
    expect(inContents('Wuthering Heights', 'Wuthering Heights'), false);
  });
}
