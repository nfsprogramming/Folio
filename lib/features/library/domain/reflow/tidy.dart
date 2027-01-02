import '../document_node.dart';

/// Cleans up what book files get wrong. Applied when a book is opened, so
/// books imported earlier benefit too.

final _chapterMark = RegExp(r'\b(?:CHAPTER|Chapter)\s+(?:[IVXLCDM]+|\d+)\b');
final _chapterTitle = RegExp(
    r'^(?:(?:chapter|part|book|volume|letter)\s+(?:[ivxlcdm]+|\d+|one|two|three|four|five|six|seven|eight|nine|ten)\b|(?:prologue|epilogue|introduction|preface)\b)',
    caseSensitive: false);

/// Whether a heading opens a new chapter, which belongs on a new page.
bool isChapterTitle(String text) => _chapterTitle.hasMatch(text.trim());

List<DocumentNode> tidyNodes(List<DocumentNode> nodes) {
  // Project Gutenberg wraps the book in its own notices.
  var from = nodes.indexWhere((n) => n is! ImageNode && _textOf(n).startsWith('*** START OF'));
  from = from < 0 ? 0 : from + 1;
  var to = nodes.indexWhere((n) => n is! ImageNode && _textOf(n).startsWith('*** END OF'), from);
  if (to < 0) to = nodes.length;

  final out = <DocumentNode>[];
  for (final node in nodes.sublist(from, to)) {
    if (node is HeadingNode) {
      final text = node.text.trim();
      if (text.toLowerCase().contains('project gutenberg')) continue;
      // "by Emily Brontë" is a byline, not a chapter.
      if (RegExp(r'^by\s', caseSensitive: false).hasMatch(text)) {
        out.add(ParagraphNode(id: node.id, sourcePageNumber: node.sourcePageNumber, text: text));
        continue;
      }
      // A picture's caption can be glued in front of the chapter number.
      final mark = _chapterMark.firstMatch(text);
      if (mark != null && mark.start > 0 && !isChapterTitle(text)) {
        out.add(ParagraphNode(
            id: '${node.id}c', sourcePageNumber: node.sourcePageNumber, text: text.substring(0, mark.start).trim()));
        out.add(HeadingNode(
            id: node.id, sourcePageNumber: node.sourcePageNumber, text: text.substring(mark.start), level: 2));
        continue;
      }
    } else if (node is ParagraphNode && node.text.length < 24 && isChapterTitle(node.text)) {
      out.add(HeadingNode(id: node.id, sourcePageNumber: node.sourcePageNumber, text: node.text.trim(), level: 2));
      continue;
    }
    out.add(node);
  }
  return out;
}

String _textOf(DocumentNode n) => switch (n) {
      ParagraphNode p => p.text,
      HeadingNode h => h.text,
      _ => '',
    };

/// Whether a heading is worth listing in the table of contents.
bool inContents(String heading, String bookTitle) {
  final text = heading.trim().toLowerCase();
  return text != bookTitle.trim().toLowerCase() &&
      text != 'contents' &&
      text != 'list of illustrations' &&
      !text.startsWith('by ');
}
