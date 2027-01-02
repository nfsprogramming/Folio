import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'theme/folio_theme.dart';
import 'theme/folio_ui.dart';
import 'theme/theme_provider.dart';

/// How the phone behaves while a book is open.
class Comfort {
  final bool volumeTurns, keepScreenOn;

  /// Screen brightness from 0 to 1 inside the reader, or -1 for the phone's.
  final double brightness;

  const Comfort({this.volumeTurns = true, this.keepScreenOn = true, this.brightness = -1});

  Comfort copyWith({bool? volumeTurns, bool? keepScreenOn, double? brightness}) => Comfort(
        volumeTurns: volumeTurns ?? this.volumeTurns,
        keepScreenOn: keepScreenOn ?? this.keepScreenOn,
        brightness: brightness ?? this.brightness,
      );
}

class ComfortNotifier extends Notifier<Comfort> {
  @override
  Comfort build() {
    try {
      final prefs = ref.watch(sharedPreferencesProvider);
      return Comfort(
        volumeTurns: prefs.getBool('volume_turns') ?? true,
        keepScreenOn: prefs.getBool('keep_screen_on') ?? true,
        brightness: prefs.getDouble('reader_brightness') ?? -1,
      );
    } catch (_) {
      return const Comfort();
    }
  }

  void change(Comfort next) {
    state = next;
    final prefs = ref.read(sharedPreferencesProvider);
    prefs.setBool('volume_turns', next.volumeTurns);
    prefs.setBool('keep_screen_on', next.keepScreenOn);
    prefs.setDouble('reader_brightness', next.brightness);
  }
}

final comfortProvider = NotifierProvider<ComfortNotifier, Comfort>(ComfortNotifier.new);

/// The switches and the brightness slider, for Settings and the reader.
class ComfortControls extends ConsumerWidget {
  const ComfortControls({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = ref.watch(comfortProvider);
    final notifier = ref.read(comfortProvider.notifier);
    final title = FolioUi.body(context).copyWith(fontWeight: FontWeight.w700);

    Widget toggle(String name, String what, bool value, ValueChanged<bool> onChanged) => SwitchListTile(
          contentPadding: EdgeInsets.zero,
          activeThumbColor: FolioTheme.coral,
          title: Text(name, style: title),
          subtitle: Text(what, style: FolioUi.small(context)),
          value: value,
          onChanged: onChanged,
        );

    return Material(
      color: Colors.transparent,
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        toggle('Volume buttons turn pages', 'Up for next, down for back', c.volumeTurns,
            (v) => notifier.change(c.copyWith(volumeTurns: v))),
        toggle('Keep screen on', 'While a book is open', c.keepScreenOn,
            (v) => notifier.change(c.copyWith(keepScreenOn: v))),
        toggle('Use phone brightness', 'Turn off to set it for reading', c.brightness < 0,
            (v) => notifier.change(c.copyWith(brightness: v ? -1 : 0.5))),
        if (c.brightness >= 0)
          Row(children: [
            const Icon(Icons.brightness_low_rounded, size: 20),
            Expanded(
              child: Slider(
                value: c.brightness.clamp(0.02, 1.0),
                min: 0.02,
                activeColor: FolioTheme.coral,
                label: 'Brightness',
                onChanged: (v) => notifier.change(c.copyWith(brightness: v)),
              ),
            ),
            const Icon(Icons.brightness_high_rounded, size: 20),
          ]),
      ]),
    );
  }
}
