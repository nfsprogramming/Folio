import 'dart:ui' as ui;
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:page_flip_view/pdf.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../../core/database/app_database.dart';
import '../domain/book_repository.dart';
import '../domain/document_model.dart';
import '../domain/document_node.dart';

import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart' as drift;

import '../domain/bookmarks_repository.dart';

// Reader Settings State
class ReaderSettings {
  final String themeName;
  final double fontSize;
  final double lineHeight;
  final String fontFamily;

  const ReaderSettings({
    this.themeName = 'classic',
    this.fontSize = 16.0,
    this.lineHeight = 1.5,
    this.fontFamily = 'serif',
  });

  ReaderSettings copyWith({
    String? themeName,
    double? fontSize,
    double? lineHeight,
    String? fontFamily,
  }) {
    return ReaderSettings(
      themeName: themeName ?? this.themeName,
      fontSize: fontSize ?? this.fontSize,
      lineHeight: lineHeight ?? this.lineHeight,
      fontFamily: fontFamily ?? this.fontFamily,
    );
  }
}

class ReaderThemeData {
  final Color backgroundColor;
  final Color textColor;
  final Color secondaryTextColor;
  final Color dividerColor;
  final Color selectionColor;

  const ReaderThemeData({
    required this.backgroundColor,
    required this.textColor,
    required this.secondaryTextColor,
    required this.dividerColor,
    required this.selectionColor,
  });

  static ReaderThemeData getTheme(String themeName) {
    switch (themeName) {
      case 'sepia':
        return const ReaderThemeData(
          backgroundColor: Color(0xFFF1E4C8),
          textColor: Color(0xFF4B3828),
          secondaryTextColor: Color(0x994B3828),
          dividerColor: Color(0xFFD8C9A6),
          selectionColor: Color(0x404B3828),
        );
      case 'sage':
        return const ReaderThemeData(
          backgroundColor: Color(0xFFDDE7D8),
          textColor: Color(0xFF263629),
          secondaryTextColor: Color(0x99263629),
          dividerColor: Color(0xFFC1D0BB),
          selectionColor: Color(0x40263629),
        );
      case 'dark':
        return const ReaderThemeData(
          backgroundColor: Color(0xFF252525),
          textColor: Color(0xFFF2F0E9),
          secondaryTextColor: Color(0x99F2F0E9),
          dividerColor: Color(0xFF454545),
          selectionColor: Color(0x40F2F0E9),
        );
      case 'amoled':
        return const ReaderThemeData(
          backgroundColor: Color(0xFF090909),
          textColor: Color(0xFFF5F5F5),
          secondaryTextColor: Color(0x99F5F5F5),
          dividerColor: Color(0xFF333333),
          selectionColor: Color(0x40F5F5F5),
        );
      case 'mist':
        return const ReaderThemeData(
          backgroundColor: Color(0xFFDCE8F0),
          textColor: Color(0xFF253847),
          secondaryTextColor: Color(0x99253847),
          dividerColor: Color(0xFFC0D2E0),
          selectionColor: Color(0x40253847),
        );
      case 'classic':
      default:
        return const ReaderThemeData(
          backgroundColor: Color(0xFFFFFDF7),
          textColor: Color(0xFF292820),
          secondaryTextColor: Color(0x99292820),
          dividerColor: Color(0xFFD8D2C5),
          selectionColor: Color(0x40292820),
        );
    }
  }
}

class ReaderSettingsNotifier extends AsyncNotifier<ReaderSettings> {
  @override
  Future<ReaderSettings> build() async {
    final dao = ref.watch(appDatabaseProvider).readerSettingsDao;
    final entity = await dao.getSettings();
    if (entity != null) {
      return ReaderSettings(
        themeName: entity.themeName,
        fontSize: entity.fontSize,
        lineHeight: entity.lineHeight,
        fontFamily: entity.fontFamily,
      );
    }
    return const ReaderSettings();
  }

  Future<void> _saveSettings(ReaderSettings newSettings) async {
    state = AsyncData(newSettings);
    final dao = ref.watch(appDatabaseProvider).readerSettingsDao;
    await dao.saveSettings(
      ReaderSettingsTableCompanion(
        themeName: drift.Value(newSettings.themeName),
        fontSize: drift.Value(newSettings.fontSize),
        lineHeight: drift.Value(newSettings.lineHeight),
        fontFamily: drift.Value(newSettings.fontFamily),
      ),
    );
  }

  void updateTheme(String theme) {
    if (state.value != null) {
      _saveSettings(state.value!.copyWith(themeName: theme));
    }
  }

  void updateFontSize(double size) {
    if (state.value != null) {
      _saveSettings(state.value!.copyWith(fontSize: size));
    }
  }

  void updateLineHeight(double height) {
    if (state.value != null) {
      _saveSettings(state.value!.copyWith(lineHeight: height));
    }
  }

  void updateFontFamily(String family) {
    if (state.value != null) {
      _saveSettings(state.value!.copyWith(fontFamily: family));
    }
  }

  void reset() {
    _saveSettings(const ReaderSettings());
  }
}

final readerSettingsProvider =
    AsyncNotifierProvider<ReaderSettingsNotifier, ReaderSettings>(() {
      return ReaderSettingsNotifier();
    });

// Document Provider for the Reader
final documentModelProvider = FutureProvider.family<DocumentModel?, String>((
  ref,
  bookId,
) async {
  final storage = ref.read(fileStorageServiceProvider);
  try {
    final file = await storage.getFileFromRelativePath(
      'derived/$bookId/document.json',
    );
    if (await file.exists()) {
      final content = await file.readAsString();
      return DocumentModel.fromJson(jsonDecode(content));
    }
  } catch (e) {
    // Return null if fails
  }
  return null;
});

class DocumentNodeMatch {
  final String nodeId;
  final int nodeIndex;
  final int textMatchIndex;
  final int matchLength;

  DocumentNodeMatch({
    required this.nodeId,
    required this.nodeIndex,
    required this.textMatchIndex,
    required this.matchLength,
  });
}

class ReflowPageData {
  final int pageIndex; // 0-based
  final int? sourcePageNumber;
  final List<DocumentNode> nodes;
  final String? chapterTitle;

  const ReflowPageData({
    required this.pageIndex,
    this.sourcePageNumber,
    required this.nodes,
    this.chapterTitle,
  });
}

class ReaderScreen extends ConsumerStatefulWidget {
  final String bookId;

  const ReaderScreen({super.key, required this.bookId});

  @override
  ConsumerState<ReaderScreen> createState() => _ReaderScreenState();
}

class _ReaderScreenState extends ConsumerState<ReaderScreen> {
  bool _showToolbar = true;
  final PageFlipController _pdfPageFlipController = PageFlipController();
  final PageFlipController _reflowPageFlipController = PageFlipController();

  bool _bookOpenedTracked = false;
  int? _initialPdfPage;
  Timer? _pdfPageSaveTimer;
  int? _pendingPdfPage;
  int _currentPdfPage = 1;
  int _pdfPageCount = 1;

  // Reflow pagination & state
  List<ReflowPageData> _reflowPages = [];
  int _currentReflowPage = 1;
  String? _lastPaginatedKey;
  Timer? _reflowSaveTimer;
  int? _pendingReflowPage;

