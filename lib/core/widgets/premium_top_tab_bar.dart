import 'package:flutter/material.dart';
import 'package:flutter/physics.dart';
import 'package:liquid_glass_easy/liquid_glass_easy.dart';
import 'package:folio/core/theme/app_glass.dart';

class PremiumTopTabBar extends StatefulWidget {
  final int selectedIndex;
  final ValueChanged<int> onChanged;
  final List<String> tabs;

  const PremiumTopTabBar({
    super.key,
    required this.selectedIndex,
    required this.onChanged,
    required this.tabs,
  });

  @override
  State<PremiumTopTabBar> createState() => _PremiumTopTabBarState();
}

class _PremiumTopTabBarState extends State<PremiumTopTabBar>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  double _currentPosition = 0;
  double _velocity = 0;
  double _lastTime = 0;
  double _lastPos = 0;

  @override
  void initState() {
    super.initState();
    _currentPosition = widget.selectedIndex.toDouble();
    _lastPos = _currentPosition;
    _controller = AnimationController.unbounded(vsync: this)
      ..value = _currentPosition
      ..addListener(() {
        final double now = DateTime.now().millisecondsSinceEpoch / 1000.0;
        final double dt = now - _lastTime;
        if (dt > 0.001) {
          final double newVel = (_controller.value - _lastPos) / dt;
          _velocity = _velocity * 0.5 + newVel * 0.5;
        }
        _lastTime = now;
        _lastPos = _controller.value;
        setState(() {
          _currentPosition = _controller.value;
        });
      });
    _lastTime = DateTime.now().millisecondsSinceEpoch / 1000.0;
  }

  @override
  void didUpdateWidget(PremiumTopTabBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.selectedIndex != widget.selectedIndex) {
      final spring = const SpringDescription(
        mass: 1.0,
        stiffness: 280.0,
        damping: 26.0,
      );
      final simulation = SpringSimulation(
        spring,
        _currentPosition,
        widget.selectedIndex.toDouble(),
        _velocity,
      );
      _controller.animateWith(simulation);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      height: 50,
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: LiquidGlassLens(
        style: AppGlassStyle.capsule(isDark, cornerRadius: 25),
        child: Stack(
          children: [
            // The Liquid Glass Active Indicator
            Positioned.fill(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final tabWidth = constraints.maxWidth / widget.tabs.length;
                  final indicatorCenter = (_currentPosition + 0.5) * tabWidth;

                  // We want the indicator to nearly fill the tab but with some padding
                  final double baseWidth = tabWidth - 8.0;
                  final double baseHeight = constraints.maxHeight - 8.0;

                  // Velocity-based stretching
                  final double stretchAmount = (_velocity.abs() * 8.0).clamp(
                    0.0,
                    tabWidth * 0.4,
                  );
                  final double currentWidth = baseWidth + stretchAmount;

                  // Squish effect
                  final double squishAmount = (_velocity.abs() * 1.5).clamp(
                    0.0,
                    4.0,
                  );
                  final double currentHeight = baseHeight - squishAmount;

                  return Align(
                    alignment: Alignment.topLeft,
                    child: Transform.translate(
                      offset: Offset(
                        indicatorCenter - (currentWidth / 2),
                        (constraints.maxHeight - currentHeight) / 2,
                      ),
                      child: SizedBox(
                        width: currentWidth,
                        height: currentHeight,
                        child: LiquidGlassLens(
                          style: AppGlassStyle.pill(
                            isDark,
                            cornerRadius: currentHeight / 2,
                          ),
                          child: const SizedBox.expand(),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),

            // Tab Labels
            Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: List.generate(widget.tabs.length, (index) {
                final String label = widget.tabs[index];
                final double distance = (_currentPosition - index).abs();
                final double proximity = (1.0 - distance).clamp(0.0, 1.0);

                return Expanded(
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => widget.onChanged(index),
                    child: _TopTabItem(
                      label: label,
                      proximity: proximity,
                      isDark: isDark,
                    ),
                  ),
                );
              }),
            ),
          ],
        ),
      ),
    );
  }
}

class _TopTabItem extends StatelessWidget {
  final String label;
  final double proximity;
  final bool isDark;

  const _TopTabItem({
    required this.label,
    required this.proximity,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final Color inactiveColor = theme.colorScheme.onSurface.withValues(
      alpha: 0.5,
    );
    final Color activeColor = isDark ? Colors.white : theme.colorScheme.primary;

    final Color currentColor = Color.lerp(
      inactiveColor,
      activeColor,
      proximity,
    )!;

    // Very subtle scale bump for active text
    final double scale = 0.95 + (0.05 * proximity);
    // Weight interpolates using a simple lerp for visuals
    final FontWeight weight = proximity > 0.5
        ? FontWeight.w600
        : FontWeight.w500;

    return Center(
      child: Transform.scale(
        scale: scale,
        child: Text(
          label,
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: weight,
            color: currentColor,
            letterSpacing: 0.2,
          ),
        ),
      ),
    );
  }
}
