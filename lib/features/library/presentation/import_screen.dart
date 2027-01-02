import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../../core/services/file_picker_service.dart';
import '../domain/book_repository.dart';
import '../../../core/theme/app_colors.dart';
import '../domain/extraction/extraction_pipeline.dart';

enum ImportState { initial, picking, importing, processing, complete, error }

class ImportScreen extends ConsumerStatefulWidget {
  const ImportScreen({super.key});

  @override
  ConsumerState<ImportScreen> createState() => _ImportScreenState();
}

class _ImportScreenState extends ConsumerState<ImportScreen> {
  ImportState _state = ImportState.initial;
  String? _errorMessage;
  String? _importedBookId;
  StreamSubscription? _bookSubscription;
  double _progress = 0.0;

  @override
  void dispose() {
    _bookSubscription?.cancel();
    super.dispose();
  }

  Future<void> _startImport() async {
    setState(() {
      _state = ImportState.picking;
      _errorMessage = null;
      _progress = 0.0;
    });

    try {
      final result = await ref
          .read(filePickerProvider)
          .pickFiles(type: FileType.custom, allowedExtensions: ['pdf', 'epub']);

      if (result.isEmpty) {
        setState(() {
          _state = ImportState.initial;
        });
        return;
      }

      final file = result.first;

      if (!await file.exists() || await file.length() == 0) {
        throw Exception('The selected file is empty or inaccessible.');
      }

      setState(() {
        _state = ImportState.importing;
      });

      // 1. Import book (copy to private storage, save to DB)
      final bookId = await ref.read(bookRepositoryProvider).importBook(file);
      _importedBookId = bookId;

      setState(() {
        _state = ImportState.processing;
      });

      _bookSubscription = ref
          .read(bookRepositoryProvider)
          .watchAllBooks()
          .listen((books) {
            if (!mounted) return;
            try {
              final updatedBook = books.firstWhere((b) => b.id == bookId);
              if (updatedBook.processingStatus == 'completed') {
                setState(() {
                  _state = ImportState.complete;
                  _progress = 1.0;
                });
                _bookSubscription?.cancel();
              } else if (updatedBook.processingStatus == 'failed') {
                setState(() {
                  _state = ImportState.error;
                  _errorMessage = updatedBook.processingError ?? 'Processing failed.';
                });
                _bookSubscription?.cancel();
              } else {
                // update progress
                setState(() {
                  _progress = updatedBook.readingProgress;
                });
              }
            } catch (_) {}
          });

      // 2. Trigger Extraction Pipeline
      await ref.read(extractionPipelineProvider).processBook(bookId, askPassword: _askPassword);
    } catch (e) {
      if (mounted) {
        setState(() {
          _state = ImportState.error;
          _errorMessage = e.toString();
        });
      }
    }
  }

