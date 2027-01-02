import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/database/app_database.dart';
import '../../core/profile/profile.dart';
import '../../core/stats/reading_stats.dart';
import '../../core/storage/book_covers.dart';
import '../../core/theme/folio_theme.dart';
import '../../core/theme/folio_ui.dart';
import '../../core/widgets/book_cover.dart';
import '../../core/widgets/liquid.dart';
import '../../core/widgets/smooth.dart';
import '../discover/catalog_ranking.dart';
import '../library/domain/book_repository.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  final _pages = PageController();
  final _scroll = ScrollController();
  final _pastHero = ValueNotifier(false);
  Timer? _auto;
  int _count = 0;
  int _page = 0;

  @override
  void initState() {
    super.initState();
    _scroll.addListener(() => _pastHero.value = _scroll.offset > _heroHeight - MediaQuery.paddingOf(context).top - 40);
    _play();
  }

  void _play() {
    _auto?.cancel();
    _auto = Timer.periodic(const Duration(seconds: 5), (_) {
      if (!mounted || _count < 2 || !_pages.hasClients) return;
      _pages.animateToPage((_page + 1) % _count,
          duration: const Duration(milliseconds: 700), curve: Curves.easeInOutCubic);
    });
  }

  @override
  void dispose() {
    _auto?.cancel();
    _pages.dispose();
    _scroll.dispose();
    _pastHero.dispose();
    super.dispose();
  }

  double get _heroHeight => (MediaQuery.sizeOf(context).height * 0.66).clamp(440.0, 600.0);

  /// Most recently used first, and never the same title twice.
  static List<BookEntity> _distinct(List<BookEntity> books) {
    final sorted = List.of(books)
      ..sort((a, b) => (b.lastOpenedAt ?? b.importedAt).compareTo(a.lastOpenedAt ?? a.importedAt));
    final seen = <String>{};
    return [
      for (final b in sorted)
        if (seen.add(titleKey(b.title))) b
    ];
  }

  @override
  Widget build(BuildContext context) {
    final booksAsync = ref.watch(allBooksProvider);
    return Scaffold(
      backgroundColor: FolioUi.bg(context),
      body: booksAsync.when(
        loading: () => const Center(child: BookLoader()),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (books) {
          final all = _distinct(books);
          final hero = all.take(3).toList();
          final rest = all.skip(3).toList();
          final started = rest.where((b) => b.readingProgress > 0 && b.readingProgress < 1).toList();
          final added = rest.where((b) => !started.contains(b)).toList()
            ..sort((a, b) => b.importedAt.compareTo(a.importedAt));
          _count = hero.length;
          if (_page >= _count) _page = 0;

          final list = ListView(
            controller: _scroll,
            // No bounce: the hero stays against the top edge, under the status bar.
            physics: const ClampingScrollPhysics(),
            padding: const EdgeInsets.only(bottom: FolioUi.bottomSpace),
            children: [
              _hero(context, hero),
              if (hero.isNotEmpty)
                const Padding(
                  padding: EdgeInsets.fromLTRB(FolioUi.margin, 20, FolioUi.margin, 0),
                  child: GoalCard(),
                ),
              if (started.isNotEmpty) _shelf(context, 'Jump back in', started),
              if (added.isNotEmpty) _shelf(context, 'Recently added', added),
              if (rest.isEmpty) _findMore(context),
            ],
          );
          return ValueListenableBuilder(
            valueListenable: _pastHero,
            child: list,
            builder: (context, past, child) => AnnotatedRegion<SystemUiOverlayStyle>(
              value: past ? darkStatusIcons : lightStatusIcons,
              child: Stack(children: [
                child!,
                Positioned(
                  left: 0,
                  right: 0,
                  top: 0,
                  height: MediaQuery.paddingOf(context).top,
                  child: IgnorePointer(
                    child: AnimatedOpacity(
                      opacity: past ? 1 : 0,
                      duration: FolioUi.fast,
                      child: ColoredBox(color: FolioUi.bg(context)),
                    ),
                  ),
                ),
              ]),
            ),
          );
        },
      ),
    );
  }

  Widget _hero(BuildContext context, List<BookEntity> books) {
    final top = MediaQuery.paddingOf(context).top;
    final height = _heroHeight;
    return ClipRRect(
      borderRadius: const BorderRadius.vertical(bottom: Radius.circular(36)),
      child: SizedBox(
        height: height,
        child: Stack(children: [
          if (books.isEmpty)
            Positioned.fill(child: _welcome(context))
          else
            Positioned.fill(
              child: Listener(
                onPointerDown: (_) => _auto?.cancel(),
                onPointerUp: (_) => _play(),
                onPointerCancel: (_) => _play(),
                child: PageView.builder(
                  controller: _pages,
                  physics: const ClampingScrollPhysics(),
                  itemCount: books.length,
                  onPageChanged: (i) => setState(() => _page = i),
                  itemBuilder: (context, i) => _slide(context, books[i], i, top),
                ),
              ),
            ),
          Positioned(left: FolioUi.margin, right: FolioUi.margin, top: top + 10, child: _header(context)),
          if (books.length > 1)
            Positioned(
              left: 0,
              right: 0,
              bottom: 14,
              child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                for (var i = 0; i < books.length; i++)
                  AnimatedContainer(
                    duration: FolioUi.medium,
                    curve: FolioUi.curve,
                    margin: const EdgeInsets.symmetric(horizontal: 3),
                    width: i == _page ? 22 : 6,
                    height: 6,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: i == _page ? 1 : 0.45),
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
              ]),
            ),
        ]),
      ),
    );
  }

  Widget _header(BuildContext context) {
    final profile = ref.watch(profileProvider);
    return Row(children: [
      Image.asset('assets/app_logo.png', width: 38, height: 38),
      const SizedBox(width: 9),
      Text('Folio', style: GoogleFonts.literata(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w700)),
      const Spacer(),
      Pressable(
        child: IconButton(
          tooltip: 'Search',
          style: IconButton.styleFrom(backgroundColor: Colors.white.withValues(alpha: 0.2)),
          icon: const Icon(Icons.search_rounded, color: Colors.white),
          onPressed: () => context.push('/discover'),
        ),
      ),
      const SizedBox(width: 10),
      Pressable(
        child: GestureDetector(onTap: () => context.go('/settings'), child: ProfileAvatar(profile, size: 40)),
      ),
    ]);
  }

  /// A soft wash of the cover's own colours, dimmed so white text reads.
  Widget _backdrop(BookEntity book, int i) {
    const fallbacks = [
      [Color(0xFFB65A3C), Color(0xFF6E3526)],
      [Color(0xFF4F6A93), Color(0xFF232F47)],
      [Color(0xFF5E7A5C), Color(0xFF2C3B2B)],
    ];
    final picture = BookCovers.find(book.id);
    return Stack(fit: StackFit.expand, children: [
      DecoratedBox(
        decoration: BoxDecoration(
          gradient:
              LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: fallbacks[i % 3]),
        ),
      ),
      // A tiny decode stretched to fill is a blur that costs nothing per frame.
      if (picture != null) Image.file(picture, fit: BoxFit.cover, cacheWidth: 16, filterQuality: FilterQuality.medium),
      const DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0x80000000), Color(0x40000000), Color(0xB3000000)],
          ),
        ),
      ),
    ]);
  }

  Widget _slide(BuildContext context, BookEntity book, int i, double top) {
    final percent = (book.readingProgress * 100).round().clamp(0, 100);
    return GestureDetector(
      onTap: () => context.push('/reader/${book.id}'),
      child: Stack(fit: StackFit.expand, children: [
        _backdrop(book, i),
        Padding(
          padding: EdgeInsets.fromLTRB(32, top + 66, 32, 34),
          child: Column(children: [
            Expanded(
              child: AnimatedBuilder(
                animation: _pages,
                // The cover drifts and shrinks a little as the slide leaves.
                builder: (context, child) {
                  final at = _pages.hasClients && _pages.position.haveDimensions ? _pages.page! : _page.toDouble();
                  final away = (at - i).clamp(-1.0, 1.0);
                  return Transform.translate(
                    offset: Offset(away * 70, 0),
                    child: Transform.scale(scale: 1 - away.abs() * 0.15, child: child),
                  );
                },
                child: Center(
                  child: AspectRatio(
                    aspectRatio: 2 / 3,
                    child: LayoutBuilder(
                      builder: (context, box) => DecoratedBox(
                        decoration: const BoxDecoration(
                          boxShadow: [BoxShadow(color: Colors.black38, blurRadius: 24, offset: Offset(0, 12))],
                        ),
                        child: BookCoverWidget(
                          bookId: book.id,
                          title: book.title,
                          author: book.originalFileName,
                          width: box.maxWidth,
                          height: box.maxHeight,
                          showShadow: false,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(book.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: GoogleFonts.literata(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w700)),
            const SizedBox(height: 4),
            Text('${authorLabel(book.originalFileName)} · $percent% read',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.plusJakartaSans(color: Colors.white70, fontSize: 13)),
            const SizedBox(height: 14),
            Pressable(
              child: FilledButton.icon(
                style: FilledButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: const Color(0xFF2B2A28),
                  padding: const EdgeInsets.symmetric(horizontal: 26, vertical: 14),
                ),
                onPressed: () => context.push('/reader/${book.id}'),
                icon: const Icon(Icons.menu_book_rounded, size: 18),
                label: Text(percent > 0 ? 'Continue reading' : 'Start reading'),
              ),
            ),
          ]),
        ),
      ]),
    );
  }

  Widget _welcome(BuildContext context) {
    final name = ref.watch(profileProvider).name;
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
            begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFFE0735C), Color(0xFF8E3F2C)]),
      ),
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(mainAxisAlignment: MainAxisAlignment.end, children: [
          const Icon(Icons.auto_stories_rounded, color: Colors.white, size: 72),
          const SizedBox(height: 20),
          Text(name.isEmpty ? 'Start your next story' : 'Welcome, $name',
              textAlign: TextAlign.center,
              style: GoogleFonts.literata(color: Colors.white, fontSize: 28, fontWeight: FontWeight.w700)),
          const SizedBox(height: 22),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.white, foregroundColor: const Color(0xFF2B2A28)),
            onPressed: () => context.push('/discover'),
            child: const Text('Find a free book'),
          ),
          TextButton(
            style: TextButton.styleFrom(foregroundColor: Colors.white),
            onPressed: () => context.push('/import'),
            child: const Text('Import a PDF or EPUB'),
          ),
          const SizedBox(height: 20),
        ]),
      ),
    );
  }

  Widget _shelf(BuildContext context, String title, List<BookEntity> books) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(FolioUi.margin, 24, FolioUi.margin, 12),
        child: Text(title, style: FolioUi.heading(context)),
      ),
      SizedBox(
        height: 232,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: FolioUi.margin),
          itemCount: books.length,
          separatorBuilder: (_, _) => const SizedBox(width: 14),
          itemBuilder: (context, i) {
            final book = books[i];
            return SizedBox(
              width: 120,
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Stack(children: [
                  Pressable(
                    child: BookCoverWidget(
                      bookId: book.id,
                      title: book.title,
                      author: book.originalFileName,
                      width: 120,
                      height: 180,
                      onTap: () => context.push('/reader/${book.id}'),
                    ),
                  ),
                  Positioned(
                    top: 6,
                    right: 6,
                    child: HeartButton(
                      on: book.isFavorite,
                      onTap: () => ref.read(bookRepositoryProvider).toggleFavorite(book.id, !book.isFavorite),
                    ),
                  ),
                ]),
                const SizedBox(height: 8),
                Text(book.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: FolioUi.bookTitle(context)),
                Text(authorLabel(book.originalFileName),
                    maxLines: 1, overflow: TextOverflow.ellipsis, style: FolioUi.small(context)),
              ]),
            );
          },
        ),
      ),
    ]);
  }

  Widget _findMore(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(FolioUi.margin, 24, FolioUi.margin, 0),
        child: Pressable(
          child: GestureDetector(
            onTap: () => context.push('/discover'),
            child: Container(
              padding: const EdgeInsets.all(20),
              decoration: FolioUi.card(context),
              child: Row(children: [
                const Icon(Icons.travel_explore_rounded, color: FolioTheme.coral, size: 32),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text('Find your next read', style: FolioUi.heading(context)),
                    Text('Thousands of free classics', style: FolioUi.small(context)),
                  ]),
                ),
                Icon(Icons.arrow_forward_rounded, color: FolioUi.muted(context)),
              ]),
            ),
          ),
        ),
      );
}
