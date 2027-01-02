import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../theme/folio_theme.dart';
import '../theme/folio_ui.dart';

/// The two edges of a pill moving from [from] to [to] like a drop of liquid:
/// the front edge leaps ahead, the back edge follows, so the pill stretches.
({double left, double right}) liquidEdges(
    ({double left, double right}) from, ({double left, double right}) to, double t) {
  const lead = Cubic(0.2, 0.9, 0.25, 1.0), trail = Cubic(0.65, 0.0, 0.25, 1.0);
  final forward = to.left >= from.left;
  return (
    left: lerpDouble(from.left, to.left, (forward ? trail : lead).transform(t))!,
    right: lerpDouble(from.right, to.right, (forward ? lead : trail).transform(t))!,
  );
}

/// Filter tabs with a liquid selection.
class LiquidTabs extends StatefulWidget {
  final List<String> labels;
  final int index;
  final ValueChanged<int> onChanged;
  const LiquidTabs({super.key, required this.labels, required this.index, required this.onChanged});

  @override
  State<LiquidTabs> createState() => _LiquidTabsState();
}

class _LiquidTabsState extends State<LiquidTabs> with SingleTickerProviderStateMixin {
  late final _t = AnimationController(vsync: this, duration: FolioUi.slow, value: 1);
  late int _from = widget.index;

  @override
  void didUpdateWidget(LiquidTabs old) {
    super.didUpdateWidget(old);
    if (old.index != widget.index) {
      _from = old.index;
      _t.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _t.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 46,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(color: FolioUi.panel(context), borderRadius: BorderRadius.circular(FolioUi.pill)),
      child: LayoutBuilder(builder: (context, box) {
        final w = box.maxWidth / widget.labels.length;
        ({double left, double right}) slot(int i) => (left: w * i, right: w * (i + 1));
        return AnimatedBuilder(
          animation: _t,
          builder: (context, _) {
            final pill = liquidEdges(slot(_from), slot(widget.index), _t.value);
            return Stack(children: [
              Positioned(
                left: pill.left,
                width: pill.right - pill.left,
                top: 0,
                bottom: 0,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                      color: FolioUi.ink(context), borderRadius: BorderRadius.circular(FolioUi.pill)),
                ),
              ),
              Row(children: [
                for (var i = 0; i < widget.labels.length; i++)
                  Expanded(
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => widget.onChanged(i),
                      child: Center(
                        child: AnimatedDefaultTextStyle(
                          duration: FolioUi.medium,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: i == widget.index ? FolioUi.panel(context) : FolioUi.muted(context),
                          ),
                          child: Text(widget.labels[i], maxLines: 1),
                        ),
                      ),
                    ),
                  ),
              ]),
            ]);
          },
        );
      }),
    );
  }
}

/// A heart that pops when it fills.
class HeartButton extends StatelessWidget {
  final bool on;
  final VoidCallback onTap;
  const HeartButton({super.key, required this.on, required this.onTap});

  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: onTap,
        child: Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.9),
            shape: BoxShape.circle,
            boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.1), blurRadius: 4)],
          ),
          child: AnimatedSwitcher(
            duration: FolioUi.slow,
            transitionBuilder: (child, a) =>
                ScaleTransition(scale: CurvedAnimation(parent: a, curve: FolioUi.spring), child: child),
            child: Icon(
              on ? Icons.favorite_rounded : Icons.favorite_border_rounded,
              key: ValueKey(on),
              size: 18,
              color: on ? FolioTheme.coral : const Color(0xFF2B2A28),
            ),
          ),
        ),
      );
}

/// The loading animation: a drop that flows along three beads.
class BookLoader extends StatefulWidget {
  final double width;
  const BookLoader({super.key, this.width = 72});

  @override
  State<BookLoader> createState() => _BookLoaderState();
}

class _BookLoaderState extends State<BookLoader> with SingleTickerProviderStateMixin {
  late final _t = AnimationController(vsync: this, duration: const Duration(milliseconds: 1300))..repeat();

  @override
  void dispose() {
    _t.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Semantics(
        label: 'Loading',
        child: RepaintBoundary(
          child: CustomPaint(size: Size(widget.width, widget.width / 3), painter: _Drop(_t)),
        ),
      );
}

class _Drop extends CustomPainter {
  final Animation<double> t;
  _Drop(this.t) : super(repaint: t);

  @override
  void paint(Canvas canvas, Size size) {
    final r = size.height * 0.2, y = size.height / 2;
    final xs = [size.width * 0.16, size.width * 0.5, size.width * 0.84];
    // Out and back, easing at both ends.
    final p = 0.5 - 0.5 * math.cos(t.value * 2 * math.pi);
    final from = (left: xs.first - r * 1.5, right: xs.first + r * 1.5);
    final to = (left: xs.last - r * 1.5, right: xs.last + r * 1.5);
    final drop = t.value < 0.5 ? liquidEdges(from, to, t.value * 2) : liquidEdges(to, from, t.value * 2 - 1);
    final faint = Paint()..color = FolioTheme.coral.withValues(alpha: 0.3);
    for (final x in xs) {
      canvas.drawCircle(Offset(x, y), r * (1 + 0.15 * (1 - (x / size.width - p).abs())), faint);
    }
    final stretch = (drop.right - drop.left) / (r * 3);
    final h = r * 1.5 / math.sqrt(stretch.clamp(1.0, 4.0));
    canvas.drawRRect(
        RRect.fromLTRBR(drop.left, y - h, drop.right, y + h, Radius.circular(h)), Paint()..color = FolioTheme.coral);
  }

  @override
  bool shouldRepaint(_Drop old) => false;
}
