import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../theme/folio_theme.dart';
import 'floating_nav_bar.dart';

class ScaffoldWithNavBar extends StatelessWidget {
  final StatefulNavigationShell navigationShell;

  const ScaffoldWithNavBar({super.key, required this.navigationShell});

  void _onItemTapped(int index) {
    navigationShell.goBranch(
      index,
      initialLocation: index == navigationShell.currentIndex,
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final screenWidth = MediaQuery.of(context).size.width;
    final isDesktop = screenWidth >= 900;

    return Scaffold(
      backgroundColor: isDark ? FolioTheme.darkBg : FolioTheme.lightBg,
      body: Stack(
        children: [
          if (isDesktop)
            Row(
              children: [
                _buildDesktopSidebar(context, isDark),
                Expanded(
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 960),
                      child: navigationShell,
                    ),
                  ),
                ),
              ],
            )
          else
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 540),
                child: navigationShell,
              ),
            ),

          // Floating bottom navigation bar (on mobile / narrower screens)
          if (!isDesktop)
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 540),
                  child: FloatingNavBar(
                    currentIndex: navigationShell.currentIndex,
                    onTabSelected: _onItemTapped,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildDesktopSidebar(BuildContext context, bool isDark) {
    final panelColor = isDark ? FolioTheme.darkPanel : FolioTheme.lightPanel;
    final lineColor = isDark ? FolioTheme.darkLine : FolioTheme.lightLine;
    final inkColor = isDark ? FolioTheme.darkInk : FolioTheme.lightInk;
    final mutedColor = isDark ? FolioTheme.darkMuted : FolioTheme.lightMuted;

    return Container(
      width: 240,
      decoration: BoxDecoration(
        color: panelColor,
        border: Border(right: BorderSide(color: lineColor)),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Logo
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Row(
              children: [
                Container(
                  width: 32,
                  height: 32,
                  decoration: const BoxDecoration(
                    color: FolioTheme.coral,
                    shape: BoxShape.circle,
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    'F',
                    style: GoogleFonts.literata(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Text(
                  'Folio',
                  style: GoogleFonts.literata(
                    color: inkColor,
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Nav Items
          _buildDesktopNavItem(
            index: 0,
            icon: Icons.home_rounded,
            label: 'Home',
            inkColor: inkColor,
            mutedColor: mutedColor,
          ),
          const SizedBox(height: 6),
          _buildDesktopNavItem(
            index: 1,
            icon: Icons.auto_stories_rounded,
            label: 'Library',
            inkColor: inkColor,
            mutedColor: mutedColor,
          ),
          const SizedBox(height: 6),
          _buildDesktopNavItem(
            index: 2,
            icon: Icons.favorite_rounded,
            label: 'Favorite',
            inkColor: inkColor,
            mutedColor: mutedColor,
          ),
          const SizedBox(height: 6),
          _buildDesktopNavItem(
            index: 3,
            icon: Icons.tune_rounded,
            label: 'Settings',
            inkColor: inkColor,
            mutedColor: mutedColor,
          ),

          const Spacer(),

          // Guest reader tag
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: isDark ? FolioTheme.darkBg : FolioTheme.lightBg,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: const BoxDecoration(
                    color: FolioTheme.navy,
                    shape: BoxShape.circle,
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    'GR',
                    style: GoogleFonts.plusJakartaSans(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                      fontSize: 12,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Guest Reader',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.literata(
                          color: inkColor,
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        'Offline Ready',
                        style: GoogleFonts.plusJakartaSans(
                          color: FolioTheme.coral,
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDesktopNavItem({
    required int index,
    required IconData icon,
    required String label,
    required Color inkColor,
    required Color mutedColor,
  }) {
    final isSelected = navigationShell.currentIndex == index;

    return InkWell(
      onTap: () => _onItemTapped(index),
      borderRadius: BorderRadius.circular(16),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? FolioTheme.coral : Colors.transparent,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          children: [
            Icon(icon, size: 20, color: isSelected ? Colors.white : mutedColor),
            const SizedBox(width: 12),
            Text(
              label,
              style: GoogleFonts.plusJakartaSans(
                color: isSelected ? Colors.white : inkColor,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                fontSize: 14,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
