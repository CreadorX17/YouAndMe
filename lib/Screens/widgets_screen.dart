import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../Services/home_widgets.dart';
import '../Theme/app_theme.dart';
import '../Widgets/app_scope.dart';
import '../Widgets/form_sheet.dart';
import '../Widgets/mood_calendar.dart';
import '../Widgets/narrow.dart';
import '../l10n/app_localizations.dart';
import '../l10n/l10n_x.dart';

/// Los widgets disponibles: identificador en Android, icono, color y nombre corto.
/// Icono y color son los mismos que pinta Android (res/drawable/widget_*).
final List<(String, IconData, Tone Function(BuildContext), String Function(AppLocalizations))> homeWidgetList = [
  ('tasks', Icons.check_circle, _lilac, (l) => l.widgetTasks),
  ('next', Icons.schedule, (c) => c.tones.peach, (l) => l.widgetNext),
  ('checkin', Icons.favorite, _lilac, (l) => l.modCheckin),
  ('points', Icons.star, (c) => c.tones.yellow, (l) => l.widgetPoints),
  ('reward', Icons.card_giftcard, (c) => c.tones.pink, (l) => l.widgetReward),
  ('subMood', Icons.mood, (c) => c.tones.mint, (l) => l.widgetSubMood),
  ('review', Icons.visibility, (c) => c.tones.peach, (l) => l.widgetReview),
  ('progress', Icons.trending_up, (c) => c.tones.mint, (l) => l.widgetProgress),
  ('countdown', Icons.event, _lilac, (l) => l.widgetCountdown),
];

bool _isDark(BuildContext context) => Theme.of(context).brightness == Brightness.dark;

Tone _lilac(BuildContext context) => _isDark(context)
    ? const Tone(Color(0xFF2E2744), Color(0xFFCDBBFA))
    : const Tone(Color(0xFFEAE2FB), Color(0xFF5B3FA8));

/// Una columna con la vista previa de cada widget; tocarla lo añade a la pantalla de inicio.
class WidgetsScreen extends StatelessWidget {
  const WidgetsScreen({super.key});

