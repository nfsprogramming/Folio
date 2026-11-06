import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:go_router/go_router.dart';

import '../../core/database/app_database.dart';
import '../../core/theme/folio_theme.dart';
import '../../core/widgets/book_cover.dart';
import '../library/domain/book_repository.dart';

enum FavoritesFilter { all, reading, finished }

enum ViewLayout { grid, list }

class FavoritesScreen extends ConsumerStatefulWidget {
  final bool isStandalone;

  const FavoritesScreen({super.key, this.isStandalone = false});

  @override
  ConsumerState<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends ConsumerState<FavoritesScreen> {
  FavoritesFilter _currentFilter = FavoritesFilter.all;
  ViewLayout _viewLayout = ViewLayout.grid;
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<BookEntity> _filterFavorites(List<BookEntity> allBooks) {
    var list = allBooks.where((b) => b.isFavorite).toList();

    switch (_currentFilter) {
      case FavoritesFilter.reading:
        list = list
            .where((b) => b.readingProgress > 0 && b.readingProgress < 1.0)
            .toList();
        break;
      case FavoritesFilter.finished:
        list = list.where((b) => b.readingProgress >= 1.0).toList();
        break;
      case FavoritesFilter.all:
        break;
    }

    if (_searchQuery.trim().isNotEmpty) {
      final q = _searchQuery.trim().toLowerCase();
      list = list
          .where(
            (b) =>
                b.title.toLowerCase().contains(q) ||
                b.originalFileName.toLowerCase().contains(q),
          )
          .toList();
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
          final totalSaved = allBooks.where((b) => b.isFavorite).length;
          final favoriteBooks = _filterFavorites(allBooks);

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
                            'Favorites',
                            style: GoogleFonts.literata(
                              color: inkColor,
                              fontSize: 27,
                              fontWeight: FontWeight.w700,
                              letterSpacing: -0.6,
                            ),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: panelColor,
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(
                              color: lineColor.withValues(alpha: 0.5),
                            ),
                          ),
                          child: Text(
                            '$totalSaved saved',
                            style: GoogleFonts.plusJakartaSans(
                              color: mutedColor,
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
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
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 8,
                  ),
                  child: Row(
                    children: [
                      _buildTab(
                        'All',
                        FavoritesFilter.all,
                        isDark,
                        panelColor,
                        inkColor,
                        mutedColor,
                      ),
                      _buildTab(
                        'Reading',
                        FavoritesFilter.reading,
                        isDark,
                        panelColor,
                        inkColor,
                        mutedColor,
                      ),
                      _buildTab(
                        'Finished',
                        FavoritesFilter.finished,
                        isDark,
                        panelColor,
                        inkColor,
                        mutedColor,
                      ),
                    ],
                  ),
                ),
              ),

              // Search & Toggle
              if (totalSaved > 0)
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 18,
                      vertical: 6,
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Container(
                            height: 44,
                            decoration: BoxDecoration(
                              color: panelColor,
                              borderRadius: BorderRadius.circular(999),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.04),
                                  offset: const Offset(0, 2),
                                  blurRadius: 8,
                                ),
                              ],
                            ),
                            child: TextField(
                              controller: _searchController,
                              onChanged: (val) {
                                setState(() {
                                  _searchQuery = val;
                                });
                              },
                              style: GoogleFonts.plusJakartaSans(
                                color: inkColor,
                                fontSize: 14,
                              ),
                              decoration: InputDecoration(
                                hintText: 'Search favorites...',
                                hintStyle: GoogleFonts.plusJakartaSans(
                                  color: mutedColor,
                                  fontSize: 14,
                                ),
                                prefixIcon: Icon(
                                  Icons.search_rounded,
                                  color: mutedColor,
                                  size: 20,
                                ),
                                border: InputBorder.none,
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 12,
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

              // Empty or Content
              if (favoriteBooks.isEmpty)
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.all(32),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        vertical: 48,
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
                              Icons.favorite_border_rounded,
                              size: 32,
                              color: FolioTheme.coral,
                            ),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'No favorites yet',
                            style: GoogleFonts.literata(
                              color: inkColor,
                              fontSize: 20,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Tap the heart on any book in your library to save it here for quick access.',
                            textAlign: TextAlign.center,
                            style: GoogleFonts.plusJakartaSans(
                              color: mutedColor,
                              fontSize: 13,
                              height: 1.4,
                            ),
                          ),
                          const SizedBox(height: 20),
                          ElevatedButton(
                            onPressed: () => context.go('/library'),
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
                            child: const Text('Browse Library'),
                          ),
                        ],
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
                      final book = favoriteBooks[index];
                      return _buildGridBookCard(book, inkColor, mutedColor);
                    }, childCount: favoriteBooks.length),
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
                      final book = favoriteBooks[index];
                      return _buildListBookRow(
                        book,
                        inkColor,
                        mutedColor,
                        panelColor,
                        lineColor,
                      );
                    }, childCount: favoriteBooks.length),
                  ),
                ),

              const SliverToBoxAdapter(child: SizedBox(height: 96)),
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, stack) => Center(child: Text('Error: $err')),
      ),
    );
  }

  Widget _buildTab(
    String label,
    FavoritesFilter filter,
    bool isDark,
    Color panelColor,
    Color inkColor,
    Color mutedColor,
  ) {
    final isSelected = _currentFilter == filter;

    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: InkWell(
        onTap: () => setState(() => _currentFilter = filter),
        borderRadius: BorderRadius.circular(999),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 9),
          decoration: BoxDecoration(
            color: isSelected
                ? (isDark ? FolioTheme.lightPanel : FolioTheme.lightInk)
                : panelColor,
            borderRadius: BorderRadius.circular(999),
          ),
          child: Text(
            label,
            style: GoogleFonts.plusJakartaSans(
              color: isSelected
                  ? (isDark ? FolioTheme.lightInk : FolioTheme.lightPanel)
                  : mutedColor,
              fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
              fontSize: 14,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildGridBookCard(BookEntity book, Color inkColor, Color mutedColor) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Stack(
            children: [
              BookCoverWidget(
                title: book.title,
                author: book.originalFileName,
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
          book.originalFileName,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: GoogleFonts.plusJakartaSans(color: mutedColor, fontSize: 12),
        ),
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
                    book.originalFileName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.plusJakartaSans(
                      color: mutedColor,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '$pct% read',
                    style: GoogleFonts.plusJakartaSans(
                      color: FolioTheme.coral,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
          _buildHeartButton(book),
        ],
      ),
    );
  }

  Widget _buildHeartButton(BookEntity book) {
    return GestureDetector(
      onTap: () {
        ref
            .read(bookRepositoryProvider)
            .toggleFavorite(book.id, !book.isFavorite);
      },
      child: Container(
        width: 32,
        height: 32,
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.88),
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.1),
              blurRadius: 4,
            ),
          ],
        ),
        child: const Icon(
          Icons.favorite_rounded,
          size: 18,
          color: FolioTheme.coral,
        ),
      ),
    );
  }
}
