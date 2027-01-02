import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:go_router/go_router.dart';

import '../../../core/widgets/liquid.dart';
import '../../../core/widgets/smooth.dart';
import '../../../core/database/app_database.dart';
import '../../../core/theme/folio_theme.dart';
import '../../../core/theme/folio_ui.dart';
import '../../../core/widgets/book_cover.dart';
import '../domain/book_repository.dart';
import 'collections_ui.dart';

enum LibraryFilter { all, reading, finished, unread }

enum ViewLayout { grid, list }

class LibraryScreen extends ConsumerStatefulWidget {
  const LibraryScreen({super.key});

  @override
  ConsumerState<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends ConsumerState<LibraryScreen> {
  LibraryFilter _currentFilter = LibraryFilter.all;
  ViewLayout _viewLayout = ViewLayout.grid;
  String? _collection;

  void _importDocument() {
    context.push('/import');
  }

  List<BookEntity> _filterBooks(List<BookEntity> books) {
    final members = ref.watch(collectionsProvider)[_collection];
    var list = members == null ? books : books.where((b) => members.contains(b.id)).toList();

    // Filter status
    switch (_currentFilter) {
      case LibraryFilter.reading:
        list = list
            .where((b) => b.readingProgress > 0 && b.readingProgress < 1.0)
            .toList();
        break;
      case LibraryFilter.finished:
        list = list.where((b) => b.readingProgress >= 1.0).toList();
        break;
      case LibraryFilter.unread:
        list = list.where((b) => b.readingProgress == 0).toList();
        break;
      case LibraryFilter.all:
        break;
    }

    return list;
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final inkColor = isDark ? FolioTheme.darkInk : FolioTheme.lightInk;
    final mutedColor = isDark ? FolioTheme.darkMuted : FolioTheme.lightMuted;
    final panelColor = isDark ? FolioTheme.darkPanel : FolioTheme.lightPanel;
    final lineColor = isDark ? FolioTheme.darkLine : FolioTheme.lightLine;

    final booksAsync = ref.watch(allBooksProvider);

    return Scaffold(
      backgroundColor: isDark ? FolioTheme.darkBg : FolioTheme.lightBg,
      body: booksAsync.when(
        data: (allBooks) {
          final books = _filterBooks(allBooks);

          return CustomScrollView(
            slivers: [
              // Header
              SliverToBoxAdapter(
                child: SafeArea(
                  bottom: false,
                  child: Padding(
                    padding: const EdgeInsets.only(
                      left: 18,
                      right: 18,
                      top: 12,
                      bottom: 8,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            'Library',
                            style: GoogleFonts.literata(
                              color: inkColor,
                              fontSize: 27,
                              fontWeight: FontWeight.w700,
                              letterSpacing: -0.6,
                            ),
                          ),
                        ),
                        ElevatedButton.icon(
                          onPressed: _importDocument,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: FolioTheme.coral,
                            foregroundColor: Colors.white,
                            elevation: 0,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 10,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(999),
                            ),
                          ),
                          icon: const Icon(Icons.add, size: 18),
                          label: Text(
                            'Add PDF',
                            style: GoogleFonts.plusJakartaSans(
                              fontWeight: FontWeight.w700,
                              fontSize: 14,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              // Filter Tabs
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: FolioUi.margin, vertical: 8),
                  child: LiquidTabs(
                    labels: const ['All', 'Reading', 'Finished', 'Unread'],
                    index: _currentFilter.index,
                    onChanged: (i) => setState(() => _currentFilter = LibraryFilter.values[i]),
                  ),
                ),
              ),

              if (allBooks.isNotEmpty)
                SliverToBoxAdapter(
                  child: CollectionChips(
                    selected: _collection,
                    onSelected: (name) => setState(() => _collection = name),
                  ),
                ),

              // Search Bar & Grid/List View Toggle
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 6,
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        // One search for everything: it opens the search
                        // screen, which looks on this phone and online.
                        child: Pressable(
                          child: Material(
                              color: panelColor,
                              borderRadius: BorderRadius.circular(999),
                              child: InkWell(
                                borderRadius: BorderRadius.circular(999),
                                onTap: () => context.push('/discover'),
                                child: SizedBox(
                                  height: 46,
                                  child: Row(children: [
                                    const SizedBox(width: 16),
                                    Icon(Icons.search_rounded, color: mutedColor, size: 20),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Text(
                                        'Search your books and free books',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: GoogleFonts.plusJakartaSans(color: mutedColor, fontSize: 14),
                                      ),
                                    ),
                                  ]),
                                ),
                              ),
                            ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      IconButton(
                        onPressed: () {
                          setState(() {
                            _viewLayout = _viewLayout == ViewLayout.grid
                                ? ViewLayout.list
                                : ViewLayout.grid;
                          });
                        },
                        style: IconButton.styleFrom(
                          backgroundColor: panelColor,
                          padding: const EdgeInsets.all(10),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        icon: Icon(
                          _viewLayout == ViewLayout.grid
                              ? Icons.view_list_rounded
                              : Icons.grid_view_rounded,
                          color: inkColor,
                          size: 20,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Book List or Empty State
              if (allBooks.isEmpty)
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.all(32),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        vertical: 40,
                        horizontal: 24,
                      ),
                      decoration: BoxDecoration(
                        color: panelColor,
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(
                          color: lineColor.withValues(alpha: 0.5),
                        ),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            width: 64,
                            height: 64,
                            decoration: BoxDecoration(
                              color: FolioTheme.coral.withValues(alpha: 0.12),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.auto_stories_rounded,
                              size: 32,
                              color: FolioTheme.coral,
                            ),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'Your reading space starts here.',
                            textAlign: TextAlign.center,
                            style: GoogleFonts.literata(
                              color: inkColor,
                              fontSize: 20,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Import your first PDF document to begin reading with typography designed for focus.',
                            textAlign: TextAlign.center,
                            style: GoogleFonts.plusJakartaSans(
                              color: mutedColor,
                              fontSize: 13,
                              height: 1.4,
                            ),
                          ),
                          const SizedBox(height: 20),
                          ElevatedButton.icon(
                            onPressed: _importDocument,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: FolioTheme.coral,
                              foregroundColor: Colors.white,
                              elevation: 0,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 24,
                                vertical: 12,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(999),
                              ),
                            ),
                            icon: const Icon(Icons.add, size: 18),
                            label: const Text('Add Document'),
                          ),
                        ],
                      ),
                    ),
                  ),
                )
              else if (books.isEmpty)
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.all(40),
                    child: Center(
                      child: Text(
                        'No books match your current filter.',
                        style: GoogleFonts.plusJakartaSans(
                          color: mutedColor,
                          fontSize: 14,
                        ),
                      ),
                    ),
                  ),
                )
              else if (_viewLayout == ViewLayout.grid)
                SliverPadding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 12,
                  ),
                  sliver: SliverGrid(
                    gridDelegate:
                        const SliverGridDelegateWithMaxCrossAxisExtent(
                          maxCrossAxisExtent: 180,
                          mainAxisSpacing: 22,
                          crossAxisSpacing: 16,
                          childAspectRatio: 0.56,
                        ),
                    delegate: SliverChildBuilderDelegate((context, index) {
                      final book = books[index];
                      return GestureDetector(
                        onLongPress: () => showBookCollections(context, book.id, book.title),
                        child: _buildGridBookCard(book, inkColor, mutedColor),
                      );
                    }, childCount: books.length),
                  ),
                )
              else
                SliverPadding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 10,
                  ),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate((context, index) {
                      final book = books[index];
                      return GestureDetector(
                        onLongPress: () => showBookCollections(context, book.id, book.title),
                        child: _buildListBookRow(book, inkColor, mutedColor, panelColor, lineColor),
                      );
                    }, childCount: books.length),
                  ),
                ),

              const SliverToBoxAdapter(child: SizedBox(height: FolioUi.bottomSpace)),
            ],
          );
        },
        loading: () => const Center(child: BookLoader()),
        error: (err, stack) => Center(child: Text('Error: $err')),
      ),
    );
  }

  Widget _buildGridBookCard(BookEntity book, Color inkColor, Color mutedColor) {
    final progress = book.readingProgress.clamp(0.0, 1.0);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Stack(
            children: [
              BookCoverWidget(
                bookId: book.id,
                title: book.title,
                author: book.originalFileName,
                showDetails: false,
                onTap: () => context.push('/reader/${book.id}'),
              ),
              Positioned(top: 6, right: 6, child: _buildHeartButton(book)),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Text(
          book.title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: GoogleFonts.literata(
            color: inkColor,
            fontSize: 14,
            fontWeight: FontWeight.w700,
          ),
        ),
        Text(
          authorLabel(book.originalFileName),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: GoogleFonts.plusJakartaSans(color: mutedColor, fontSize: 12),
        ),
        if (progress > 0) ...[
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(2),
            child: LinearProgressIndicator(
              value: progress,
              backgroundColor: mutedColor.withValues(alpha: 0.15),
              valueColor: const AlwaysStoppedAnimation(FolioTheme.coral),
              minHeight: 3.5,
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildListBookRow(
    BookEntity book,
    Color inkColor,
    Color mutedColor,
    Color panelColor,
    Color lineColor,
  ) {
    final progress = book.readingProgress.clamp(0.0, 1.0);
    final pct = (progress * 100).round();

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: panelColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: lineColor.withValues(alpha: 0.6)),
      ),
      child: Row(
        children: [
          BookCoverWidget(
            bookId: book.id,
            title: book.title,
            author: book.originalFileName,
            width: 54,
            height: 81,
            showDetails: false,
            onTap: () => context.push('/reader/${book.id}'),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: InkWell(
              onTap: () => context.push('/reader/${book.id}'),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    book.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.literata(
                      color: inkColor,
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    authorLabel(book.originalFileName),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.plusJakartaSans(
                      color: mutedColor,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(2),
                          child: LinearProgressIndicator(
                            value: progress,
                            backgroundColor: mutedColor.withValues(alpha: 0.15),
                            valueColor: const AlwaysStoppedAnimation(
                              FolioTheme.coral,
                            ),
                            minHeight: 4,
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Text(
                        '$pct%',
                        style: GoogleFonts.plusJakartaSans(
                          color: mutedColor,
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 8),
          _buildHeartButton(book),
        ],
      ),
    );
  }

  Widget _buildHeartButton(BookEntity book) => HeartButton(
        on: book.isFavorite,
        onTap: () => ref.read(bookRepositoryProvider).toggleFavorite(book.id, !book.isFavorite),
      );
}
