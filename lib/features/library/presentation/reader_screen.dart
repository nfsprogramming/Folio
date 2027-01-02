import 'dart:ui' as ui;
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:page_flip_view/pdf.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../../core/database/app_database.dart';
import '../domain/book_repository.dart';
import '../../../core/database/daos/books_dao.dart';
import '../domain/document_model.dart';
import '../domain/document_node.dart';
import '../domain/extraction/extraction_pipeline.dart';

import 'dart:async';
import 'dart:convert';

import 'package:drift/drift.dart' as drift;

import '../domain/bookmarks_repository.dart';
import '../domain/reflow/reflow_paginator.dart';
import '../../../core/theme/folio_theme.dart';
import '../../../core/theme/folio_ui.dart';
import 'reading_style.dart';
import '../domain/reflow/tidy.dart';
import '../../../core/platform/folio_native.dart';
import 'reflow_view.dart';

export 'reading_style.dart';

// Document Provider for the Reader
final documentModelProvider = FutureProvider.autoDispose.family<DocumentModel?, String>((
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
      final doc = DocumentModel.fromJson(jsonDecode(content));
      // Version 1 files have reversed text and must be rebuilt.
      if (doc.metadata.schemaVersion < 2) return null;
      return DocumentModel(
        metadata: doc.metadata,
        chapters: [
          for (final c in doc.chapters)
            Chapter(
                id: c.id, title: c.title, nodes: tidyNodes(c.nodes), startPage: c.startPage, endPage: c.endPage),
        ],
      );
    }
  } catch (e) {
    // Return null if fails
  }
  return null;
});

class ReaderScreen extends ConsumerStatefulWidget {
  final String bookId;

  const ReaderScreen({super.key, required this.bookId});

  @override
  ConsumerState<ReaderScreen> createState() => _ReaderScreenState();
}

class _ReaderScreenState extends ConsumerState<ReaderScreen> {
  late final BooksDao _booksDao;
  bool _showToolbar = true;
  final PageFlipController _pdfPageFlipController = PageFlipController();
  final ReflowController _reflow = ReflowController();

  bool _bookOpenedTracked = false;
  int? _initialPdfPage;
  Future<String?>? _pdfPathFuture;
  Timer? _pdfPageSaveTimer;
  int? _pendingPdfPage;
  int _currentPdfPage = 1;
  int _pdfPageCount = 1;

  Timer? _reflowSaveTimer;

  // Search State
  bool _isSearching = false;
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();
  String _searchQuery = '';
  Timer? _searchDebouncer;

  // Reflow Search State
  List<ReadingPosition> _matches = [];
  int _currentMatchIndex = 0;

