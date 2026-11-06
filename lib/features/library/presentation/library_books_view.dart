import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../domain/book_repository.dart';
import '../../../core/widgets/book_card.dart';
import '../../../core/database/app_database.dart';
import '../../../core/theme/app_radii.dart';
import '../../../core/theme/app_spacing.dart';

enum SortOption { recentlyAdded, titleAZ, titleZA, recentlyOpened, fileSize }

enum LayoutMode { grid, list }

enum ReadingStatusFilter { all, currentlyReading, notStarted, completed }

class LibraryBooksView extends ConsumerStatefulWidget {
  const LibraryBooksView({super.key});

  @override
  ConsumerState<LibraryBooksView> createState() => _LibraryBooksViewState();
}

class _LibraryBooksViewState extends ConsumerState<LibraryBooksView> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  SortOption _sortOption = SortOption.recentlyAdded;
  LayoutMode _layoutMode = LayoutMode.grid;
  ReadingStatusFilter _readingFilter = ReadingStatusFilter.all;
  String? _newlyImportedBookId;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<BookEntity> _filterBySearch(List<BookEntity> books) {
    if (_searchQuery.trim().isEmpty) return books.toList();
    final query = _searchQuery.trim().toLowerCase();
    return books
        .where(
          (b) =>
              b.title.toLowerCase().contains(query) ||
              b.originalFileName.toLowerCase().contains(query),
        )
        .toList();
  }

  bool _isNotStarted(double progress) => progress <= 0.0;
  bool _isCompleted(double progress) => progress >= 0.99;
  bool _isCurrentlyReading(double progress) =>
      progress > 0.0 && progress < 0.99;

  List<BookEntity> _processBooks(List<BookEntity> searchedBooks) {
    var result = searchedBooks;

    switch (_readingFilter) {
      case ReadingStatusFilter.all:
        break;
      case ReadingStatusFilter.currentlyReading:
        result = result
            .where((b) => _isCurrentlyReading(b.readingProgress))
            .toList();
        break;
      case ReadingStatusFilter.notStarted:
        result = result.where((b) => _isNotStarted(b.readingProgress)).toList();
        break;
      case ReadingStatusFilter.completed:
        result = result.where((b) => _isCompleted(b.readingProgress)).toList();
        break;
    }

    switch (_sortOption) {
      case SortOption.recentlyAdded:
        result.sort((a, b) => b.importedAt.compareTo(a.importedAt));
        break;
      case SortOption.titleAZ:
        result.sort(
          (a, b) => a.title.toLowerCase().compareTo(b.title.toLowerCase()),
        );
        break;
      case SortOption.titleZA:
        result.sort(
          (a, b) => b.title.toLowerCase().compareTo(a.title.toLowerCase()),
        );
        break;
      case SortOption.recentlyOpened:
        result.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
        break;
      case SortOption.fileSize:
        result.sort((a, b) => b.fileSizeBytes.compareTo(a.fileSizeBytes));
        break;
    }
    return result;
  }

  void _showSortOptions(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: RoundedRectangleBorder(borderRadius: AppRadii.sheetTopRadius),
      builder: (context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: AppSpacing.small),
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.onSurface
                      .withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: AppSpacing.section),
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.section,
                ),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'Sort by',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.compact),
              _buildSortTile('Recently added', SortOption.recentlyAdded),
              _buildSortTile('Recently opened', SortOption.recentlyOpened),
              _buildSortTile('Title: A–Z', SortOption.titleAZ),
              _buildSortTile('Title: Z–A', SortOption.titleZA),
              _buildSortTile('Largest file size', SortOption.fileSize),
              const SizedBox(height: AppSpacing.standard),
            ],
          ),
        );
      },
    );
  }

  Widget _buildSortTile(String title, SortOption option) {
    final theme = Theme.of(context);
    final isSelected = _sortOption == option;
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.section,
      ),
      title: Text(
        title,
        style: theme.textTheme.bodyLarge?.copyWith(
          fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
        ),
      ),
      trailing: isSelected
          ? Icon(Icons.check, color: theme.colorScheme.primary)
          : null,
      onTap: () {
        setState(() {
          _sortOption = option;
        });
        Navigator.pop(context);
      },
    );
  }

  Widget _buildReadingFilters(List<BookEntity> searchedBooks, ThemeData theme) {
    final counts = {
      ReadingStatusFilter.all: searchedBooks.length,
      ReadingStatusFilter.currentlyReading: searchedBooks
          .where((b) => _isCurrentlyReading(b.readingProgress))
          .length,
      ReadingStatusFilter.notStarted: searchedBooks
          .where((b) => _isNotStarted(b.readingProgress))
          .length,
      ReadingStatusFilter.completed: searchedBooks
          .where((b) => _isCompleted(b.readingProgress))
          .length,
    };

    return SizedBox(
      height: 40,
      child: ListView(
        scrollDirection: Axis.horizontal,

        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.section),
        children: [
          _buildFilterChip(
            'All Books',
            ReadingStatusFilter.all,
            counts[ReadingStatusFilter.all]!,
            theme,
          ),
          const SizedBox(width: 8),
          _buildFilterChip(
            'Currently Reading',
            ReadingStatusFilter.currentlyReading,
            counts[ReadingStatusFilter.currentlyReading]!,
            theme,
          ),
          const SizedBox(width: 8),
          _buildFilterChip(
            'Not Started',
            ReadingStatusFilter.notStarted,
            counts[ReadingStatusFilter.notStarted]!,
            theme,
          ),
          const SizedBox(width: 8),
          _buildFilterChip(
            'Completed',
            ReadingStatusFilter.completed,
            counts[ReadingStatusFilter.completed]!,
            theme,
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip(
    String label,
    ReadingStatusFilter filter,
    int count,
    ThemeData theme,
  ) {
    final isSelected = _readingFilter == filter;

    return GestureDetector(
      onTap: () {
        setState(() {
          _readingFilter = filter;
        });
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected
              ? theme.colorScheme.primary.withValues(alpha: 0.12)
              : theme.cardColor,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected
                ? theme.colorScheme.primary.withValues(alpha: 0.5)
                : theme.colorScheme.outline.withValues(
                    alpha: theme.brightness == Brightness.dark ? 0.18 : 0.12,
                  ),
            width: 1,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                color: isSelected
                    ? theme.colorScheme.primary
                    : theme.colorScheme.onSurface.withValues(alpha: 0.7),
              ),
            ),
            if (count > 0 || filter == ReadingStatusFilter.all) ...[
              const SizedBox(width: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: isSelected
                      ? theme.colorScheme.primary.withValues(alpha: 0.15)
                      : theme.colorScheme.onSurface.withValues(alpha: 0.05),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  count.toString(),
                  style: theme.textTheme.labelSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: isSelected
                        ? theme.colorScheme.primary
                        : theme.colorScheme.onSurface.withValues(alpha: 0.6),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final booksAsyncValue = ref.watch(allBooksProvider);
    final theme = Theme.of(context);

    return booksAsyncValue.when(
      data: (allBooks) {
        final isCompletelyEmpty = allBooks.isEmpty && _searchQuery.isEmpty;
        final searchedBooks = _filterBySearch(allBooks);
        final processedBooks = _processBooks(searchedBooks);

        return CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: isCompletelyEmpty
                  ? const SizedBox.shrink()
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Padding(
                          padding: const EdgeInsets.fromLTRB(
                            AppSpacing.section,
                            AppSpacing.standard,
                            AppSpacing.section,
                            AppSpacing.standard,
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: TextField(
                                  controller: _searchController,
                                  onChanged: (value) {
                                    setState(() {
                                      _searchQuery = value;
                                    });
                                  },
                                  decoration: InputDecoration(
                                    hintText: 'Search documents...',
                                    prefixIcon: const Icon(Icons.search),
                                    suffixIcon: _searchQuery.isNotEmpty
                                        ? IconButton(
                                            icon: const Icon(Icons.clear),
                                            onPressed: () {
                                              _searchController.clear();
                                              setState(() {
                                                _searchQuery = '';
                                              });
                                            },
                                          )
                                        : null,
                                    filled: true,
                                    fillColor: theme.cardColor,
                                    contentPadding: EdgeInsets.zero,
                                    border: OutlineInputBorder(
                                      borderRadius: AppRadii.inputRadius,
                                      borderSide: BorderSide(
                                        color: theme.colorScheme.outline
                                            .withValues(
                                              alpha:
                                                  theme.brightness ==
                                                      Brightness.dark
                                                  ? 0.18
                                                  : 0.12,
                                            ),
                                      ),
                                    ),
                                    enabledBorder: OutlineInputBorder(
                                      borderRadius: AppRadii.inputRadius,
                                      borderSide: BorderSide(
                                        color: theme.colorScheme.outline
                                            .withValues(
                                              alpha:
                                                  theme.brightness ==
                                                      Brightness.dark
                                                  ? 0.18
                                                  : 0.12,
                                            ),
                                      ),
                                    ),
                                    focusedBorder: OutlineInputBorder(
                                      borderRadius: AppRadii.inputRadius,
                                      borderSide: BorderSide(
                                        color: theme.colorScheme.primary
                                            .withValues(alpha: 0.5),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: AppSpacing.small),
                              IconButton(
                                icon: Icon(
                                  _layoutMode == LayoutMode.grid
                                      ? Icons.view_list_rounded
                                      : Icons.grid_view_rounded,
                                  size: 24,
                                ),
                                color: theme.colorScheme.onSurface.withValues(
                                  alpha: 0.7,
                                ),
                                tooltip: _layoutMode == LayoutMode.grid
                                    ? 'List View'
                                    : 'Grid View',
                                onPressed: () {
                                  setState(() {
                                    _layoutMode = _layoutMode == LayoutMode.grid
                                        ? LayoutMode.list
                                        : LayoutMode.grid;
                                  });
                                },
                              ),
                              IconButton(
                                onPressed: () => _showSortOptions(context),
                                icon: const Icon(Icons.sort, size: 24),
                                color: theme.colorScheme.onSurface.withValues(
                                  alpha: 0.7,
                                ),
                                tooltip: 'Sort',
                              ),
                            ],
                          ),
                        ),
                        _buildReadingFilters(_filterBySearch(allBooks), theme),
                        const SizedBox(height: AppSpacing.standard),
                      ],
                    ),
            ),
            if (isCompletelyEmpty)
              SliverFillRemaining(
                hasScrollBody: false,
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.major,
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.auto_stories_outlined,
                          size: 64,
                          color: theme.colorScheme.onSurface.withValues(
                            alpha: 0.2,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.section),
                        Text(
                          'Your reading space starts here.',
                          textAlign: TextAlign.center,
                          style: theme.textTheme.headlineMedium,
                        ),
                        const SizedBox(height: AppSpacing.compact),
                        Text(
                          'Import a PDF to build a library that feels like your own.',
                          textAlign: TextAlign.center,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.colorScheme.onSurface.withValues(
                              alpha: 0.6,
                            ),
                          ),
                        ),
                        const SizedBox(height: AppSpacing.major),
                        ElevatedButton.icon(
                          onPressed: () async {
                            final result = await context.push('/import');
                            if (result != null && result is String && mounted) {
                              setState(() {
                                _newlyImportedBookId = result;
                              });
                              Future.delayed(
                                const Duration(milliseconds: 1500),
                                () {
                                  if (mounted) {
                                    setState(() {
                                      _newlyImportedBookId = null;
                                    });
                                  }
                                },
                              );
                            }
                          },
                          icon: const Icon(Icons.add),
                          label: const Text('Import PDF'),
                          style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.section,
                              vertical: AppSpacing.small,
                            ),
                            elevation: 0,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              )
            else if (processedBooks.isEmpty)
              SliverFillRemaining(
                hasScrollBody: false,
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        _readingFilter == ReadingStatusFilter.all
                            ? Icons.search_off
                            : _readingFilter ==
                                  ReadingStatusFilter.currentlyReading
                            ? Icons.menu_book
                            : _readingFilter == ReadingStatusFilter.notStarted
                            ? Icons.bookmark_border
                            : Icons.done_all,
                        size: 48,
                        color: theme.colorScheme.onSurface.withValues(
                          alpha: 0.2,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.standard),
                      Text(
                        _searchQuery.isNotEmpty
                            ? 'No documents found.'
                            : _readingFilter ==
                                  ReadingStatusFilter.currentlyReading
                            ? 'Your reading journey starts here.'
                            : _readingFilter == ReadingStatusFilter.notStarted
                            ? 'All caught up? Discover your next book.'
                            : _readingFilter == ReadingStatusFilter.completed
                            ? 'Your reading milestones will appear here.'
                            : 'No documents found.',
                        style: theme.textTheme.titleLarge,
                      ),
                      if (_searchQuery.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(
                            top: AppSpacing.compact,
                          ),
                          child: TextButton(
                            onPressed: () {
                              _searchController.clear();
                              setState(() {
                                _searchQuery = '';
                              });
                            },
                            child: const Text('Clear search'),
                          ),
                        ),
                    ],
                  ),
                ),
              )
            else
              SliverPadding(
                padding: EdgeInsets.fromLTRB(
                  AppSpacing.section,
                  AppSpacing.compact,
                  AppSpacing.section,
                  MediaQuery.paddingOf(context).bottom + AppSpacing.section,
                ),
                sliver: _layoutMode == LayoutMode.grid
                    ? SliverGrid(
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 2,
                              childAspectRatio: 0.7,
                              crossAxisSpacing: AppSpacing.standard,
                              mainAxisSpacing: AppSpacing.section,
                            ),
                        delegate: SliverChildBuilderDelegate((context, index) {
                          final book = processedBooks[index];
                          return BookCard(
                            book: book,
                            isNewlyImported: _newlyImportedBookId == book.id,
                            onFavoriteToggled: () async {
                              await ref
                                  .read(bookRepositoryProvider)
                                  .toggleFavorite(book.id, !book.isFavorite);
                            },
                          );
                        }, childCount: processedBooks.length),
                      )
                    : SliverList(
                        delegate: SliverChildBuilderDelegate((context, index) {
                          final book = processedBooks[index];
                          return Padding(
                            padding: const EdgeInsets.only(
                              bottom: AppSpacing.standard,
                            ),
                            child: SizedBox(
                              height: 140,
                              child: BookCard(
                                book: book,
                                isListMode: true,
                                isNewlyImported:
                                    _newlyImportedBookId == book.id,
                                onFavoriteToggled: () async {
                                  await ref
                                      .read(bookRepositoryProvider)
                                      .toggleFavorite(
                                        book.id,
                                        !book.isFavorite,
                                      );
                                },
                              ),
                            ),
                          );
                        }, childCount: processedBooks.length),
                      ),
              ),
          ],
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, stack) => Center(child: Text('Error: $error')),
    );
  }
}
