import 'dart:math';

import '../document_node.dart';
import 'tidy.dart';

/// One laid-out line: its height and the text offset just after it.
typedef LineBox = ({double height, int end});

/// A piece of one node on one page. [start] and [end] are text offsets.
class PageSlice {
  final int node, start, end;
  final double height;
  const PageSlice(this.node, this.start, this.end, this.height);
}

class ReflowPage {
  final List<PageSlice> slices;
  final String section;
  const ReflowPage(this.slices, this.section);
}

/// A place in the book that survives any change of font or screen size.
typedef ReadingPosition = ({int node, int offset});

String textOf(DocumentNode n) => switch (n) {
      ParagraphNode p => p.text,
      HeadingNode h => h.text,
      TableNode t => t.rawData,
      _ => '',
    };

String encodePosition(List<DocumentNode> nodes, ReadingPosition p) =>
    nodes.isEmpty ? '' : '${nodes[p.node.clamp(0, nodes.length - 1)].id}@${p.offset}';

ReadingPosition? decodePosition(List<DocumentNode> nodes, String? saved) {
  if (saved == null || saved.isEmpty) return null;
  final at = saved.lastIndexOf('@');
  final id = (at < 0 ? saved : saved.substring(0, at)).split('_part').first;
  final node = nodes.indexWhere((n) => n.id == id);
  if (node < 0) return null;
  return (node: node, offset: at < 0 ? 0 : int.tryParse(saved.substring(at + 1)) ?? 0);
}

/// The page that holds [p].
int pageOf(List<ReflowPage> pages, ReadingPosition p) {
  var found = 0;
  for (var i = 0; i < pages.length; i++) {
    if (pages[i].slices.isEmpty) continue;
    final first = pages[i].slices.first;
    if (first.node > p.node || (first.node == p.node && first.start > p.offset)) break;
    found = i;
  }
  return found;
}

/// Fills pages line by line. Nothing is lost, repeated or cut through a line.
/// Call [step] until it returns false; each call lays out one node, so the
/// caller can pause between calls and keep animations smooth.
class ReflowPaginator {
  final List<DocumentNode> nodes;
  final double pageHeight;

  /// All lines of a node. A picture is a single box.
  final List<LineBox> Function(DocumentNode node) measure;
  final double Function(DocumentNode node) spaceBefore;
  final double Function(DocumentNode node) spaceAfter;

  final List<ReflowPage> pages = [];
  var _slices = <PageSlice>[];
  var _used = 0.0;
  var _section = '';
  var _pageSection = '';
  var _next = 0;

  ReflowPaginator({
    required this.nodes,
    required this.pageHeight,
    required this.measure,
    required this.spaceBefore,
    required this.spaceAfter,
    String title = '',
  }) : _section = title, _pageSection = title;

  int get done => _next;

  List<ReflowPage> run() {
    while (step()) {}
    return pages;
  }

  void _flush() {
    if (_slices.isEmpty) return;
    pages.add(ReflowPage(_slices, _pageSection));
    _slices = [];
    _used = 0;
  }

  void _add(int node, int start, int end, double height) {
    if (_slices.isEmpty) _pageSection = _section;
    _slices.add(PageSlice(node, start, end, height));
    _used += height;
  }

  bool step() {
    if (_next >= nodes.length) {
      _flush();
      return false;
    }
    final i = _next++;
    final node = nodes[i];
    final lines = measure(node);
    if (lines.isEmpty) return true;
    final total = lines.fold(0.0, (h, l) => h + l.height);
    final before = _slices.isEmpty ? 0.0 : spaceBefore(node);
    final after = spaceAfter(node);

    if (node is HeadingNode) {
      // A chapter opens a new page, keeping any title already above it.
      if ((node.level <= 1 || isChapterTitle(node.text)) &&
          _slices.any((s) => nodes[s.node] is! HeadingNode)) {
        _flush();
      }
      // Keep a heading with at least two lines of what follows.
      if (_used + before + total + after + _bodyLines(2) > pageHeight) _flush();
      if (node.level <= 2) _section = node.text;
    }

    if (node is! ParagraphNode) {
      var gap = _slices.isEmpty ? 0.0 : spaceBefore(node);
      if (_used + gap + total > pageHeight) {
        _flush();
        gap = 0;
      }
      _add(i, 0, textOf(node).length, min(total + gap + after, pageHeight - _used));
      return true;
    }

    var from = 0, start = 0;
    while (from < lines.length) {
      final room = pageHeight - _used;
      var count = 0;
      var height = 0.0;
      while (from + count < lines.length && height + lines[from + count].height <= room) {
        height += lines[from + count].height;
        count++;
      }
      final left = lines.length - from;
      if (count < left) {
        // No lone first line at the foot of a page, no lone last line on the next.
        if (count < 2 && _slices.isNotEmpty) {
          _flush();
          continue;
        }
        if (left - count == 1 && count > 2) {
          count--;
          height -= lines[from + count].height;
        }
        if (count == 0) {
          count = 1;
          height = lines[from].height;
        }
      }
      final end = lines[from + count - 1].end;
      final last = from + count == lines.length;
      _add(i, start, end, last ? min(height + after, pageHeight - _used) : height);
      from += count;
      start = end;
      if (!last) _flush();
    }
    return true;
  }

  double _bodyLines(int n) {
    for (var j = _next; j < nodes.length; j++) {
      if (nodes[j] is ParagraphNode) {
        final l = measure(nodes[j]);
        return l.take(n).fold(0.0, (h, e) => h + e.height);
      }
    }
    return 0;
  }
}
