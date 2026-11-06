import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../database/app_database.dart';
import 'book_cover.dart';

class ContinueReadingWideWidget extends StatelessWidget {
  final String title;
  final String author;
  final int progressPercent;
  final int totalPages;
  final VoidCallback? onResume;
  final VoidCallback? onAdvance;

  const ContinueReadingWideWidget({
    super.key,
    required this.title,
    required this.author,
    required this.progressPercent,
    this.totalPages = 312,
    this.onResume,
    this.onAdvance,
  });

  factory ContinueReadingWideWidget.fromEntity({
    Key? key,
    required BookEntity book,
    VoidCallback? onResume,
    VoidCallback? onAdvance,
  }) {
    final pct = (book.readingProgress * 100).round().clamp(0, 100);
    final pages = (book.pageCount != null && book.pageCount! > 0)
        ? book.pageCount!
        : 312;
    return ContinueReadingWideWidget(
      key: key,
      title: book.title,
      author: book.originalFileName,
      progressPercent: pct,
      totalPages: pages,
      onResume: onResume,
      onAdvance: onAdvance,
    );
  }

  @override
  Widget build(BuildContext context) {
    final page = ((progressPercent / 100.0) * totalPages).round().clamp(
      1,
      totalPages,
    );

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: onResume ?? onAdvance,
        child: Container(
          width: double.infinity,
          constraints: const BoxConstraints(maxWidth: 360),
          height: 152,
          padding: const EdgeInsets.fromLTRB(20, 16, 8, 16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(28),
            gradient: const LinearGradient(
              colors: [Color(0xFFB65A3C), Color(0xFFE0735C)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.45),
                blurRadius: 34,
                offset: const Offset(0, 14),
              ),
            ],
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.18),
              width: 1,
            ),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'CONTINUE READING',
                      style: GoogleFonts.plusJakartaSans(
                        color: Colors.white.withValues(alpha: 0.8),
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.6,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.literata(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        height: 1.15,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      'Page $page of $totalPages · $progressPercent%',
                      style: GoogleFonts.plusJakartaSans(
                        color: Colors.white.withValues(alpha: 0.9),
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 8),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(2),
                      child: LinearProgressIndicator(
                        value: (progressPercent / 100.0).clamp(0.0, 1.0),
                        backgroundColor: Colors.white.withValues(alpha: 0.25),
                        valueColor: const AlwaysStoppedAnimation(Colors.white),
                        minHeight: 4,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Transform.rotate(
                angle: 0.06,
                child: BookCoverWidget(
                  title: title,
                  author: author,
                  width: 76,
                  height: 114,
                  showShadow: false,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class ContinueReadingSquareWidget extends StatelessWidget {
  final String title;
  final String author;
  final int progressPercent;
  final VoidCallback? onResume;
  final VoidCallback? onAdvance;

  const ContinueReadingSquareWidget({
    super.key,
    required this.title,
    required this.author,
    required this.progressPercent,
    this.onResume,
    this.onAdvance,
  });

  factory ContinueReadingSquareWidget.fromEntity({
    Key? key,
    required BookEntity book,
    VoidCallback? onResume,
    VoidCallback? onAdvance,
  }) {
    final pct = (book.readingProgress * 100).round().clamp(0, 100);
    return ContinueReadingSquareWidget(
      key: key,
      title: book.title,
      author: book.originalFileName,
      progressPercent: pct,
      onResume: onResume,
      onAdvance: onAdvance,
    );
  }

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: onResume ?? onAdvance,
        child: Container(
          width: 152,
          height: 152,
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(28),
            gradient: const LinearGradient(
              colors: [Color(0xFFB65A3C), Color(0xFFE0735C)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.45),
                blurRadius: 34,
                offset: const Offset(0, 14),
              ),
            ],
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.18),
              width: 1,
            ),
          ),
          child: Stack(
            children: [
              Positioned(
                top: -2,
                right: -2,
                child: Transform.rotate(
                  angle: 0.087,
                  child: BookCoverWidget(
                    title: title,
                    author: author,
                    width: 44,
                    height: 66,
                    showShadow: true,
                    onTap: onResume,
                  ),
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 70),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '$progressPercent%',
                          style: GoogleFonts.literata(
                            color: Colors.white,
                            fontSize: 30,
                            fontWeight: FontWeight.w700,
                            height: 1.0,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          'Continue reading',
                          style: GoogleFonts.plusJakartaSans(
                            color: Colors.white.withValues(alpha: 0.88),
                            fontSize: 10.5,
                            fontWeight: FontWeight.w500,
                            height: 1.15,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.literata(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 6),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(3),
                        child: Container(
                          height: 5,
                          width: double.infinity,
                          color: Colors.white.withValues(alpha: 0.28),
                          child: FractionallySizedBox(
                            alignment: Alignment.centerLeft,
                            widthFactor: (progressPercent / 100.0).clamp(
                              0.0,
                              1.0,
                            ),
                            child: Container(
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(3),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