  // Search State
  bool _isSearching = false;
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();
  String _searchQuery = '';
  Timer? _searchDebouncer;

  // Reflow Search State
  List<DocumentNodeMatch> _reflowMatches = [];
  int _currentMatchIndex = 0;

  @override
  void initState() {
    super.initState();
  }

  void _onPdfPageChanged(int page, BookEntity book) {
    if (_currentPdfPage != page) {
      setState(() => _currentPdfPage = page);
    }
    _pendingPdfPage = page;
    _pdfPageSaveTimer?.cancel();
    _pdfPageSaveTimer = Timer(const Duration(milliseconds: 500), () {
      if (!mounted) return;
      final currentBook = ref.read(bookByIdProvider(widget.bookId)).value;
      if (currentBook != null &&
          currentBook.originalPdfPage != _pendingPdfPage) {
        final total = _pdfPageCount > 1
            ? _pdfPageCount
            : (currentBook.pageCount ?? 1);
        final progress =
            (total > 0
                    ? (_pendingPdfPage! / total)
                    : currentBook.readingProgress)
                .clamp(0.0, 1.0);
        ref
            .read(booksDaoProvider)
            .updateBook(
              currentBook.copyWith(
                originalPdfPage: _pendingPdfPage!,
                readingProgress: progress,
              ),
            );
      }
    });
  }

  void _onReflowPageChanged(
    int pageIndex,
    BookEntity book,
    List<ReflowPageData> pages,
  ) {
    final newPage = pageIndex + 1;
    if (_currentReflowPage != newPage) {
      setState(() => _currentReflowPage = newPage);
    }
    _pendingReflowPage = newPage;
    _reflowSaveTimer?.cancel();
    _reflowSaveTimer = Timer(const Duration(milliseconds: 500), () {
      if (!mounted) return;
      final currentBook = ref.read(bookByIdProvider(widget.bookId)).value;
      if (currentBook != null &&
          pages.isNotEmpty &&
          _pendingReflowPage != null) {
        final safeIndex = (_pendingReflowPage! - 1).clamp(0, pages.length - 1);
        final firstNodeId = pages[safeIndex].nodes.isNotEmpty
            ? pages[safeIndex].nodes.first.id
            : null;
        final progress = (_pendingReflowPage! / pages.length).clamp(0.0, 1.0);
        ref
            .read(booksDaoProvider)
            .updateBook(
              currentBook.copyWith(
                reflowPositionNodeId: drift.Value(firstNodeId),
                readingProgress: progress,
              ),
            );
      }
    });
  }

  void _onSearchQueryChanged(String query) {
    if (_searchQuery == query) return;
    setState(() {
      _searchQuery = query;
    });

    _searchDebouncer?.cancel();
    _searchDebouncer = Timer(const Duration(milliseconds: 300), () {
      if (!mounted) return;
      if (query.isEmpty) {
        setState(() {
          _reflowMatches = [];
          _currentMatchIndex = 0;
        });
        return;
      }
      final book = ref.read(bookByIdProvider(widget.bookId)).value;
      if (book == null) return;

      if (book.preferredReadingMode == 'original') {
        // PDF search
      } else {
        _performReflowSearch(query);
      }
    });
  }

  void _performReflowSearch(String query) {
    final doc = ref.read(documentModelProvider(widget.bookId)).value;
    if (doc == null || doc.chapters.isEmpty) return;

    final matches = <DocumentNodeMatch>[];
    final q = query.toLowerCase();

    for (int i = 0; i < doc.chapters.first.nodes.length; i++) {
      final node = doc.chapters.first.nodes[i];
      String text = '';
      if (node is ParagraphNode) text = node.text;
      if (node is HeadingNode) text = node.text;

      if (text.isNotEmpty) {
        int index = text.toLowerCase().indexOf(q);
        while (index != -1) {
          matches.add(
            DocumentNodeMatch(
              nodeId: node.id,
              nodeIndex: i,
              textMatchIndex: index,
              matchLength: query.length,
            ),
          );
          index = text.toLowerCase().indexOf(q, index + query.length);
        }
      }
    }

    setState(() {
      _reflowMatches = matches;
      _currentMatchIndex = matches.isNotEmpty ? 0 : -1;
    });

    if (matches.isNotEmpty) {
      _scrollToReflowMatch(_currentMatchIndex);
    }
  }

  void _scrollToReflowMatch(int matchIndex) {
    if (matchIndex < 0 || matchIndex >= _reflowMatches.length) return;
    final match = _reflowMatches[matchIndex];
    final targetPage = _reflowPages.indexWhere(
      (p) => p.nodes.any((n) => n.id.startsWith(match.nodeId)),
    );
    if (targetPage != -1) {
      setState(() {
        _currentReflowPage = targetPage + 1;
      });
      if (_reflowPageFlipController.isAttached) {
        _reflowPageFlipController.jumpTo(targetPage);
      }
    }
  }

  void _nextMatch() {
    final book = ref.read(bookByIdProvider(widget.bookId)).value;
    if (book == null) return;
    if (book.preferredReadingMode == 'original') {
      // PDF text search
    } else {
      if (_reflowMatches.isNotEmpty) {
        setState(() {
          _currentMatchIndex = (_currentMatchIndex + 1) % _reflowMatches.length;
        });
        _scrollToReflowMatch(_currentMatchIndex);
      }
    }
  }

  void _previousMatch() {
    final book = ref.read(bookByIdProvider(widget.bookId)).value;
    if (book == null) return;
    if (book.preferredReadingMode == 'original') {
      // PDF text search
    } else {
      if (_reflowMatches.isNotEmpty) {
        setState(() {
          _currentMatchIndex =
              (_currentMatchIndex - 1 + _reflowMatches.length) %
              _reflowMatches.length;
        });
        _scrollToReflowMatch(_currentMatchIndex);
      }
    }
  }

  ColorFilter? _getColorFilterForTheme(String themeName) {
    switch (themeName) {
      case 'sepia':
        return PdfFlipBook.sepia;
      case 'dark':
        return PdfFlipBook.dim;
      case 'amoled':
        return PdfFlipBook.nightMode;
      default:
        return null;
    }
  }

  Color _getPaperColorForTheme(String themeName) {
    switch (themeName) {
      case 'sepia':
        return PdfFlipBook.sepiaPaper;
      case 'dark':
        return PdfFlipBook.dimPaper;
      case 'amoled':
        return PdfFlipBook.nightPaper;
      case 'sage':
        return const Color(0xFFDDE7D8);
      case 'mist':
        return const Color(0xFFDCE8F0);
      case 'classic':
      default:
        return Colors.white;
    }
  }

