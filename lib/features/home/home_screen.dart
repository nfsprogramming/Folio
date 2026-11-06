import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:go_router/go_router.dart';

import '../../core/database/app_database.dart';
import '../../core/theme/folio_theme.dart';
import '../../core/widgets/book_cover.dart';
import '../library/domain/book_repository.dart';
import '../settings/widgets_and_notifications_screen.dart';

enum HomeFilter { forYou, reading, popular, newArrivals }

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  late final PageController _pageController;
  int _currentHeroIndex = 0;
  Timer? _autoPlayTimer;
  HomeFilter _currentFilter = HomeFilter.forYou;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
    _startAutoPlay();
  }

  void _startAutoPlay() {
    _autoPlayTimer?.cancel();
    _autoPlayTimer = Timer.periodic(const Duration(milliseconds: 4500), (
      timer,
    ) {
      if (!mounted) return;
      final nextIndex = (_currentHeroIndex + 1) % 3;
      _pageController.animateToPage(
        nextIndex,
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeOutCubic,
      );
    });
  }

  void _pauseAutoPlay() {
    _autoPlayTimer?.cancel();
  }

  @override
  void dispose() {
    _autoPlayTimer?.cancel();
    _pageController.dispose();
    super.dispose();
  }

  void _importDocument(BuildContext context) {
    context.push('/import');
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
        data: (books) {
          final sortedBooks = List.of(books)
            ..sort((a, b) {
              final aDate = a.lastOpenedAt ?? a.updatedAt;
              final bDate = b.lastOpenedAt ?? b.updatedAt;
              return bDate.compareTo(aDate);
            });

          final readingBooks = books
              .where((b) => b.readingProgress > 0 && b.readingProgress < 1.0)
              .toList();
          final newBooks = List.of(books)
            ..sort((a, b) => b.importedAt.compareTo(a.importedAt));

          final continueBook = sortedBooks.isNotEmpty
              ? sortedBooks.first
              : null;

          return CustomScrollView(
            slivers: [
              // Top App Bar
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
                        // Folio Logo
                        Row(
                          children: [
                            Container(
                              width: 32,
                              height: 32,
                              decoration: const BoxDecoration(
                                color: FolioTheme.coral,
                                shape: BoxShape.circle,
                              ),
                              alignment: Alignment.center,
                              child: Text(
                                'F',
                                style: GoogleFonts.literata(
                                  color: Colors.white,
                                  fontSize: 18,
                                  fontWeight: FontWeight.w700,
                                  fontStyle: FontStyle.italic,
                                ),
                              ),
                            ),
                            const SizedBox(width: 9),
                            Text(
                              'Folio',
                              style: GoogleFonts.literata(
                                color: inkColor,
                                fontSize: 24,
                                fontWeight: FontWeight.w700,
                                letterSpacing: -0.5,
                              ),
                            ),
                          ],
                        ),

                        // Search & Profile Avatar
                        Row(
                          children: [
                            IconButton(
                              onPressed: () => context.go('/library'),
                              tooltip: 'Search library',
                              style: IconButton.styleFrom(
                                backgroundColor: panelColor,
                                padding: const EdgeInsets.all(10),
                                shape: const CircleBorder(),
                                elevation: 1,
                                shadowColor: Colors.black12,
                              ),
                              icon: Icon(
                                Icons.search_rounded,
                                color: inkColor,
                                size: 21,
                              ),
                            ),
                            const SizedBox(width: 8),
                            IconButton(
                              onPressed: () =>
                                  WidgetsAndNotificationsScreen.show(context),
                              tooltip: 'Widgets & Lock Screen Studio',
                              style: IconButton.styleFrom(
                                backgroundColor: panelColor,
                                padding: const EdgeInsets.all(10),
                                shape: const CircleBorder(),
                                elevation: 1,
                                shadowColor: Colors.black12,
                              ),
                              icon: const Icon(
                                Icons.widgets_outlined,
                                color: FolioTheme.coral,
                                size: 20,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Container(
                              width: 38,
                              height: 38,
                              decoration: const BoxDecoration(
                                color: FolioTheme.navy,
                                shape: BoxShape.circle,
                              ),
                              alignment: Alignment.center,
                              child: Text(
                                'GR',
                                style: GoogleFonts.plusJakartaSans(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 13,
                                ),
                              ),
                            ),
                          ],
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
                      _buildFilterTab(
                        'For you',
                        HomeFilter.forYou,
                        isDark,
                        panelColor,
                        inkColor,
                        mutedColor,
                      ),
                      _buildFilterTab(
                        'Reading',
                        HomeFilter.reading,
                        isDark,
                        panelColor,
                        inkColor,
                        mutedColor,
                      ),
                      _buildFilterTab(
                        'Popular',
                        HomeFilter.popular,
                        isDark,
                        panelColor,
                        inkColor,
                        mutedColor,
                      ),
                      _buildFilterTab(
                        'New',
                        HomeFilter.newArrivals,
                        isDark,
                        panelColor,
                        inkColor,
                        mutedColor,
                      ),
                    ],
                  ),
                ),
              ),

              // Hero Featured Carousel
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 10,
                  ),
                  child: Column(
                    children: [
                      SizedBox(
                        height: 236,
                        child: Listener(
                          onPointerDown: (_) => _pauseAutoPlay(),
                          onPointerUp: (_) => _startAutoPlay(),
                          child: PageView(
                            controller: _pageController,
                            onPageChanged: (idx) {
                              setState(() => _currentHeroIndex = idx);
                            },
                            children: [
                              _buildHeroSlideContinue(continueBook),
                              _buildHeroSlideNewWeek(books),
                              _buildHeroSlideImport(),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: List.generate(3, (i) {
                          final isActive = _currentHeroIndex == i;
                          return AnimatedContainer(
                            duration: const Duration(milliseconds: 280),
                            curve: Curves.easeOutCubic,
                            margin: const EdgeInsets.symmetric(horizontal: 3),
                            width: isActive ? 22 : 6,
                            height: 6,
                            decoration: BoxDecoration(
                              color: isActive ? FolioTheme.coral : lineColor,
                              borderRadius: BorderRadius.circular(3),
                            ),
                          );
                        }),
                      ),
                    ],
                  ),
                ),
              ),

              // Tab Content
              if (_currentFilter == HomeFilter.forYou) ...[
                // Continue reading rail
                if (readingBooks.isNotEmpty || sortedBooks.isNotEmpty)
                  _buildBookRailSection(
                    title: 'Continue reading',
                    books: readingBooks.isNotEmpty
                        ? readingBooks
                        : sortedBooks.take(5).toList(),
                    seeAllAction: () => context.go('/library'),
                  ),

                // Trending / Recently opened
                if (sortedBooks.isNotEmpty)
                  _buildBookRailSection(
                    title: 'Trending now',
                    books: sortedBooks,
                    seeAllAction: () =>
                        setState(() => _currentFilter = HomeFilter.popular),
                  ),

                // New arrivals
                if (newBooks.isNotEmpty)
                  _buildBookRailSection(
                    title: 'New arrivals',
                    books: newBooks,
                    seeAllAction: () =>
                        setState(() => _currentFilter = HomeFilter.newArrivals),
                  ),

                if (books.isEmpty)
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.all(40),
                      child: Center(
                        child: Column(
                          children: [
                            const Icon(
                              Icons.auto_stories_outlined,
                              size: 48,
                              color: FolioTheme.coral,
                            ),
                            const SizedBox(height: 12),
                            Text(
                              'Your reading space',
                              style: GoogleFonts.literata(
                                color: inkColor,
                                fontSize: 18,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'Import a PDF to build your custom library.',
                              style: GoogleFonts.plusJakartaSans(
                                color: mutedColor,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
              ] else ...[
                _buildFilteredGridView(books, inkColor, mutedColor),
              ],

              const SliverToBoxAdapter(child: SizedBox(height: 96)),
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, stack) => Center(child: Text('Error: $err')),
      ),
    );
  }

  Widget _buildFilterTab(
    String label,
    HomeFilter filter,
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
            boxShadow: isSelected
                ? null
                : [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.04),
                      offset: const Offset(0, 1),
                      blurRadius: 3,
                    ),
                  ],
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

  Widget _buildHeroSlideContinue(BookEntity? book) {
    final title = book?.title ?? 'Start your journey';
    final author = book?.originalFileName ?? 'Import a book';
    final pct = book != null ? (book.readingProgress * 100).round() : 0;
    final page = book?.originalPdfPage ?? 1;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(26),
        gradient: const LinearGradient(
          colors: [Color(0xFFB65A3C), Color(0xFFE0735C)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFB65A3C).withValues(alpha: 0.35),
            blurRadius: 22,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Continue reading',
                    style: GoogleFonts.plusJakartaSans(
                      color: Colors.white.withValues(alpha: 0.85),
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.literata(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      height: 1.15,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '$pct% complete · page $page',
                    style: GoogleFonts.plusJakartaSans(
                      color: Colors.white.withValues(alpha: 0.9),
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 10),
                  ElevatedButton(
                    onPressed: book != null
                        ? () => context.push('/reader/${book.id}')
                        : () => _importDocument(context),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: const Color(0xFF2B2A28),
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 18,
                        vertical: 8,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(999),
                      ),
                    ),
                    child: Text(
                      book != null ? 'Resume' : 'Add First PDF',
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
          const SizedBox(width: 14),
          Transform.rotate(
            angle: 0.08,
            child: BookCoverWidget(
              title: title,
              author: author,
              width: 95,
              height: 142,
              onTap: book != null
                  ? () => context.push('/reader/${book.id}')
                  : null,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeroSlideNewWeek(List<BookEntity> books) {
    final book1 = books.length > 1
        ? books[1]
        : (books.isNotEmpty ? books.first : null);
    final book0 = books.isNotEmpty ? books.first : null;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(26),
        gradient: const LinearGradient(
          colors: [Color(0xFF2F3E5C), Color(0xFF4F6A93)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF2F3E5C).withValues(alpha: 0.35),
            blurRadius: 22,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'New this week',
                    style: GoogleFonts.plusJakartaSans(
                      color: Colors.white.withValues(alpha: 0.85),
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Slow reads for long days',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.literata(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      height: 1.15,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Calm, curious picks to start tonight.',
                    style: GoogleFonts.plusJakartaSans(
                      color: Colors.white.withValues(alpha: 0.9),
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 10),
                  ElevatedButton(
                    onPressed: () =>
                        setState(() => _currentFilter = HomeFilter.newArrivals),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: const Color(0xFF2B2A28),
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 18,
                        vertical: 8,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(999),
                      ),
                    ),
                    child: Text(
                      'Browse new',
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
          const SizedBox(width: 8),
          SizedBox(
            width: 110,
            height: 150,
            child: Stack(
              alignment: Alignment.centerRight,
              children: [
                Positioned(
                  right: 32,
                  child: Transform.rotate(
                    angle: -0.07,
                    child: BookCoverWidget(
                      title: book0?.title ?? 'Curiosity',
                      author: book0?.originalFileName ?? 'Folio',
                      width: 78,
                      height: 118,
                    ),
                  ),
                ),
                Positioned(
                  right: 0,
                  child: Transform.rotate(
                    angle: 0.08,
                    child: BookCoverWidget(
                      title: book1?.title ?? 'Design Craft',
                      author: book1?.originalFileName ?? 'Studio',
                      width: 82,
                      height: 124,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeroSlideImport() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(26),
        gradient: const LinearGradient(
          colors: [Color(0xFF5F7F66), Color(0xFF93B197)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF5F7F66).withValues(alpha: 0.35),
            blurRadius: 22,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Your own books',
                    style: GoogleFonts.plusJakartaSans(
                      color: Colors.white.withValues(alpha: 0.85),
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Import any PDF',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.literata(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      height: 1.15,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Read it like a real book, anywhere.',
                    style: GoogleFonts.plusJakartaSans(
                      color: Colors.white.withValues(alpha: 0.9),
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 10),
                  ElevatedButton.icon(
                    onPressed: () => _importDocument(context),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: const Color(0xFF2B2A28),
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 18,
                        vertical: 8,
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
          const SizedBox(width: 14),
          Transform.rotate(
            angle: 0.05,
            child: const BookCoverWidget(
              title: 'Your PDF',
              author: 'Add a book',
              width: 92,
              height: 138,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBookRailSection({
    required String title,
    required List<BookEntity> books,
    required VoidCallback seeAllAction,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final inkColor = isDark ? FolioTheme.darkInk : FolioTheme.lightInk;

    return SliverToBoxAdapter(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(
              left: 18,
              right: 18,
              top: 22,
              bottom: 12,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  title,
                  style: GoogleFonts.literata(
                    color: inkColor,
                    fontSize: 19,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.3,
                  ),
                ),
                TextButton(
                  onPressed: seeAllAction,
                  style: TextButton.styleFrom(
                    foregroundColor: FolioTheme.coral,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    minimumSize: const Size(0, 32),
                  ),
                  child: Text(
                    'See all',
                    style: GoogleFonts.plusJakartaSans(
                      fontWeight: FontWeight.w700,
                      fontSize: 13,
                    ),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(
            height: 245,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 18),
              itemCount: books.length,
              itemBuilder: (context, index) {
                final book = books[index];
                return Container(
                  width: 130,
                  margin: const EdgeInsets.only(right: 14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Stack(
                        children: [
                          BookCoverWidget(
                            title: book.title,
                            author: book.originalFileName,
                            width: 130,
                            height: 185,
                            onTap: () => context.push('/reader/${book.id}'),
                          ),
                          Positioned(
                            top: 6,
                            right: 6,
                            child: _buildHeartButton(book),
                          ),
                        ],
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
                        style: GoogleFonts.plusJakartaSans(
                          color: isDark
                              ? FolioTheme.darkMuted
                              : FolioTheme.lightMuted,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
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
        child: Icon(
          book.isFavorite
              ? Icons.favorite_rounded
              : Icons.favorite_border_rounded,
          size: 18,
          color: book.isFavorite ? FolioTheme.coral : const Color(0xFF2B2A28),
        ),
      ),
    );
  }

  Widget _buildFilteredGridView(
    List<BookEntity> allBooks,
    Color inkColor,
    Color mutedColor,
  ) {
    List<BookEntity> list;
    switch (_currentFilter) {
      case HomeFilter.reading:
        list = allBooks
            .where((b) => b.readingProgress > 0 && b.readingProgress < 1.0)
            .toList();
        break;
      case HomeFilter.popular:
        list = List.of(allBooks)
          ..sort(
            (a, b) => (b.lastOpenedAt ?? b.updatedAt).compareTo(
              a.lastOpenedAt ?? a.updatedAt,
            ),
          );
        break;
      case HomeFilter.newArrivals:
        list = List.of(allBooks)
          ..sort((a, b) => b.importedAt.compareTo(a.importedAt));
        break;
      default:
        list = allBooks;
    }

    if (list.isEmpty) {
      return SliverToBoxAdapter(
        child: Padding(
          padding: const EdgeInsets.all(40),
          child: Center(
            child: Text(
              'No books found in this section.',
              style: GoogleFonts.plusJakartaSans(
                color: mutedColor,
                fontSize: 15,
              ),
            ),
          ),
        ),
      );
    }

    return SliverPadding(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
      sliver: SliverGrid(
        gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
          maxCrossAxisExtent: 180,
          mainAxisSpacing: 20,
          crossAxisSpacing: 16,
          childAspectRatio: 0.58,
        ),
        delegate: SliverChildBuilderDelegate((context, index) {
          final book = list[index];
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
                    Positioned(
                      top: 6,
                      right: 6,
                      child: _buildHeartButton(book),
                    ),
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
                style: GoogleFonts.plusJakartaSans(
                  color: mutedColor,
                  fontSize: 12,
                ),
              ),
            ],
          );
        }, childCount: list.length),
      ),
    );
  }
}
