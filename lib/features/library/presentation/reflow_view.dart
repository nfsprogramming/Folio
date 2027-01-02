import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:page_flip_view/page_flip_view.dart';

import '../../../core/theme/folio_theme.dart';
import '../../../core/theme/folio_ui.dart';
import '../domain/book_repository.dart';
import '../domain/document_model.dart';
import '../domain/document_node.dart';
import '../domain/highlights.dart';
import '../domain/time_left.dart';
import '../domain/reflow/tidy.dart';
import 'notes_sheets.dart';
import '../domain/reflow/reflow_paginator.dart';
import 'reading_style.dart';

/// The reader's handle on the laid-out book.
class ReflowController extends ChangeNotifier {
  List<DocumentNode> nodes = const [];
  List<ReflowPage> pages = const [];
  int page = 0;

  /// The exact place being read. It only moves when the reader moves, so
  /// changing the text size back and forth never drifts.
  ReadingPosition? anchor;
  PageFlipController? _flip;

  String get savedPlace => anchor == null ? '' : encodePosition(nodes, anchor!);

  /// Drops the place, so that it is read afresh from what is saved.
  void forget() => anchor = null;

  void jumpToPage(int index) {
    if (pages.isEmpty) return;
    page = index.clamp(0, pages.length - 1);
    final first = pages[page].slices.first;
    anchor = (node: first.node, offset: first.start);
    if (_flip?.isAttached ?? false) _flip!.jumpTo(page);
    notifyListeners();
  }

  /// Turns one page with the curl, as a swipe would.
  void turn({required bool forward}) {
    final flip = _flip;
    if (flip == null || !flip.isAttached) return;
    forward ? flip.next() : flip.previous();
  }

  void jumpTo(ReadingPosition position) {
    anchor = position;
    if (pages.isEmpty) return;
    page = pageOf(pages, position);
    if (_flip?.isAttached ?? false) _flip!.jumpTo(page);
    notifyListeners();
  }

  void _turned(int index) {
    if (index < 0 || index >= pages.length) return;
    page = index;
    final first = pages[index].slices.first;
    anchor = (node: first.node, offset: first.start);
    notifyListeners();
  }

  /// Whether [saved] (a stored place) is on the page being shown.
  bool shows(String saved) {
    final p = decodePosition(nodes, saved);
    return p != null && pages.isNotEmpty && pageOf(pages, p) == page;
  }

  String get excerpt {
    if (pages.isEmpty) return '';
    for (final s in pages[page].slices) {
      final text = textOf(nodes[s.node]);
      if (text.isNotEmpty) return text.substring(s.start, s.end).trim();
    }
    return '';
  }
}

class ReflowView extends ConsumerStatefulWidget {
  final String bookId;
  final DocumentModel doc;
  final ReaderSettings settings;
  final ReflowController controller;
  final String? savedPlace;

  /// PDF page last seen in the original view.
  final int originalPage;
  final String query;
  final ReadingPosition? match;
  final VoidCallback onCenterTap;
  final VoidCallback onPlaceChanged;
  final List<Highlight> highlights;

  /// Text was pressed and held at this place.
  final void Function(ReadingPosition place) onHold;

  const ReflowView({
    super.key,
    required this.bookId,
    required this.doc,
    required this.settings,
    required this.controller,
    required this.savedPlace,
    required this.originalPage,
    required this.onCenterTap,
    required this.onPlaceChanged,
    required this.onHold,
    this.highlights = const [],
    this.query = '',
    this.match,
  });

  @override
  ConsumerState<ReflowView> createState() => _ReflowViewState();
}

class _ReflowViewState extends ConsumerState<ReflowView> {
  static const _header = 40.0, _footer = 32.0, _side = 24.0;

  String? _wanted, _ready;
  String _folder = '';
  int _generation = 0;

  List<DocumentNode> get _nodes => [for (final c in widget.doc.chapters) ...c.nodes];

