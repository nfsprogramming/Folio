import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../theme/folio_theme.dart';
import '../theme/folio_ui.dart';
import '../theme/theme_provider.dart';
import 'reading_log.dart';

class ReadingStats extends Notifier<ReadingLog> {
  @override
  ReadingLog build() {
    final prefs = ref.watch(sharedPreferencesProvider);
    var seconds = <String, int>{};
    try {
      seconds = (jsonDecode(prefs.getString('read_days') ?? '{}') as Map).cast<String, int>();
    } catch (_) {}
    return ReadingLog(seconds, prefs.getInt('goal_minutes') ?? 10);
  }

  void add(int seconds) {
    final today = ReadingLog.key(DateTime.now());
    final days = {...state.seconds, today: (state.seconds[today] ?? 0) + seconds};
    state = ReadingLog(days, state.goalMinutes);
    ref.read(sharedPreferencesProvider).setString('read_days', jsonEncode(days));
  }

  void setGoal(int minutes) {
    state = ReadingLog(state.seconds, minutes);
    ref.read(sharedPreferencesProvider).setInt('goal_minutes', minutes);
  }
}

final readingStatsProvider = NotifierProvider<ReadingStats, ReadingLog>(ReadingStats.new);

/// Today's reading against the goal, and the run of days that met it.
class GoalCard extends ConsumerWidget {
  /// Shows the buttons for choosing the goal.
  final bool choose;
  const GoalCard({super.key, this.choose = false});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final log = ref.watch(readingStatsProvider);
    final now = DateTime.now();
    final minutes = log.minutesOn(now);
    final streak = log.streak(now);
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: FolioUi.card(context),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          SizedBox(
            width: 48,
            height: 48,
            child: TweenAnimationBuilder(
              tween: Tween(end: (minutes / log.goalMinutes).clamp(0.0, 1.0)),
              duration: FolioUi.slow,
              curve: FolioUi.curve,
              builder: (context, value, _) => CircularProgressIndicator(
                value: value,
                strokeWidth: 6,
                strokeCap: StrokeCap.round,
                color: FolioTheme.coral,
                backgroundColor: FolioUi.line(context),
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('$minutes of ${log.goalMinutes} min today', style: FolioUi.heading(context)),
              Text(
                streak == 0 ? 'Reach your goal to start a streak' : '$streak day${streak == 1 ? '' : 's'} in a row',
                style: FolioUi.small(context),
              ),
            ]),
          ),
          if (streak > 0) const Icon(Icons.local_fire_department_rounded, color: FolioTheme.coral, size: 28),
        ]),
        if (choose) ...[
          const SizedBox(height: 14),
          Text('Daily goal', style: FolioUi.bookTitle(context)),
          const SizedBox(height: 8),
          Wrap(spacing: 8, children: [
            for (final m in const [5, 10, 20, 30, 60])
              ChoiceChip(
                label: Text('$m min'),
                selected: log.goalMinutes == m,
                onSelected: (_) => ref.read(readingStatsProvider.notifier).setGoal(m),
              ),
          ]),
        ],
      ]),
    );
  }
}
