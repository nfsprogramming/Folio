import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:file_picker/file_picker.dart';
import 'package:go_router/go_router.dart';

import '../../features/library/domain/book_repository.dart';
import '../services/file_picker_service.dart';
import '../theme/folio_theme.dart';

class ImportBookDialog extends ConsumerStatefulWidget {
  const ImportBookDialog({super.key});

  static Future<void> show(BuildContext context) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => const ImportBookDialog(),
    );
  }

  @override
  ConsumerState<ImportBookDialog> createState() => _ImportBookDialogState();
}

class _ImportBookDialogState extends ConsumerState<ImportBookDialog> {
  bool _isLoading = false;
  String? _statusText;

  Future<void> _pickAndImport() async {
    setState(() {
      _isLoading = true;
      _statusText = 'Opening file selector...';
    });

    try {
      final files = await ref
          .read(filePickerProvider)
          .pickFiles(type: FileType.custom, allowedExtensions: ['pdf']);

      if (files.isNotEmpty) {
        final file = files.first;
        setState(() {
          _statusText = 'Importing into library...';
        });
        final bookId = await ref.read(bookRepositoryProvider).importBook(file);
        if (mounted) {
          Navigator.of(context).pop();
          context.push('/document/$bookId');
        }
        return;
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Import failed: $e')));
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _statusText = null;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final panelColor = isDark ? FolioTheme.darkPanel : FolioTheme.lightPanel;
    final inkColor = isDark ? FolioTheme.darkInk : FolioTheme.lightInk;
    final mutedColor = isDark ? FolioTheme.darkMuted : FolioTheme.lightMuted;

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: panelColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: mutedColor.withValues(alpha: 0.3),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'Add to Library',
              style: GoogleFonts.literata(
                color: inkColor,
                fontSize: 22,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Select a PDF document from your device to add to your Folio collection.',
              style: GoogleFonts.plusJakartaSans(
                color: mutedColor,
                fontSize: 13,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 24),
            if (_isLoading) ...[
              Center(
                child: Column(
                  children: [
                    const CircularProgressIndicator(color: FolioTheme.coral),
                    const SizedBox(height: 12),
                    Text(
                      _statusText ?? 'Processing...',
                      style: GoogleFonts.plusJakartaSans(
                        color: mutedColor,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
            ] else ...[
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: _pickAndImport,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: FolioTheme.coral,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                  icon: const Icon(Icons.file_upload_outlined, size: 20),
                  label: Text(
                    'Choose PDF File',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: () {
                    Navigator.of(context).pop();
                    context.push('/import');
                  },
                  style: OutlinedButton.styleFrom(
                    foregroundColor: inkColor,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    side: BorderSide(
                      color: isDark
                          ? FolioTheme.darkLine
                          : FolioTheme.lightLine,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                  child: Text(
                    'Advanced Import Screen',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
