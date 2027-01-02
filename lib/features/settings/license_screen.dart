import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/folio_theme.dart';
import '../../core/theme/folio_ui.dart';
import '../../core/widgets/liquid.dart';
import '../../core/widgets/smooth.dart';
import '../library/presentation/reading_style.dart';

class PackageLicenseData {
  final String packageName;
  final List<LicenseEntry> entries;

  PackageLicenseData(this.packageName, this.entries);
}

/// The common licences, and what each one means in everyday words.
({String name, String meaning}) describeLicense(String text) {
  final t = text.toLowerCase().replaceAll(RegExp(r'\s+'), ' ');
  if (t.contains('apache license')) {
    return (name: 'Apache 2.0', meaning: 'Free to use and change. Keep the notices; patent rights are included.');
  }
  if (t.contains('mozilla public license')) {
    return (name: 'Mozilla Public License', meaning: 'Free to use. Changes to its own files must be shared.');
  }
  if (t.contains('sil open font license')) {
    return (name: 'Open Font License', meaning: 'A free font that may be used and shared with apps.');
  }
  if (t.contains('gnu lesser general public')) {
    return (name: 'LGPL', meaning: 'Free to use. Changes to the library itself must be shared.');
  }
  if (t.contains('permission is hereby granted, free of charge')) {
    return (name: 'MIT', meaning: 'Free to use, change and share. Keep the copyright notice.');
  }
  if (t.contains('redistribution and use in source and binary forms')) {
    return (name: 'BSD', meaning: 'Free to use and share. Keep the notice; do not imply endorsement.');
  }
  return (name: 'Licence', meaning: 'The full terms are below.');
}

class PremiumLicenseScreen extends StatefulWidget {
  const PremiumLicenseScreen({super.key});

  @override
  State<PremiumLicenseScreen> createState() => _PremiumLicenseScreenState();
}

class _PremiumLicenseScreenState extends State<PremiumLicenseScreen> {
  List<PackageLicenseData>? _all;
  String _query = '';

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final map = <String, List<LicenseEntry>>{};
    await for (final entry in LicenseRegistry.licenses) {
      for (final package in entry.packages) {
        map.putIfAbsent(package, () => []).add(entry);
      }
    }
    final all = [for (final e in map.entries) PackageLicenseData(e.key, e.value)]
      ..sort((a, b) => a.packageName.toLowerCase().compareTo(b.packageName.toLowerCase()));
    if (mounted) setState(() => _all = all);
  }

  @override
  Widget build(BuildContext context) {
    final all = _all;
    final shown = all?.where((p) => p.packageName.toLowerCase().contains(_query)).toList() ?? [];
    return Scaffold(
      backgroundColor: FolioUi.bg(context),
      body: SafeArea(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(6, 8, FolioUi.margin, 0),
            child: Row(children: [
              IconButton(icon: const Icon(Icons.arrow_back_rounded), onPressed: () => context.pop()),
              Text('Open source', style: FolioUi.title(context)),
            ]),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(FolioUi.margin, 8, FolioUi.margin, 4),
            child: Text('Folio is built with these free projects. Tap one to read its licence.',
                style: FolioUi.small(context).copyWith(fontSize: 14)),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: FolioUi.margin, vertical: 10),
            child: TextField(
              onChanged: (v) => setState(() => _query = v.trim().toLowerCase()),
              decoration: InputDecoration(
                hintText: 'Search',
                prefixIcon: const Icon(Icons.search_rounded),
                filled: true,
                fillColor: FolioUi.panel(context),
                border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(FolioUi.pill), borderSide: BorderSide.none),
              ),
            ),
          ),
          Expanded(
            child: all == null
                ? const Center(child: BookLoader())
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(FolioUi.margin, 4, FolioUi.margin, 24),
                    itemCount: shown.length,
                    itemBuilder: (context, i) {
                      final package = shown[i];
                      final kind = describeLicense(package.entries.first.paragraphs.map((p) => p.text).join(' '));
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: Pressable(
                          child: Material(
                            color: FolioUi.panel(context),
                            borderRadius: BorderRadius.circular(18),
                            child: ListTile(
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                              title: Text(package.packageName, style: FolioUi.bookTitle(context)),
                              subtitle: Text(kind.name, style: FolioUi.small(context)),
                              trailing: Icon(Icons.chevron_right_rounded, color: FolioUi.muted(context)),
                              onTap: () => context.push('/licenses/detail', extra: package),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ]),
      ),
    );
  }
}

class LicenseDetailScreen extends StatelessWidget {
  final PackageLicenseData package;

  const LicenseDetailScreen({super.key, required this.package});

  @override
  Widget build(BuildContext context) {
    final text = readerFont('serif').copyWith(fontSize: 15, height: 1.65, color: FolioUi.ink(context));
    return Scaffold(
      backgroundColor: FolioUi.bg(context),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        leading: IconButton(icon: const Icon(Icons.arrow_back_rounded), onPressed: () => context.pop()),
        title: Text(package.packageName, style: FolioUi.heading(context)),
      ),
      body: SelectionArea(
        child: ListView.builder(
          padding: const EdgeInsets.fromLTRB(FolioUi.margin, 8, FolioUi.margin, 32),
          itemCount: package.entries.length,
          itemBuilder: (context, i) {
            final paragraphs = package.entries[i].paragraphs.toList();
            final kind = describeLicense(paragraphs.map((p) => p.text).join(' '));
            return Container(
              margin: const EdgeInsets.only(bottom: 16),
              padding: const EdgeInsets.all(20),
              decoration: FolioUi.card(context),
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                Text(kind.name, style: FolioUi.heading(context).copyWith(color: FolioTheme.coral)),
                const SizedBox(height: 4),
                Text(kind.meaning, style: FolioUi.small(context).copyWith(fontSize: 13)),
                const Divider(height: 28),
                for (final p in paragraphs)
                  Padding(
                    // Centred paragraphs carry a negative indent.
                    padding: EdgeInsets.only(left: p.indent > 0 ? p.indent * 14.0 : 0, bottom: 14),
                    child: Text(
                      p.text,
                      textAlign: p.indent < 0 ? TextAlign.center : TextAlign.start,
                      style: p.indent < 0 ? text.copyWith(fontWeight: FontWeight.w700) : text,
                    ),
                  ),
              ]),
            );
          },
        ),
      ),
    );
  }
}
