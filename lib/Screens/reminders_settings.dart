import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../Services/reminders.dart';
import '../Theme/app_theme.dart';
import '../Widgets/app_scope.dart';
import '../Widgets/form_sheet.dart';
import '../l10n/l10n_x.dart';

/// Ajustes de los recordatorios de tareas: cada persona elige cuáles recibe y a qué hora.
List<Widget> reminderSettings(BuildContext context) {
  final l = context.l;
  final app = context.app;
  final s = app.settings;
  final scheduler = context.read<ReminderScheduler?>();
  if (scheduler == null || !scheduler.available) return const [];

  Future<void> toggle(bool on) async {
    if (on && !await scheduler.permission(ask: true)) {
      if (context.mounted) toast(context, l.remindersDenied);
      return;
    }
    s.remindTasks = on;
    app.commit();
  }

  String clock(int minutes) =>
      '${(minutes ~/ 60).toString().padLeft(2, '0')}:${(minutes % 60).toString().padLeft(2, '0')}';
  String lead(int m) => m % 60 == 0 ? l.reminderHours(m ~/ 60) : l.reminderMinutes(m);

  return [
    SwitchListTile(
      secondary: const Icon(Icons.alarm_rounded),
      title: Text(l.remindersTitle),
      subtitle: Text(l.remindersSubtitle),
      value: s.remindTasks,
      onChanged: toggle,
    ),
    if (s.remindTasks) ...[
      SwitchListTile(
        contentPadding: const EdgeInsets.only(left: 72, right: 16),
        title: Text(l.remindersBefore),
        value: s.remindBefore,
        onChanged: (v) {
          s.remindBefore = v;
          app.commit();
        },
      ),
      if (s.remindBefore)
        Padding(
          padding: const EdgeInsets.fromLTRB(72, 0, 16, 8),
          child: Wrap(spacing: 8, runSpacing: 8, crossAxisAlignment: WrapCrossAlignment.center, children: [
            Text(l.remindersBeforeHow),
            for (final m in const [10, 30, 60, 120])
              ChoiceChip(
                label: Text(lead(m)),
                selected: s.remindBeforeMinutes == m,
                onSelected: (_) {
                  s.remindBeforeMinutes = m;
                  app.commit();
                },
              ),
          ]),
        ),
      SwitchListTile(
        contentPadding: const EdgeInsets.only(left: 72, right: 16),
        title: Text(l.remindersDaily),
        subtitle: s.remindDaily ? Text(l.remindersDailyAt(clock(s.remindDailyMinutes))) : null,
        value: s.remindDaily,
        onChanged: (v) {
          s.remindDaily = v;
          app.commit();
        },
      ),
      if (s.remindDaily)
        Padding(
          padding: const EdgeInsets.fromLTRB(72, 0, 16, 8),
          child: Align(
            alignment: Alignment.centerLeft,
            child: OutlinedButton.icon(
              icon: const Icon(Icons.schedule_rounded),
              label: Text(clock(s.remindDailyMinutes)),
              onPressed: () async {
                final picked = await showTimePicker(
                  context: context,
                  initialTime: TimeOfDay(hour: s.remindDailyMinutes ~/ 60, minute: s.remindDailyMinutes % 60),
                );
                if (picked == null) return;
                s.remindDailyMinutes = picked.hour * 60 + picked.minute;
                app.commit();
              },
            ),
          ),
        ),
      Padding(
        padding: const EdgeInsets.fromLTRB(72, 0, 16, 8),
        child: Text(l.remindersNames, style: context.text.bodySmall),
      ),
    ],
  ];
}
