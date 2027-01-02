import 'package:folio/core/storage/book_covers.dart';
import 'package:folio/core/theme/folio_ui.dart';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../database/app_database.dart';

class BookCoverPalette {
  final Color bg;
  final Color shape1;
  final Color shape2;
  final Color textColor;

  const BookCoverPalette({
    required this.bg,
    required this.shape1,
    required this.shape2,
    required this.textColor,
  });
}

class BookCoverArtHelper {
  static const List<BookCoverPalette> palettes = [
    BookCoverPalette(
      bg: Color(0xFF2F3E5C),
      shape1: Color(0xFFE0735C),
      shape2: Color(0xFFF2C879),
      textColor: Color(0xFFFFFFFF),
    ),
    BookCoverPalette(
      bg: Color(0xFFF2C879),
      shape1: Color(0xFF2F3E5C),
      shape2: Color(0xFFE0735C),
      textColor: Color(0xFF2B2A28),
    ),
    BookCoverPalette(
      bg: Color(0xFF5F7F66),
      shape1: Color(0xFFF7F2E9),
      shape2: Color(0xFFF2C879),
      textColor: Color(0xFFFFFFFF),
    ),
    BookCoverPalette(
      bg: Color(0xFFE0735C),
      shape1: Color(0xFF2F3E5C),
      shape2: Color(0xFFF7F2E9),
      textColor: Color(0xFF2B2A28),
    ),
    BookCoverPalette(
      bg: Color(0xFFB65A3C),
      shape1: Color(0xFFF2C879),
      shape2: Color(0xFFF7F2E9),
      textColor: Color(0xFFFFFFFF),
    ),
    BookCoverPalette(
      bg: Color(0xFFF1E6D2),
      shape1: Color(0xFFB65A3C),
      shape2: Color(0xFF2F3E5C),
      textColor: Color(0xFF2B2A28),
    ),
    BookCoverPalette(
      bg: Color(0xFF3A3835),
      shape1: Color(0xFFE0735C),
      shape2: Color(0xFFF2C879),
      textColor: Color(0xFFFFFFFF),
    ),
    BookCoverPalette(
      bg: Color(0xFFE9D5C3),
      shape1: Color(0xFF2F3E5C),
      shape2: Color(0xFFE0735C),
      textColor: Color(0xFF2B2A28),
    ),
  ];

  static int hashString(String str) {
    var h = 7;
    for (var i = 0; i < str.length; i++) {
      h = ((h * 31) + str.codeUnitAt(i)) & 0xFFFFFFFF;
    }
    return h;
  }

  static BookCoverPalette getPalette(String title) {
    final h = hashString(title);
    return palettes[h % palettes.length];
  }

  static int getArtIndex(String title) {
    final h = hashString(title);
    return (h >> 4) % 6;
  }
}

class BookCoverWidget extends StatelessWidget {
  final String title;
  final String author;
  final double? width;
  final double? height;
  final bool showShadow;
  final bool showDetails;
  final VoidCallback? onTap;

  /// Lets the saved cover picture be shown, when the book has one.
  final String? bookId;

  const BookCoverWidget({
    super.key,
    this.bookId,
    required this.title,
    this.author = 'Unknown Author',
    this.width,
    this.height,
    this.showShadow = true,
    this.showDetails = true,
    this.onTap,
  });

  factory BookCoverWidget.fromEntity({
    Key? key,
    required BookEntity book,
    double? width,
    double? height,
    bool showShadow = true,
    bool showDetails = true,
    VoidCallback? onTap,
  }) {
    return BookCoverWidget(
      key: key,
      bookId: book.id,
      title: book.title,
      author: book.originalFileName,
      width: width,
      height: height,
      showShadow: showShadow,
      showDetails: showDetails,
      onTap: onTap,
    );
  }

  @override
  Widget build(BuildContext context) {
    final palette = BookCoverArtHelper.getPalette(title);
    final artIndex = BookCoverArtHelper.getArtIndex(title);

    Widget coverWidget = LayoutBuilder(
      builder: (context, constraints) {
        final w = width ?? constraints.maxWidth;
        final h = height ?? (w * 1.5);
        final titleFontSize = (w * 0.105).clamp(10.0, 20.0);
        final authorFontSize = (w * 0.075).clamp(8.0, 14.0);

        return Container(
          width: w,
          height: h,
          decoration: BoxDecoration(
            color: palette.bg,
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(5),
              bottomLeft: Radius.circular(5),
              topRight: Radius.circular(13),
              bottomRight: Radius.circular(13),
            ),
            boxShadow: showShadow
                ? [
                    BoxShadow(
                      color: const Color(0xFF28190A).withValues(alpha: 0.22),
                      offset: const Offset(0, 8),
                      blurRadius: 18,
                      spreadRadius: -2,
                    ),
                  ]
                : null,
          ),
          child: Stack(
            children: [
              // Generative Vector Art in top 60%
              Positioned(
                left: 0,
                right: 0,
                top: 0,
                bottom: showDetails ? h * 0.42 : 0,
                child: ClipRRect(
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(5),
                    topRight: Radius.circular(13),
                  ),
                  child: CustomPaint(
                    painter: _CoverArtPainter(
                      artIndex: artIndex,
                      color1: palette.shape1,
                      color2: palette.shape2,
                    ),
                  ),
                ),
              ),

              // Spine Left Crease Shadow
              Positioned(
                left: 0,
                top: 0,
                bottom: 0,
                width: (w * 0.08).clamp(3.0, 8.0),
                child: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        Colors.black.withValues(alpha: 0.25),
                        Colors.black.withValues(alpha: 0.08),
                        Colors.transparent,
                      ],
                      stops: const [0.0, 0.4, 1.0],
                    ),
                  ),
                ),
              ),

