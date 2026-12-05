import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../Models/util.dart';
import '../Theme/app_theme.dart';
import '../l10n/l10n_x.dart';
import 'app_scope.dart';

const moodFaces = ['😞', '🙁', '😐', '🙂', '😄'];

/// Mes en cuadrícula: cada día se pinta según el ánimo del check-in de esa persona.
/// El color no va solo: cada día lleva su número y la leyenda enseña la carita de cada nivel.
class MoodCalendar extends StatefulWidget {
  const MoodCalendar({super.key, required this.memberId});
  final String memberId;
  @override
  State<MoodCalendar> createState() => _MoodCalendarState();
}

class _MoodCalendarState extends State<MoodCalendar> {
  DateTime month = DateTime(DateTime.now().year, DateTime.now().month);

  void _shift(int delta) => setState(() => month = DateTime(month.year, month.month + delta));

  Tone _tone(BuildContext context, int mood) {
    final t = context.tones;
    return switch (mood) {
      1 => t.red,
      2 => t.peach,
      3 => t.yellow,
      4 => t.mint,
      _ => Tone(context.scheme.primary, context.scheme.onPrimary),
    };
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final app = context.app;
    final locale = Localizations.localeOf(context).toString();
    final lead = DateTime(month.year, month.month).weekday - 1;
    final days = DateUtils.getDaysInMonth(month.year, month.month);
    final cells = ((lead + days + 6) ~/ 7) * 7;
    final now = DateTime.now();
    final canNext = DateTime(month.year, month.month + 1).isBefore(DateTime(now.year, now.month + 1));

    return Column(children: [
      Row(children: [
        IconButton(tooltip: '‹', icon: const Icon(Icons.chevron_left_rounded), onPressed: () => _shift(-1)),
        Expanded(
          child: Text(DateFormat.yMMMM(locale).format(month),
              textAlign: TextAlign.center, style: context.text.titleSmall?.copyWith(fontWeight: FontWeight.w800)),
        ),
        IconButton(tooltip: '›', icon: const Icon(Icons.chevron_right_rounded), onPressed: canNext ? () => _shift(1) : null),
      ]),
      Row(children: [
        for (var d = 1; d <= 7; d++) Expanded(child: Center(child: Text(weekdayLetter(l, d), style: context.text.labelSmall))),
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
              final mood = app.moodOnDay(widget.memberId, d);
              final tone = mood == null ? null : _tone(context, mood);
              final today = dayKey(d) == dayKey(now);
              final date = DateFormat.MMMMd(locale).format(d);
              return Padding(
                padding: const EdgeInsets.all(2),
                child: Semantics(
                  label: l.moodDayLabel(date, mood == null ? l.moodNoCheckin : '${moodFaces[mood - 1]} $mood'),
                  child: ExcludeSemantics(
                    child: Container(
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: tone?.bg,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: today ? context.tones.accentText : context.scheme.outlineVariant,
                          width: today ? 2 : 1,
                        ),
                      ),
                      child: Text('$n',
                          style: TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 13,
                              color: tone?.fg ?? context.scheme.onSurfaceVariant)),
                    ),
                  ),
                ),
              );
            }(),
        ],
      ),
      const SizedBox(height: 8),
      Wrap(spacing: 10, runSpacing: 6, alignment: WrapAlignment.center, children: [
        for (var m = 1; m <= 5; m++)
          Row(mainAxisSize: MainAxisSize.min, children: [
            Container(
              width: 14,
              height: 14,
              decoration: BoxDecoration(color: _tone(context, m).bg, borderRadius: BorderRadius.circular(4)),
            ),
            const SizedBox(width: 4),
            Text(moodFaces[m - 1], style: context.text.labelMedium),
          ]),
      ]),
    ]);
  }
}
