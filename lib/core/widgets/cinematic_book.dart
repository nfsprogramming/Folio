import 'dart:math';

import 'package:flutter/material.dart';

class CinematicBook extends AnimatedWidget {
  final Color coverColor;
  final Color pageColor;
  final Color inkColor;

  const CinematicBook({
    super.key,
    required Animation<double> animation,
    required this.coverColor,
    required this.pageColor,
    required this.inkColor,
  }) : super(listenable: animation);

  @override
  Widget build(BuildContext context) {
    final animation = listenable as Animation<double>;

    // Animation phases:
    // 0.0 -> 0.2: Fade & Scale (handled externally or here, we'll assume external scale)
    // 0.2 -> 0.5: Cover opens
    // 0.4 -> 0.7: Page 1 turns
    // 0.5 -> 0.8: Page 2 turns
    // 0.8 -> 1.0: Settles, logo reveal (external)

    final coverAngle = _getAngle(animation.value, 0.2, 0.5);
    final page1Angle = _getAngle(animation.value, 0.4, 0.7);
    final page2Angle = _getAngle(animation.value, 0.5, 0.8);

    return SizedBox(
      width: 120,
      height: 160,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Back cover
          _buildCover(isBack: true),

          // Right Pages (rest of book)
          Positioned(right: 0, child: _buildPageBundle(false)),

          // Left Pages (turned)
          Positioned(left: 0, child: _buildPageBundle(true)),

          // Flipping Page 2
          if (page2Angle > 0 && page2Angle < pi) _buildFlippingPage(page2Angle),

          // Flipping Page 1
          if (page1Angle > 0 && page1Angle < pi) _buildFlippingPage(page1Angle),

          // Front cover
          if (coverAngle <
              pi / 2) // only show when not fully flipped past 90 deg
            _buildFlippingCover(coverAngle),

          // Inside front cover (visible after 90 deg)
          if (coverAngle >= pi / 2)
            _buildFlippingCover(coverAngle, isInside: true),
        ],
      ),
    );
  }

  double _getAngle(double value, double start, double end) {
    if (value <= start) return 0.0;
    if (value >= end) return pi;
    // Ease out sine
    final t = (value - start) / (end - start);
    return sin(t * pi / 2) * pi;
  }

  Widget _buildCover({required bool isBack}) {
    return Container(
      width: 120,
      height: 160,
      decoration: BoxDecoration(
        color: coverColor,
        borderRadius: BorderRadius.horizontal(
          right: isBack ? const Radius.circular(8) : Radius.zero,
          left: isBack ? Radius.zero : const Radius.circular(8),
        ),
        boxShadow: isBack
            ? [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.1),
                  blurRadius: 10,
                  offset: const Offset(4, 4),
                ),
              ]
            : null,
      ),
    );
  }

  Widget _buildPageBundle(bool isLeft) {
    return Container(
      width: 58,
      height: 150,
      margin: EdgeInsets.only(left: isLeft ? 2 : 0, right: isLeft ? 0 : 2),
      decoration: BoxDecoration(
        color: pageColor,
        borderRadius: BorderRadius.horizontal(
          left: isLeft ? const Radius.circular(4) : Radius.zero,
          right: isLeft ? Radius.zero : const Radius.circular(4),
        ),
        border: Border(
          left: isLeft
              ? BorderSide(color: Colors.black.withValues(alpha: 0.05))
              : BorderSide.none,
          right: isLeft
              ? BorderSide.none
              : BorderSide(color: Colors.black.withValues(alpha: 0.05)),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 2,
            offset: isLeft ? const Offset(-2, 0) : const Offset(2, 0),
          ),
        ],
      ),
    );
  }

  Widget _buildFlippingCover(double angle, {bool isInside = false}) {
    // Determine rotation based on side
    final rotateAngle = isInside ? (pi - angle) : -angle;

    return Positioned(
      left: 60,
      child: Transform(
        alignment: Alignment.centerLeft,
        transform: Matrix4.identity()
          ..setEntry(3, 2, 0.002) // perspective
          ..rotateY(rotateAngle),
        child: Container(
          width: 60,
          height: 160,
          decoration: BoxDecoration(
            color: isInside ? coverColor.withValues(alpha: 0.9) : coverColor,
            borderRadius: const BorderRadius.horizontal(
              right: Radius.circular(8),
            ),
            boxShadow: [
              if (!isInside)
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.2 * (angle / pi)),
                  blurRadius: 15,
                  offset: Offset(-10 * (angle / pi), 5),
                ),
            ],
            border: Border(
              left: BorderSide(color: Colors.black.withValues(alpha: 0.1)),
            ),
          ),
          child: !isInside
              ? Center(
                  child: Icon(
                    Icons.bookmark,
                    color: inkColor.withValues(alpha: 0.3),
                  ),
                )
              : null,
        ),
      ),
    );
  }

  Widget _buildFlippingPage(double angle) {
    final isFlippedPastHalf = angle > pi / 2;
    final rotateAngle = -angle;

    return Positioned(
      left: 60,
      child: Transform(
        alignment: Alignment.centerLeft,
        transform: Matrix4.identity()
          ..setEntry(3, 2, 0.001) // perspective
          ..rotateY(rotateAngle),
        child: Container(
          width: 58,
          height: 150,
          decoration: BoxDecoration(
            color: pageColor,
            borderRadius: const BorderRadius.horizontal(
              right: Radius.circular(4),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.05),
                blurRadius: 5,
                offset: Offset(isFlippedPastHalf ? -2 : 2, 0),
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.all(8.0),
            child: Column(
              crossAxisAlignment: isFlippedPastHalf
                  ? CrossAxisAlignment.end
                  : CrossAxisAlignment.start,
              children: [
                _buildMockTextLine(0.8),
                const SizedBox(height: 8),
                _buildMockTextLine(0.9),
                const SizedBox(height: 8),
                _buildMockTextLine(0.6),
                const Spacer(),
                _buildMockTextLine(0.4),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMockTextLine(double widthFactor) {
    return FractionallySizedBox(
      widthFactor: widthFactor,
      child: Container(
        height: 4,
        decoration: BoxDecoration(
          color: inkColor.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(2),
        ),
      ),
    );
  }
}
