import 'package:flutter/material.dart';

import '../theme/folio_theme.dart';
import '../theme/folio_ui.dart';
import 'folio_native.dart';

const _sizes = [
  ('small', 'Small', 'Progress at a glance · 2 × 2', Icons.crop_square_rounded),
  ('wide', 'Wide', 'Cover, title and progress · 4 × 2', Icons.crop_16_9_rounded),
  ('large', 'Large', 'Big cover and resume button · 4 × 3', Icons.crop_din_rounded),
];

/// Lets the reader pick a widget and asks Android to put it on the home
/// screen, saying how to do it by hand where the launcher cannot.
Future<void> addHomeWidget(BuildContext context) async {
  final messenger = ScaffoldMessenger.of(context);
  final size = await showModalBottomSheet<String>(
    context: context,
    useRootNavigator: true,
    backgroundColor: FolioUi.panel(context),
    builder: (context) => SafeArea(
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        const SizedBox(height: 18),
        Text('Choose a widget', style: FolioUi.heading(context)),
        const SizedBox(height: 8),
        for (final (id, name, detail, icon) in _sizes)
          ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 24),
            leading: Icon(icon, color: FolioTheme.coral, size: 30),
            title: Text(name, style: FolioUi.body(context).copyWith(fontWeight: FontWeight.w700)),
            subtitle: Text(detail, style: FolioUi.small(context)),
            onTap: () => Navigator.of(context).pop(id),
          ),
        const SizedBox(height: 10),
      ]),
    ),
  );
  if (size == null || await FolioNative.pinWidget(size)) return;
  messenger.showSnackBar(const SnackBar(
    content: Text('Long-press your home screen, choose Widgets, then Folio.'),
  ));
}
