import 'package:drift/drift.dart' as drift;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/database/app_database.dart';
import '../../../core/theme/folio_theme.dart';
import '../../../core/theme/folio_ui.dart';
import '../../../core/widgets/smooth.dart';
import '../domain/book_repository.dart';

/// Faces chosen for comfortable long reading.
const readerFonts = {
  'serif': 'Literata',
  'merriweather': 'Merriweather',
  'lora': 'Lora',
  'garamond': 'EB Garamond',
  'crimson': 'Crimson Pro',
  'source': 'Source Serif 4',
  'sans': 'Plus Jakarta Sans',
  'inter': 'Inter',
  'lexend': 'Lexend',
  'atkinson': 'Atkinson Hyperlegible',
  'fell': 'IM Fell English',
  'hand': 'Caveat',
  'typewriter': 'Special Elite',
};

/// A page colour and a typeface that suit each other, applied in one tap.
typedef ReadingCombo = ({String name, String theme, String font, double size, double spacing});

const readingCombos = <ReadingCombo>[
  (name: 'Old Vintage', theme: 'vintage', font: 'fell', size: 19, spacing: 1.5),
  (name: 'Old Letter', theme: 'vintage', font: 'hand', size: 22, spacing: 1.3),
  (name: 'Typewriter', theme: 'ivory', font: 'typewriter', size: 16, spacing: 1.6),
  (name: 'Classic Book', theme: 'sepia', font: 'garamond', size: 19, spacing: 1.4),
  (name: 'Night Lamp', theme: 'coffee', font: 'lora', size: 17, spacing: 1.6),
  (name: 'Easy Read', theme: 'classic', font: 'atkinson', size: 18, spacing: 1.7),
];

TextStyle readerFont(String id, {FontWeight? weight}) =>
    GoogleFonts.getFont(readerFonts[id] ?? 'Literata', fontWeight: weight);

class ReaderSettings {
  final String themeName;
  final double fontSize;
  final double lineHeight;
  final String fontFamily;

  const ReaderSettings({
    this.themeName = 'classic',
    this.fontSize = 16.0,
    this.lineHeight = 1.5,
    this.fontFamily = 'serif',
  });

  ReaderSettings copyWith({String? themeName, double? fontSize, double? lineHeight, String? fontFamily}) =>
      ReaderSettings(
        themeName: themeName ?? this.themeName,
        fontSize: fontSize ?? this.fontSize,
        lineHeight: lineHeight ?? this.lineHeight,
        fontFamily: fontFamily ?? this.fontFamily,
      );
}

class ReaderThemeData {
  final String label;
  final Color backgroundColor;
  final Color textColor;

  const ReaderThemeData._(this.label, this.backgroundColor, this.textColor);

  Color get secondaryTextColor => textColor.withValues(alpha: 0.6);
  Color get dividerColor => textColor.withValues(alpha: 0.18);
  Color get selectionColor => textColor.withValues(alpha: 0.25);
  bool get isDark => backgroundColor.computeLuminance() < 0.2;

  static const Map<String, ReaderThemeData> all = {
    'classic': ReaderThemeData._('Classic', Color(0xFFFFFDF7), Color(0xFF292820)),
    'ivory': ReaderThemeData._('Ivory', Color(0xFFFAF3E0), Color(0xFF3A3226)),
    'sepia': ReaderThemeData._('Sepia', Color(0xFFF1E4C8), Color(0xFF4B3828)),
    'vintage': ReaderThemeData._('Vintage', Color(0xFFEAD9AE), Color(0xFF46301C)),
    'peach': ReaderThemeData._('Peach', Color(0xFFFBE3CF), Color(0xFF4A2F1D)),
    'rose': ReaderThemeData._('Rose', Color(0xFFF7E1E0), Color(0xFF4A2C2E)),
    'lavender': ReaderThemeData._('Lavender', Color(0xFFE9E4F5), Color(0xFF2F2A45)),
    'mist': ReaderThemeData._('Mist', Color(0xFFDCE8F0), Color(0xFF253847)),
    'sage': ReaderThemeData._('Sage', Color(0xFFDDE7D8), Color(0xFF263629)),
    'dark': ReaderThemeData._('Dark', Color(0xFF252525), Color(0xFFF2F0E9)),
    'coffee': ReaderThemeData._('Coffee', Color(0xFF2E241E), Color(0xFFE8DCCB)),
    'midnight': ReaderThemeData._('Midnight', Color(0xFF1B2233), Color(0xFFD6DEF0)),
    'forest': ReaderThemeData._('Forest', Color(0xFF1E2B23), Color(0xFFD5E3D6)),
    'slate': ReaderThemeData._('Slate', Color(0xFF33393F), Color(0xFFE4E8EC)),
    'amoled': ReaderThemeData._('AMOLED', Color(0xFF090909), Color(0xFFF5F5F5)),
  };

