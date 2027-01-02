import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../theme/folio_theme.dart';
import '../theme/folio_ui.dart';
import 'liquid.dart';

class FloatingNavBar extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTabSelected;

  const FloatingNavBar({
    super.key,
    required this.currentIndex,
    required this.onTabSelected,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final panelColor = isDark ? FolioTheme.darkPanel : FolioTheme.lightPanel;
    final mutedColor = isDark ? FolioTheme.darkMuted : FolioTheme.lightMuted;

    return SafeArea(
      bottom: true,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
        child: Container(
          height: 62,
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: panelColor.withValues(alpha: 0.92),
            borderRadius: BorderRadius.circular(31),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF28190A)
                    .withValues(alpha: isDark ? 0.45 : 0.16),
                offset: const Offset(0, 10),
                blurRadius: 28,
                spreadRadius: -2,
              ),
            ],
            border: Border.all(
              color: (isDark ? FolioTheme.darkLine : FolioTheme.lightLine)
                  .withValues(alpha: 0.5),
              width: 1,
            ),
          ),
          child: _LiquidRow(index: currentIndex, muted: mutedColor, onTap: onTabSelected),
        ),
      ),
    );
  }
}

const _items = [
  (Icons.home_rounded, 'Home'),
  (Icons.auto_stories_rounded, 'Library'),
  (Icons.favorite_rounded, 'Favorite'),
  (Icons.tune_rounded, 'Settings'),
];

/// One drop of colour that flows to the chosen tab while the tabs make room.
class _LiquidRow extends StatefulWidget {
  final int index;
  final Color muted;
  final ValueChanged<int> onTap;
  const _LiquidRow({required this.index, required this.muted, required this.onTap});

  @override
  State<_LiquidRow> createState() => _LiquidRowState();
}

class _LiquidRowState extends State<_LiquidRow> with SingleTickerProviderStateMixin {
  late final _t = AnimationController(vsync: this, duration: FolioUi.slow, value: 1);
  late int _from = widget.index;

  @override
  void didUpdateWidget(_LiquidRow old) {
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
  Widget build(BuildContext context) => LayoutBuilder(builder: (context, box) {
        return AnimatedBuilder(
          animation: _t,
          builder: (context, _) {
            final e = FolioUi.curve.transform(_t.value);
            // How selected each tab is right now, and so how wide.
            double amount(int i) {
              if (_from == widget.index) return i == widget.index ? 1 : 0;
              return i == widget.index ? e : (i == _from ? 1 - e : 0);
            }

            List<({double left, double right})> slots(double Function(int) of) {
              final flex = [for (var i = 0; i < _items.length; i++) 10 + 8 * of(i)];
              final unit = box.maxWidth / flex.fold(0.0, (a, b) => a + b);
              var x = 0.0;
              return [for (final f in flex) (left: x, right: x += f * unit)];
            }

            final now = slots(amount);
            final pill = liquidEdges(slots((i) => i == _from ? 1 : 0)[_from],
                slots((i) => i == widget.index ? 1 : 0)[widget.index], _t.value);
            return Stack(clipBehavior: Clip.none, children: [
              Positioned(
                left: pill.left,
                width: pill.right - pill.left,
                top: 0,
                bottom: 0,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: FolioTheme.coral,
                    borderRadius: BorderRadius.circular(25),
                    boxShadow: [
                      BoxShadow(
                          color: FolioTheme.coral.withValues(alpha: 0.38),
                          offset: const Offset(0, 4),
                          blurRadius: 12),
                    ],
                  ),
                ),
              ),
              for (var i = 0; i < _items.length; i++)
                Positioned(
                  left: now[i].left,
                  width: now[i].right - now[i].left,
                  top: 0,
                  bottom: 0,
                  child: _item(i, amount(i)),
                ),
            ]);
          },
        );
      });

  Widget _item(int i, double selected) {
    final (icon, label) = _items[i];
    final color = Color.lerp(widget.muted, Colors.white, selected)!;
    final style = GoogleFonts.plusJakartaSans(color: color, fontSize: 13, fontWeight: FontWeight.w700);
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => widget.onTap(i),
      child: Stack(alignment: Alignment.center, children: [
        Row(mainAxisSize: MainAxisSize.min, children: [
          Transform.scale(scale: 1 + 0.08 * selected, child: Icon(icon, size: 20, color: color)),
          Flexible(
            child: ClipRect(
              child: Align(
                alignment: Alignment.centerLeft,
                widthFactor: selected,
                child: selected == 0
                    ? null
                    : Padding(
                        padding: const EdgeInsets.only(left: 6),
                        child: Opacity(
                          opacity: selected,
                          child: Text(label, maxLines: 1, softWrap: false, overflow: TextOverflow.clip, style: style),
                        ),
                      ),
              ),
            ),
          ),
        ]),
        if (selected == 0) Text(label, style: const TextStyle(color: Colors.transparent, fontSize: 12)),
      ]),
    );
  }
}
