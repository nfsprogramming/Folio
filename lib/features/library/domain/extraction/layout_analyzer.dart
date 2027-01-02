import 'dart:math';

import '../document_node.dart';
import 'pdf_extraction_adapter.dart';

class PageText {
  final PdfPageInfo info;
  final List<PdfTextSpan> spans;
  const PageText(this.info, this.spans);
}

class _Line {
  final String text;
  final double left, right, top, bottom;
  final int page;
  int column = 0;
  bool table = false;
  double margin = 0, edge = 0;
  _Line(this.text, this.left, this.right, this.top, this.bottom, this.page);
  double get h => bottom - top;
}

final _space = RegExp(r'\s+');
const _ligatures = {
  '\uFB00': 'ff', '\uFB01': 'fi', '\uFB02': 'fl', '\uFB03': 'ffi', '\uFB04': 'ffl', '\uFB05': 'st', '\uFB06': 'st',
};
final _ligature = RegExp('[\uFB00-\uFB06]');
// PDFium marks a line-break hyphen as U+0002 or U+FFFE.
final _softHyphen = RegExp('[\u00AD\u0002\uFFFE]');
final _junk = RegExp('[\u0000-\u0001\u0003-\u0008\u000B\u000C\u000E-\u001F\u200B\uFEFF\uFFFF]');

/// Repairs text as PDFs store it, so it wraps, reads and searches correctly.
String cleanPdfText(String s) => s
    .replaceAll(_softHyphen, '-')
    .replaceAll(_junk, '')
    .replaceAllMapped(_ligature, (m) => _ligatures[m[0]]!)
    .replaceAll(_space, ' ')
    .trim();

final _section = RegExp(r'^(prologue|epilogue|introduction|preface|foreword|afterword|contents|acknowledgements?|appendix(\s+[a-z0-9]+)?)$', caseSensitive: false);
final _roman = RegExp(r'^(?=[IVXL])X{0,3}(IX|IV|V?I{0,3})\.?$');
final _pageNo = RegExp(r'^[-–—\s]*(page\s*)?(\d{1,4}|[ivxlc]{1,7})(\s*(of|/)\s*\d+)?[-–—\s]*$', caseSensitive: false);
final _chapter = RegExp(r'^(chapter|part|book)\s+(\d+|[ivxlc]+|one|two|three|four|five|six|seven|eight|nine|ten)\b', caseSensitive: false);
final _bullet = RegExp(r'^([•▪‣*]|\d{1,3}[.)])\s');
final _sentenceEnd = RegExp('[.!?…:—]["”’\')\\]]*\$');
final _compound = RegExp(r'\p{L}+-\p{L}+', unicode: true);
final _wordEnd = RegExp(r'\p{L}+-$', unicode: true);
final _wordStart = RegExp(r'^\p{Ll}+', unicode: true);

double _median(List<double> v) {
  if (v.isEmpty) return 0;
  v.sort();
  return v[v.length ~/ 2];
}

/// Groups fragments into visual lines, splitting at wide gaps (column gutters).
List<_Line> _lines(PageText p) {
  final spans = p.spans.where((s) => s.text.trim().isNotEmpty).toList();
  final drawn = <String>{};
  spans.removeWhere((s) => !drawn.add('${s.left.round()}:${s.top.round()}:${s.text}'));
  final usual = _median([for (final s in spans) s.bottom - s.top]);
  final caps = spans.where((s) => s.bottom - s.top > usual * 1.8 &&
      RegExp(r'^\p{Lu}$', unicode: true).hasMatch(s.text.trim())).toList();
  spans.removeWhere(caps.contains);
  spans.sort((a, b) => (a.top + a.bottom).compareTo(b.top + b.bottom));
  final rows = <List<PdfTextSpan>>[];
  var mid = 0.0;
  for (final s in spans) {
    final c = (s.top + s.bottom) / 2;
    if (rows.isNotEmpty && (c - mid).abs() < (s.bottom - s.top) * 0.5) {
      rows.last.add(s);
    } else {
      rows.add([s]);
      mid = c;
    }
  }
  final out = <_Line>[];
  for (final row in rows) {
    row.sort((a, b) => a.left.compareTo(b.left));
    final start = out.length;
    final buf = StringBuffer();
    var first = row.first;
    var right = first.left, top = first.top, bottom = first.bottom;
    void emit() {
      final t = cleanPdfText(buf.toString());
      if (t.isNotEmpty) out.add(_Line(t, first.left, right, top, bottom, p.info.pageNumber));
      buf.clear();
    }
    for (final s in row) {
      final gap = s.left - right;
      final h = s.bottom - s.top;
      final middle = right < p.info.width * 0.6 && s.left > p.info.width * 0.4;
      if (buf.isNotEmpty && (gap > h * 1.8 || (middle && gap > h * 0.8))) {
        emit();
        first = s;
        top = s.top;
        bottom = s.bottom;
      } else if (buf.isNotEmpty && gap > h * 0.15) {
        buf.write(' ');
      }
      buf.write(s.text.replaceAll('\n', ' '));
      right = s.right;
      top = min(top, s.top);
      bottom = max(bottom, s.bottom);
    }
    emit();
    // Three or more short cells on one row: keep them together as a table row.
    final cells = out.sublist(start);
    if (cells.length >= 3 && cells.every((c) => c.right - c.left < p.info.width * 0.25)) {
      out.removeRange(start, out.length);
      out.add(_Line(cells.map((c) => c.text).join(' | '), cells.first.left, cells.last.right,
          cells.first.top, cells.first.bottom, p.info.pageNumber)..table = true);
    }
  }
  for (final c in caps) {
    final i = out.indexWhere((l) => l.left >= c.right - 2 && l.top < c.bottom && l.bottom > c.top);
    if (i < 0) {
      out.add(_Line(c.text.trim(), c.left, c.right, c.top, c.bottom, p.info.pageNumber));
    } else {
      final l = out[i];
      out[i] = _Line('${c.text.trim()}${l.text}', c.left, l.right, l.top, l.bottom, l.page);
    }
  }
  return out;
}