  TextStyle _style(DocumentNode node, Color color) {
    final s = widget.settings;
    final heading = node is HeadingNode;
    final bold = MediaQuery.boldTextOf(context);
    final base = readerFont(s.fontFamily, weight: heading || bold ? FontWeight.w700 : FontWeight.w400);
    return base.copyWith(
      inherit: false,
      textBaseline: TextBaseline.alphabetic,
      color: color,
      fontSize: switch (node) {
        HeadingNode h => s.fontSize + (6 - h.level.clamp(1, 5)) * 2.0,
        TableNode _ => s.fontSize * 0.85,
        _ => s.fontSize,
      },
      fontWeight: heading || bold ? FontWeight.w700 : FontWeight.w400,
      letterSpacing: 0,
      wordSpacing: 0,
      height: heading ? 1.25 : s.lineHeight.clamp(1.2, 2.2),
    );
  }

  double _before(DocumentNode n) => n is HeadingNode ? widget.settings.fontSize : 0;
  double _after(DocumentNode n) => n is HeadingNode ? widget.settings.fontSize * 0.6 : widget.settings.fontSize * 0.75;

  double _pictureHeight(Size body) => math.min(body.height * 0.6, 360);

  List<LineBox> _measure(DocumentNode node, Size body, TextScaler scaler) {
    if (node is ImageNode) return [(height: _pictureHeight(body), end: 0)];
    final text = textOf(node);
    if (text.isEmpty) return const [];
    final painter = TextPainter(
      text: TextSpan(text: text, style: _style(node, Colors.black)),
      textDirection: TextDirection.ltr,
      textScaler: scaler,
    )..layout(maxWidth: body.width);
    final metrics = painter.computeLineMetrics();
    final lines = <LineBox>[];
    var start = 0;
    for (var i = 0; i < metrics.length && start < text.length; i++) {
      var end = painter.getLineBoundary(TextPosition(offset: start)).end;
      if (end <= start) end = start + 1;
      while (end < text.length && (text[end] == ' ' || text[end] == '\n')) {
        end++;
      }
      if (i == metrics.length - 1) end = text.length;
      lines.add((height: metrics[i].height, end: end));
      start = end;
    }
    painter.dispose();
    return lines;
  }

