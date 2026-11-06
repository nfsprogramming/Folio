import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../database/app_database.dart';
import '../theme/folio_theme.dart';
import 'book_cover.dart';

class NotificationPreviewCard extends StatelessWidget {
  final String title;
  final String author;
  final int progress;
  final int totalPages;
  final String notificationTitle;
  final bool isExpanded;
  final VoidCallback? onResume;
  final VoidCallback? onSnooze;

  const NotificationPreviewCard({
    super.key,
    required this.title,
    required this.author,
    this.progress = 68,
    this.totalPages = 312,
    this.notificationTitle = 'Pick up where you left off',
    this.isExpanded = false,
    this.onResume,
    this.onSnooze,
  });

  factory NotificationPreviewCard.fromEntity({
    Key? key,
    required BookEntity book,
    String notificationTitle = 'Pick up where you left off',
    bool isExpanded = false,
    VoidCallback? onResume,
    VoidCallback? onSnooze,
  }) {
    final pct = (book.readingProgress * 100).round().clamp(0, 100);
    final pages = (book.pageCount != null && book.pageCount! > 0)
        ? book.pageCount!
        : 312;
    return NotificationPreviewCard(
      key: key,
      title: book.title,
      author: book.originalFileName,
      progress: pct,
      totalPages: pages,
      notificationTitle: notificationTitle,
      isExpanded: isExpanded,
      onResume: onResume,
      onSnooze: onSnooze,
    );
  }

  @override
  Widget build(BuildContext context) {
    final page = ((progress / 100.0) * totalPages).round().clamp(1, totalPages);
    final pagesLeft = totalPages - page;
    final progressFraction = (progress / 100.0).clamp(0.0, 1.0);

    return Container(
      width: double.infinity,
      constraints: const BoxConstraints(maxWidth: 380),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: const Color(0xFFFFFDF8),
        borderRadius: BorderRadius.circular(26),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.35),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 18,
                height: 18,
                decoration: const BoxDecoration(
                  color: FolioTheme.coral,
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: Text(
                  'F',
                  style: GoogleFonts.literata(
                    color: Colors.white,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                'Folio',
                style: GoogleFonts.plusJakartaSans(
                  color: const Color(0xFF2B2A28),
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.2,
                ),
              ),
              const SizedBox(width: 4),
              const Text(
                '·',
                style: TextStyle(color: Color(0xFF7A7367), fontSize: 12),
              ),
              const SizedBox(width: 4),
              Text(
                'now',
                style: GoogleFonts.plusJakartaSans(
                  color: const Color(0xFF7A7367),
                  fontSize: 12,
                ),
              ),
              const Spacer(),
              const Icon(
                Icons.keyboard_arrow_down_rounded,
                color: Color(0xFF7A7367),
                size: 18,
              ),
            ],
          ),
          const SizedBox(height: 10),

          // Body: Text info + Book Cover
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      notificationTitle,
                      style: GoogleFonts.plusJakartaSans(
                        color: const Color(0xFF2B2A28),
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        height: 1.25,
                      ),
                    ),
                    const SizedBox(height: 4),
                    if (isExpanded)
                      Text(
                        '$title by $author. Twenty quiet minutes tonight gets you ${pagesLeft > 40 ? 'about 20 pages' : 'to the last page'} closer to the end.',
                        style: GoogleFonts.plusJakartaSans(
                          color: const Color(0xFF4A463F),
                          fontSize: 13,
                          height: 1.35,
                        ),
                      )
                    else
                      Text(
                        '$title · $progress% read — $pagesLeft pages to go',
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.plusJakartaSans(
                          color: const Color(0xFF4A463F),
                          fontSize: 13,
                          height: 1.35,
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              BookCoverWidget(
                title: title,
                author: author,
                width: isExpanded ? 64 : 52,
                height: isExpanded ? 96 : 78,
                showShadow: true,
                onTap: onResume,
              ),
            ],
          ),

          if (isExpanded) ...[
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(3),
              child: Container(
                height: 5,
                width: double.infinity,
                color: const Color(0xFFE6DDCC),
                child: FractionallySizedBox(
                  alignment: Alignment.centerLeft,
                  widthFactor: progressFraction,
                  child: Container(
                    decoration: BoxDecoration(
                      color: FolioTheme.coral,
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 6),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Page $page of $totalPages',
                  style: GoogleFonts.plusJakartaSans(
                    color: const Color(0xFF7A7367),
                    fontSize: 11,
                  ),
                ),
                Text(
                  '$progress% complete',
                  style: GoogleFonts.plusJakartaSans(
                    color: FolioTheme.coral,
                    fontWeight: FontWeight.w600,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: onResume,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: FolioTheme.coral,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(999),
                      ),
                    ),
                    child: Text(
                      'Open Folio',
                      style: GoogleFonts.plusJakartaSans(
                        fontWeight: FontWeight.w700,
                        fontSize: 13,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton(
                    onPressed: onSnooze,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: const Color(0xFF7A7367),
                      side: const BorderSide(color: Color(0xFFE6DDCC)),
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(999),
                      ),
                    ),
                    child: Text(
                      'Remind in 1h',
                      style: GoogleFonts.plusJakartaSans(
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
