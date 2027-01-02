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

/// The projects a reader might recognise, and what each does here.
const _mainParts = {
  'flutter': ('Flutter', 'Draws the whole app'),
  'pdfrx': ('PDF viewer', 'Opens your PDF books'),
  'google_mlkit_text_recognition': ('Text recognition', 'Reads scanned pages'),
  'page_flip_view': ('Page curl', 'Turns the pages'),
  'drift': ('Library storage', 'Keeps your books and reading place'),
  'flutter_riverpod': ('Riverpod', 'Keeps screens up to date'),
  'go_router': ('Navigation', 'Moves between screens'),
  'file_picker': ('File picker', 'Lets you choose a book'),
  'google_fonts': ('Google Fonts', 'Loads the typefaces'),
  'archive': ('Archive', 'Unpacks EPUB books'),
  'xml': ('XML reader', 'Reads EPUB chapters'),
  'http': ('Web requests', 'Searches for free books'),
};

/// What a licence lets people do, and what it asks in return.
({List<String> can, List<String> must}) _terms(String name) => (
      can: const ['Use it for free', 'Change it', 'Share it inside apps'],
      must: switch (name) {
        'Apache 2.0' => const ['Keep the copyright and licence notice', 'Say which files were changed'],
        'Mozilla Public License' => const ['Keep the notices', 'Share changes made to its own files'],
        'LGPL' => const ['Keep the notices', 'Share changes made to the library'],
        'Open Font License' => const ['Keep the licence with the font', 'Not sell the font on its own'],
        'BSD' => const ['Keep the copyright notice', 'Not claim its authors endorse the app'],
        _ => const ['Keep the copyright notice'],
      },
    );

bool _isFont(PackageLicenseData p) => p.packageName.endsWith(' font');

/// "path_provider" and "PlusJakartaSans font" as ordinary words.
String _friendlyName(String package) {
  final main = _mainParts[package];
  if (main != null) return main.$1;
  final words = package
      .replaceAll(' font', '')
      .replaceAll(RegExp('[_-]+'), ' ')
      .replaceAllMapped(RegExp('([a-z])([A-Z])'), (m) => '${m[1]} ${m[2]}')
      .trim();
  return words.isEmpty ? package : words[0].toUpperCase() + words.substring(1);
}

String _textOf(LicenseEntry entry) => entry.paragraphs.map((p) => p.text).join(' ');

class PremiumLicenseScreen extends StatefulWidget {
  const PremiumLicenseScreen({super.key});

  @override
  State<PremiumLicenseScreen> createState() => _PremiumLicenseScreenState();
}

class _PremiumLicenseScreenState extends State<PremiumLicenseScreen> {
  List<PackageLicenseData>? _all;
  String _query = '';
  bool _showRest = false;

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
      ..sort((a, b) => _friendlyName(a.packageName).toLowerCase().compareTo(_friendlyName(b.packageName).toLowerCase()));
    if (mounted) setState(() => _all = all);
  }

  Widget _section(String title) => Padding(
        padding: const EdgeInsets.fromLTRB(4, 14, 4, 10),
        child: Text(title, style: FolioUi.heading(context)),
      );

  Widget _tile(PackageLicenseData package) {
    final kind = describeLicense(_textOf(package.entries.first));
    final does = _mainParts[package.packageName]?.$2;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Pressable(
        child: Material(
          color: FolioUi.panel(context),
          borderRadius: BorderRadius.circular(18),
          child: ListTile(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
            title: Text(_friendlyName(package.packageName), style: FolioUi.bookTitle(context)),
            subtitle: Text(does ?? kind.name, style: FolioUi.small(context)),
            trailing: Icon(Icons.chevron_right_rounded, color: FolioUi.muted(context)),
            onTap: () => context.push('/licenses/detail', extra: package),
          ),
        ),
      ),
    );
  }

  /// Headings and rows, in the order they are read.
  List<Widget> _rows(List<PackageLicenseData> all) {
    if (_query.isNotEmpty) {
      final found = all.where((p) =>
          '${p.packageName} ${_friendlyName(p.packageName)}'.toLowerCase().contains(_query));
      return [
        if (found.isEmpty)
          Padding(padding: const EdgeInsets.all(24), child: Text('Nothing found', style: FolioUi.small(context))),
        for (final p in found) _tile(p),
      ];
    }
    final main = all.where((p) => _mainParts.containsKey(p.packageName)).toList();
    final fonts = all.where(_isFont).toList();
    final rest = all.where((p) => !_isFont(p) && !_mainParts.containsKey(p.packageName)).toList();
    return [
      Container(
        padding: const EdgeInsets.all(20),
        decoration: FolioUi.card(context),
        child: Text(
          'Folio is built with free work shared by other people. Each one has a licence: '
          'a short set of rules for using it. You do not need to pay or accept anything.',
          style: FolioUi.body(context).copyWith(height: 1.6),
        ),
      ),
      if (main.isNotEmpty) _section('Main parts of the app'),
      for (final p in main) _tile(p),
      if (fonts.isNotEmpty) _section('Fonts'),
      for (final p in fonts) _tile(p),
      if (rest.isNotEmpty)
        TextButton.icon(
          style: TextButton.styleFrom(foregroundColor: FolioTheme.coral),
          onPressed: () => setState(() => _showRest = !_showRest),
          icon: Icon(_showRest ? Icons.expand_less_rounded : Icons.expand_more_rounded),
          label: Text(_showRest ? 'Hide smaller parts' : 'Show ${rest.length} smaller parts'),
        ),
      if (_showRest)
        for (final p in rest) _tile(p),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final all = _all;
    final rows = all == null ? const <Widget>[] : _rows(all);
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
                    itemCount: rows.length,
                    itemBuilder: (context, i) => rows[i],
                  ),
          ),
        ]),
      ),
    );
  }
}

