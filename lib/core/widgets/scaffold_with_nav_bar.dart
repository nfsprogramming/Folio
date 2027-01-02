import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../profile/profile.dart';
import '../theme/folio_theme.dart';
import '../theme/folio_ui.dart';
import 'add_button.dart';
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
                      child: _TabFade(index: navigationShell.currentIndex, child: navigationShell),
                    ),
                  ),
                ),
              ],
            )
          else
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 540),
                child: _TabFade(index: navigationShell.currentIndex, child: navigationShell),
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

          // Lists must not show through the status bar. Home has its own.
          if (navigationShell.currentIndex != 0)
            Positioned(
              left: 0,
              right: 0,
              top: 0,
              height: MediaQuery.paddingOf(context).top,
              child: ColoredBox(color: isDark ? FolioTheme.darkBg : FolioTheme.lightBg),
            ),

          const Positioned.fill(child: AddButton()),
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
                Consumer(builder: (_, ref, _) => ProfileAvatar(ref.watch(profileProvider), size: 36)),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Consumer(builder: (_, ref, _) => Text(
                        ref.watch(profileProvider).shownName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.literata(
                          color: inkColor,
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                        )),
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

/// Eases each tab in while keeping every tab's state.
class _TabFade extends StatefulWidget {
  final int index;
  final Widget child;
  const _TabFade({required this.index, required this.child});

  @override
  State<_TabFade> createState() => _TabFadeState();
}

class _TabFadeState extends State<_TabFade> with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(vsync: this, duration: FolioUi.medium, value: 1);
  late final _curved = CurvedAnimation(parent: _controller, curve: FolioUi.curve);

  @override
  void didUpdateWidget(_TabFade old) {
    super.didUpdateWidget(old);
    if (old.index != widget.index) _controller.forward(from: 0);
  }

  @override
  void dispose() {
    _curved.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => FadeTransition(
        opacity: _curved,
        child: SlideTransition(
          position: Tween(begin: const Offset(0, 0.02), end: Offset.zero).animate(_curved),
          child: widget.child,
        ),
      );
}