void _setMargins(List<_Line> lines) {
  if (lines.isEmpty) return;
  final lefts = lines.map((l) => l.left).toList()..sort();
  final rights = lines.map((l) => l.right).toList()..sort();
  for (final l in lines) {
    l.margin = lefts[(lefts.length * 0.2).floor()];
    l.edge = rights[(rights.length * 0.85).floor()];
  }
}

/// Reading order for one page: columns left to right, split recursively so
/// three or more work. Full-width lines act as separators.
List<_Line> _order(List<_Line> lines, double lo, double hi, double page, [int depth = 0]) {
  lines.sort((a, b) => a.top.compareTo(b.top));
  double? gutter;
  var best = lines.length;
  for (var f = 0.3; depth < 2 && f <= 0.7; f += 0.02) {
    final x = lo + (hi - lo) * f;
    final l = lines.where((e) => e.right <= x).toList();
    final r = lines.where((e) => e.left >= x).toList();
    final cross = lines.length - l.length - r.length;
    if (l.length < 5 || r.length < 5 || cross > lines.length * 0.2 || cross >= best) continue;
    if (_median([for (final e in l) e.right - e.left]) > page * 0.2 &&
        _median([for (final e in r) e.right - e.left]) > page * 0.2) {
      best = cross;
      gutter = x;
    }
  }
  if (gutter == null) {
    _setMargins(lines);
    return lines;
  }
  final out = <_Line>[], left = <_Line>[], right = <_Line>[];
  void flush() {
    if (left.isNotEmpty) out.addAll(_order([...left], lo, gutter!, page, depth + 1));
    if (right.isNotEmpty) out.addAll(_order([...right], gutter!, hi, page, depth + 1));
    left.clear();
    right.clear();
  }

  for (final l in lines) {
    if (l.right <= gutter) {
      l.column = l.column * 3 + 1;
      left.add(l);
    } else if (l.left >= gutter) {
      l.column = l.column * 3 + 2;
      right.add(l);
    } else {
      flush();
      l.margin = l.left;
      l.edge = l.right;
      out.add(l);
    }
  }
  flush();
  return out;
}

