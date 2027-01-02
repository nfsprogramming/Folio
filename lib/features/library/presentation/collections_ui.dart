import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/folio_theme.dart';
import '../../../core/theme/folio_ui.dart';
import '../../../core/theme/theme_provider.dart';
import '../domain/collections.dart';

class CollectionsNotifier extends Notifier<Collections> {
  @override
  Collections build() {
    try {
      return decodeCollections(ref.watch(sharedPreferencesProvider).getString('collections'));
    } catch (_) {
      return {};
    }
  }

  void save(Collections next) {
    state = next;
    ref.read(sharedPreferencesProvider).setString('collections', encodeCollections(next));
  }
}

final collectionsProvider = NotifierProvider<CollectionsNotifier, Collections>(CollectionsNotifier.new);

/// Asks for a name. Null when cancelled or left empty.
Future<String?> askCollectionName(BuildContext context) async {
  var name = '';
  final result = await showDialog<String>(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('New collection'),
      content: TextField(
        autofocus: true,
        maxLength: 30,
        textCapitalization: TextCapitalization.sentences,
        decoration: const InputDecoration(hintText: 'Classics, To read…'),
        onChanged: (v) => name = v,
        onSubmitted: (v) => Navigator.pop(context, v),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
        TextButton(onPressed: () => Navigator.pop(context, name), child: const Text('Create')),
      ],
    ),
  );
  final trimmed = result?.trim() ?? '';
  return trimmed.isEmpty ? null : trimmed;
}

/// Chooses which collections a book is in.
Future<void> showBookCollections(BuildContext context, String bookId, String title) => showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      backgroundColor: FolioUi.panel(context),
      builder: (_) => Consumer(builder: (context, ref, _) {
        final all = ref.watch(collectionsProvider);
        final notifier = ref.read(collectionsProvider.notifier);
        return SafeArea(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.7),
            child: ListView(shrinkWrap: true, padding: const EdgeInsets.all(FolioUi.margin), children: [
              Text(title, maxLines: 2, overflow: TextOverflow.ellipsis, style: FolioUi.heading(context)),
              const SizedBox(height: 6),
              for (final e in all.entries)
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  activeColor: FolioTheme.coral,
                  title: Text(e.key, style: FolioUi.body(context)),
                  value: e.value.contains(bookId),
                  onChanged: (on) => notifier.save(withBook(all, e.key, bookId, on ?? false)),
                ),
              TextButton.icon(
                onPressed: () async {
                  final name = await askCollectionName(context);
                  if (name != null) {
                    notifier.save(withBook(ref.read(collectionsProvider), name, bookId, true));
                  }
                },
                icon: const Icon(Icons.add_rounded),
                label: const Text('New collection'),
              ),
            ]),
          ),
        );
      }),
    );

/// The row of collections above the library. Hold one to delete it.
class CollectionChips extends ConsumerWidget {
  final String? selected;
  final ValueChanged<String?> onSelected;
  const CollectionChips({super.key, required this.selected, required this.onSelected});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final all = ref.watch(collectionsProvider);
    final notifier = ref.read(collectionsProvider.notifier);

    Future<void> delete(String name) async {
      final sure = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text('Delete "$name"?'),
          content: const Text('The books stay in your library.'),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
            TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('Delete')),
          ],
        ),
      );
      if (sure != true) return;
      notifier.save({...ref.read(collectionsProvider)}..remove(name));
      if (selected == name) onSelected(null);
    }

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: FolioUi.margin),
      child: Row(children: [
        for (final name in all.keys)
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: GestureDetector(
              onLongPress: () => delete(name),
              child: FilterChip(
                label: Text(name),
                selected: selected == name,
                onSelected: (on) => onSelected(on ? name : null),
              ),
            ),
          ),
        ActionChip(
          avatar: const Icon(Icons.add_rounded, size: 18),
          label: const Text('Collection'),
          onPressed: () async {
            final name = await askCollectionName(context);
            if (name == null) return;
            final now = ref.read(collectionsProvider);
            if (!now.containsKey(name)) notifier.save({...now, name: <String>{}});
            if (context.mounted) {
              ScaffoldMessenger.of(context)
                  .showSnackBar(const SnackBar(content: Text('Press and hold a book to add it.')));
            }
          },
        ),
      ]),
    );
  }
}
