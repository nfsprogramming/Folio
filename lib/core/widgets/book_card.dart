import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../database/app_database.dart';
import '../theme/app_spacing.dart';
import '../theme/app_glass.dart';

import 'package:liquid_glass_easy/liquid_glass_easy.dart';

import '../../features/library/domain/book_repository.dart';
import 'book_cover.dart';

class BookCard extends ConsumerStatefulWidget {
  final BookEntity book;
  final VoidCallback? onFavoriteToggled;
  final bool isListMode;
  final bool isNewlyImported;

  const BookCard({
    super.key,
    required this.book,
    this.onFavoriteToggled,
    this.isListMode = false,
    this.isNewlyImported = false,
  });

  @override
  ConsumerState<BookCard> createState() => _BookCardState();
}

class _BookCardState extends ConsumerState<BookCard> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    // Status visualization
    final isProcessing = widget.book.processingStatus == 'processing';
    final isError = widget.book.processingStatus == 'failed';
    final progress = widget.book.readingProgress.clamp(0.0, 1.0);

    final isDark = theme.brightness == Brightness.dark;

    Widget cardWidget = GestureDetector(
      onTapDown: (_) {
        if (!isProcessing) setState(() => _isPressed = true);
      },
      onTapUp: (_) {
        if (!isProcessing) setState(() => _isPressed = false);
      },
      onTapCancel: () {
        if (!isProcessing) setState(() => _isPressed = false);
      },
      onTap: () {
        if (!isProcessing) {
          context.push('/document/${widget.book.id}');
        }
      },
      child: AnimatedScale(
        scale: _isPressed ? 0.96 : 1.0,
        duration: const Duration(milliseconds: 150),
        curve: Curves.easeOutCubic,
        child: LiquidGlassLens(
          style: AppGlassStyle.card(isDark, cornerRadius: 18),
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              widget.isListMode
                  ? Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        SizedBox(
                          width: 100,
                          child: _buildCoverArea(
                            theme,
                            isProcessing,
                            isError,
                            progress,
                          ),
                        ),
                        Expanded(
                          child: _buildMetadataArea(
                            context,
                            theme,
                            progress,
                            isList: true,
                          ),
                        ),
                      ],
                    )
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(
                          child: _buildCoverArea(
                            theme,
                            isProcessing,
                            isError,
                            progress,
                          ),
                        ),
                        _buildMetadataArea(context, theme, progress),
                      ],
                    ),

              // Favorite Badge
              if (!widget.isListMode)
                Positioned(
                  top: 12.0,
                  right: 12.0,
                  child:
                      GestureDetector(
                            onTap: () async {
                              if (widget.onFavoriteToggled != null) {
                                widget.onFavoriteToggled!();
                              }
                            },
                            child: Container(
                              padding: const EdgeInsets.all(6),
                              decoration: BoxDecoration(
                                color: theme.cardColor.withValues(alpha: 0.9),
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                widget.book.isFavorite
                                    ? Icons.favorite
                                    : Icons.favorite_border,
                                size: 16,
                                color: widget.book.isFavorite
                                    ? theme.colorScheme.error
                                    : theme.colorScheme.onSurface.withValues(
                                        alpha: 0.5,
                                      ),
                              ),
                            ),
                          )
                          .animate(target: widget.book.isFavorite ? 1 : 0)
                          .scaleXY(
                            begin: 1.0,
                            end: 1.2,
                            duration: 200.ms,
                            curve: Curves.easeOut,
                          )
                          .then()
                          .scaleXY(
                            begin: 1.2,
                            end: 1.0,
                            duration: 200.ms,
                            curve: Curves.easeInOut,
                          ),
                ),
            ],
          ),
        ),
      ),
    );

    if (widget.isNewlyImported) {
      return cardWidget
          .animate()
          .fadeIn(duration: 800.ms, curve: Curves.easeOut)
          .slideY(
            begin: -0.2,
            end: 0,
            duration: 800.ms,
            curve: Curves.elasticOut,
          )
          .scaleXY(
            begin: 0.5,
            end: 1.0,
            duration: 800.ms,
            curve: Curves.elasticOut,
          )
          .shimmer(
            delay: 400.ms,
            duration: 1200.ms,
            color: theme.colorScheme.primary.withValues(alpha: 0.3),
          );
    }

    return cardWidget
        .animate()
        .fadeIn(duration: 500.ms, curve: Curves.easeOut)
        .slideY(
          begin: 0.1,
          end: 0,
          duration: 500.ms,
          curve: Curves.easeOutCubic,
        )
        .scaleXY(
          begin: 0.95,
          end: 1.0,
          duration: 500.ms,
          curve: Curves.easeOutCubic,
        );
  }

  Widget _buildCoverArea(
    ThemeData theme,
    bool isProcessing,
    bool isError,
    double progress,
  ) {
    return Stack(
      fit: StackFit.expand,
      children: [
        BookCoverWidget(
          bookId: widget.book.id,
          title: widget.book.title,
          author: widget.book.originalFileName,
          showShadow: false,
          showDetails: true,
        ),

        if (isProcessing)
          Container(
            color: Colors.black.withValues(alpha: 0.6),
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(
                      valueColor: const AlwaysStoppedAnimation(Colors.white),
                      strokeWidth: 2,
                      value: progress > 0 ? progress : null,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.small),
                  Text(
                    '${(progress * 100).toInt()}%',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),

        if (isError)
          Container(
            color: theme.colorScheme.error.withValues(alpha: 0.1),
            child: Center(
              child: Icon(
                Icons.error_outline,
                color: theme.colorScheme.error,
                size: 32,
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildMetadataArea(
    BuildContext context,
    ThemeData theme,
    double progress, {
    bool isList = false,
  }) {
    // Format file size
    String fileSizeStr = '';
    if (widget.book.fileSizeBytes > 0) {
      final kb = widget.book.fileSizeBytes / 1024;
      if (kb > 1024) {
        fileSizeStr = '${(kb / 1024).toStringAsFixed(1)} MB';
      } else {
        fileSizeStr = '${kb.toStringAsFixed(0)} KB';
      }
    }

    return Container(
      padding: const EdgeInsets.all(AppSpacing.small),
      color: theme.cardColor,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: isList ? MainAxisSize.max : MainAxisSize.min,
        mainAxisAlignment: isList
            ? MainAxisAlignment.center
            : MainAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  widget.book.title,
                  maxLines: isList ? 3 : 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                    height: 1.2,
                  ),
                ),
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (isList)
                    IconButton(
                      icon: Icon(
                        widget.book.isFavorite
                            ? Icons.favorite
                            : Icons.favorite_border,
                        size: 20,
                        color: widget.book.isFavorite
                            ? theme.colorScheme.error
                            : theme.colorScheme.onSurface.withValues(
                                alpha: 0.6,
                              ),
                      ),
                      onPressed: widget.onFavoriteToggled,
                      padding: const EdgeInsets.only(right: AppSpacing.small),
                      constraints: const BoxConstraints(),
                    ),
                  _buildOverflowMenu(context),
                ],
              ),
            ],
          ),
          if (isList &&
              widget.book.originalFileName.isNotEmpty &&
              widget.book.originalFileName != widget.book.title) ...[
            const SizedBox(height: AppSpacing.micro),
            Text(
              widget.book.originalFileName,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurface.withValues(alpha: 0.5),
                fontSize: 11,
              ),
            ),
          ],
          if (isList && fileSizeStr.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.micro),
            Text(
              fileSizeStr,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurface.withValues(alpha: 0.4),
                fontSize: 10,
              ),
            ),
          ],
          if (isList) const Spacer(),
          if (!isList) const SizedBox(height: AppSpacing.small),
          Row(
            children: [
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(2),
                  child: LinearProgressIndicator(
                    value: progress,
                    backgroundColor: theme.colorScheme.onSurface.withValues(
                      alpha: 0.1,
                    ),
                    valueColor: AlwaysStoppedAnimation(
                      theme.colorScheme.primary,
                    ),
                    minHeight: 4,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.compact),
              Text(
                '${(progress * 100).toInt()}%',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.5),
                  fontSize: 10,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildOverflowMenu(BuildContext context) {
    return Consumer(
      builder: (context, ref, child) {
        return PopupMenuButton<String>(
          icon: Icon(
            Icons.more_vert,
            size: 20,
            color: Theme.of(context).colorScheme.onSurface
                .withValues(alpha: 0.6),
          ),
          padding: EdgeInsets.zero,
          onSelected: (value) {
            if (value == 'rename') {
              _showRenameDialog(context, ref, widget.book.title);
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
        );
      },
    );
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
                    .renameBook(widget.book.id, newTitle);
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
              await ref.read(bookRepositoryProvider).deleteBook(widget.book.id);
              if (ctx.mounted) {
                Navigator.pop(ctx); // Close dialog
              }
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
}