  Future<String?> _askPassword() async {
    if (!mounted) return null;
    var value = '';
    return showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('PDF password'),
        content: TextField(obscureText: true, autofocus: true, onChanged: (v) => value = v),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          TextButton(onPressed: () => Navigator.pop(context, value), child: const Text('Open')),
        ],
      ),
    );
  }

  void _openDocument() {
    if (_importedBookId != null) {
      context.replace('/reader/$_importedBookId');
    }
  }

  void _viewDetails() {
    if (_importedBookId != null) {
      context.replace('/document/$_importedBookId');
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.colorScheme.surface,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => context.pop(
            _state == ImportState.complete ? _importedBookId : null,
          ),
        ),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Spacer(flex: 2),
              Icon(
                    _getIconForState(),
                    size: 80,
                    color: theme.colorScheme.primary.withValues(alpha: 0.8),
                  )
                  .animate(target: 1, key: ValueKey(_state))
                  .scale(
                    duration: 600.ms,
                    curve: Curves.elasticOut,
                    begin: const Offset(0.5, 0.5),
                  )
                  .fadeIn(duration: 400.ms)
                  .shimmer(
                    delay: 200.ms,
                    duration: 1200.ms,
                    color: theme.colorScheme.primary.withValues(alpha: 0.5),
                    blendMode: BlendMode.srcATop,
                  ),
              const SizedBox(height: 32),
              Text(
                    _getTitleForState(),
                    textAlign: TextAlign.center,
                    style: theme.textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.5,
                      color: theme.colorScheme.onSurface,
                    ),
                  )
                  .animate(target: 1, key: ValueKey('title_$_state'))
                  .fadeIn(duration: 600.ms, delay: 100.ms)
                  .slideY(
                    begin: 0.2,
                    end: 0,
                    duration: 600.ms,
                    curve: Curves.easeOutQuart,
                  )
                  .blurXY(begin: 4, end: 0, duration: 400.ms, delay: 100.ms),
              const SizedBox(height: 16),
              Text(
                    _getSubtitleForState(),
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyLarge?.copyWith(
                      color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
                      height: 1.5,
                    ),
                  )
                  .animate(target: 1, key: ValueKey('subtitle_$_state'))
                  .fadeIn(duration: 600.ms, delay: 200.ms)
                  .slideY(
                    begin: 0.2,
                    end: 0,
                    duration: 600.ms,
                    curve: Curves.easeOutQuart,
                  )
                  .blurXY(begin: 4, end: 0, duration: 400.ms, delay: 200.ms),
              const SizedBox(height: 48),
              if (_state == ImportState.processing ||
                  _state == ImportState.importing) ...[
                LinearProgressIndicator(
                  value: _state == ImportState.processing && _progress > 0
                      ? _progress
                      : null,
                  backgroundColor: theme.colorScheme.surfaceContainerHighest,
                  valueColor: AlwaysStoppedAnimation<Color>(
                    theme.colorScheme.primary,
                  ),
                  borderRadius: BorderRadius.circular(4),
                ),
                const SizedBox(height: 16),
                Text(
                      _state == ImportState.importing
                          ? 'Copying securely to Folio...'
                          : 'Extracting text and preparing pages...',
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurface.withValues(
                          alpha: 0.5,
                        ),
                      ),
                    )
                    .animate(
                      onPlay: (controller) => controller.repeat(reverse: true),
                    )
                    .fade(begin: 0.6, end: 1.0, duration: 1000.ms),
              ],
              if (_state == ImportState.initial || _state == ImportState.error)
                ElevatedButton.icon(
                  onPressed: _startImport,
                  icon: const Icon(Icons.file_upload),
                  label: Text(
                    _state == ImportState.error
                        ? 'Try Again'
                        : 'Choose PDF Document',
                  ),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              if (_state == ImportState.complete) ...[
                ElevatedButton.icon(
                      onPressed: () {
                        // Update preferred mode to original and open
                        if (_importedBookId != null) {
                          ref
                              .read(booksDaoProvider)
                              .getBookById(_importedBookId!)
                              .then((book) {
                                if (book != null) {
                                  ref
                                      .read(booksDaoProvider)
                                      .updateBook(
                                        book.copyWith(
                                          preferredReadingMode: 'original',
                                        ),
                                      );
                                }
                                _openDocument();
                              });
                        }
                      },
                      icon: const Icon(Icons.picture_as_pdf_outlined),
                      label: const Text('Read Original PDF'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: theme.colorScheme.primary,
                        foregroundColor: theme.colorScheme.onPrimary,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        elevation: 4,
                        shadowColor: theme.colorScheme.primary.withValues(
                          alpha: 0.4,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                    )
                    .animate()
                    .slideY(
                      begin: 0.2,
                      end: 0,
                      duration: 600.ms,
                      delay: 400.ms,
                      curve: Curves.easeOutQuart,
                    )
                    .fadeIn(duration: 600.ms, delay: 400.ms)
                    .shimmer(
                      delay: 1000.ms,
                      duration: 1500.ms,
                      color: Colors.white.withValues(alpha: 0.2),
                    ),
                const SizedBox(height: 12),
                ElevatedButton.icon(
                      onPressed: () {
                        // Update preferred mode to reflow and open
                        if (_importedBookId != null) {
                          ref
                              .read(booksDaoProvider)
                              .getBookById(_importedBookId!)
                              .then((book) {
                                if (book != null) {
                                  ref
                                      .read(booksDaoProvider)
                                      .updateBook(
                                        book.copyWith(
                                          preferredReadingMode: 'reflow',
                                        ),
                                      );
                                }
                                _openDocument();
                              });
                        }
                      },
                      icon: const Icon(Icons.article_outlined),
                      label: const Text('Read in Reflow'),
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        elevation: 0,
                        backgroundColor: AppColors.mutedOliveAccent,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                    )
                    .animate()
                    .slideY(
                      begin: 0.2,
                      end: 0,
                      duration: 600.ms,
                      delay: 500.ms,
                      curve: Curves.easeOutQuart,
                    )
                    .fadeIn(duration: 600.ms, delay: 500.ms),
                const SizedBox(height: 12),
                TextButton(
                      onPressed: _viewDetails,
                      child: Text(
                        'View Details',
                        style: theme.textTheme.labelLarge?.copyWith(
                          color: theme.colorScheme.primary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    )
                    .animate()
                    .slideY(
                      begin: 0.2,
                      end: 0,
                      duration: 600.ms,
                      delay: 600.ms,
                      curve: Curves.easeOutQuart,
                    )
                    .fadeIn(duration: 600.ms, delay: 600.ms),
              ],
              if (_state == ImportState.error &&
                  _errorMessage != null &&
                  _errorMessage!.contains('Duplicate')) ...[
                const SizedBox(height: 12),
                ElevatedButton.icon(
                  onPressed: _openDocument,
                  icon: const Icon(Icons.menu_book),
                  label: const Text('Open Existing Document'),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    elevation: 0,
                    backgroundColor: AppColors.mutedOliveAccent,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ],
              const Spacer(flex: 3),
            ],
          ),
        ),
      ),
    );
  }

  IconData _getIconForState() {
    switch (_state) {
      case ImportState.initial:
      case ImportState.picking:
        return Icons.post_add_rounded;
      case ImportState.importing:
        return Icons.drive_folder_upload_rounded;
      case ImportState.processing:
        return Icons.document_scanner_rounded;
      case ImportState.complete:
        return Icons.check_circle_outline_rounded;
      case ImportState.error:
        return Icons.error_outline_rounded;
    }
  }

  String _getTitleForState() {
    switch (_state) {
      case ImportState.initial:
      case ImportState.picking:
        return 'Import to Folio';
      case ImportState.importing:
        return 'Importing...';
      case ImportState.processing:
        return 'Optimizing Document';
      case ImportState.complete:
        return 'Import Complete';
      case ImportState.error:
        return 'Import Failed';
    }
  }

  String _getSubtitleForState() {
    switch (_state) {
      case ImportState.initial:
      case ImportState.picking:
        return 'Folio will copy your PDF into private, offline storage and optimize it for a premium reading experience.';
      case ImportState.importing:
        return 'Moving your document into Folio\'s local library.';
      case ImportState.processing:
        return 'Preparing text for Reflow Reader and indexing content for offline search. This may take a moment.';
      case ImportState.complete:
        return 'Your document is ready to read.';
      case ImportState.error:
        return _errorMessage ?? 'An unknown error occurred during import.';
    }
  }
}
