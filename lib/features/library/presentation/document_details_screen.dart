import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../domain/book_repository.dart';
import '../domain/bookmarks_repository.dart';

class DocumentDetailsScreen extends ConsumerWidget {
  final String bookId;

  const DocumentDetailsScreen({super.key, required this.bookId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bookAsync = ref.watch(bookByIdProvider(bookId));
    final bookmarksAsync = ref.watch(bookBookmarksProvider(bookId));
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: theme.colorScheme.onSurface),
          onPressed: () {
            if (context.canPop()) {
              context.pop();
            } else {
              context.go('/library');
            }
          },
        ),
        actions: bookAsync.when(
          data: (book) {
            if (book == null) return [];
            return [
              IconButton(
                icon: Icon(
                  book.isFavorite ? Icons.bookmark : Icons.bookmark_border,
                  color: theme.colorScheme.onSurface,
                ),
                onPressed: () {
                  ref
                      .read(bookRepositoryProvider)
                      .toggleFavorite(bookId, !book.isFavorite);
                  ref.invalidate(bookByIdProvider(bookId));
                },
              ),
              PopupMenuButton<String>(
                icon: Icon(Icons.more_vert, color: theme.colorScheme.onSurface),
                onSelected: (value) async {
                  if (value == 'rename') {
                    _showRenameDialog(context, ref, book.title);
                  } else if (value == 'delete') {
                    _showDeleteConfirmation(context, ref);
                  }
                },
                itemBuilder: (context) => [
                  const PopupMenuItem(value: 'rename', child: Text('Rename')),
                  const PopupMenuItem(
                    value: 'delete',
                    child: Text(
                      'Delete Document',
                      style: TextStyle(color: Colors.red),
                    ),
                  ),
                ],
              ),
            ];
          },
          loading: () => [],
          error: (error, stack) => [],
        ),
      ),
      body: bookAsync.when(
        data: (book) {
          if (book == null) {
            return const Center(child: Text('Document not found.'));
          }

          final formatSize = _formatBytes(book.fileSizeBytes);
          final importedDate = DateFormat.yMMMd().format(book.importedAt);
          final bookmarksCount = bookmarksAsync.value?.length ?? 0;

          return SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Cover and Header
                  Center(
                    child: Container(
                      width: 160,
                      height: 220,
                      decoration: BoxDecoration(
                        color: theme.cardColor,
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.1),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Center(
                        child: Icon(
                          Icons.picture_as_pdf,
                          size: 64,
                          color: theme.colorScheme.secondary,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 32),
                  Text(
                    book.title,
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: theme.colorScheme.primary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'PDF Document • $formatSize',
                    style: TextStyle(
                      fontSize: 16,
                      color: theme.colorScheme.primary.withValues(alpha: 0.7),
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Actions
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (book.readingProgress > 0) ...[
                        FilledButton.icon(
                          onPressed: () => context.push('/reader/${book.id}'),
                          icon: const Icon(Icons.play_circle_outline),
                          label: const Text('Continue reading'),
                          style: FilledButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            backgroundColor: theme.colorScheme.secondary,
                            foregroundColor: theme.colorScheme.onSecondary,
                          ),
                        ),
                        const SizedBox(height: 12),
                      ],
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: () async {
                                await ref
                                    .read(booksDaoProvider)
                                    .updateBook(
                                      book.copyWith(
                                        preferredReadingMode: 'original',
                                      ),
                                    );
                                if (context.mounted) {
                                  context.push('/reader/${book.id}');
                                }
                              },
                              icon: const Icon(Icons.picture_as_pdf_outlined),
                              label: const Text('Original PDF'),
                              style: OutlinedButton.styleFrom(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 16,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                            ),
                          ),
                          if (book.processingStatus == 'completed') ...[
                            const SizedBox(width: 12),
                            Expanded(
                              child: OutlinedButton.icon(
                                onPressed: () async {
                                  await ref
                                      .read(booksDaoProvider)
                                      .updateBook(
                                        book.copyWith(
                                          preferredReadingMode: 'reflow',
                                        ),
                                      );
                                  if (context.mounted) {
                                    context.push('/reader/${book.id}');
                                  }
                                },
                                icon: const Icon(Icons.article_outlined),
                                label: const Text('Read in Reflow'),
                                style: OutlinedButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 16,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 32),

                  // Info Cards
                  _buildInfoSection(
                    theme: theme,
                    title: 'Information',
                    children: [
                      _buildInfoRow(
                        'Original File',
                        book.originalFileName,
                        theme,
                      ),
                      _buildInfoRow('Imported', importedDate, theme),
                      _buildInfoRow(
                        'Status',
                        book.processingStatus == 'completed'
                            ? 'Reflow Available'
                            : book.processingStatus.toUpperCase(),
                        theme,
                      ),
                      _buildInfoRow(
                        'Reading Progress',
                        '${(book.readingProgress.clamp(0.0, 1.0) * 100).toStringAsFixed(0)}%',
                        theme,
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  _buildInfoSection(
                    theme: theme,
                    title: 'Annotations',
                    children: [
                      _buildInfoRow(
                        'Bookmarks',
                        bookmarksCount.toString(),
                        theme,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
        loading: () => Center(
          child: CircularProgressIndicator(color: theme.colorScheme.secondary),
        ),
        error: (err, stack) => Center(child: Text('Error: $err')),
      ),
    );
  }

  Widget _buildInfoSection({
    required ThemeData theme,
    required String title,
    required List<Widget> children,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: theme.colorScheme.primary,
          ),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: theme.cardColor,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: theme.colorScheme.outlineVariant),
          ),
          child: Column(children: children),
        ),
      ],
    );
  }

  Widget _buildInfoRow(String label, String value, ThemeData theme) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 2,
            child: Text(
              label,
              style: TextStyle(
                color: theme.colorScheme.primary.withValues(alpha: 0.6),
                fontSize: 14,
              ),
            ),
          ),
          Expanded(
            flex: 3,
            child: Text(
              value,
              style: TextStyle(
                color: theme.colorScheme.primary,
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _formatBytes(int bytes) {
    if (bytes <= 0) return "0 B";
    const suffixes = ["B", "KB", "MB", "GB", "TB"];
    var i = (bytes.bitLength - 1) ~/ 10;
    return '${(bytes / (1 << (i * 10))).toStringAsFixed(1)} ${suffixes[i]}';
  }

  void _showRenameDialog(
    BuildContext context,
    WidgetRef ref,
    String currentTitle,
  ) {
    final controller = TextEditingController(text: currentTitle);
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Theme.of(context).cardColor,
        title: const Text('Rename Document'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(hintText: 'Document title'),
          autofocus: true,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              final newTitle = controller.text.trim();
              if (newTitle.isNotEmpty && newTitle != currentTitle) {
                await ref
                    .read(bookRepositoryProvider)
                    .renameBook(bookId, newTitle);
                ref.invalidate(bookByIdProvider(bookId));
              }
              if (ctx.mounted) Navigator.pop(ctx);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  void _showDeleteConfirmation(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Theme.of(context).cardColor,
        title: const Text('Delete Document'),
        content: const Text(
          'Are you sure you want to delete this document? This will remove the file from your local library, and delete all associated progress and bookmarks. This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            onPressed: () async {
              await ref.read(bookRepositoryProvider).deleteBook(bookId);
              if (ctx.mounted) {
                Navigator.pop(ctx); // Close dialog
                context.go('/library'); // Return to library
              }
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
}
