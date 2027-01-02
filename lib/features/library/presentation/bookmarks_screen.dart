import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:drift/drift.dart' as drift;

import '../domain/bookmarks_repository.dart';
import '../domain/book_repository.dart';

class BookmarksScreen extends ConsumerWidget {
  const BookmarksScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final bookmarksAsync = ref.watch(allBookmarksProvider);

    return bookmarksAsync.when(
      data: (bookmarks) {
        if (bookmarks.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.bookmark_border,
                  size: 64,
                  color: theme.colorScheme.outline,
                ),
                const SizedBox(height: 16),
                Text('No bookmarks yet', style: theme.textTheme.titleLarge),
                const SizedBox(height: 8),
                Text(
                  'Bookmarks you add while reading will appear here.',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: bookmarks.length,
          itemBuilder: (context, index) {
            final bookmark = bookmarks[index];
            final bookAsync = ref.watch(bookByIdProvider(bookmark.bookId));

            return bookAsync.when(
              data: (book) {
                if (book == null) {
                  return const SizedBox.shrink(); // Document was deleted
                }

                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                    side: BorderSide(
                      color: theme.colorScheme.outline.withValues(alpha: 0.1),
                    ),
                  ),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: () {
                      final repo = ref.read(booksDaoProvider);
                      if (bookmark.readerMode == 'original') {
                        repo.updateBook(
                          book.copyWith(
                            preferredReadingMode: bookmark.readerMode,
                            originalPdfPage:
                                int.tryParse(bookmark.locationId.replaceFirst('pdf_', '')) ?? 1,
                          ),
                        );
                      } else {
                        repo.updateBook(
                          book.copyWith(
                            preferredReadingMode: bookmark.readerMode,
                            // So the bookmark wins over the last PDF page.
                            originalPdfPage: 1,
                            reflowPositionNodeId: drift.Value(
                              bookmark.locationId,
                            ),
                          ),
                        );
                      }
                      context.push('/reader/${book.id}');
                    },
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  book.title,
                                  style: theme.textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.bold,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              IconButton(
                                icon: const Icon(
                                  Icons.delete_outline,
                                  size: 20,
                                ),
                                onPressed: () {
                                  ref
                                      .read(bookmarksRepositoryProvider)
                                      .removeBookmark(
                                        bookmark.bookId,
                                        bookmark.locationId,
                                      );
                                },
                                visualDensity: VisualDensity.compact,
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${bookmark.locationLabel ?? 'Location'} • ${bookmark.readerMode == 'original' ? 'Original PDF' : 'Reflow'}',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.primary,
                            ),
                          ),
                          if (bookmark.excerpt != null &&
                              bookmark.excerpt!.isNotEmpty) ...[
                            const SizedBox(height: 12),
                            Text(
                              '"${bookmark.excerpt}"',
                              style: theme.textTheme.bodyMedium?.copyWith(
                                fontStyle: FontStyle.italic,
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                              maxLines: 3,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                          const SizedBox(height: 12),
                          Text(
                            DateFormat.yMMMd().add_jm().format(
                              bookmark.createdAt,
                            ),
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: theme.colorScheme.outline,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
              loading: () => const SizedBox.shrink(),
              error: (e, st) => const SizedBox.shrink(),
            );
          },
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, st) => Center(child: Text('Error: $e')),
    );
  }
}
