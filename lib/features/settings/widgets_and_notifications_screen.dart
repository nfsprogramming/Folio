import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:go_router/go_router.dart';

import '../../core/database/app_database.dart';
import '../../core/theme/folio_theme.dart';
import '../../core/widgets/continue_reading_widget.dart';
import '../../core/widgets/notification_preview_card.dart';
import '../library/domain/book_repository.dart';

class WidgetsAndNotificationsScreen extends ConsumerStatefulWidget {
  final int initialTab; // 0 for Widgets, 1 for Notifications

  const WidgetsAndNotificationsScreen({super.key, this.initialTab = 0});

  static void show(BuildContext context, {int initialTab = 0}) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) =>
            WidgetsAndNotificationsScreen(initialTab: initialTab),
      ),
    );
  }

  @override
  ConsumerState<WidgetsAndNotificationsScreen> createState() =>
      _WidgetsAndNotificationsScreenState();
}

class _WidgetsAndNotificationsScreenState
    extends ConsumerState<WidgetsAndNotificationsScreen> {
  late int _activeTab;
  int _selectedBookIndex = 0;

  // Notification Template Editor state
  late final TextEditingController _notifTitleController;
  late final TextEditingController _bookTitleController;
  late final TextEditingController _authorController;
  int _customProgress = 68;

  @override
  void initState() {
    super.initState();
    _activeTab = widget.initialTab;
    _notifTitleController = TextEditingController(
      text: 'Pick up where you left off',
    );
    _bookTitleController = TextEditingController(text: 'The Creative Act');
    _authorController = TextEditingController(text: 'Rick Rubin');
  }

  @override
  void dispose() {
    _notifTitleController.dispose();
    _bookTitleController.dispose();
    _authorController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final inkColor = isDark ? FolioTheme.darkInk : FolioTheme.lightInk;
    final mutedColor = isDark ? FolioTheme.darkMuted : FolioTheme.lightMuted;
    final panelColor = isDark ? FolioTheme.darkPanel : FolioTheme.lightPanel;
    final lineColor = isDark ? FolioTheme.darkLine : FolioTheme.lightLine;

    final booksAsync = ref.watch(allBooksProvider);
    final books = booksAsync.value ?? [];

    final hasBooks = books.isNotEmpty;
    final selectedBook = hasBooks
        ? books[_selectedBookIndex.clamp(0, books.length - 1)]
        : null;

    final displayTitle = selectedBook?.title ?? _bookTitleController.text;
    final displayAuthor =
        selectedBook?.originalFileName ?? _authorController.text;
    final displayProgress = selectedBook != null
        ? (selectedBook.readingProgress * 100).round()
        : _customProgress;
    final displayPages =
        (selectedBook?.pageCount != null && selectedBook!.pageCount! > 0)
        ? selectedBook.pageCount!
        : 312;

    return Scaffold(
      backgroundColor: isDark ? FolioTheme.darkBg : FolioTheme.lightBg,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(
          'Widgets & Notifications',
          style: GoogleFonts.literata(
            color: inkColor,
            fontSize: 20,
            fontWeight: FontWeight.w700,
          ),
        ),
        leading: IconButton(
          icon: Icon(Icons.arrow_back_rounded, color: inkColor),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Studio Tab Selector
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
              child: Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: panelColor,
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(color: lineColor.withValues(alpha: 0.5)),
                ),
                child: Row(
                  children: [
                    _buildTabSelector(
                      title: 'Home Widgets',
                      icon: Icons.widgets_outlined,
                      index: 0,
                      inkColor: inkColor,
                      mutedColor: mutedColor,
                    ),
                    _buildTabSelector(
                      title: 'Daily Reminders',
                      icon: Icons.notifications_active_outlined,
                      index: 1,
                      inkColor: inkColor,
                      mutedColor: mutedColor,
                    ),
                  ],
                ),
              ),
            ),

            // Tab Content
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 12,
                ),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 540),
                    child: _activeTab == 0
                        ? _buildWidgetsStudio(
                            books: books,
                            displayTitle: displayTitle,
                            displayAuthor: displayAuthor,
                            displayProgress: displayProgress,
                            displayPages: displayPages,
                            selectedBookId: selectedBook?.id,
                            inkColor: inkColor,
                            mutedColor: mutedColor,
                            panelColor: panelColor,
                            lineColor: lineColor,
                            isDark: isDark,
                          )
                        : _buildNotificationsStudio(
                            displayTitle: displayTitle,
                            displayAuthor: displayAuthor,
                            displayProgress: displayProgress,
                            displayPages: displayPages,
                            inkColor: inkColor,
                            mutedColor: mutedColor,
                            panelColor: panelColor,
                            lineColor: lineColor,
                            isDark: isDark,
                          ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTabSelector({
    required String title,
    required IconData icon,
    required int index,
    required Color inkColor,
    required Color mutedColor,
  }) {
    final isSelected = _activeTab == index;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _activeTab = index),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: isSelected ? FolioTheme.coral : Colors.transparent,
            borderRadius: BorderRadius.circular(999),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 18,
                color: isSelected ? Colors.white : mutedColor,
              ),
              const SizedBox(width: 8),
              Text(
                title,
                style: GoogleFonts.plusJakartaSans(
                  color: isSelected ? Colors.white : inkColor,
                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
                  fontSize: 13,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildWidgetsStudio({
    required List<BookEntity> books,
    required String displayTitle,
    required String displayAuthor,
    required int displayProgress,
    required int displayPages,
    required String? selectedBookId,
    required Color inkColor,
    required Color mutedColor,
    required Color panelColor,
    required Color lineColor,
    required bool isDark,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Center(
          child: Column(
            children: [
              Text(
                'Continue Reading Widget',
                style: GoogleFonts.literata(
                  color: inkColor,
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Android & iOS Home Screen Widget Preview',
                style: GoogleFonts.plusJakartaSans(
                  color: mutedColor,
                  fontSize: 13,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),

        _buildSectionHeader('4 × 2 WIDE WIDGET', mutedColor),
        Center(
          child: ContinueReadingWideWidget(
            title: displayTitle,
            author: displayAuthor,
            progressPercent: displayProgress,
            totalPages: displayPages,
            onResume: selectedBookId != null
                ? () {
                    Navigator.of(context).pop();
                    context.push('/reader/$selectedBookId');
                  }
                : null,
          ),
        ),
        const SizedBox(height: 24),

        _buildSectionHeader('2 × 2 SQUARE WIDGET', mutedColor),
        Center(
          child: ContinueReadingSquareWidget(
            title: displayTitle,
            author: displayAuthor,
            progressPercent: displayProgress,
            onResume: selectedBookId != null
                ? () {
                    Navigator.of(context).pop();
                    context.push('/reader/$selectedBookId');
                  }
                : null,
          ),
        ),
        const SizedBox(height: 24),

        if (books.isNotEmpty) ...[
          _buildSectionHeader('SELECT BOOK FROM YOUR LIBRARY', mutedColor),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            alignment: WrapAlignment.center,
            children: List.generate(books.length, (i) {
              final b = books[i];
              final isPressed = _selectedBookIndex == i;
              return ChoiceChip(
                label: Text(
                  b.title.length > 20
                      ? '${b.title.substring(0, 19)}…'
                      : b.title,
                  style: GoogleFonts.plusJakartaSans(
                    color: isPressed ? Colors.white : inkColor,
                    fontSize: 13,
                    fontWeight: isPressed ? FontWeight.w700 : FontWeight.w500,
                  ),
                ),
                selected: isPressed,
                selectedColor: FolioTheme.coral,
                backgroundColor: panelColor,
                onSelected: (_) {
                  setState(() {
                    _selectedBookIndex = i;
                  });
                },
              );
            }),
          ),
          const SizedBox(height: 24),
        ],

        _buildSectionHeader('STATUS & CONFIGURATION', mutedColor),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: panelColor,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: FolioTheme.coral.withValues(alpha: 0.3)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: FolioTheme.coral.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(
                      Icons.install_mobile_rounded,
                      color: FolioTheme.coral,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Native Home Screen AppWidgets',
                          style: GoogleFonts.plusJakartaSans(
                            color: inkColor,
                            fontWeight: FontWeight.w700,
                            fontSize: 14,
                          ),
                        ),
                        Text(
                          'Synchronizes reading progress with home screen',
                          style: GoogleFonts.plusJakartaSans(
                            color: mutedColor,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Widget preview configuration synced!'),
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: FolioTheme.coral,
                  foregroundColor: Colors.white,
                  minimumSize: const Size(double.infinity, 44),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
                icon: const Icon(Icons.sync_rounded, size: 18),
                label: const Text('Update Widget State'),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildNotificationsStudio({
    required String displayTitle,
    required String displayAuthor,
    required int displayProgress,
    required int displayPages,
    required Color inkColor,
    required Color mutedColor,
    required Color panelColor,
    required Color lineColor,
    required bool isDark,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Center(
          child: Column(
            children: [
              Text(
                'Lock Screen Notification',
                style: GoogleFonts.literata(
                  color: inkColor,
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Android System Notification & Lock Screen Preview',
                style: GoogleFonts.plusJakartaSans(
                  color: mutedColor,
                  fontSize: 13,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),

        _buildSectionHeader('COLLAPSED PREVIEW', mutedColor),
        Center(
          child: NotificationPreviewCard(
            title: displayTitle,
            author: displayAuthor,
            progress: displayProgress,
            totalPages: displayPages,
            notificationTitle: _notifTitleController.text,
            isExpanded: false,
          ),
        ),
        const SizedBox(height: 24),

        _buildSectionHeader('EXPANDED LOCK SCREEN PREVIEW', mutedColor),
        Center(
          child: NotificationPreviewCard(
            title: displayTitle,
            author: displayAuthor,
            progress: displayProgress,
            totalPages: displayPages,
            notificationTitle: _notifTitleController.text,
            isExpanded: true,
          ),
        ),
        const SizedBox(height: 24),

        _buildSectionHeader('NOTIFICATION TEMPLATE CUSTOMIZER', mutedColor),
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: panelColor,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: lineColor.withValues(alpha: 0.5)),
          ),
          child: Column(
            children: [
              TextField(
                controller: _notifTitleController,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  labelText: 'Notification Banner Title',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Simulate progress: $_customProgress%',
                      style: GoogleFonts.plusJakartaSans(
                        color: inkColor,
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                      ),
                    ),
                  ),
                  Slider(
                    value: _customProgress.toDouble(),
                    min: 0,
                    max: 100,
                    divisions: 100,
                    activeColor: FolioTheme.coral,
                    onChanged: (val) {
                      setState(() => _customProgress = val.round());
                    },
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSectionHeader(String title, Color mutedColor) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10, left: 4),
      child: Text(
        title,
        style: GoogleFonts.plusJakartaSans(
          color: mutedColor,
          fontSize: 11,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.8,
        ),
      ),
    );
  }
}