/// Rebuilds headings and paragraphs from the positioned text of a whole book.
List<DocumentNode> analyzeLayout(List<PageText> pages) {
  final raw = [for (final p in pages) _lines(p)];

  // Body text height: the height that carries the most characters.
  final weight = <int, int>{};
  for (final l in raw.expand((r) => r)) {
    weight.update((l.h * 2).round(), (v) => v + l.text.length, ifAbsent: () => l.text.length);
  }
  if (weight.isEmpty) return [];
  final body = weight.entries.reduce((a, b) => a.value >= b.value ? a : b).key / 2;

  // Running headers, footers and page numbers. Chapter titles often run as
  // headers for only a few pages, so three repeats are enough.
  String key(_Line l) => _chapter.hasMatch(l.text) && l.h > body * 1.2
      ? l.text.toLowerCase()
      : l.text.toLowerCase().replaceAll(RegExp(r'\d+'), '#');
  bool inMargin(_Line l, double ph) => l.bottom < ph * 0.11 || l.top > ph * 0.9;
  final seen = <String, int>{};
  for (var i = 0; i < pages.length; i++) {
    for (final k in {for (final l in raw[i]) if (inMargin(l, pages[i].info.height)) key(l)}) {
      seen.update(k, (v) => v + 1, ifAbsent: () => 1);
    }
  }
  final repeated = pages.length < 8 ? 2 : 3;

  final noteStart = RegExp(r'^(\d{1,3}|[*†‡])[.)]?\s*\S');
  final lines = <_Line>[];
  final notesByPage = <int, List<_Line>>{};
  for (var i = 0; i < pages.length; i++) {
    final height = pages[i].info.height;
    final kept = raw[i]
        .where((l) => !inMargin(l, height) || (!_pageNo.hasMatch(l.text) && (seen[key(l)] ?? 0) < repeated))
        .toList();
    // Footnotes: small marked text at the foot of the page, plus its wrapped lines.
    kept.sort((a, b) => a.top.compareTo(b.top));
    var inNote = false;
    final flow = <_Line>[];
    for (final l in kept) {
      final small = l.top > height * 0.65 && l.h < body * 0.85;
      if (small && (inNote || noteStart.hasMatch(l.text))) {
        inNote = true;
        (notesByPage[l.page] ??= []).add(l);
      } else {
        flow.add(l);
      }
    }
    lines.addAll(_order(flow, 0, pages[i].info.width, pages[i].info.width));
  }
  if (lines.isEmpty && notesByPage.isEmpty) return [];

  bool sameFlow(_Line a, _Line b) => a.page == b.page && a.column == b.column && b.top > a.top;
  final steps = <double>[
    for (var i = 1; i < lines.length; i++)
      if (sameFlow(lines[i - 1], lines[i]) && lines[i].top - lines[i - 1].top < body * 3)
        lines[i].top - lines[i - 1].top
  ];
  final pitch = steps.isEmpty ? body * 1.4 : _median(steps);

  // Words the book itself writes with a hyphen keep it when wrapped.
  final compounds = <String>{
    for (final l in lines)
      for (final m in _compound.allMatches(l.text)) m[0]!.toLowerCase()
  };

  String join(String a, String b) {
    if (a.endsWith('—')) return '$a$b';
    final end = _wordEnd.firstMatch(a)?[0];
    final start = _wordStart.firstMatch(b)?[0];
    if (end == null || start == null) return a.endsWith('-') ? '$a$b' : '$a $b';
    if (compounds.contains('$end$start'.toLowerCase()) ||
        const {'well-', 'self-', 'non-', 'ex-', 'half-', 'long-', 'short-', 'high-', 'low-'}
            .contains(end.toLowerCase())) {
      return '$a$b';
    }
    return '${a.substring(0, a.length - 1)}$b';
  }

  final out = <DocumentNode>[];
  var text = '';
  var level = 0; // 0 = paragraph
  var startPage = 1;
  var count = 0;
  _Line? prev;

  void emitNotes(int upTo) {
    for (final page in notesByPage.keys.where((p) => p <= upTo).toList()..sort()) {
      final notes = <String>[];
      for (final l in notesByPage.remove(page)!) {
        if (notes.isEmpty || noteStart.hasMatch(l.text)) {
          notes.add(l.text);
        } else {
          notes.last = join(notes.last, l.text);
        }
      }
      for (final note in notes) {
        out.add(ParagraphNode(id: 'f_${page}_${count++}', sourcePageNumber: page, text: note));
      }
    }
  }

  void flush() {
    if (text.isEmpty) return;
    final id = 'n_${startPage}_${count++}';
    out.add(level == 0
        ? ParagraphNode(id: id, sourcePageNumber: startPage, text: text)
        : HeadingNode(id: id, sourcePageNumber: startPage, text: text, level: level));
    text = '';
  }

  for (final l in lines) {
    final chapter = l.text.length < 60 && _chapter.hasMatch(l.text) && !_sentenceEnd.hasMatch(l.text);
    final allCaps = l.text.length < 50 && l.text == l.text.toUpperCase() &&
        RegExp(r'\p{Lu}{3}', unicode: true).hasMatch(l.text) &&
        (prev == null || !sameFlow(prev, l) || l.top - prev.top > pitch * 1.3);
    final alone = prev == null || prev.page != l.page || l.top - prev.top > pitch * 1.6;
    final centred = (l.left - l.margin) > body * 2 && (l.edge - l.right) > body * 2;
    final named = alone && (_section.hasMatch(l.text) || (centred && _roman.hasMatch(l.text)));
    final big = (l.h > body * 1.3 && l.text.length < 120 && !_sentenceEnd.hasMatch(l.text)) || allCaps;
    final lv = chapter || named || (big && l.h > body * 1.6) ? 1 : (big ? 2 : 0);

    var starts = text.isEmpty || lv != level || l.table || (prev?.table ?? false);
    final p = prev;
    if (!starts && p != null) {
      final indented = l.left - l.margin > body * 0.8;
      final gap = sameFlow(p, l) && l.top - p.top > pitch * 1.45;
      if (lv > 0) {
        starts = gap || p.page != l.page;
      } else {
        final ended = _sentenceEnd.hasMatch(p.text);
        final short = p.edge - p.right > body * 3;
        final verse = p.edge - p.right > (p.edge - p.margin) * 0.4 &&
            RegExp(r'^\p{Lu}', unicode: true).hasMatch(l.text);
        starts = gap || verse || _bullet.hasMatch(l.text) || (ended && (indented || short));
      }
    }
    if (starts) {
      flush();
      // Notes of finished pages go between paragraphs, never inside one.
      emitNotes(l.page - 1);
      text = l.text;
      level = lv;
      startPage = l.page;
    } else {
      text = join(text, l.text);
    }
    prev = l;
  }
  flush();
  emitNotes(pages.isEmpty ? 0 : pages.last.info.pageNumber);
  return out;
}