  Future<void> _add(BuildContext context, String id) async {
    final l = context.l;
    final asked = await context.read<HomeWidgets?>()?.pin(id) ?? false;
    if (!asked && context.mounted) toast(context, l.widgetAddByHand);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final app = context.app;
    final details = app.settings.widgetDetails;
    return Scaffold(
      appBar: AppBar(title: Text(l.widgetsTitle)),
      body: Builder(
        builder: (context) => ListView(
          padding: pagePad(context, h: 16, top: 8, bottom: 24, max: 440),
          children: [
            SwitchListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 8),
              title: Text(l.widgetDetailsTitle),
              subtitle: Text(l.widgetDetailsHint),
              value: details,
              onChanged: app.setWidgetDetails,
            ),
            for (final (id, icon, tone, name) in homeWidgetList)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: _Preview(
                  id: id,
                  icon: icon,
                  tone: tone(context),
                  name: name(l),
                  details: details,
                  onAdd: () => _add(context, id),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// El widget tal como se verá, con datos de ejemplo.
class _Preview extends StatelessWidget {
  const _Preview({
    required this.id,
    required this.icon,
    required this.tone,
    required this.name,
    required this.details,
    required this.onAdd,
  });

  final String id, name;
  final IconData icon;
  final Tone tone;
  final bool details;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final badge = _isDark(context) ? const Color(0x1FFFFFFF) : const Color(0xB8FFFFFF);
    return Material(
      color: tone.bg,
      borderRadius: BorderRadius.circular(24),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onAdd,
        excludeFromSemantics: true, // el botón ya ofrece la misma acción
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 12, 16),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Row(children: [
              CircleAvatar(radius: 16, backgroundColor: badge, child: Icon(icon, size: 18, color: tone.fg)),
              const SizedBox(width: 10),
              Expanded(
                child: Text(name, style: context.text.titleMedium?.copyWith(color: tone.fg, fontWeight: FontWeight.w800)),
              ),
              IconButton(
                tooltip: l.widgetAdd(name),
                style: IconButton.styleFrom(backgroundColor: badge, foregroundColor: tone.fg),
                icon: const Icon(Icons.add_rounded),
                onPressed: onAdd,
              ),
            ]),
            const SizedBox(height: 8),
            ExcludeSemantics(child: Padding(padding: const EdgeInsets.only(right: 4), child: _sample(context))),
          ]),
        ),
      ),
    );
  }

  Widget _sample(BuildContext context) {
    final l = context.l;
    final ink = context.scheme.onSurface;
    Widget big(String value, {String unit = '', double size = 34}) => Text.rich(
          TextSpan(text: value, children: [TextSpan(text: unit, style: TextStyle(fontSize: size * 0.55))]),
          style: TextStyle(fontSize: size, height: 1.15, fontWeight: FontWeight.w700, color: ink),
        );
    Widget small(String text) => Text(text, style: TextStyle(fontSize: 13, height: 1.45, color: ink));
    Widget bar(double value) => Padding(
          padding: const EdgeInsets.only(top: 8),
          child: LinearProgressIndicator(
            value: value,
            minHeight: 10,
            borderRadius: BorderRadius.circular(5),
            color: tone.fg,
            backgroundColor: ink.withValues(alpha: 0.12),
          ),
        );
    Widget column(List<Widget> children) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: children);

    final until = l.widgetUntil('18:00');
    return switch (id) {
      'tasks' => column([
          big(l.widgetPending(2), size: 20),
          small(details
              ? '• ${l.widgetSampleTask1} · 18:00\n• ${l.widgetSampleTask2}'
              : '$until\n${l.widgetUntil('21:00')}'),
        ]),
      'next' => column([
          big('1:27:54', size: 32),
          big(details ? l.widgetSampleTask1 : l.widgetPending(2), size: 16),
          small(until),
        ]),
      'checkin' => const _Faces(),
      'points' => column([
          big('120', unit: ' ${context.app.settings.terms['points'] ?? l.pointsAbbr}'),
          small(l.homeLevel(3)),
          bar(0.6),
        ]),
      'reward' => column([
          details ? big('🎬 ${l.widgetSampleReward}', size: 18) : big('🎬'),
          small(l.missingPoints(30)),
          bar(0.75),
        ]),
      'subMood' => column([big(moodFaces[3]), small('${l.energyLabel} 4/5')]),
      'review' => column([big('2'), small('${l.homePendingReviews(1)}\n${l.homeProposals(1)}')]),
      'progress' => column([big('3', unit: ' / 5'), bar(0.6)]),
      _ => column([
          big(l.widgetInDays.replaceFirst('%d', '5'), size: 28),
          small(details ? l.widgetSampleScene : '24/12'),
        ]),
    };
  }
}

/// Las cinco caritas del check-in, cada una en su color.
class _Faces extends StatelessWidget {
  const _Faces();

  @override
  Widget build(BuildContext context) {
    final colors = _isDark(context)
        ? const [Color(0xFF5C3038), Color(0xFF5C3D29), Color(0xFF574A21), Color(0xFF285041), Color(0xFF2F634F)]
        : const [Color(0xFFFFD0D0), Color(0xFFFFD9BC), Color(0xFFFFEBAA), Color(0xFFC9EFDB), Color(0xFFACE5C8)];
    return Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
      for (var i = 0; i < 5; i++)
        Flexible(
          child: Container(
            constraints: const BoxConstraints(maxWidth: 48),
            margin: const EdgeInsets.symmetric(horizontal: 2),
            child: AspectRatio(
              aspectRatio: 1,
              child: DecoratedBox(
                decoration: BoxDecoration(color: colors[i], shape: BoxShape.circle),
                child: Padding(padding: const EdgeInsets.all(8), child: FittedBox(child: Text(moodFaces[i]))),
              ),
            ),
          ),
        ),
    ]);
  }
}
