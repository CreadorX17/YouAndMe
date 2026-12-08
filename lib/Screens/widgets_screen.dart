import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../Services/home_widgets.dart';
import '../Widgets/app_scope.dart';
import '../Widgets/form_sheet.dart';
import '../Widgets/narrow.dart';
import '../l10n/app_localizations.dart';
import '../l10n/l10n_x.dart';

/// Los widgets disponibles: identificador en Android, icono, nombre y qué enseña.
final List<(String, IconData, String Function(AppLocalizations), String Function(AppLocalizations))> homeWidgetList = [
  ('tasks', Icons.checklist_rounded, (l) => l.widgetTasks, (l) => l.widgetTasksAbout),
  ('next', Icons.timer_outlined, (l) => l.widgetNext, (l) => l.widgetNextAbout),
  ('checkin', Icons.favorite_rounded, (l) => l.modCheckin, (l) => l.widgetCheckinAbout),
  ('points', Icons.star_rounded, (l) => l.widgetPoints, (l) => l.widgetPointsAbout),
  ('reward', Icons.card_giftcard_rounded, (l) => l.widgetReward, (l) => l.widgetRewardAbout),
  ('subMood', Icons.mood_rounded, (l) => l.widgetSubMood, (l) => l.widgetSubMoodAbout),
  ('review', Icons.inbox_rounded, (l) => l.widgetReview, (l) => l.widgetReviewAbout),
  ('progress', Icons.trending_up_rounded, (l) => l.widgetProgress, (l) => l.widgetProgressAbout),
  ('countdown', Icons.event_rounded, (l) => l.widgetCountdown, (l) => l.widgetCountdownAbout),
];

class WidgetsScreen extends StatelessWidget {
  const WidgetsScreen({super.key});

  Future<void> _add(BuildContext context, String id) async {
    final l = context.l;
    final asked = await context.read<HomeWidgets>().pin(id);
    if (!asked && context.mounted) toast(context, l.widgetAddByHand);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final app = context.app;
    return Scaffold(
      appBar: AppBar(title: Text(l.widgetsTitle)),
      body: Builder(
        builder: (context) => ListView(padding: pagePad(context, h: 12, top: 8, bottom: 24), children: [
          SwitchListTile(
            title: Text(l.widgetDetailsTitle),
            subtitle: Text(l.widgetDetailsHint),
            value: app.settings.widgetDetails,
            onChanged: app.setWidgetDetails,
          ),
          for (final (id, icon, name, about) in homeWidgetList)
            Card(
              child: ListTile(
                leading: Icon(icon),
                title: Text(name(l), style: const TextStyle(fontWeight: FontWeight.w800)),
                subtitle: Text(about(l)),
                trailing: IconButton.filledTonal(
                  tooltip: l.widgetAdd(name(l)),
                  icon: const Icon(Icons.add_rounded),
                  onPressed: () => _add(context, id),
                ),
              ),
            ),
          Padding(padding: const EdgeInsets.all(12), child: Text(l.widgetAddByHand)),
        ]),
      ),
    );
  }
}