  List<ReflowPageData> _paginateDocument(
    DocumentModel doc,
    ReaderSettings settings,
  ) {
    if (doc.chapters.isEmpty || doc.chapters.first.nodes.isEmpty) return [];

    final rawNodes = doc.chapters.first.nodes;
    final defaultTitle = doc.chapters.first.title.isNotEmpty
        ? doc.chapters.first.title
        : doc.metadata.title;

    final int charBudget = ((1100 * 16) / settings.fontSize).round().clamp(
      450,
      2400,
    );

    final pages = <ReflowPageData>[];
    var currentNodes = <DocumentNode>[];
    int currentChars = 0;
    int? currentSourcePage;
    String currentSection = defaultTitle;

    for (int i = 0; i < rawNodes.length; i++) {
      final node = rawNodes[i];
      final nodePage = node.sourcePageNumber;
      if (node is HeadingNode && node.level <= 2) {
        currentSection = node.text;
      }

      // If sourcePageNumber changed and current page has substantial content, start a new page
      if (nodePage != null &&
          currentSourcePage != null &&
          nodePage != currentSourcePage &&
          currentChars > 280) {
        pages.add(
          ReflowPageData(
            pageIndex: pages.length,
            sourcePageNumber: currentSourcePage,
            nodes: currentNodes,
            chapterTitle: currentSection,
          ),
        );
        currentNodes = [];
        currentChars = 0;
      }
      if (nodePage != null) {
        currentSourcePage = nodePage;
      }

      // Major headings start on a new page if current page has >40% content
      if (node is HeadingNode &&
          node.level <= 2 &&
          currentChars > (charBudget * 0.4)) {
        pages.add(
          ReflowPageData(
            pageIndex: pages.length,
            sourcePageNumber: currentSourcePage,
            nodes: currentNodes,
            chapterTitle: currentSection,
          ),
        );
        currentNodes = [];
        currentChars = 0;
      }

      String text = '';
      if (node is ParagraphNode) text = node.text;
      if (node is HeadingNode) text = node.text;
      if (node is TableNode) text = node.rawData;
      if (node is UnknownNode) text = (node.rawJson['text'] as String?) ?? '';

      final nodeLen = text.length;

      // Check if adding this node exceeds the budget
      if (currentChars + nodeLen > charBudget && currentNodes.isNotEmpty) {
        pages.add(
          ReflowPageData(
            pageIndex: pages.length,
            sourcePageNumber: currentSourcePage,
            nodes: currentNodes,
            chapterTitle: currentSection,
          ),
        );
        currentNodes = [];
        currentChars = 0;
      }

      // If a single paragraph is longer than charBudget, split into sentences
      if (node is ParagraphNode && nodeLen > charBudget) {
        final sentences = node.text.split(RegExp(r'(?<=[.!?])\s+'));
        var buffer = StringBuffer();
        int partIndex = 1;

        for (final sentence in sentences) {
          if (buffer.length + sentence.length > charBudget &&
              buffer.isNotEmpty) {
            currentNodes.add(
              ParagraphNode(
                id: '${node.id}_part$partIndex',
                sourcePageNumber: node.sourcePageNumber,
                text: buffer.toString().trim(),
              ),
            );
            partIndex++;
            pages.add(
              ReflowPageData(
                pageIndex: pages.length,
                sourcePageNumber: currentSourcePage,
                nodes: currentNodes,
                chapterTitle: currentSection,
              ),
            );
            currentNodes = [];
            buffer.clear();
          }
          if (buffer.isNotEmpty) buffer.write(' ');
          buffer.write(sentence);
        }

        if (buffer.isNotEmpty) {
          currentNodes.add(
            ParagraphNode(
              id: '${node.id}_part$partIndex',
              sourcePageNumber: node.sourcePageNumber,
              text: buffer.toString().trim(),
            ),
          );
          currentChars = buffer.length;
        }
      } else {
        currentNodes.add(node);
        currentChars += nodeLen > 0 ? nodeLen : 200;
      }
    }

    if (currentNodes.isNotEmpty) {
      pages.add(
        ReflowPageData(
          pageIndex: pages.length,
          sourcePageNumber: currentSourcePage,
          nodes: currentNodes,
          chapterTitle: currentSection,
        ),
      );
    }

    return pages;
  }

  void _updateReflowPages(
    DocumentModel doc,
    ReaderSettings settings,
    BookEntity book,
  ) {
    final paginationKey =
        '${doc.chapters.first.nodes.length}_${settings.fontSize}_${settings.fontFamily}_${settings.lineHeight}';
    if (_lastPaginatedKey == paginationKey && _reflowPages.isNotEmpty) {
      return;
    }

    // Remember previous node to preserve reading position
    String? previousNodeId;
    if (_reflowPages.isNotEmpty && _currentReflowPage <= _reflowPages.length) {
      final prevPage = _reflowPages[_currentReflowPage - 1];
      if (prevPage.nodes.isNotEmpty) previousNodeId = prevPage.nodes.first.id;
    } else if (book.reflowPositionNodeId != null) {
      previousNodeId = book.reflowPositionNodeId;
    }

    _reflowPages = _paginateDocument(doc, settings);
    _lastPaginatedKey = paginationKey;

    if (previousNodeId != null && _reflowPages.isNotEmpty) {
      final matchIndex = _reflowPages.indexWhere(
        (p) => p.nodes.any((n) => n.id.startsWith(previousNodeId!)),
      );
      if (matchIndex != -1) {
        _currentReflowPage = matchIndex + 1;
      }
    } else {
      _currentReflowPage = 1;
    }
  }

