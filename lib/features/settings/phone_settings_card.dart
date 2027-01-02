import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/platform/folio_native.dart';
import '../../core/platform/widget_actions.dart';
import '../../core/theme/folio_theme.dart';
import '../../core/theme/folio_ui.dart';
import '../../core/theme/theme_provider.dart';

/// Home screen widget and daily reminder: both live outside the app.
class PhoneSettingsCard extends ConsumerStatefulWidget {
  const PhoneSettingsCard({super.key});

  @override
  ConsumerState<PhoneSettingsCard> createState() => _PhoneSettingsCardState();
}

class _PhoneSettingsCardState extends ConsumerState<PhoneSettingsCard> {
  late bool _on = ref.read(sharedPreferencesProvider).getBool('reminder_on') ?? false;
  late TimeOfDay _time = TimeOfDay(
    hour: ref.read(sharedPreferencesProvider).getInt('reminder_hour') ?? 20,
    minute: ref.read(sharedPreferencesProvider).getInt('reminder_minute') ?? 0,
  );

  Future<void> _apply(bool on, TimeOfDay time) async {
    final prefs = ref.read(sharedPreferencesProvider);
    if (on && !await _allowed()) on = false;
    if (!mounted) return;
    setState(() {
      _on = on;
      _time = time;
    });
    await prefs.setBool('reminder_on', on);
    await prefs.setInt('reminder_hour', time.hour);
    await prefs.setInt('reminder_minute', time.minute);
    await FolioNative.setReminder(enabled: on, hour: time.hour, minute: time.minute);
  }

  Future<bool> _allowed() async {
    final messenger = ScaffoldMessenger.of(context);
    final ok = await FolioNative.requestNotifications();
    if (!ok) {
      messenger.showSnackBar(const SnackBar(
        content: Text('Allow notifications for Folio in your phone settings first.'),
      ));
    }
    return ok;
  }

  @override
  Widget build(BuildContext context) {
    final title = FolioUi.body(context).copyWith(fontWeight: FontWeight.w700);
    Widget row(IconData icon, String text, String detail, VoidCallback onTap) => ListTile(
          contentPadding: EdgeInsets.zero,
          leading: Icon(icon, color: FolioTheme.coral),
          title: Text(text, style: title),
          subtitle: Text(detail, style: FolioUi.small(context)),
          onTap: onTap,
        );

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
      decoration: FolioUi.card(context),
      child: Material(
        color: Colors.transparent,
        child: Column(children: [
          row(Icons.widgets_outlined, 'Add home screen widget', 'Your current book on your phone’s home screen',
              () => addHomeWidget(context)),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            secondary: const Icon(Icons.notifications_outlined, color: FolioTheme.coral),
            title: Text('Daily reading reminder', style: title),
            subtitle: Text('A notification from your phone each day', style: FolioUi.small(context)),
            value: _on,
            activeTrackColor: FolioTheme.coral,
            onChanged: (v) => _apply(v, _time),
          ),
          AnimatedSize(
            duration: FolioUi.medium,
            curve: FolioUi.curve,
            child: _on
                ? row(Icons.schedule_rounded, 'Reminder time', _time.format(context), () async {
                    final picked = await showTimePicker(context: context, initialTime: _time);
                    if (picked != null && mounted) await _apply(true, picked);
                  })
                : const SizedBox(width: double.infinity),
          ),
          row(Icons.send_outlined, 'Send a test notification', 'Check that reminders reach you', () async {
            if (await _allowed()) await FolioNative.testNotification();
          }),
        ]),
      ),
    );
  }
}
