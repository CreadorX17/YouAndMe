import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../Widgets/narrow.dart';

import '../Models/util.dart';
import '../Theme/app_theme.dart';
import '../Widgets/app_scope.dart';
import '../l10n/l10n_x.dart';
import 'scenes_screen.dart';

/// Mes con puntos en los días que tienen escenas o tareas puntuales.
class CalendarScreen extends StatefulWidget {
  const CalendarScreen({super.key});
  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  late DateTime month = DateTime(DateTime.now().year, DateTime.now().month);
  DateTime selected = dateOnly(DateTime.now());

  void _shift(int delta) => setState(() => month = DateTime(month.year, month.month + delta));

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final app = context.app;
    final locale = Localizations.localeOf(context).toString();
    final first = DateTime(month.year, month.month);
    final lead = first.weekday - 1; // lunes primero
    final days = DateUtils.getDaysInMonth(month.year, month.month);
    final cells = ((lead + days + 6) ~/ 7) * 7;
    final scenes = app.scenesOn(selected);
    final tasks = app.onceTasksOn(selected);

    return Scaffold(
      appBar: AppBar(title: Text(l.calendarTitle)),
      floatingActionButton: FloatingActionButton.extended(
          heroTag: null,
          onPressed: () => editScene(context, date: selected),
        icon: const Icon(Icons.add_rounded),
        label: Text(l.newScene),
      ),
      body: ListView(padding: pagePad(context, h: 12, bottom: 96), children: [
        Row(children: [
          IconButton(tooltip: '‹', icon: const Icon(Icons.chevron_left_rounded), onPressed: () => _shift(-1)),
          Expanded(
            child: Text(DateFormat.yMMMM(locale).format(month),
                textAlign: TextAlign.center, style: context.text.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
          ),
          IconButton(tooltip: '›', icon: const Icon(Icons.chevron_right_rounded), onPressed: () => _shift(1)),
        ]),
        Row(children: [
          for (var d = 1; d <= 7; d++)
            Expanded(child: Center(child: Text(weekdayLetter(l, d), style: context.text.labelMedium))),
        ]),
        const SizedBox(height: 4),
        GridView.count(
          crossAxisCount: 7,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          children: [
            for (var i = 0; i < cells; i++)
              () {
                final n = i - lead + 1;
                if (n < 1 || n > days) return const SizedBox.shrink();
                final d = DateTime(month.year, month.month, n);
                final isSel = dayKey(d) == dayKey(selected);
                final isToday = dayKey(d) == dayKey(DateTime.now());
                final hasScene = app.scenesOn(d).isNotEmpty;
                final hasTask = app.onceTasksOn(d).isNotEmpty;
                return Padding(
                  padding: const EdgeInsets.all(3),
                  child: Semantics(
                    button: true,
                    selected: isSel,
                    label: DateFormat.MMMMd(locale).format(d),
                    child: InkWell(
                      customBorder: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      onTap: () => setState(() => selected = d),
                      child: Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(10),
                          color: isSel ? context.scheme.primary : null,
                          border: isToday && !isSel ? Border.all(color: context.scheme.primary, width: 2) : null,
                        ),
                        // La cuadrícula tiene celdas fijas: el número no crece más allá de la celda.
                        child: MediaQuery.withClampedTextScaling(
                            maxScaleFactor: 1.2,
                            child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                          Text('$n',
                              style: TextStyle(
                                  fontWeight: FontWeight.w700,
                                  color: isSel ? context.scheme.onPrimary : context.scheme.onSurface)),
                          SizedBox(
                            height: 6,
                            child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                              if (hasScene) _Dot(context.tones.pink.fg),
                              if (hasTask) _Dot(context.tones.mint.fg),
                            ]),
                          ),
                        ])),
                      ),
                    ),
                  ),
                );
              }(),
          ],
        ),
        const SizedBox(height: 12),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: Text(DateFormat.yMMMMEEEEd(locale).format(selected),
              style: context.text.titleSmall?.copyWith(fontWeight: FontWeight.w800)),
        ),
        if (scenes.isEmpty && tasks.isEmpty)
          Padding(padding: const EdgeInsets.all(12), child: Text(l.calendarNoEvents)),
        for (final s in scenes)
          Card(
            margin: const EdgeInsets.symmetric(vertical: 4),
            child: ListTile(
              leading: Icon(Icons.theater_comedy_rounded, color: context.tones.pink.fg),
              title: Text(s.title, style: const TextStyle(fontWeight: FontWeight.w800)),
              subtitle: Text(l.calendarScenes),
              onTap: () => editScene(context, scene: s),
            ),
          ),
        for (final t in tasks)
          Card(
            margin: const EdgeInsets.symmetric(vertical: 4),
            child: ListTile(
              leading: Icon(Icons.checklist_rounded, color: context.tones.mint.fg),
              title: Text(t.title, style: const TextStyle(fontWeight: FontWeight.w800)),
              subtitle: Text(l.calendarTasks),
            ),
          ),
      ]),
    );
  }
}

class _Dot extends StatelessWidget {
  const _Dot(this.color);
  final Color color;
  @override
  Widget build(BuildContext context) => Container(
        width: 5,
        height: 5,
        margin: const EdgeInsets.symmetric(horizontal: 1),
        decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      );
}