class LicenseDetailScreen extends StatefulWidget {
  final PackageLicenseData package;

  const LicenseDetailScreen({super.key, required this.package});

  @override
  State<LicenseDetailScreen> createState() => _LicenseDetailScreenState();
}

class _LicenseDetailScreenState extends State<LicenseDetailScreen> {
  bool _legal = false;

  Widget _point(IconData icon, Color color, String text) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Icon(icon, size: 20, color: color),
          const SizedBox(width: 10),
          Expanded(child: Text(text, style: FolioUi.body(context).copyWith(height: 1.4))),
        ]),
      );

  Widget _summary(String name, String meaning) {
    final terms = _terms(name);
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(20),
      decoration: FolioUi.card(context),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(name, style: FolioUi.heading(context).copyWith(color: FolioTheme.coral)),
        const SizedBox(height: 4),
        Text(meaning, style: FolioUi.small(context).copyWith(fontSize: 13)),
        // Only a licence we recognise gets a summary of its terms.
        if (name != 'Licence') ...[
          const SizedBox(height: 18),
          Text('Anyone may', style: FolioUi.bookTitle(context)),
          const SizedBox(height: 10),
          for (final t in terms.can) _point(Icons.check_circle_rounded, const Color(0xFF4E8A5A), t),
          const SizedBox(height: 8),
          Text('But must', style: FolioUi.bookTitle(context)),
          const SizedBox(height: 10),
          for (final t in terms.must) _point(Icons.info_rounded, FolioTheme.coral, t),
        ],
      ]),
    );
  }

  @override
  Widget build(BuildContext context) {
    final package = widget.package;
    final text = readerFont('serif').copyWith(fontSize: 15, height: 1.65, color: FolioUi.ink(context));
    // One card for each different licence, however many files carry it.
    final kinds = <String, String>{};
    for (final entry in package.entries) {
      final kind = describeLicense(_textOf(entry));
      kinds[kind.name] = kind.meaning;
    }
    final paragraphs = [
      if (_legal)
        for (final entry in package.entries) ...entry.paragraphs,
    ];
    final top = <Widget>[
      for (final kind in kinds.entries) _summary(kind.key, kind.value),
      TextButton.icon(
        style: TextButton.styleFrom(foregroundColor: FolioTheme.coral),
        onPressed: () => setState(() => _legal = !_legal),
        icon: Icon(_legal ? Icons.expand_less_rounded : Icons.expand_more_rounded),
        label: Text(_legal ? 'Hide the full legal text' : 'Show the full legal text'),
      ),
    ];
    return Scaffold(
      backgroundColor: FolioUi.bg(context),
      appBar: AppBar(
        leading: IconButton(icon: const Icon(Icons.arrow_back_rounded), onPressed: () => context.pop()),
        title: Text(_friendlyName(package.packageName), style: FolioUi.heading(context)),
      ),
      body: SelectionArea(
        child: ListView.builder(
          padding: const EdgeInsets.fromLTRB(FolioUi.margin, 8, FolioUi.margin, 32),
          itemCount: top.length + paragraphs.length,
          itemBuilder: (context, i) {
            if (i < top.length) return top[i];
            final p = paragraphs[i - top.length];
            // Centred paragraphs carry a negative indent.
            return Padding(
              padding: EdgeInsets.only(left: p.indent > 0 ? p.indent * 14.0 : 0, bottom: 14),
              child: Text(
                p.text,
                textAlign: p.indent < 0 ? TextAlign.center : TextAlign.start,
                style: p.indent < 0 ? text.copyWith(fontWeight: FontWeight.w700) : text,
              ),
            );
          },
        ),
      ),
    );
  }
}
