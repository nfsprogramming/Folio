import 'dart:convert';
import 'dart:io';

/// A marked passage, with an optional note.
class Highlight {
  /// The paragraph it is in, and the character range inside it.
  final String nodeId;
  final int start, end;
  final String text;
  final String note;

  /// Index into the highlight colours.
  final int color;

  const Highlight({
    required this.nodeId,
    required this.start,
    required this.end,
    required this.text,
    this.note = '',
    this.color = 0,
  });

  Highlight copyWith({String? note, int? color}) => Highlight(
      nodeId: nodeId, start: start, end: end, text: text, note: note ?? this.note, color: color ?? this.color);

  /// Where the passage is in [paragraph]. If the book was processed again and
  /// the offsets moved, the words themselves are looked for.
  ({int start, int end})? rangeIn(String paragraph) {
    if (start >= 0 && end <= paragraph.length && start < end && paragraph.substring(start, end) == text) {
      return (start: start, end: end);
    }
    final at = text.isEmpty ? -1 : paragraph.indexOf(text);
    return at < 0 ? null : (start: at, end: at + text.length);
  }

  Map<String, Object> toJson() =>
      {'node': nodeId, 'start': start, 'end': end, 'text': text, 'note': note, 'color': color};

  static Highlight fromJson(Map<String, dynamic> j) => Highlight(
        nodeId: j['node'] as String,
        start: j['start'] as int,
        end: j['end'] as int,
        text: j['text'] as String,
        note: j['note'] as String? ?? '',
        color: j['color'] as int? ?? 0,
      );
}

/// The sentence around [offset].
({int start, int end}) sentenceAt(String text, int offset) {
  if (text.isEmpty) return (start: 0, end: 0);
  final at = offset.clamp(0, text.length - 1);
  var start = 0;
  // A full stop after a short title such as "Mr." does not end a sentence.
  final ends = RegExp(r'''(?<!\b(?:Mr|Mrs|Ms|Dr|St|Rev))[.!?…]+["'”’)]*\s+''');
  for (final m in ends.allMatches(text)) {
    if (m.end > at) return (start: start, end: start + text.substring(start, m.end).trimRight().length);
    start = m.end;
  }
  return (start: start, end: start + text.substring(start).trimRight().length);
}

/// One file of highlights per book, inside the library folder so that backups
/// include it.
class HighlightStore {
  final File file;
  HighlightStore(Directory library, String bookId) : file = File('${library.path}/highlights/$bookId.json');

  Future<List<Highlight>> load() async {
    try {
      if (!await file.exists()) return [];
      final list = jsonDecode(await file.readAsString()) as List;
      return [for (final j in list) Highlight.fromJson(j as Map<String, dynamic>)];
    } catch (_) {
      return [];
    }
  }

  Future<void> save(List<Highlight> all) async {
    await file.parent.create(recursive: true);
    // Replaced in one step, so a crash cannot leave half a file.
    final next = File('${file.path}.new');
    await next.writeAsString(jsonEncode([for (final h in all) h.toJson()]), flush: true);
    await next.rename(file.path);
  }
}
