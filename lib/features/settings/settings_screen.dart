import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:go_router/go_router.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../../core/theme/folio_theme.dart';
import '../../core/theme/theme_provider.dart';
import '../library/domain/book_repository.dart';
import 'widgets_and_notifications_screen.dart';

final packageInfoProvider = FutureProvider<PackageInfo>((ref) async {
  return await PackageInfo.fromPlatform();
});

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  ReaderThemePreset _readerTheme = ReaderThemePreset.paper;
  double _fontSize = 19.0;
  bool _isSerif = true;
  bool _dailyReminder = true;
  bool _syncDevices = true;
  String _userName = 'Guest Reader';
  String _userEmail = 'you@example.com';

  void _showEditProfileDialog() {
    final nameController = TextEditingController(text: _userName);
    final emailController = TextEditingController(text: _userEmail);

    showDialog(
      context: context,
      builder: (ctx) {
        final isDark = Theme.of(context).brightness == Brightness.dark;
        return AlertDialog(
          backgroundColor: isDark
              ? FolioTheme.darkPanel
              : FolioTheme.lightPanel,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          title: Text(
            'Edit Profile',
            style: GoogleFonts.literata(fontWeight: FontWeight.w700),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                decoration: InputDecoration(
                  labelText: 'Name',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: emailController,
                decoration: InputDecoration(
                  labelText: 'Email',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                setState(() {
                  _userName = nameController.text.trim().isEmpty
                      ? 'Guest Reader'
                      : nameController.text.trim();
                  _userEmail = emailController.text.trim();
                });
                Navigator.of(ctx).pop();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: FolioTheme.coral,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
              child: const Text('Save'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final inkColor = isDark ? FolioTheme.darkInk : FolioTheme.lightInk;
    final mutedColor = isDark ? FolioTheme.darkMuted : FolioTheme.lightMuted;
    final panelColor = isDark ? FolioTheme.darkPanel : FolioTheme.lightPanel;
    final lineColor = isDark ? FolioTheme.darkLine : FolioTheme.lightLine;

    final themeMode = ref.watch(themeModeProvider);
    final booksAsync = ref.watch(allBooksProvider);
    final booksCount = booksAsync.value?.length ?? 0;
    final packageInfoAsync = ref.watch(packageInfoProvider);

    return Scaffold(
      backgroundColor: isDark ? FolioTheme.darkBg : FolioTheme.lightBg,
      body: CustomScrollView(
        slivers: [
          // Header
          SliverToBoxAdapter(
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.only(
                  left: 18,
                  right: 18,
                  top: 12,
                  bottom: 8,
                ),
                child: Text(
                  'Settings',
                  style: GoogleFonts.literata(
                    color: inkColor,
                    fontSize: 27,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.6,
                  ),
                ),
              ),
            ),
          ),

          // Profile Card
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
              child: Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: panelColor,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.04),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Container(
                      width: 52,
                      height: 52,
                      decoration: const BoxDecoration(
                        color: FolioTheme.navy,
                        shape: BoxShape.circle,
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        _userName.isNotEmpty ? _userName[0].toUpperCase() : 'G',
                        style: GoogleFonts.plusJakartaSans(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                          fontSize: 20,
                        ),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _userName,
                            style: GoogleFonts.literata(
                              color: inkColor,
                              fontSize: 17,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            _userEmail,
                            style: GoogleFonts.plusJakartaSans(
                              color: mutedColor,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: _showEditProfileDialog,
                      style: IconButton.styleFrom(
                        backgroundColor: (isDark
                            ? FolioTheme.darkBg
                            : FolioTheme.lightBg),
                        padding: const EdgeInsets.all(10),
                      ),
                      icon: Icon(
                        Icons.edit_outlined,
                        color: inkColor,
                        size: 18,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Reading Preferences Section
          _buildSectionHeader('READING PREFERENCES', mutedColor),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 4),
              child: Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: panelColor,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.04),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Page Theme',
                      style: GoogleFonts.plusJakartaSans(
                        color: inkColor,
                        fontWeight: FontWeight.w700,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        _buildThemePresetOption(
                          preset: ReaderThemePreset.paper,
                          label: 'Paper',
                          colors:
                              FolioTheme.readerColors[ReaderThemePreset.paper]!,
                          isSelected: _readerTheme == ReaderThemePreset.paper,
                        ),
                        const SizedBox(width: 10),
                        _buildThemePresetOption(
                          preset: ReaderThemePreset.white,
                          label: 'White',
                          colors:
                              FolioTheme.readerColors[ReaderThemePreset.white]!,
                          isSelected: _readerTheme == ReaderThemePreset.white,
                        ),
                        const SizedBox(width: 10),
                        _buildThemePresetOption(
                          preset: ReaderThemePreset.night,
                          label: 'Night',
                          colors:
                              FolioTheme.readerColors[ReaderThemePreset.night]!,
                          isSelected: _readerTheme == ReaderThemePreset.night,
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    Divider(color: lineColor.withValues(alpha: 0.5)),
                    const SizedBox(height: 12),

                    // Font Size Slider
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Text Size',
                          style: GoogleFonts.plusJakartaSans(
                            color: inkColor,
                            fontWeight: FontWeight.w700,
                            fontSize: 14,
                          ),
                        ),
                        Text(
                          '${_fontSize.round()} pt',
                          style: GoogleFonts.plusJakartaSans(
                            color: FolioTheme.coral,
                            fontWeight: FontWeight.w700,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                    Slider(
                      value: _fontSize,
                      min: 14.0,
                      max: 26.0,
                      divisions: 12,
                      activeColor: FolioTheme.coral,
                      onChanged: (val) {
                        setState(() => _fontSize = val);
                      },
                    ),
                    const SizedBox(height: 8),

                    // Serif / Sans Toggle
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Typeface',
                                style: GoogleFonts.plusJakartaSans(
                                  color: inkColor,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 14,
                                ),
                              ),
                              Text(
                                _isSerif
                                    ? 'Literata (Editorial Serif)'
                                    : 'Plus Jakarta (Modern Sans)',
                                style: GoogleFonts.plusJakartaSans(
                                  color: mutedColor,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Switch(
                          value: _isSerif,
                          activeThumbColor: FolioTheme.coral,
                          onChanged: (val) {
                            setState(() => _isSerif = val);
                          },
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),

          // App Appearance
          _buildSectionHeader('APP APPEARANCE', mutedColor),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 4),
              child: Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: panelColor,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.04),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    _buildAppearanceButton(
                      'Light',
                      ThemeMode.light,
                      themeMode,
                      isDark,
                      inkColor,
                      mutedColor,
                    ),
                    const SizedBox(width: 8),
                    _buildAppearanceButton(
                      'Dark',
                      ThemeMode.dark,
                      themeMode,
                      isDark,
                      inkColor,
                      mutedColor,
                    ),
                    const SizedBox(width: 8),
                    _buildAppearanceButton(
                      'System',
                      ThemeMode.system,
                      themeMode,
                      isDark,
                      inkColor,
                      mutedColor,
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Widgets and Studio
          _buildSectionHeader('WIDGETS & STUDIO', mutedColor),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 4),
              child: Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: panelColor,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.04),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Material(
                  color: Colors.transparent,
                  child: Column(
                    children: [
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: FolioTheme.coral.withValues(alpha: 0.12),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.widgets_outlined,
                            color: FolioTheme.coral,
                            size: 22,
                          ),
                        ),
                        title: Text(
                          'Widgets & Lock Screen Studio',
                          style: GoogleFonts.plusJakartaSans(
                            color: inkColor,
                            fontWeight: FontWeight.w700,
                            fontSize: 14,
                          ),
                        ),
                        subtitle: Text(
                          'Live home screen & lock screen previews',
                          style: GoogleFonts.plusJakartaSans(
                            color: mutedColor,
                            fontSize: 12,
                          ),
                        ),
                        trailing: const Icon(
                          Icons.arrow_forward_ios_rounded,
                          size: 16,
                        ),
                        onTap: () =>
                            WidgetsAndNotificationsScreen.show(context),
                      ),
                      Divider(color: lineColor.withValues(alpha: 0.5)),
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(
                          'Daily reading reminder',
                          style: GoogleFonts.plusJakartaSans(
                            color: inkColor,
                            fontWeight: FontWeight.w600,
                            fontSize: 14,
                          ),
                        ),
                        subtitle: Text(
                          'Gentle nudge to keep your streak going',
                          style: GoogleFonts.plusJakartaSans(
                            color: mutedColor,
                            fontSize: 12,
                          ),
                        ),
                        value: _dailyReminder,
                        activeTrackColor: FolioTheme.coral,
                        onChanged: (val) =>
                            setState(() => _dailyReminder = val),
                      ),
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(
                          'Sync across devices',
                          style: GoogleFonts.plusJakartaSans(
                            color: inkColor,
                            fontWeight: FontWeight.w600,
                            fontSize: 14,
                          ),
                        ),
                        subtitle: Text(
                          'Preserve bookmarks and offline reading progress',
                          style: GoogleFonts.plusJakartaSans(
                            color: mutedColor,
                            fontSize: 12,
                          ),
                        ),
                        value: _syncDevices,
                        activeTrackColor: FolioTheme.coral,
                        onChanged: (val) => setState(() => _syncDevices = val),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),

          // Storage & About
          _buildSectionHeader('ABOUT & STORAGE', mutedColor),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 4),
              child: Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: panelColor,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.04),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Material(
                  color: Colors.transparent,
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Total Documents',
                            style: GoogleFonts.plusJakartaSans(
                              color: inkColor,
                              fontWeight: FontWeight.w600,
                              fontSize: 14,
                            ),
                          ),
                          Text(
                            '$booksCount items',
                            style: GoogleFonts.plusJakartaSans(
                              color: FolioTheme.coral,
                              fontWeight: FontWeight.w700,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Divider(color: lineColor.withValues(alpha: 0.5)),
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(
                          'Open Source Licenses',
                          style: GoogleFonts.plusJakartaSans(
                            color: inkColor,
                            fontWeight: FontWeight.w600,
                            fontSize: 14,
                          ),
                        ),
                        trailing: const Icon(
                          Icons.arrow_forward_ios_rounded,
                          size: 16,
                        ),
                        onTap: () => context.push('/licenses'),
                      ),
                      const SizedBox(height: 6),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Folio Version',
                            style: GoogleFonts.plusJakartaSans(
                              color: mutedColor,
                              fontSize: 12,
                            ),
                          ),
                          Text(
                            packageInfoAsync.value?.version ?? '1.0.0',
                            style: GoogleFonts.plusJakartaSans(
                              color: mutedColor,
                              fontWeight: FontWeight.w600,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),

          const SliverToBoxAdapter(child: SizedBox(height: 96)),
        ],
      ),
    );
  }

  Widget _buildAppearanceButton(
    String label,
    ThemeMode mode,
    ThemeMode currentMode,
    bool isDark,
    Color inkColor,
    Color mutedColor,
  ) {
    final isSelected = currentMode == mode;
    return Expanded(
      child: GestureDetector(
        onTap: () {
          ref.read(themeModeProvider.notifier).setThemeMode(mode);
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: isSelected
                ? FolioTheme.coral
                : (isDark ? FolioTheme.darkBg : FolioTheme.lightBg),
            borderRadius: BorderRadius.circular(14),
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            style: GoogleFonts.plusJakartaSans(
              color: isSelected ? Colors.white : inkColor,
              fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
              fontSize: 13,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildThemePresetOption({
    required ReaderThemePreset preset,
    required String label,
    required ReaderThemeColors colors,
    required bool isSelected,
  }) {
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _readerTheme = preset),
        child: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: colors.page,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: isSelected ? FolioTheme.coral : const Color(0xFFE6DDCC),
              width: isSelected ? 2 : 1,
            ),
          ),
          child: Column(
            children: [
              Text(
                'Aa',
                style: GoogleFonts.literata(
                  color: colors.text,
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                label,
                style: GoogleFonts.plusJakartaSans(
                  color: colors.text,
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title, Color mutedColor) {
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.only(left: 22, right: 18, top: 20, bottom: 6),
        child: Text(
          title,
          style: GoogleFonts.plusJakartaSans(
            color: mutedColor,
            fontSize: 11,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.8,
          ),
        ),
      ),
    );
  }
}