  static ReaderThemeData getTheme(String name) => all[name] ?? all['classic']!;
}

class ReaderSettingsNotifier extends AsyncNotifier<ReaderSettings> {
  @override
  Future<ReaderSettings> build() async {
    final entity = await ref.watch(appDatabaseProvider).readerSettingsDao.getSettings();
    if (entity == null) return const ReaderSettings();
    return ReaderSettings(
      themeName: entity.themeName,
      fontSize: entity.fontSize,
      lineHeight: entity.lineHeight,
      fontFamily: entity.fontFamily,
    );
  }

  Future<void> _save(ReaderSettings s) async {
    state = AsyncData(s);
    await ref.read(appDatabaseProvider).readerSettingsDao.saveSettings(
          ReaderSettingsTableCompanion(
            themeName: drift.Value(s.themeName),
            fontSize: drift.Value(s.fontSize),
            lineHeight: drift.Value(s.lineHeight),
            fontFamily: drift.Value(s.fontFamily),
          ),
        );
  }

  void _change(ReaderSettings Function(ReaderSettings) f) {
    final current = state.value;
    if (current != null) _save(f(current));
  }

  void updateTheme(String theme) => _change((s) => s.copyWith(themeName: theme));
  void updateFontSize(double size) => _change((s) => s.copyWith(fontSize: size));
  void updateLineHeight(double height) => _change((s) => s.copyWith(lineHeight: height));
  void updateFontFamily(String family) => _change((s) => s.copyWith(fontFamily: family));
  void reset() => _save(const ReaderSettings());
  void applyCombo(ReadingCombo c) =>
      _save(ReaderSettings(themeName: c.theme, fontFamily: c.font, fontSize: c.size, lineHeight: c.spacing));
}

final readerSettingsProvider =
    AsyncNotifierProvider<ReaderSettingsNotifier, ReaderSettings>(ReaderSettingsNotifier.new);

/// The reading options, identical in the reader and in Settings.
class ReadingStylePanel extends ConsumerStatefulWidget {
  const ReadingStylePanel({super.key});

  @override
  ConsumerState<ReadingStylePanel> createState() => _ReadingStylePanelState();
}

class _ReadingStylePanelState extends ConsumerState<ReadingStylePanel> {
  // Held while a slider moves, so pages are laid out once, on release.
  double? _size, _spacing;

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(readerSettingsProvider).value;
    if (settings == null) {
      return const SizedBox(height: 320, child: Center(child: CircularProgressIndicator()));
    }
    final notifier = ref.read(readerSettingsProvider.notifier);
    final label = FolioUi.body(context).copyWith(fontWeight: FontWeight.w700);
    final size = (_size ?? settings.fontSize).clamp(12.0, 32.0);
    final spacing = (_spacing ?? settings.lineHeight).clamp(1.2, 2.2);

