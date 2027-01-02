import 'package:flutter/material.dart';

import '../../../core/dictionary/dictionary.dart';
import '../../../core/platform/folio_native.dart';
import '../../../core/theme/folio_theme.dart';
import '../../../core/theme/folio_ui.dart';
import '../domain/highlights.dart';

/// Translucent, so they read on light and dark pages alike.
const highlightColors = [Color(0x66F2C037), Color(0x665BC27A), Color(0x664FA3E0), Color(0x66E57FA8)];

/// What can be done with a held sentence. [onChange] gets the highlight to
/// keep, or null to remove it.
Future<void> showPassageSheet(
  BuildContext context, {
  required Highlight passage,
  required bool saved,
  required ValueChanged<Highlight?> onChange,
  required VoidCallback onReadAloud,
}) =>
    showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      backgroundColor: FolioUi.panel(context),
      builder: (_) => _PassageSheet(passage, saved, onChange, onReadAloud),
    );

class _PassageSheet extends StatefulWidget {
  final Highlight passage;
  final bool saved;
  final ValueChanged<Highlight?> onChange;
  final VoidCallback onReadAloud;
  const _PassageSheet(this.passage, this.saved, this.onChange, this.onReadAloud);

  @override
  State<_PassageSheet> createState() => _PassageSheetState();
}

class _PassageSheetState extends State<_PassageSheet> {
  late var _passage = widget.passage;
  late var _saved = widget.saved;
  late final _note = TextEditingController(text: widget.passage.note);

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  void _mark(Highlight h) {
    setState(() {
      _passage = h;
      _saved = true;
    });
    widget.onChange(h);
  }

  @override
  Widget build(BuildContext context) {
    final words = RegExp(r"[A-Za-zÀ-ÿ]+(?:['’][A-Za-z]+)?").allMatches(_passage.text).map((m) => m[0]!);
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SafeArea(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.75),
          child: ListView(
            shrinkWrap: true,
            padding: const EdgeInsets.all(FolioUi.margin),
            children: [
              Text('Tap a word for its meaning', style: FolioUi.small(context)),
              const SizedBox(height: 8),
              Wrap(spacing: 2, runSpacing: 2, children: [
                for (final w in words)
                  InkWell(
                    borderRadius: BorderRadius.circular(6),
                    onTap: () => showMeaning(context, w),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
                      child: Text(w, style: FolioUi.body(context).copyWith(fontSize: 16)),
                    ),
                  ),
              ]),
              const SizedBox(height: 16),
              Row(children: [
                Text('Highlight', style: FolioUi.bookTitle(context)),
                const Spacer(),
                for (var i = 0; i < highlightColors.length; i++)
                  Semantics(
                    button: true,
                    label: 'Highlight colour ${i + 1}',
                    child: GestureDetector(
                      onTap: () => _mark(_passage.copyWith(color: i, note: _note.text.trim())),
                      child: Container(
                        width: 36,
                        height: 36,
                        margin: const EdgeInsets.only(left: 8),
                        decoration: BoxDecoration(
                          color: highlightColors[i].withValues(alpha: 1),
                          shape: BoxShape.circle,
                          border: Border.all(
                              width: 3,
                              color: _saved && _passage.color == i ? FolioUi.ink(context) : Colors.transparent),
                        ),
                      ),
                    ),
                  ),
              ]),
              const SizedBox(height: 14),
              TextField(
                controller: _note,
                minLines: 1,
                maxLines: 4,
                decoration: const InputDecoration(labelText: 'Note', border: OutlineInputBorder()),
              ),
              const SizedBox(height: 10),
              Wrap(alignment: WrapAlignment.end, spacing: 4, children: [
                TextButton.icon(
                  onPressed: () {
                    Navigator.pop(context);
                    widget.onReadAloud();
                  },
                  icon: const Icon(Icons.volume_up_rounded),
                  label: const Text('Read from here'),
                ),
                if (_saved)
                  TextButton(
                    onPressed: () {
                      widget.onChange(null);
                      Navigator.pop(context);
                    },
                    child: const Text('Remove'),
                  ),
                TextButton(
                  style: TextButton.styleFrom(foregroundColor: FolioTheme.coral),
                  onPressed: () {
                    final note = _note.text.trim();
                    if (_saved || note.isNotEmpty) widget.onChange(_passage.copyWith(note: note));
                    Navigator.pop(context);
                  },
                  child: const Text('Done'),
                ),
              ]),
            ],
          ),
        ),
      ),
    );
  }
}

/// Every highlight and note in the book. Tapping one goes to it.
Future<void> showNotesList(
  BuildContext context, {
  required List<Highlight> all,
  required String bookTitle,
  required ValueChanged<Highlight> onOpen,
  required ValueChanged<Highlight> onDelete,
}) {
  final shown = List.of(all);
  return showModalBottomSheet<void>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    backgroundColor: FolioUi.panel(context),
    builder: (_) => StatefulBuilder(
      builder: (context, update) => SafeArea(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.75),
          child: ListView(
            shrinkWrap: true,
            padding: const EdgeInsets.all(FolioUi.margin),
            children: [
              Row(children: [
                Expanded(child: Text('Highlights and notes', style: FolioUi.heading(context))),
                if (shown.isNotEmpty)
                  IconButton(
                    tooltip: 'Share',
                    icon: const Icon(Icons.share_rounded),
                    onPressed: () => FolioNative.shareText([
                      'My highlights from $bookTitle',
                      for (final h in shown) '“${h.text}”${h.note.isEmpty ? '' : '\nNote: ${h.note}'}',
                    ].join('\n\n')),
                  ),
              ]),
              if (shown.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 24),
                  child: Text('Press and hold a sentence in the book to highlight it.',
                      style: FolioUi.body(context)),
                ),
              for (final h in shown)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Container(
                      width: 6, height: 40, color: highlightColors[h.color % highlightColors.length].withValues(alpha: 1)),
                  title: Text(h.text, maxLines: 3, overflow: TextOverflow.ellipsis, style: FolioUi.body(context)),
                  subtitle: h.note.isEmpty ? null : Text(h.note, style: FolioUi.small(context)),
                  trailing: IconButton(
                    tooltip: 'Delete',
                    icon: const Icon(Icons.delete_outline_rounded),
                    onPressed: () {
                      onDelete(h);
                      update(() => shown.remove(h));
                    },
                  ),
                  onTap: () {
                    Navigator.pop(context);
                    onOpen(h);
                  },
                ),
            ],
          ),
        ),
      ),
    ),
  );
}
