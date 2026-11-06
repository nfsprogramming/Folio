import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../theme/folio_theme.dart';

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
          child: Row(
            children: [
              _buildNavItem(
                index: 0,
                icon: Icons.home_rounded,
                label: 'Home',
                mutedColor: mutedColor,
              ),
              _buildNavItem(
                index: 1,
                icon: Icons.auto_stories_rounded,
                label: 'Library',
                mutedColor: mutedColor,
              ),
              _buildNavItem(
                index: 2,
                icon: Icons.favorite_rounded,
                label: 'Favorite',
                mutedColor: mutedColor,
              ),
              _buildNavItem(
                index: 3,
                icon: Icons.tune_rounded,
                label: 'Settings',
                mutedColor: mutedColor,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem({
    required int index,
    required IconData icon,
    required String label,
    required Color mutedColor,
  }) {
    final isSelected = currentIndex == index;

    return Expanded(
      flex: isSelected ? 18 : 10,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOutCubic,
        height: 50,
        decoration: BoxDecoration(
          color: isSelected ? FolioTheme.coral : Colors.transparent,
          borderRadius: BorderRadius.circular(25),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: FolioTheme.coral.withValues(alpha: 0.38),
                    offset: const Offset(0, 4),
                    blurRadius: 12,
                  ),
                ]
              : null,
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: () => onTabSelected(index),
            borderRadius: BorderRadius.circular(25),
            child: Center(
              child: isSelected
                  ? Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(icon, size: 20, color: Colors.white),
                        const SizedBox(width: 6),
                        Flexible(
                          child: Text(
                            label,
                            maxLines: 1,
                            overflow: TextOverflow.clip,
                            style: GoogleFonts.plusJakartaSans(
                              color: Colors.white,
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    )
                  : Stack(
                      alignment: Alignment.center,
                      children: [
                        Icon(icon, size: 20, color: mutedColor),
                        Text(
                          label,
                          style: const TextStyle(
                            color: Colors.transparent,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
            ),
          ),
        ),
      ),
    );
  }
}