    Widget swatch(String name) {
      final t = ReaderThemeData.getTheme(name);
      final on = settings.themeName == name;
      return Expanded(
        child: Semantics(
          button: true,
          selected: on,
          child: GestureDetector(
            onTap: () => notifier.updateTheme(name),
            child: AnimatedContainer(
              duration: FolioUi.fast,
              curve: FolioUi.curve,
              height: 46,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: t.backgroundColor,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: on ? FolioTheme.coral : FolioUi.line(context), width: on ? 2.5 : 1),
              ),
              child: Text(t.label,
                  style: GoogleFonts.plusJakartaSans(color: t.textColor, fontSize: 12, fontWeight: FontWeight.w600)),
            ),
          ),
        ),
      );
    }

    Widget combo(ReadingCombo c) {
      final t = ReaderThemeData.getTheme(c.theme);
      final on = settings.themeName == c.theme &&
          settings.fontFamily == c.font &&
          settings.fontSize == c.size &&
          settings.lineHeight == c.spacing;
      return Semantics(
        button: true,
        selected: on,
        child: Pressable(
          child: GestureDetector(
            onTap: () => notifier.applyCombo(c),
            child: AnimatedContainer(
              duration: FolioUi.medium,
              curve: FolioUi.curve,
              width: 118,
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
              decoration: BoxDecoration(
                color: t.backgroundColor,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: on ? FolioTheme.coral : FolioUi.line(context), width: on ? 2.5 : 1),
              ),
              // Shrinks rather than overflows when the phone's text is large.
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Column(children: [
                  Text('Aa', style: readerFont(c.font).copyWith(color: t.textColor, fontSize: 28, height: 1.1)),
                  const SizedBox(height: 4),
                  Text(c.name, style: readerFont(c.font).copyWith(color: t.textColor, fontSize: 14, height: 1.1)),
                ]),
              ),
            ),
          ),
        ),
      );
    }

    Widget typeface(String id) {
      final on = settings.fontFamily == id;
      return Pressable(
        child: GestureDetector(
          onTap: () => notifier.updateFontFamily(id),
          child: AnimatedContainer(
            duration: FolioUi.medium,
            curve: FolioUi.curve,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(
              color: on ? FolioTheme.coral : FolioUi.bg(context),
              borderRadius: BorderRadius.circular(FolioUi.pill),
            ),
            child: Text(readerFonts[id]!,
                style: readerFont(id).copyWith(color: on ? Colors.white : FolioUi.ink(context), fontSize: 14)),
          ),
        ),
      );
    }

    Widget row(String name, String value) => Padding(
          padding: const EdgeInsets.only(top: 16),
          child: Row(children: [
            Text(name, style: label),
            const Spacer(),
            Text(value, style: label.copyWith(color: FolioTheme.coral)),
          ]),
        );

    final names = ReaderThemeData.all.keys.toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text('Reading combos', style: label),
        const SizedBox(height: 10),
        SizedBox(
          height: 88,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: readingCombos.length,
            separatorBuilder: (_, _) => const SizedBox(width: 10),
            itemBuilder: (context, i) => combo(readingCombos[i]),
          ),
        ),
        const SizedBox(height: 16),
        Text('Page theme', style: label),
        const SizedBox(height: 10),
        for (var i = 0; i < names.length; i += 3)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(children: [
              swatch(names[i]),
              const SizedBox(width: 8),
              swatch(names[i + 1]),
              const SizedBox(width: 8),
              swatch(names[i + 2]),
            ]),
          ),
        row('Text size', '${size.round()} pt'),
        Slider(
          value: size,
          min: 12,
          max: 32,
          divisions: 20,
          activeColor: FolioTheme.coral,
          onChanged: (v) => setState(() => _size = v),
          onChangeEnd: (v) {
            notifier.updateFontSize(v);
            _size = null;
          },
        ),
        row('Line spacing', spacing.toStringAsFixed(1)),
        Slider(
          value: spacing,
          min: 1.2,
          max: 2.2,
          divisions: 10,
          activeColor: FolioTheme.coral,
          onChanged: (v) => setState(() => _spacing = v),
          onChangeEnd: (v) {
            notifier.updateLineHeight(v);
            _spacing = null;
          },
        ),
        const SizedBox(height: 8),
        Text('Typeface', style: label),
        const SizedBox(height: 10),
        Wrap(spacing: 8, runSpacing: 8, children: [for (final id in readerFonts.keys) typeface(id)]),
        const SizedBox(height: 12),
        TextButton(
          onPressed: notifier.reset,
          style: TextButton.styleFrom(foregroundColor: FolioTheme.coral),
          child: const Text('Reset reading style'),
        ),
      ],
    );
  }
}
