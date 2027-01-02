import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../platform/folio_native.dart';
import '../platform/widget_actions.dart';
import '../theme/folio_theme.dart';
import '../theme/folio_ui.dart';
import 'smooth.dart';

/// The floating + above the navigation bar. It also opens the book tapped in
/// the home screen widget or a notification.
class AddButton extends StatefulWidget {
  const AddButton({super.key});

  @override
  State<AddButton> createState() => _AddButtonState();
}

class _AddButtonState extends State<AddButton> with SingleTickerProviderStateMixin {
  late final _open = AnimationController(vsync: this, duration: FolioUi.medium, reverseDuration: FolioUi.fast);

  @override
  void initState() {
    super.initState();
    // Closing the menu must also take its options off screen.
    _open.addStatusListener((_) {
      if (mounted) setState(() {});
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final router = GoRouter.maybeOf(context);
      if (router == null) return;
      FolioNative.listen((id) {
        // Never stack one reader on another.
        final now = router.routerDelegate.currentConfiguration.last.matchedLocation;
        if (now == '/reader/$id') return;
        now.startsWith('/reader/') ? router.pushReplacement('/reader/$id') : router.push('/reader/$id');
      });
    });
  }

  @override
  void dispose() {
    _open.dispose();
    super.dispose();
  }

  bool get _isOpen => _open.status == AnimationStatus.forward || _open.status == AnimationStatus.completed;

  void _toggle() => _isOpen ? _open.reverse() : _open.forward();

  void _run(VoidCallback action) {
    _toggle();
    action();
  }

  Widget _option(int index, IconData icon, String text, VoidCallback onTap) {
    final a = CurvedAnimation(parent: _open, curve: Interval(index * 0.12, 1, curve: FolioUi.spring));
    return AnimatedBuilder(
      animation: _open,
      builder: (context, child) => _open.isDismissed
          ? const SizedBox.shrink()
          : Opacity(
              opacity: a.value.clamp(0.0, 1.0),
              child: Transform.translate(offset: Offset(0, (1 - a.value) * 24), child: child),
            ),
      child: Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Pressable(
          child: Material(
            color: FolioUi.panel(context),
            elevation: 4,
            shadowColor: Colors.black26,
            borderRadius: BorderRadius.circular(FolioUi.pill),
            child: InkWell(
              borderRadius: BorderRadius.circular(FolioUi.pill),
              onTap: () => _run(onTap),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  Icon(icon, size: 20, color: FolioTheme.coral),
                  const SizedBox(width: 10),
                  Text(text, style: FolioUi.body(context).copyWith(fontWeight: FontWeight.w700)),
                ]),
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !_isOpen,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _toggle();
      },
      child: Stack(children: [
        // Only catches touches while the menu is open.
        if (_isOpen)
          Positioned.fill(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: _toggle,
              child: FadeTransition(opacity: _open, child: const ColoredBox(color: Color(0x33000000))),
            ),
          ),
        Positioned(
          right: FolioUi.margin,
          bottom: 88 + MediaQuery.paddingOf(context).bottom,
          child: Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
            _option(1, Icons.widgets_outlined, 'Add home screen widget', () => addHomeWidget(context)),
            _option(0, Icons.picture_as_pdf_outlined, 'Import PDF or EPUB', () => context.push('/import')),
            Pressable(
              child: FloatingActionButton(
                heroTag: null,
                tooltip: 'Add',
                backgroundColor: FolioTheme.coral,
                foregroundColor: Colors.white,
                shape: const CircleBorder(),
                onPressed: _toggle,
                child: AnimatedRotation(
                  turns: _isOpen ? 0.125 : 0,
                  duration: FolioUi.medium,
                  curve: FolioUi.spring,
                  child: const Icon(Icons.add_rounded, size: 30),
                ),
              ),
            ),
          ]),
        ),
      ]),
    );
  }
}