  /// Lays the book out in small slices of time so animations keep running.
  Future<void> _paginate(String key, Size body, TextScaler scaler) async {
    final generation = ++_generation;
    final nodes = _nodes;
    // Measuring before the font has loaded would give wrong line breaks.
    for (final n in const [ParagraphNode(id: '', text: ''), HeadingNode(id: '', text: '', level: 1)]) {
      _style(n, Colors.black);
    }
    try {
      await GoogleFonts.pendingFonts();
    } catch (_) {
      // Offline: the fallback font is used for both measuring and drawing.
    }
    if (!mounted || generation != _generation) return;
    final file = await ref.read(fileStorageServiceProvider).getFileFromRelativePath('x');
    if (!mounted || generation != _generation) return;
    _folder = file.parent.path;

    final cache = <DocumentNode, List<LineBox>>{};
    final paginator = ReflowPaginator(
      nodes: nodes,
      pageHeight: body.height - 2,
      measure: (n) => cache.putIfAbsent(n, () => _measure(n, body, scaler)),
      spaceBefore: _before,
      spaceAfter: _after,
      title: widget.doc.metadata.title,
    );
    final clock = Stopwatch()..start();
    while (paginator.step()) {
      if (clock.elapsedMilliseconds > 8) {
        await Future<void>.delayed(Duration.zero);
        if (!mounted || generation != _generation) return;
        clock.reset();
      }
    }

    final c = widget.controller;
    c
      ..nodes = nodes
      ..pages = paginator.pages;
    var anchor = c.anchor ?? decodePosition(nodes, widget.savedPlace);
    // The original PDF view was read further since: follow it.
    if (c.anchor == null && widget.originalPage > 1) {
      final saved = anchor == null ? 0 : nodes[anchor.node].sourcePageNumber ?? 0;
      if (anchor == null || saved != widget.originalPage) {
        final i = nodes.indexWhere((n) => (n.sourcePageNumber ?? 0) >= widget.originalPage);
        if (i >= 0) anchor = (node: i, offset: 0);
      }
    }
    c.anchor = anchor ?? (node: 0, offset: 0);
    c.page = c.pages.isEmpty ? 0 : pageOf(c.pages, c.anchor!);
    c._flip = PageFlipController(initialPage: c.page);
    setState(() => _ready = key);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) widget.onPlaceChanged();
    });
  }

  @override
  void dispose() {
    _generation++;
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = ReaderThemeData.getTheme(widget.settings.themeName);
    final scaler = MediaQuery.textScalerOf(context);
    final padding = MediaQuery.viewPaddingOf(context);
    final top = math.max(padding.top, 12.0), bottom = math.max(padding.bottom, 8.0);

    return ColoredBox(
      color: theme.backgroundColor,
      child: LayoutBuilder(builder: (context, constraints) {
        final spread = constraints.maxWidth > 800;
        final width = math.min(constraints.maxWidth / (spread ? 2 : 1), 720.0) - _side * 2;
        final body = Size(math.max(100, width),
            math.max(100, constraints.maxHeight - top - bottom - _header - _footer));
        final s = widget.settings;
        final key = '${body.width}_${body.height}_${s.fontSize}_${s.lineHeight}_${s.fontFamily}_'
            '${scaler.scale(100)}_${MediaQuery.boldTextOf(context)}_${widget.doc.metadata.updatedAt}';
        if (key != _wanted) {
          _wanted = key;
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted && _wanted == key) _paginate(key, body, scaler);
          });
        }

        final c = widget.controller;
        // Keep showing the old pages until the new ones are ready.
        final child = _ready == null || c.pages.isEmpty
            ? Center(
                key: const ValueKey('wait'),
                child: Text('Setting your pages…', style: TextStyle(color: theme.secondaryTextColor))
                    .animate(onPlay: (a) => a.repeat(reverse: true))
                    .fade(begin: 0.4, end: 1, duration: 700.ms),
              )
            : PageFlipView(
                key: ValueKey(_ready),
                controller: c._flip,
                initialPage: c.page,
                itemCount: c.pages.length,
                paperColor: theme.backgroundColor,
                // A blank page back draws far faster than a see-through one.
                backsideOpacity: 0,
                flipDuration: const Duration(milliseconds: 460),
                followFactor: 0.4,
                spread: spread,
                onPageChanged: (i) {
                  c._turned(i);
                  widget.onPlaceChanged();
                },
                onCenterTap: widget.onCenterTap,
                itemBuilder: (_, i) => _page(i, theme, body, top, bottom),
              );
        return AnimatedSwitcher(duration: FolioUi.medium, switchInCurve: FolioUi.curve, child: child);
      }),
    );
  }

  Widget _page(int index, ReaderThemeData theme, Size body, double top, double bottom) {
    final c = widget.controller;
    if (index >= c.pages.length) return const SizedBox.shrink();
    final page = c.pages[index];
    final small = GoogleFonts.plusJakartaSans(color: theme.secondaryTextColor, fontSize: 11);
    return ColoredBox(
      color: theme.backgroundColor,
      child: Center(
        child: SizedBox(
          width: body.width,
          child: Column(children: [
            SizedBox(height: top),
            SizedBox(
              height: _header,
              child: Center(
                child: Text(page.section,
                    maxLines: 1, overflow: TextOverflow.ellipsis, textScaler: TextScaler.noScaling, style: small),
              ),
            ),
            SizedBox(
              height: body.height,
              // Pages are measured to fit; scrolling is off and nothing spills out.
              child: ClipRect(
                child: SingleChildScrollView(
                  physics: const NeverScrollableScrollPhysics(),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (var i = 0; i < page.slices.length; i++) _slice(page.slices[i], i == 0, theme, body),
                    ],
                  ),
                ),
              ),
            ),
            SizedBox(
              height: _footer,
              child: Row(children: [
                Text('Page ${index + 1} of ${c.pages.length}', textScaler: TextScaler.noScaling, style: small),
                Expanded(
                  child: Text(_timeLeft(index),
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textScaler: TextScaler.noScaling,
                      style: small),
                ),
                Text('${((index + 1) / c.pages.length * 100).floor()}%',
                    textScaler: TextScaler.noScaling, style: small),
              ]),
            ),
            SizedBox(height: bottom),
          ]),
        ),
      ),
    );
  }

  /// "8 min left in chapter", counted from the top of page [index].
  String _timeLeft(int index) {
    final c = widget.controller;
    if (c.pages[index].slices.isEmpty) return '';
    final first = c.pages[index].slices.first;
    final chapters = <int>{
      for (var i = 0; i < c.nodes.length; i++)
        if (c.nodes[i] case final HeadingNode h when h.level <= 1 || isChapterTitle(h.text)) i,
    };
    final paragraphs = [for (final n in c.nodes) textOf(n)];
    final minutes = minutesLeft(paragraphs, chapters, first.node, first.start);
    if (minutes == 0) return '';
    return '${timeLeftLabel(minutes)} left${chapters.isEmpty ? '' : ' in chapter'}';
  }

  Widget _slice(PageSlice slice, bool first, ReaderThemeData theme, Size body) {
    final node = widget.controller.nodes[slice.node];
    if (node is ImageNode) {
      return SizedBox(
        height: slice.height,
        child: Align(
          alignment: Alignment.topCenter,
          child: SizedBox(
            height: math.min(_pictureHeight(body), slice.height),
            child: Image.file(
              File('$_folder/${node.assetPath}'),
              fit: BoxFit.contain,
              errorBuilder: (_, _, _) => Icon(Icons.image_not_supported_outlined, color: theme.secondaryTextColor),
            ),
          ),
        ),
      );
    }
    final text = textOf(node).substring(slice.start, slice.end).trimRight();
    return Padding(
      padding: EdgeInsets.only(
        top: first ? 0 : _before(node),
        // Space between paragraphs, after the one that ends here.
        bottom: slice.end >= textOf(node).length ? _after(node) : 0,
      ),
      // The style goes on the Text itself, or the app's default letter spacing
      // is added on screen but not when measuring, and the last line is cut.
      child: GestureDetector(
        onLongPressStart: (details) {
          final style = _style(node, theme.textColor);
          final painter = TextPainter(
            text: TextSpan(text: text, style: style),
            textDirection: TextDirection.ltr,
            textScaler: MediaQuery.textScalerOf(context),
          )..layout(maxWidth: body.width);
          final at = painter.getPositionForOffset(details.localPosition).offset;
          painter.dispose();
          widget.onHold((node: slice.node, offset: slice.start + at));
        },
        child: Text.rich(_marked(text, slice, _style(node, theme.textColor)), style: _style(node, theme.textColor)),
      ),
    );
  }

  /// The slice's text with highlights and search matches painted behind it.
  TextSpan _marked(String text, PageSlice slice, TextStyle style) {
    final node = widget.controller.nodes[slice.node];
    final paints = <({int from, int to, Color color})>[];
    final paragraph = textOf(node);
    for (final h in widget.highlights) {
      if (h.nodeId != node.id) continue;
      final r = h.rangeIn(paragraph);
      if (r != null) {
        paints.add((from: r.start - slice.start, to: r.end - slice.start, color: highlightColors[h.color % 4]));
      }
    }
    final q = widget.query.toLowerCase();
    final lower = text.toLowerCase();
    if (q.isNotEmpty && lower.length == text.length) {
      for (var i = lower.indexOf(q); i >= 0; i = lower.indexOf(q, i + q.length)) {
        final current = widget.match?.node == slice.node && widget.match?.offset == slice.start + i;
        paints.add((from: i, to: i + q.length, color: FolioTheme.coral.withValues(alpha: current ? 0.6 : 0.25)));
      }
    }
    if (paints.isEmpty) return TextSpan(text: text, style: style);
    // Cut wherever any colour starts or ends; a later colour wins.
    final cuts = <int>{0, text.length};
    for (final p in paints) {
      cuts
        ..add(p.from.clamp(0, text.length))
        ..add(p.to.clamp(0, text.length));
    }
    final edges = cuts.toList()..sort();
    final spans = <TextSpan>[];
    for (var i = 0; i + 1 < edges.length; i++) {
      Color? color;
      for (final p in paints) {
        if (p.from <= edges[i] && p.to >= edges[i + 1]) color = p.color;
      }
      spans.add(TextSpan(
          text: text.substring(edges[i], edges[i + 1]),
          style: color == null ? null : TextStyle(backgroundColor: color)));
    }
    return TextSpan(style: style, children: spans);
  }
}