  @override
  void dispose() {
    _reflowSaveTimer?.cancel();
    _pdfPageSaveTimer?.cancel();
    _searchDebouncer?.cancel();
    _searchController.dispose();
    _searchFocusNode.dispose();
    _reflowPageFlipController.dispose();
    _pdfPageFlipController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bookAsync = ref.watch(bookByIdProvider(widget.bookId));
    final settingsAsync = ref.watch(readerSettingsProvider);

    return Scaffold(
      body: bookAsync.when(
        data: (book) {
          if (book == null) {
            return _buildErrorState('Book not found');
          }

          if (!_bookOpenedTracked) {
            _bookOpenedTracked = true;
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (mounted) {
                ref
                    .read(booksDaoProvider)
                    .updateBook(
                      book.copyWith(lastOpenedAt: drift.Value(DateTime.now())),
                    );
              }
            });
          }

          return settingsAsync.when(
            data: (settings) {
              final mode = book.preferredReadingMode;
              final readerTheme = ReaderThemeData.getTheme(settings.themeName);

              return Container(
                    color: mode == 'reflow'
                        ? readerTheme.backgroundColor
                        : (Theme.of(context).brightness == Brightness.dark
                              ? const Color(0xFF141413)
                              : const Color(0xFF2C2B29)),
                    child: SafeArea(
                      child: Stack(
                        children: [
                          Positioned.fill(
                            child: mode == 'reflow'
                                ? _buildReflowMode(book, settings, readerTheme)
                                : _buildPdfMode(book, settings, readerTheme),
                          ),

                          AnimatedPositioned(
                            duration: const Duration(milliseconds: 300),
                            curve: Curves.easeOutCubic,
                            top: _showToolbar ? 0 : -100,
                            left: 0,
                            right: 0,
                            child: AnimatedOpacity(
                              duration: const Duration(milliseconds: 300),
                              opacity: _showToolbar ? 1.0 : 0.0,
                              child: IgnorePointer(
                                ignoring: !_showToolbar,
                                child: _buildToolbar(book),
                              ),
                            ),
                          ),

                          AnimatedPositioned(
                            duration: const Duration(milliseconds: 300),
                            curve: Curves.easeOutCubic,
                            bottom: _showToolbar ? 0 : -150,
                            left: 0,
                            right: 0,
                            child: AnimatedOpacity(
                              duration: const Duration(milliseconds: 300),
                              opacity: _showToolbar ? 1.0 : 0.0,
                              child: IgnorePointer(
                                ignoring: !_showToolbar,
                                child: _buildBottomControls(book, mode),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                  .animate()
                  .fadeIn(duration: 600.ms, curve: Curves.easeOut)
                  .scaleXY(
                    begin: 0.96,
                    end: 1.0,
                    duration: 600.ms,
                    curve: Curves.easeOutCubic,
                  );
            },
            loading: () => const _PremiumLoadingScreen(),
            error: (e, st) => _buildErrorState(e.toString()),
          );
        },
        loading: () => const _PremiumLoadingScreen(),
        error: (e, st) => _buildErrorState(e.toString()),
      ),
    );
  }

  Widget _buildToolbar(BookEntity book) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    Widget content;
    if (_isSearching) {
      content = Row(
        children: [
          IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () {
              setState(() {
                _isSearching = false;
                _searchController.clear();
                _onSearchQueryChanged('');
              });
            },
            tooltip: 'Close Search',
          ),
          Expanded(
            child: TextField(
              controller: _searchController,
              focusNode: _searchFocusNode,
              decoration: InputDecoration(
                hintText: 'Search in document...',
                border: InputBorder.none,
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                          _onSearchQueryChanged('');
                        },
                      )
                    : null,
              ),
              onChanged: _onSearchQueryChanged,
            ),
          ),
          if (book.preferredReadingMode == 'reflow' && _searchQuery.isNotEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Text(
                _reflowMatches.isEmpty
                    ? '0 of 0'
                    : '${_currentMatchIndex + 1} of ${_reflowMatches.length}',
                style: theme.textTheme.bodyMedium,
              ),
            ),
          IconButton(
            icon: const Icon(Icons.keyboard_arrow_up),
            onPressed: _previousMatch,
            tooltip: 'Previous',
          ),
          IconButton(
            icon: const Icon(Icons.keyboard_arrow_down),
            onPressed: _nextMatch,
            tooltip: 'Next',
          ),
        ],
      );
    } else {
      content = Row(
        children: [
          IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () => context.pop(),
            tooltip: 'Back',
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              book.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.search),
            tooltip: 'Search',
            onPressed: () {
              setState(() {
                _isSearching = true;
              });
              _searchFocusNode.requestFocus();
            },
          ),
          if (book.preferredReadingMode == 'original')
            IconButton(
              icon: const Icon(Icons.info_outline),
              tooltip: 'Document Info',
              onPressed: () => _showDocumentInfoDialog(book),
            ),
          Consumer(
            builder: (context, ref, child) {
              final isOriginal = book.preferredReadingMode == 'original';
              final locationId = isOriginal
                  ? 'pdf_$_currentPdfPage'
                  : 'reflow_$_currentReflowPage';

              final isBookmarkedAsync = ref.watch(
                bookBookmarksProvider(book.id),
              );
              return isBookmarkedAsync.when(
                data: (bookmarks) {
                  final isBookmarked = bookmarks.any(
                    (b) =>
                        b.locationId == locationId ||
                        (isOriginal &&
                            b.locationId == _currentPdfPage.toString()),
                  );
                  return IconButton(
                    icon: Icon(
                      isBookmarked ? Icons.bookmark : Icons.bookmark_border,
                    ),
                    tooltip: isBookmarked ? 'Remove Bookmark' : 'Add Bookmark',
                    onPressed: () async {
                      final repo = ref.read(bookmarksRepositoryProvider);
                      if (isBookmarked) {
                        await repo.removeBookmark(book.id, locationId);
                        if (isOriginal) {
                          await repo.removeBookmark(
                            book.id,
                            _currentPdfPage.toString(),
                          );
                        }
                      } else {
                        String? excerpt;
                        String label = isOriginal
                            ? 'Page $_currentPdfPage'
                            : 'Page $_currentReflowPage';

                        if (!isOriginal &&
                            _reflowPages.isNotEmpty &&
                            _currentReflowPage <= _reflowPages.length) {
                          final page = _reflowPages[_currentReflowPage - 1];
                          for (final n in page.nodes) {
                            if (n is ParagraphNode && n.text.isNotEmpty) {
                              excerpt = n.text;
                              break;
                            } else if (n is HeadingNode && n.text.isNotEmpty) {
                              excerpt = n.text;
                              break;
                            }
                          }
                        }

                        if (excerpt != null && excerpt.length > 100) {
                          excerpt = '${excerpt.substring(0, 100)}...';
                        }

                        await repo.addBookmark(
                          bookId: book.id,
                          readerMode: book.preferredReadingMode,
                          locationId: locationId,
                          locationLabel: label,
                          excerpt: excerpt,
                        );
                      }
                    },
                  );
                },
                loading: () => const IconButton(
                  icon: Icon(Icons.bookmark_border),
                  onPressed: null,
                ),
                error: (error, stack) => const IconButton(
                  icon: Icon(Icons.error_outline),
                  onPressed: null,
                ),
              );
            },
          ),
          Consumer(
            builder: (context, ref, child) {
              if (book.preferredReadingMode != 'reflow') {
                return const SizedBox.shrink();
              }
              final docAsync = ref.watch(documentModelProvider(book.id));
              return docAsync.maybeWhen(
                data: (doc) {
                  if (doc == null || doc.chapters.isEmpty) {
                    return const SizedBox.shrink();
                  }
                  final hasHeadings = doc.chapters.first.nodes.any(
                    (n) => n is HeadingNode,
                  );
                  if (!hasHeadings) return const SizedBox.shrink();

                  return IconButton(
                    icon: const Icon(Icons.format_list_bulleted),
                    tooltip: 'Table of Contents',
                    onPressed: () => _showTOCSheet(book, doc),
                  );
                },
                orElse: () => const SizedBox.shrink(),
              );
            },
          ),
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert),
            tooltip: 'More Options',
            onSelected: (value) async {
              if (value == 'toggle_mode') {
                final isOriginal = book.preferredReadingMode == 'original';
                final newMode = isOriginal ? 'reflow' : 'original';
                await ref
                    .read(booksDaoProvider)
                    .updateBook(book.copyWith(preferredReadingMode: newMode));
                ref.invalidate(bookByIdProvider(book.id));
              }
            },
            itemBuilder: (context) {
              final isOriginal = book.preferredReadingMode == 'original';
              return [
                PopupMenuItem(
                  value: 'toggle_mode',
                  child: Text(
                    isOriginal
                        ? 'Switch to Reflow Mode'
                        : 'Switch to Original PDF',
                  ),
                ),
              ];
            },
          ),
        ],
      );
    }

    return ClipRect(
      child: BackdropFilter(
        filter: ui.ImageFilter.blur(sigmaX: 16, sigmaY: 16),
        child: Container(
          decoration: BoxDecoration(
            color: isDark
                ? const Color(0xFF181817).withValues(alpha: 0.6)
                : Colors.white.withValues(alpha: 0.7),
            border: Border(
              bottom: BorderSide(
                color: theme.colorScheme.outline.withValues(
                  alpha: isDark ? 0.2 : 0.4,
                ),
                width: 0.5,
              ),
            ),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 720),
              child: content,
            ),
          ),
        ),
      ),
    );
  }

  void _showDocumentInfoDialog(BookEntity book) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Document Info'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Title: ${book.title}'),
              const SizedBox(height: 8),
              const Text('Format: PDF'),
              const SizedBox(height: 8),
              Text(
                'Pages: ${_pdfPageCount > 1 ? _pdfPageCount : (book.pageCount ?? "Unknown")}',
              ),
              const SizedBox(height: 8),
              const Text('Storage: Managed Local'),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Close'),
            ),
          ],
        );
      },
    );
  }

  void _showTOCSheet(BookEntity book, DocumentModel doc) {
    if (doc.chapters.isEmpty) return;

    final headings = <Map<String, dynamic>>[];
    int index = 0;
    for (final node in doc.chapters.first.nodes) {
      if (node is HeadingNode) {
        headings.add({'index': index, 'node': node});
      }
      index++;
    }

    if (headings.isEmpty) return;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Theme.of(context).colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return Container(
          height: MediaQuery.of(context).size.height * 0.7,
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).padding.bottom,
          ),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(24.0),
                child: Row(
                  children: [
                    Text(
                      'Table of Contents',
                      style: Theme.of(context).textTheme.titleMedium
                          ?.copyWith(fontWeight: FontWeight.bold),
                    ),
                    const Spacer(),
                    IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ],
                ),
              ),
              const Divider(height: 1),
              Expanded(
                child: ListView.builder(
                  itemCount: headings.length,
                  itemBuilder: (context, i) {
                    final h = headings[i];
                    final node = h['node'] as HeadingNode;

                    return ListTile(
                      contentPadding: EdgeInsets.only(
                        left: 24.0 + ((node.level - 1) * 16.0),
                        right: 24.0,
                      ),
                      title: Text(
                        node.text,
                        style: TextStyle(
                          fontWeight: node.level == 1
                              ? FontWeight.bold
                              : FontWeight.normal,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      onTap: () {
                        Navigator.of(context).pop();
                        if (book.preferredReadingMode == 'reflow') {
                          final targetPage = _reflowPages.indexWhere(
                            (p) => p.nodes.any((n) => n.id.startsWith(node.id)),
                          );
                          if (targetPage != -1) {
                            setState(() {
                              _currentReflowPage = targetPage + 1;
                            });
                            if (_reflowPageFlipController.isAttached) {
                              _reflowPageFlipController.jumpTo(targetPage);
                            }
                            _onReflowPageChanged(
                              targetPage,
                              book,
                              _reflowPages,
                            );
                          }
                        } else {
                          if (node.sourcePageNumber != null) {
                            final targetPage = node.sourcePageNumber!;
                            setState(() {
                              _currentPdfPage = targetPage;
                            });
                            if (_pdfPageFlipController.isAttached) {
                              _pdfPageFlipController.jumpTo(targetPage - 1);
                            }
                            _onPdfPageChanged(targetPage, book);
                          }
                        }
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildModeSwitcher(BookEntity book) {
    final theme = Theme.of(context);
    final isOriginal = book.preferredReadingMode == 'original';

    return Container(
      decoration: BoxDecoration(
        color: theme.colorScheme.onSurface.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildModeButton(
            icon: Icons.picture_as_pdf,
            label: 'PDF',
            isSelected: isOriginal,
            onTap: () async {
              if (!isOriginal) {
                // Sync reading position from Reflow to PDF
                int targetPdfPage = 1;
                if (_reflowPages.isNotEmpty &&
                    _currentReflowPage <= _reflowPages.length) {
                  final curPageData = _reflowPages[_currentReflowPage - 1];
                  if (curPageData.sourcePageNumber != null) {
                    targetPdfPage = curPageData.sourcePageNumber!;
                  } else {
                    final ratio =
                        (_currentReflowPage / math.max(1, _reflowPages.length))
                            .clamp(0.0, 1.0);
                    targetPdfPage = math.max(
                      1,
                      (_pdfPageCount * ratio).round(),
                    );
                  }
                }
                _currentPdfPage = targetPdfPage;
                _initialPdfPage = targetPdfPage;
                await ref
                    .read(booksDaoProvider)
                    .updateBook(
                      book.copyWith(
                        preferredReadingMode: 'original',
                        originalPdfPage: targetPdfPage,
                      ),
                    );
                ref.invalidate(bookByIdProvider(book.id));
              }
            },
          ),
          _buildModeButton(
            icon: Icons.article,
            label: 'Reflow',
            isSelected: !isOriginal,
            onTap: () async {
              if (isOriginal) {
                // Sync reading position from PDF to Reflow
                int targetReflowIndex = 0;
                if (_reflowPages.isNotEmpty) {
                  final match = _reflowPages.indexWhere(
                    (p) => p.sourcePageNumber == _currentPdfPage,
                  );
                  if (match != -1) {
                    targetReflowIndex = match;
                  } else {
                    final ratio = (_currentPdfPage / math.max(1, _pdfPageCount))
                        .clamp(0.0, 1.0);
                    targetReflowIndex = ((_reflowPages.length - 1) * ratio)
                        .round();
                  }
                }
                _currentReflowPage = targetReflowIndex + 1;
                await ref
                    .read(booksDaoProvider)
                    .updateBook(book.copyWith(preferredReadingMode: 'reflow'));
                ref.invalidate(bookByIdProvider(book.id));
              }
            },
          ),
        ],
      ),
    );
  }

  Widget _buildModeButton({
    required IconData icon,
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    final theme = Theme.of(context);
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOutCubic,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? theme.colorScheme.surface : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.1),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ]
              : null,
        ),
        child: Row(
          children: [
            Icon(
              icon,
              size: 16,
              color: isSelected
                  ? theme.colorScheme.onSurface
                  : theme.colorScheme.onSurface.withValues(alpha: 0.5),
            ),
            if (isSelected) ...[
              const SizedBox(width: 6),
              Text(
                label,
                style: theme.textTheme.labelMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildBottomControls(BookEntity book, String mode) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    Widget content;
    if (mode == 'reflow') {
      final totalReflowPages = math.max(1, _reflowPages.length);
      content = Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconButton(
                icon: const Icon(Icons.settings),
                tooltip: 'Settings',
                onPressed: _showSettingsPanel,
              ),
              Text(
                'Page $_currentReflowPage of $totalReflowPages',
                style: theme.textTheme.labelMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              _buildModeSwitcher(book),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Text('1', style: theme.textTheme.bodySmall),
              Expanded(
                child: SliderTheme(
                  data: SliderTheme.of(context).copyWith(
                    trackHeight: 4,
                    thumbShape: const RoundSliderThumbShape(
                      enabledThumbRadius: 6,
                    ),
                    overlayShape: const RoundSliderOverlayShape(
                      overlayRadius: 14,
                    ),
                    activeTrackColor: const Color(0xFF817D68),
                    inactiveTrackColor: theme.colorScheme.onSurface.withValues(
                      alpha: 0.1,
                    ),
                    thumbColor: const Color(0xFF817D68),
                  ),
                  child: Slider(
                    value: _currentReflowPage.toDouble().clamp(
                      1.0,
                      totalReflowPages.toDouble(),
                    ),
                    min: 1.0,
                    max: totalReflowPages.toDouble(),
                    onChanged: (value) {
                      setState(() {
                        _currentReflowPage = value.toInt();
                      });
                      if (_reflowPageFlipController.isAttached) {
                        _reflowPageFlipController.jumpTo(
                          _currentReflowPage - 1,
                        );
                      }
                    },
                    onChangeEnd: (value) {
                      _onReflowPageChanged(
                        _currentReflowPage - 1,
                        book,
                        _reflowPages,
                      );
                    },
                  ),
                ),
              ),
              Text('$totalReflowPages', style: theme.textTheme.bodySmall),
            ],
          ),
        ],
      );
    } else {
      final totalPages = _pdfPageCount > 1
          ? _pdfPageCount
          : (book.pageCount ?? 1);
      content = Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconButton(
                icon: const Icon(Icons.settings),
                tooltip: 'Settings',
                onPressed: _showSettingsPanel,
              ),
              Text(
                'Page $_currentPdfPage of $totalPages',
                style: theme.textTheme.labelMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              _buildModeSwitcher(book),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Text('1', style: theme.textTheme.bodySmall),
              Expanded(
                child: SliderTheme(
                  data: SliderTheme.of(context).copyWith(
                    trackHeight: 4,
                    thumbShape: const RoundSliderThumbShape(
                      enabledThumbRadius: 6,
                    ),
                    overlayShape: const RoundSliderOverlayShape(
                      overlayRadius: 14,
                    ),
                    activeTrackColor: const Color(0xFF817D68),
                    inactiveTrackColor: theme.colorScheme.onSurface.withValues(
                      alpha: 0.1,
                    ),
                    thumbColor: const Color(0xFF817D68),
                  ),
                  child: Slider(
                    value: _currentPdfPage.toDouble().clamp(
                      1.0,
                      totalPages.toDouble(),
                    ),
                    min: 1.0,
                    max: totalPages.toDouble(),
                    onChanged: (value) {
                      setState(() {
                        _currentPdfPage = value.toInt();
                      });
                      if (_pdfPageFlipController.isAttached) {
                        _pdfPageFlipController.jumpTo(_currentPdfPage - 1);
                      }
                    },
                    onChangeEnd: (value) {
                      _onPdfPageChanged(value.toInt(), book);
                    },
                  ),
                ),
              ),
              Text('$totalPages', style: theme.textTheme.bodySmall),
            ],
          ),
        ],
      );
    }

    return Align(
      alignment: Alignment.bottomCenter,
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.only(bottom: 24, left: 16, right: 16),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(24),
              child: BackdropFilter(
                filter: ui.ImageFilter.blur(sigmaX: 20, sigmaY: 20),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    color: isDark
                        ? const Color(0xFF181817).withValues(alpha: 0.7)
                        : Colors.white.withValues(alpha: 0.85),
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(
                      color: theme.colorScheme.outline.withValues(
                        alpha: isDark ? 0.2 : 0.4,
                      ),
                      width: 0.5,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(
                          alpha: isDark ? 0.3 : 0.1,
                        ),
                        blurRadius: 16,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: content,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildReflowMode(
    BookEntity book,
    ReaderSettings settings,
    ReaderThemeData readerTheme,
  ) {
    if (book.processingStatus != 'completed') {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.hourglass_top, size: 48, color: Colors.grey),
            const SizedBox(height: 16),
            const Text('Extraction in progress or pending.'),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: () {
                ref
                    .read(booksDaoProvider)
                    .updateBook(
                      book.copyWith(preferredReadingMode: 'original'),
                    );
              },
              child: const Text('Read Original PDF'),
            ),
          ],
        ),
      );
    }

    final docAsync = ref.watch(documentModelProvider(book.id));
    return docAsync.when(
      data: (doc) {
        if (doc == null ||
            doc.chapters.isEmpty ||
            doc.chapters.first.nodes.isEmpty) {
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.info_outline, size: 48, color: Colors.grey),
                const SizedBox(height: 16),
                const Text('No reflow content available for this document.'),
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: () {
                    ref
                        .read(booksDaoProvider)
                        .updateBook(
                          book.copyWith(preferredReadingMode: 'original'),
                        );
                  },
                  child: const Text('Read Original PDF'),
                ),
              ],
            ),
          );
        }

        _updateReflowPages(doc, settings, book);

        if (_reflowPages.isEmpty) {
          return const Center(child: CircularProgressIndicator());
        }

        return LayoutBuilder(
          builder: (context, constraints) {
            return Container(
              color: readerTheme.backgroundColor,
              child: PageFlipView(
                key: ValueKey(
                  'reflow_${book.id}_${settings.themeName}_${settings.fontSize}_${_reflowPages.length}',
                ),
                controller: _reflowPageFlipController,
                itemCount: _reflowPages.length,
                initialPage: (_currentReflowPage - 1).clamp(
                  0,
                  math.max(0, _reflowPages.length - 1),
                ),
                paperColor: readerTheme.backgroundColor,
                spread: constraints.maxWidth > 800,
                onPageChanged: (pageIndex) {
                  _onReflowPageChanged(pageIndex, book, _reflowPages);
                },
                onCenterTap: () {
                  setState(() {
                    _showToolbar = !_showToolbar;
                  });
                },
                itemBuilder: (context, index) {
                  return _buildReflowPage(
                    _reflowPages[index],
                    settings,
                    readerTheme,
                    book,
                    index,
                    _reflowPages.length,
                  );
                },
              ),
            );
          },
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, st) => Center(child: Text('Failed to load document: $e')),
    );
  }

  Widget _buildReflowPage(
    ReflowPageData pageData,
    ReaderSettings settings,
    ReaderThemeData readerTheme,
    BookEntity book,
    int pageIndex,
    int totalPages,
  ) {
    return Container(
      color: readerTheme.backgroundColor,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: Padding(
            padding: const EdgeInsets.only(
              left: 28.0,
              right: 28.0,
              top: 56.0,
              bottom: 36.0,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Top Header: Chapter / book title
                if (pageData.chapterTitle != null &&
                    pageData.chapterTitle!.isNotEmpty) ...[
                  Text(
                    pageData.chapterTitle!,
                    style: TextStyle(
                      color: readerTheme.secondaryTextColor.withValues(
                        alpha: 0.7,
                      ),
                      fontSize: 11,
                      letterSpacing: 0.8,
                      fontWeight: FontWeight.w500,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 18),
                ],
                // Page Body content
                Expanded(
                  child: SingleChildScrollView(
                    physics: const ClampingScrollPhysics(),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: pageData.nodes.map((node) {
                        return _buildNode(node, settings, readerTheme, book.id);
                      }).toList(),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                // Bottom Footer: Page number and progress percentage
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Page ${pageIndex + 1} of $totalPages',
                      style: TextStyle(
                        color: readerTheme.secondaryTextColor.withValues(
                          alpha: 0.7,
                        ),
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    Text(
                      '${((pageIndex + 1) / totalPages * 100).toInt()}%',
                      style: TextStyle(
                        color: readerTheme.secondaryTextColor.withValues(
                          alpha: 0.7,
                        ),
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHighlightedText(
    String text,
    TextStyle style,
    String nodeId,
    ReaderThemeData readerTheme, {
    TextAlign textAlign = TextAlign.start,
  }) {
    if (_searchQuery.isEmpty) {
      return Text(text, style: style, textAlign: textAlign);
    }

    final nodeMatches = _reflowMatches
        .where((m) => nodeId.startsWith(m.nodeId))
        .toList();
    if (nodeMatches.isEmpty) {
      return Text(text, style: style, textAlign: textAlign);
    }

    List<TextSpan> spans = [];
    int currentPos = 0;

    for (int i = 0; i < nodeMatches.length; i++) {
      final match = nodeMatches[i];
      if (match.textMatchIndex >= currentPos &&
          match.textMatchIndex < text.length) {
        if (match.textMatchIndex > currentPos) {
          spans.add(
            TextSpan(text: text.substring(currentPos, match.textMatchIndex)),
          );
        }

        final isCurrent =
            _reflowMatches.isNotEmpty &&
            _currentMatchIndex >= 0 &&
            _currentMatchIndex < _reflowMatches.length &&
            _reflowMatches[_currentMatchIndex] == match;

        final endPos = math.min(
          text.length,
          match.textMatchIndex + match.matchLength,
        );
        spans.add(
          TextSpan(
            text: text.substring(match.textMatchIndex, endPos),
            style: TextStyle(
              backgroundColor: isCurrent
                  ? readerTheme.selectionColor.withValues(alpha: 0.8)
                  : readerTheme.selectionColor,
              color: isCurrent ? Colors.black : null,
              fontWeight: isCurrent ? FontWeight.bold : null,
            ),
          ),
        );
        currentPos = endPos;
      }
    }

    if (currentPos < text.length) {
      spans.add(TextSpan(text: text.substring(currentPos)));
    }

    return RichText(
      text: TextSpan(style: style, children: spans),
      textAlign: textAlign,
    );
  }

  Widget _buildNode(
    DocumentNode node,
    ReaderSettings settings,
    ReaderThemeData readerTheme,
    String bookId,
  ) {
    if (node is ParagraphNode) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 16.0),
        child: _buildHighlightedText(
          node.text,
          TextStyle(
            fontFamily: settings.fontFamily,
            fontSize: settings.fontSize,
            height: settings.lineHeight.clamp(1.2, 2.0) * 1.15,
            color: readerTheme.textColor,
            letterSpacing: 0.2,
          ),
          node.id,
          readerTheme,
          textAlign: TextAlign.justify,
        ),
      );
    } else if (node is HeadingNode) {
      return Padding(
        padding: const EdgeInsets.only(top: 20.0, bottom: 12.0),
        child: _buildHighlightedText(
          node.text,
          TextStyle(
            fontFamily: settings.fontFamily,
            fontSize: settings.fontSize + (6 - node.level.clamp(1, 5)) * 2.5,
            fontWeight: FontWeight.w700,
            color: readerTheme.textColor,
            height: 1.25,
            letterSpacing: -0.2,
          ),
          node.id,
          readerTheme,
          textAlign: TextAlign.start,
        ),
      );
    } else if (node is ImageNode) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 16.0),
        child: FutureBuilder<File>(
          future: ref
              .read(fileStorageServiceProvider)
              .getFileFromRelativePath(node.assetPath),
          builder: (context, snapshot) {
            if (snapshot.hasData && snapshot.data!.existsSync()) {
              return Column(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.file(snapshot.data!),
                  ),
                  if (node.caption != null) ...[
                    const SizedBox(height: 6),
                    Text(
                      node.caption!,
                      style: TextStyle(
                        color: readerTheme.secondaryTextColor,
                        fontSize: settings.fontSize * 0.8,
                      ),
                    ),
                  ],
                ],
              );
            }
            return Container(
              height: 100,
              decoration: BoxDecoration(
                color: readerTheme.textColor.withValues(alpha: 0.05),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Center(child: Icon(Icons.image_not_supported)),
            );
          },
        ),
      );
    } else if (node is TableNode) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 16.0),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            border: Border.all(color: readerTheme.dividerColor),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            node.rawData,
            style: TextStyle(
              fontFamily: 'monospace',
              fontSize: settings.fontSize * 0.85,
              color: readerTheme.textColor,
            ),
          ),
        ),
      );
    } else if (node is UnknownNode) {
      final safeText = node.rawJson['text'] as String?;
      return Padding(
        padding: const EdgeInsets.only(bottom: 16.0),
        child: Text(
          safeText ?? '[Unknown Content]',
          style: TextStyle(
            fontStyle: FontStyle.italic,
            color: readerTheme.secondaryTextColor,
          ),
        ),
      );
    }
    return const SizedBox.shrink();
  }

  Widget _buildPdfMode(
    BookEntity book,
    ReaderSettings settings,
    ReaderThemeData readerTheme,
  ) {
    _initialPdfPage ??= book.originalPdfPage;

    return FutureBuilder<String?>(
      future: _getPdfPath(book),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (!snapshot.hasData || snapshot.data == null) {
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.error_outline, size: 48, color: Colors.red),
                const SizedBox(height: 16),
                const Text('Source PDF file is missing.'),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () => context.pop(),
                  child: const Text('Return to Library'),
                ),
              ],
            ),
          );
        }

        final isDark = Theme.of(context).brightness == Brightness.dark;
        return Container(
          color: isDark ? const Color(0xFF141413) : const Color(0xFF2C2B29),
          child: PdfFlipBook.file(
            snapshot.data!,
            key: ValueKey('pdf_${book.id}_${settings.themeName}'),
            controller: _pdfPageFlipController,
            spreadMode: PageSpreadMode.auto,
            colorFilter: _getColorFilterForTheme(settings.themeName),
            paperColor: _getPaperColorForTheme(settings.themeName),
            onLoaded: (count) {
              if (mounted) {
                setState(() {
                  _pdfPageCount = count;
                });
                if (book.pageCount != count) {
                  ref
                      .read(booksDaoProvider)
                      .updateBook(book.copyWith(pageCount: drift.Value(count)));
                }
                if (_initialPdfPage != null && _initialPdfPage! > 1) {
                  WidgetsBinding.instance.addPostFrameCallback((_) {
                    if (mounted && _pdfPageFlipController.isAttached) {
                      _pdfPageFlipController.jumpTo(
                        (_initialPdfPage! - 1).clamp(0, count - 1),
                      );
                    }
                  });
                }
              }
            },
            onPageChanged: (pageIndex) {
              final newPage = pageIndex + 1;
              if (newPage != _currentPdfPage) {
                setState(() {
                  _currentPdfPage = newPage;
                });
                _onPdfPageChanged(newPage, book);
              }
            },
            onCenterTap: () {
              setState(() {
                _showToolbar = !_showToolbar;
              });
            },
          ),
        );
      },
    );
  }

  Future<String?> _getPdfPath(BookEntity book) async {
    final file = await ref
        .read(fileStorageServiceProvider)
        .getFileFromRelativePath(book.originalRelativePath);
    if (await file.exists()) {
      return file.path;
    }
    return null;
  }

  void _showSettingsPanel() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      elevation: 0,
      builder: (context) {
        return ClipRRect(
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          child: BackdropFilter(
            filter: ui.ImageFilter.blur(sigmaX: 20, sigmaY: 20),
            child: Container(
              decoration: BoxDecoration(
                color: isDark
                    ? const Color(0xFF181817).withValues(alpha: 0.75)
                    : Colors.white.withValues(alpha: 0.85),
                border: Border(
                  top: BorderSide(
                    color: Theme.of(context).colorScheme.outline
                        .withValues(alpha: isDark ? 0.2 : 0.4),
                    width: 0.5,
                  ),
                ),
              ),
              child: Consumer(
                builder: (context, ref, child) {
                  final settingsAsync = ref.watch(readerSettingsProvider);
                  if (!settingsAsync.hasValue) {
                    return const SizedBox(
                      height: 200,
                      child: Center(child: CircularProgressIndicator()),
                    );
                  }
                  final settings = settingsAsync.value!;

                  Widget buildSwatch(String name, String label) {
                    final themeData = ReaderThemeData.getTheme(name);
                    final isSelected = settings.themeName == name;
                    return GestureDetector(
                      onTap: () => ref
                          .read(readerSettingsProvider.notifier)
                          .updateTheme(name),
                      child: SizedBox(
                        width: 64,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 48,
                              height: 48,
                              decoration: BoxDecoration(
                                color: themeData.backgroundColor,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: isSelected
                                      ? Theme.of(context).colorScheme.primary
                                      : themeData.dividerColor,
                                  width: isSelected ? 2 : 1,
                                ),
                              ),
                              child: Center(
                                child: Text(
                                  'Aa',
                                  style: TextStyle(
                                    color: themeData.textColor,
                                    fontSize: 16,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              label,
                              style: Theme.of(context).textTheme.bodySmall
                                  ?.copyWith(
                                    fontWeight: isSelected
                                        ? FontWeight.bold
                                        : FontWeight.normal,
                                  ),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      ),
                    );
                  }

                  return Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 720),
                      child: Padding(
                        padding: EdgeInsets.only(
                          bottom: MediaQuery.of(context).padding.bottom + 24.0,
                          top: 24,
                          left: 24,
                          right: 24,
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Center(
                              child: Container(
                                width: 40,
                                height: 4,
                                decoration: BoxDecoration(
                                  color: Theme.of(context)
                                      .colorScheme
                                      .onSurfaceVariant
                                      .withValues(alpha: 0.4),
                                  borderRadius: BorderRadius.circular(2),
                                ),
                              ),
                            ),
                            const SizedBox(height: 24),

                            Text(
                              'Appearance',
                              style: Theme.of(context).textTheme.titleMedium
                                  ?.copyWith(fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 16),

                            SingleChildScrollView(
                              scrollDirection: Axis.horizontal,
                              child: Row(
                                children: [
                                  buildSwatch('classic', 'Classic'),
                                  const SizedBox(width: 8),
                                  buildSwatch('sepia', 'Sepia'),
                                  const SizedBox(width: 8),
                                  buildSwatch('sage', 'Sage'),
                                  const SizedBox(width: 8),
                                  buildSwatch('mist', 'Mist'),
                                  const SizedBox(width: 8),
                                  buildSwatch('dark', 'Dark'),
                                  const SizedBox(width: 8),
                                  buildSwatch('amoled', 'AMOLED'),
                                ],
                              ),
                            ),

                            const SizedBox(height: 32),
                            Text(
                              'Typography',
                              style: Theme.of(context).textTheme.titleMedium
                                  ?.copyWith(fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 16),

                            Row(
                              children: [
                                const Icon(Icons.format_size, size: 20),
                                const SizedBox(width: 16),
                                IconButton(
                                  icon: const Icon(Icons.remove),
                                  onPressed: settings.fontSize > 12.0
                                      ? () {
                                          ref
                                              .read(
                                                readerSettingsProvider.notifier,
                                              )
                                              .updateFontSize(
                                                (settings.fontSize - 2.0).clamp(
                                                  12.0,
                                                  32.0,
                                                ),
                                              );
                                        }
                                      : null,
                                ),
                                Expanded(
                                  child: Text(
                                    '${settings.fontSize.toInt()}',
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                                IconButton(
                                  icon: const Icon(Icons.add),
                                  onPressed: settings.fontSize < 32.0
                                      ? () {
                                          ref
                                              .read(
                                                readerSettingsProvider.notifier,
                                              )
                                              .updateFontSize(
                                                (settings.fontSize + 2.0).clamp(
                                                  12.0,
                                                  32.0,
                                                ),
                                              );
                                        }
                                      : null,
                                ),
                                const SizedBox(width: 16),
                                const Icon(Icons.format_size, size: 28),
                              ],
                            ),

                            const SizedBox(height: 16),
                            Row(
                              children: [
                                const Icon(Icons.format_line_spacing, size: 20),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: SliderTheme(
                                    data: SliderTheme.of(context).copyWith(
                                      trackHeight: 4,
                                      thumbShape: const RoundSliderThumbShape(
                                        enabledThumbRadius: 8,
                                      ),
                                      overlayShape:
                                          const RoundSliderOverlayShape(
                                            overlayRadius: 16,
                                          ),
                                      activeTrackColor: Theme.of(context)
                                          .colorScheme
                                          .primary,
                                    ),
                                    child: Slider(
                                      value: settings.lineHeight,
                                      min: 1.2,
                                      max: 2.2,
                                      divisions: 5,
                                      onChanged: (val) {
                                        ref
                                            .read(
                                              readerSettingsProvider.notifier,
                                            )
                                            .updateLineHeight(val);
                                      },
                                    ),
                                  ),
                                ),
                              ],
                            ),

                            const SizedBox(height: 32),
                            SizedBox(
                              width: double.infinity,
                              child: OutlinedButton(
                                onPressed: () {
                                  ref
                                      .read(readerSettingsProvider.notifier)
                                      .reset();
                                },
                                child: const Text('Reset reading appearance'),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildErrorState(String message) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.error_outline, size: 48, color: Colors.red),
          const SizedBox(height: 16),
          Text(message),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: () {
              if (mounted && Navigator.of(context).canPop()) {
                Navigator.of(context).pop();
              }
            },
            child: const Text('Return to Library'),
          ),
        ],
      ),
    );
  }
}

class _PremiumLoadingScreen extends StatelessWidget {
  const _PremiumLoadingScreen();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
          color: theme.colorScheme.surface,
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                      Icons.auto_stories_rounded,
                      size: 64,
                      color: theme.colorScheme.primary,
                    )
                    .animate(
                      onPlay: (controller) => controller.repeat(reverse: true),
                    )
                    .scaleXY(
                      begin: 0.9,
                      end: 1.1,
                      duration: 1500.ms,
                      curve: Curves.easeInOutSine,
                    )
                    .shimmer(
                      duration: 2000.ms,
                      color: theme.colorScheme.primary.withValues(alpha: 0.5),
                    ),
                const SizedBox(height: 24),
                Text(
                      'Opening Folio',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                        letterSpacing: 2.0,
                        color: theme.colorScheme.onSurface.withValues(
                          alpha: 0.7,
                        ),
                      ),
                    )
                    .animate(onPlay: (controller) => controller.repeat())
                    .shimmer(
                      duration: 2000.ms,
                      color: theme.colorScheme.primary.withValues(alpha: 0.8),
                    ),
              ],
            ),
          ),
        )
        .animate()
        .fadeIn(duration: 400.ms)
        .scale(
          begin: const Offset(0.95, 0.95),
          end: const Offset(1, 1),
          duration: 600.ms,
          curve: Curves.easeOutCubic,
        );
  }
}
