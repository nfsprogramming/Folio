import 'package:flutter/material.dart';
import '../../core/stats/reading_stats.dart';
import 'backup_card.dart';
import '../../core/reader_comfort.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:go_router/go_router.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../../core/theme/folio_theme.dart';
import '../../core/profile/profile.dart';
import '../../core/widgets/smooth.dart';
import '../library/domain/book_repository.dart';
import '../../core/theme/folio_ui.dart';
import '../library/presentation/reading_style.dart';
import 'phone_settings_card.dart';

final packageInfoProvider = FutureProvider<PackageInfo>((ref) async {
  return await PackageInfo.fromPlatform();
});

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  Future<void> _editName(String current) async {
    final field = TextEditingController(text: current);
    final name = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: FolioUi.panel(ctx),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(FolioUi.cardRadius)),
        title: Text('Your good name', style: FolioUi.heading(ctx)),
        content: TextField(
          controller: field,
          autofocus: true,
          maxLength: 30,
          textCapitalization: TextCapitalization.words,
          decoration: InputDecoration(
              counterText: '', border: OutlineInputBorder(borderRadius: BorderRadius.circular(12))),
          onSubmitted: (v) => Navigator.of(ctx).pop(v),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('Cancel')),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: FolioTheme.coral),
            onPressed: () => Navigator.of(ctx).pop(field.text),
            child: const Text('Save'),
          ),
        ],
      ),
    );
    if (name != null) await ref.read(profileProvider.notifier).setName(name);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final inkColor = isDark ? FolioTheme.darkInk : FolioTheme.lightInk;
    final mutedColor = isDark ? FolioTheme.darkMuted : FolioTheme.lightMuted;
    final panelColor = isDark ? FolioTheme.darkPanel : FolioTheme.lightPanel;
    final lineColor = isDark ? FolioTheme.darkLine : FolioTheme.lightLine;

    final profile = ref.watch(profileProvider);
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
                decoration: FolioUi.card(context),
                child: Row(children: [
                  Pressable(
                    child: GestureDetector(
                      onTap: () => showAvatarPicker(context),
                      child: ProfileAvatar(profile, size: 56),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(profile.shownName, style: FolioUi.heading(context)),
                      GestureDetector(
                        onTap: () => showAvatarPicker(context),
                        child: Text('Change avatar',
                            style: FolioUi.small(context)
                                .copyWith(color: FolioTheme.coral, fontWeight: FontWeight.w700)),
                      ),
                    ]),
                  ),
                  IconButton(
                    tooltip: 'Edit name',
                    onPressed: () => _editName(profile.name),
                    icon: Icon(Icons.edit_outlined, color: inkColor, size: 20),
                  ),
                ]),
              ),
            ),
          ),

          // Reading Preferences Section
          _buildSectionHeader('READING STYLE', mutedColor),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 4),
              child: Container(
                padding: const EdgeInsets.all(18),
                decoration: FolioUi.card(context),
                child: const ReadingStylePanel(),
              ),
            ),
          ),

          _buildSectionHeader('WHILE READING', mutedColor),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 4),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
                decoration: FolioUi.card(context),
                child: const ComfortControls(),
              ),
            ),
          ),

          _buildSectionHeader('READING GOAL', mutedColor),
          const SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 18, vertical: 4),
              child: GoalCard(choose: true),
            ),
          ),

          _buildSectionHeader('BACKUP', mutedColor),
          const SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 18, vertical: 4),
              child: BackupCard(),
            ),
          ),

          _buildSectionHeader('HOME SCREEN & REMINDERS', mutedColor),
          const SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 18, vertical: 4),
              child: PhoneSettingsCard(),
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

          const SliverToBoxAdapter(child: SizedBox(height: FolioUi.bottomSpace)),
        ],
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