              // Title, rule, and author at bottom
              if (showDetails)
                Positioned(
                  left: w * 0.11,
                  right: w * 0.09,
                  bottom: h * 0.08,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        title,
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.literata(
                          color: palette.textColor,
                          fontSize: titleFontSize,
                          fontWeight: FontWeight.w700,
                          height: 1.15,
                          letterSpacing: -0.2,
                        ),
                      ),
                      Container(
                        width: w * 0.22,
                        height: 1.5,
                        margin: EdgeInsets.symmetric(
                          vertical: (h * 0.035).clamp(3.0, 6.0),
                        ),
                        color: palette.textColor.withValues(alpha: 0.65),
                      ),
                      Text(
                        authorLabel(author),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.plusJakartaSans(
                          color: palette.textColor.withValues(alpha: 0.85),
                          fontSize: authorFontSize,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 0.1,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        );
      },
    );

    final picture = BookCovers.find(bookId);
    if (picture != null) {
      final drawn = coverWidget;
      coverWidget = LayoutBuilder(builder: (context, constraints) {
        final w = width ?? constraints.maxWidth;
        final h = height ?? w * 1.5;
        return ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: Image.file(picture,
              width: w, height: h, fit: BoxFit.cover, cacheWidth: 600, errorBuilder: (_, _, _) => drawn),
        );
      });
    }

    if (onTap != null) {
      return MouseRegion(
        cursor: SystemMouseCursors.click,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          child: coverWidget,
        ),
      );
    }
    return coverWidget;
  }
}

class _CoverArtPainter extends CustomPainter {
  final int artIndex;
  final Color color1;
  final Color color2;

  _CoverArtPainter({
    required this.artIndex,
    required this.color1,
    required this.color2,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final paint1 = Paint()
      ..color = color1
      ..isAntiAlias = true;
    final paint2 = Paint()
      ..color = color2
      ..isAntiAlias = true;

    // Viewbox reference: 100 x 100
    final scale = math.min(w, h) / 100.0;
    canvas.save();
    canvas.translate((w - 100 * scale) / 2, (h - 100 * scale) / 2);
    canvas.scale(scale);

    switch (artIndex) {
      case 0:
        canvas.drawCircle(const Offset(62, 46), 30, paint1);
        canvas.drawCircle(const Offset(34, 64), 18, paint2);
        break;

      case 1:
        final path = Path()
          ..moveTo(18, 100)
          ..lineTo(18, 56)
          ..arcToPoint(
            const Offset(82, 56),
            radius: const Radius.circular(32),
            clockwise: true,
          )
          ..lineTo(82, 100)
          ..close();
        canvas.drawPath(path, paint1);
        canvas.drawCircle(const Offset(50, 42), 11, paint2);
        break;

      case 2:
        final p1 = Path()
          ..moveTo(0, 100)
          ..arcToPoint(
            const Offset(100, 100),
            radius: const Radius.circular(50),
            clockwise: true,
          )
          ..close();
        canvas.drawPath(p1, paint1);

        final p2 = Path()
          ..moveTo(22, 100)
          ..arcToPoint(
            const Offset(78, 100),
            radius: const Radius.circular(28),
            clockwise: true,
          )
          ..close();
        canvas.drawPath(p2, paint2);
        break;

      case 3:
        for (var r = 0; r < 4; r++) {
          for (var c = 0; c < 4; c++) {
            final isAccent = (r == 1 && c == 2);
            canvas.drawCircle(
              Offset(20.0 + c * 20.0, 20.0 + r * 20.0),
              isAccent ? 9.0 : 4.5,
              isAccent ? paint2 : paint1,
            );
          }
        }
        break;

      case 4:
        final tri = Path()
          ..moveTo(0, 0)
          ..lineTo(100, 0)
          ..lineTo(0, 100)
          ..close();
        canvas.drawPath(tri, paint1);
        canvas.drawCircle(const Offset(68, 66), 20, paint2);
        break;

      case 5:
      default:
        canvas.save();
        canvas.translate(37, 49);
        canvas.rotate(12 * math.pi / 180);
        canvas.translate(-37, -49);
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            const Rect.fromLTWH(14, 26, 46, 46),
            const Radius.circular(8),
          ),
          paint1,
        );
        canvas.restore();
        canvas.drawCircle(const Offset(66, 62), 22, paint2);
        break;
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _CoverArtPainter oldDelegate) {
    return oldDelegate.artIndex != artIndex ||
        oldDelegate.color1 != color1 ||
        oldDelegate.color2 != color2;
  }
}