  @override
  void initState() {
    super.initState();
    _booksDao = ref.read(booksDaoProvider);
    // The volume keys turn pages for as long as the book is open.
    FolioNative.volumeKeys((forward) {
      if (!mounted) return;
      if (ref.read(bookByIdProvider(widget.bookId)).value?.preferredReadingMode == 'original') {
        forward ? _pdfPageFlipController.next() : _pdfPageFlipController.previous();
      } else {
        _reflow.turn(forward: forward);
      }
    });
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
            .patchBook(book.id, BooksTableCompanion(originalPdfPage: drift.Value(_pendingPdfPage!), readingProgress: drift.Value(progress)));
      }
    });
  }

  /// Saves the exact place, shortly after the reader stops turning pages.
  void _saveReflowPlace() {
    if (!mounted) return;
    setState(() {});
    _reflowSaveTimer?.cancel();
    _reflowSaveTimer = Timer(const Duration(milliseconds: 500), _writeReflowPlace);
  }

  void _writeReflowPlace() {
    final anchor = _reflow.anchor;
    if (anchor == null || _reflow.pages.isEmpty) return;
    final source = _reflow.nodes[anchor.node].sourcePageNumber;
    _booksDao.patchBook(
      widget.bookId,
      BooksTableCompanion(
        reflowPositionNodeId: drift.Value(_reflow.savedPlace),
        originalPdfPage: source == null ? const drift.Value.absent() : drift.Value(source),
        readingProgress: drift.Value(((_reflow.page + 1) / _reflow.pages.length).clamp(0.0, 1.0)),
      ),
    );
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
          _matches = [];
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
    final q = query.toLowerCase();
    final matches = <ReadingPosition>[];
    for (var i = 0; i < _reflow.nodes.length; i++) {
      final text = textOf(_reflow.nodes[i]).toLowerCase();
      for (var at = text.indexOf(q); at >= 0; at = text.indexOf(q, at + q.length)) {
        matches.add((node: i, offset: at));
      }
    }
    setState(() {
      _matches = matches;
      _currentMatchIndex = 0;
    });
    _showMatch(0);
  }

  void _showMatch(int index) {
    if (_matches.isEmpty) return;
    setState(() => _currentMatchIndex = index % _matches.length);
    _reflow.jumpTo(_matches[_currentMatchIndex]);
    _saveReflowPlace();
  }

  void _nextMatch() => _showMatch(_currentMatchIndex + 1);

  void _previousMatch() => _showMatch(_currentMatchIndex - 1 + _matches.length);

  /// Night themes dim the printed page; the rest only tint the paper.
  ColorFilter? _getColorFilterForTheme(String themeName) {
    if (themeName == 'amoled') return PdfFlipBook.nightMode;
    if (ReaderThemeData.getTheme(themeName).isDark) return PdfFlipBook.dim;
    return themeName == 'sepia' ? PdfFlipBook.sepia : null;
  }

  Color _getPaperColorForTheme(String themeName) {
    if (themeName == 'amoled') return PdfFlipBook.nightPaper;
    if (ReaderThemeData.getTheme(themeName).isDark) return PdfFlipBook.dimPaper;
    if (themeName == 'sepia') return PdfFlipBook.sepiaPaper;
    return themeName == 'classic' ? Colors.white : ReaderThemeData.getTheme(themeName).backgroundColor;
  }

  @override
  void dispose() {
    FolioNative.volumeKeys(null);
    // Leaving quickly must not lose the last page turned.
    if (_reflowSaveTimer?.isActive ?? false) {
      _reflowSaveTimer!.cancel();
      _writeReflowPlace();
    }
    _reflow.dispose();
    _pdfPageSaveTimer?.cancel();
    _searchDebouncer?.cancel();
    _searchController.dispose();
    _searchFocusNode.dispose();
    _pdfPageFlipController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bookAsync = ref.watch(bookByIdProvider(widget.bookId));
    final settingsAsync = ref.watch(readerSettingsProvider);

    return Scaffold(
      resizeToAvoidBottomInset: false,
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
                    .patchBook(book.id, BooksTableCompanion(lastOpenedAt: drift.Value(DateTime.now())));
              }
            });
          }

          return settingsAsync.when(
            data: (settings) {
              final mode = book.preferredReadingMode;
              final readerTheme = ReaderThemeData.getTheme(settings.themeName);

              return AnnotatedRegion<SystemUiOverlayStyle>(
                value: mode != 'reflow' || readerTheme.isDark ? lightStatusIcons : darkStatusIcons,
                child: Container(
                    color: mode == 'reflow'
                        ? readerTheme.backgroundColor
                        : (Theme.of(context).brightness == Brightness.dark
                              ? const Color(0xFF141413)
                              : const Color(0xFF2C2B29)),
                    child: SafeArea(
                      top: mode != 'reflow',
                      bottom: mode != 'reflow',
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
                            top: _showToolbar ? 0 : -160,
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
                _matches.isEmpty
                    ? '0 of 0'
                    : '${_currentMatchIndex + 1} of ${_matches.length}',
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
              final locationId = isOriginal ? 'pdf_$_currentPdfPage' : _reflow.savedPlace;

              final isBookmarkedAsync = ref.watch(
                bookBookmarksProvider(book.id),
              );
              return isBookmarkedAsync.when(
                data: (bookmarks) {
                  // A reflow bookmark counts when its text is on this page.
                  final saved = bookmarks.where((b) => isOriginal
                      ? b.locationId == locationId || b.locationId == _currentPdfPage.toString()
                      : b.readerMode == 'reflow' && _reflow.shows(b.locationId)).toList();
                  final isBookmarked = saved.isNotEmpty;
                  return IconButton(
                    icon: Icon(
                      isBookmarked ? Icons.bookmark : Icons.bookmark_border,
                    ),
                    tooltip: isBookmarked ? 'Remove Bookmark' : 'Add Bookmark',
                    onPressed: () async {
                      final repo = ref.read(bookmarksRepositoryProvider);
                      if (isBookmarked) {
                        for (final b in saved) {
                          await repo.removeBookmark(book.id, b.locationId);
                        }
                      } else {
                        String? excerpt = isOriginal ? null : _reflow.excerpt;
                        if (excerpt != null && excerpt.length > 100) {
                          excerpt = '${excerpt.substring(0, 100)}...';
                        }
                        final label = isOriginal ? 'Page $_currentPdfPage' : 'Page ${_reflow.page + 1}';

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
                  final hasHeadings = doc.chapters.expand((c) => c.nodes).any(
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
          if (!book.originalRelativePath.toLowerCase().endsWith('.epub'))
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert),
            tooltip: 'More Options',
            onSelected: (value) async {
              if (value == 'toggle_mode') {
                final isOriginal = book.preferredReadingMode == 'original';
                final newMode = isOriginal ? 'reflow' : 'original';
                await ref
                    .read(booksDaoProvider)
                    .patchBook(book.id, BooksTableCompanion(preferredReadingMode: drift.Value(newMode)));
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
            color: FolioUi.panel(context).withValues(alpha: 0.92),
            border: Border(
              bottom: BorderSide(
                color: theme.colorScheme.outline.withValues(
                  alpha: isDark ? 0.2 : 0.4,
                ),
                width: 0.5,
              ),
            ),
          ),
          padding: EdgeInsets.fromLTRB(
              8, 8 + (book.preferredReadingMode == 'reflow' ? MediaQuery.paddingOf(context).top : 0), 8, 8),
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
    for (final node in doc.chapters.expand((c) => c.nodes)) {
      if (node is HeadingNode && inContents(node.text, book.title)) {
        headings.add({'index': index, 'node': node});
      }
      index++;
    }

    if (headings.isEmpty) return;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: FolioUi.panel(context),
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
                    Text('Contents', style: FolioUi.heading(context)),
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
                      contentPadding: const EdgeInsets.symmetric(horizontal: 24),
                      title: Text(
                        node.text,
                        style: FolioUi.body(context).copyWith(
                          fontSize: 15,
                          fontWeight: isChapterTitle(node.text) ? FontWeight.w600 : FontWeight.w400,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      onTap: () {
                        Navigator.of(context).pop();
                        if (book.preferredReadingMode == 'reflow') {
                          final i = _reflow.nodes.indexWhere((n) => n.id == node.id);
                          if (i >= 0) {
                            _reflow.jumpTo((node: i, offset: 0));
                            _saveReflowPlace();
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
                var targetPdfPage = 1;
                final anchor = _reflow.anchor;
                if (anchor != null && _reflow.pages.isNotEmpty) {
                  final ratio = (_reflow.page + 1) / _reflow.pages.length;
                  targetPdfPage = _reflow.nodes[anchor.node].sourcePageNumber ??
                      math.max(1, (_pdfPageCount * ratio).round());
                }
                _reflowSaveTimer?.cancel();
                _reflow.forget();
                _currentPdfPage = targetPdfPage;
                _initialPdfPage = targetPdfPage;
                await ref
                    .read(booksDaoProvider)
                    .patchBook(book.id, BooksTableCompanion(preferredReadingMode: const drift.Value('original'), originalPdfPage: drift.Value(targetPdfPage)));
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
                // The reflow view opens at the PDF page last read.
                _pdfPageSaveTimer?.cancel();
                await ref
                    .read(booksDaoProvider)
                    .patchBook(book.id, BooksTableCompanion(preferredReadingMode: const drift.Value('reflow'), originalPdfPage: drift.Value(_currentPdfPage)));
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
      final totalReflowPages = math.max(1, _reflow.pages.length);
      final current = _reflow.page + 1;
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
                'Page $current of $totalReflowPages',
                style: theme.textTheme.labelMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              book.originalRelativePath.toLowerCase().endsWith('.epub')
                  ? const SizedBox(width: 48)
                  : _buildModeSwitcher(book),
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
                    activeTrackColor: FolioTheme.coral,
                    inactiveTrackColor: theme.colorScheme.onSurface.withValues(
                      alpha: 0.1,
                    ),
                    thumbColor: FolioTheme.coral,
                  ),
                  child: Slider(
                    value: current.toDouble().clamp(1.0, totalReflowPages.toDouble()),
                    min: 1.0,
                    max: totalReflowPages.toDouble(),
                    onChanged: (value) {
                      _reflow.jumpToPage(value.round() - 1);
                      setState(() {});
                    },
                    onChangeEnd: (_) => _saveReflowPlace(),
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
              book.originalRelativePath.toLowerCase().endsWith('.epub')
                  ? const SizedBox(width: 48)
                  : _buildModeSwitcher(book),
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
                    activeTrackColor: FolioTheme.coral,
                    inactiveTrackColor: theme.colorScheme.onSurface.withValues(
                      alpha: 0.1,
                    ),
                    thumbColor: FolioTheme.coral,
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
                    color: FolioUi.panel(context).withValues(alpha: 0.94),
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

  bool _rebuilding = false;

  Widget _rebuildButton(String bookId, ReaderThemeData readerTheme) {
    return TextButton(
      style: TextButton.styleFrom(foregroundColor: readerTheme.textColor),
      onPressed: _rebuilding
          ? null
          : () async {
              setState(() => _rebuilding = true);
              final container = ProviderScope.containerOf(context, listen: false);
              try {
                await container.read(extractionPipelineProvider).processBook(bookId);
                container.invalidate(documentModelProvider(bookId));
              } finally {
                if (mounted) setState(() => _rebuilding = false);
              }
            },
      child: Text(_rebuilding ? 'Rebuilding…' : 'Rebuild reflow text'),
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
            Text('Extraction in progress or pending.', style: TextStyle(color: readerTheme.textColor)),
            _rebuildButton(book.id, readerTheme),
const SizedBox(height: 16),
            FilledButton(
              onPressed: () {
                ref
                    .read(booksDaoProvider)
                    .patchBook(book.id, BooksTableCompanion(preferredReadingMode: const drift.Value('original')));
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
                Text('No reflow content available for this document.', style: TextStyle(color: readerTheme.textColor)),
            _rebuildButton(book.id, readerTheme),
const SizedBox(height: 16),
                FilledButton(
                  onPressed: () {
                    ref
                        .read(booksDaoProvider)
                        .patchBook(book.id, BooksTableCompanion(preferredReadingMode: const drift.Value('original')));
                  },
                  child: const Text('Read Original PDF'),
                ),
              ],
            ),
          );
        }

        return ReflowView(
          bookId: book.id,
          doc: doc,
          settings: settings,
          controller: _reflow,
          savedPlace: book.reflowPositionNodeId,
          originalPage: book.originalPdfPage,
          query: _isSearching ? _searchQuery : '',
          match: _matches.isEmpty ? null : _matches[_currentMatchIndex % _matches.length],
          onPlaceChanged: _saveReflowPlace,
          onCenterTap: () => setState(() => _showToolbar = !_showToolbar),
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, st) => Center(child: Text('Failed to load document: $e')),
    );
  }

  Widget _buildPdfMode(
    BookEntity book,
    ReaderSettings settings,
    ReaderThemeData readerTheme,
  ) {
    _initialPdfPage ??= book.originalPdfPage;

    return FutureBuilder<String?>(
      future: _pdfPathFuture ??= _getPdfPath(book),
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
                      .patchBook(book.id, BooksTableCompanion(pageCount: drift.Value(count)));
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
    if (file.path.toLowerCase().endsWith('.pdf') && await file.exists()) {
      return file.path;
    }
    return null;
  }

  void _showSettingsPanel() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: FolioUi.bg(context),
      showDragHandle: true,
      constraints: const BoxConstraints(maxWidth: 560),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(FolioUi.cardRadius)),
      ),
      builder: (context) => ConstrainedBox(
        constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.75),
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(
              FolioUi.margin, 0, FolioUi.margin, FolioUi.margin + MediaQuery.paddingOf(context).bottom),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Reading style', style: FolioUi.heading(context)),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(FolioUi.margin),
                decoration: FolioUi.card(context),
                child: const ReadingStylePanel(),
              ),
            ],
          ),
        ),
      ),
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
