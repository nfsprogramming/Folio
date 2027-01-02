import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/backup/backup_service.dart';
import '../../core/platform/folio_native.dart';
import '../../core/theme/folio_theme.dart';
import '../../core/theme/folio_ui.dart';
import '../../core/theme/theme_provider.dart';
import '../library/domain/book_repository.dart';

/// Back up to one file and restore from it. No account is needed.
class BackupCard extends ConsumerStatefulWidget {
  const BackupCard({super.key});

  @override
  ConsumerState<BackupCard> createState() => _BackupCardState();
}

class _BackupCardState extends ConsumerState<BackupCard> {
  bool _busy = false;

  Future<void> _run(Future<void> Function() work) async {
    if (_busy) return;
    setState(() => _busy = true);
    final messenger = ScaffoldMessenger.of(context);
    try {
      await work();
    } on FormatException {
      messenger.showSnackBar(const SnackBar(content: Text('That file is not a Folio backup.')));
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text('That did not work: $e')));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _backUp() => _run(() async {
        final messenger = ScaffoldMessenger.of(context);
        final saved = await saveBackup(ref.read(appDatabaseProvider), ref.read(sharedPreferencesProvider));
        if (saved) messenger.showSnackBar(const SnackBar(content: Text('Backup saved.')));
      });

  Future<void> _restore() async {
    final sure = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Restore a backup?'),
        content: const Text('The books, notes and settings now in Folio are replaced by those in the backup.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('Choose file')),
        ],
      ),
    );
    if (sure != true || !mounted) return;
    await _run(() async {
      if (!await pickBackup() || !mounted) return;
      await showDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (context) => const AlertDialog(
          title: Text('Ready to restore'),
          content: Text('Folio will restart to finish.'),
          actions: [TextButton(onPressed: FolioNative.restart, child: Text('Restart now'))],
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final last = DateTime.tryParse(ref.watch(sharedPreferencesProvider).getString('last_backup') ?? '');
    final title = FolioUi.body(context).copyWith(fontWeight: FontWeight.w700);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
      decoration: FolioUi.card(context),
      child: Material(
        color: Colors.transparent,
        child: Column(children: [
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.backup_outlined, color: FolioTheme.coral),
            title: Text('Back up to a file', style: title),
            subtitle: Text(
              last == null ? 'Books, reading places, notes and settings' : 'Last backup ${last.day}/${last.month}/${last.year}',
              style: FolioUi.small(context),
            ),
            trailing: _busy
                ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                : null,
            onTap: _backUp,
          ),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.restore_rounded, color: FolioTheme.coral),
            title: Text('Restore from a file', style: title),
            subtitle: Text('Bring back a saved library', style: FolioUi.small(context)),
            onTap: _restore,
          ),
        ]),
      ),
    );
  }
}
