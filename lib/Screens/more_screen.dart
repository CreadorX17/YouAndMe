import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../Navigation/app_router.dart';
import '../Theme/app_theme.dart';
import '../l10n/app_localizations.dart';
import '../l10n/l10n_x.dart';

class MoreModule {
  const MoreModule(this.id, this.icon, this.label, {this.route});
  final String id;
  final IconData icon;
  final String Function(AppLocalizations) label;
  final String? route; // null = próximamente
}

final List<MoreModule> moreModules = [
  MoreModule('summary', Icons.insights_rounded, (l) => l.modSummary, route: Routes.summary),
  MoreModule('rewards', Icons.card_giftcard_rounded, (l) => l.modRewards, route: Routes.rewards),
  MoreModule('safety', Icons.traffic_rounded, (l) => l.trafficLight, route: Routes.safety),
  MoreModule('settings', Icons.settings_rounded, (l) => l.modSettings, route: Routes.settings),
  MoreModule('people', Icons.groups_rounded, (l) => l.profilesTitle, route: Routes.profiles),
  MoreModule('rules', Icons.gavel_rounded, (l) => l.modRules, route: Routes.rules),
  MoreModule('consequences', Icons.rule_rounded, (l) => l.modConsequences, route: Routes.consequences),
  MoreModule('consent', Icons.handshake_rounded, (l) => l.modConsent, route: Routes.consent),
  MoreModule('scenes', Icons.theater_comedy_rounded, (l) => l.modScenes, route: Routes.scenes),
  MoreModule('diary', Icons.menu_book_rounded, (l) => l.modDiary, route: Routes.diary),
  MoreModule('checkin', Icons.favorite_rounded, (l) => l.modCheckin, route: Routes.checkin),
  MoreModule('gear', Icons.checkroom_rounded, (l) => l.modGear, route: Routes.gear),
  MoreModule('calendar', Icons.calendar_month_rounded, (l) => l.modCalendar, route: Routes.calendar),
  MoreModule('chat', Icons.chat_bubble_rounded, (l) => l.modChat),
];

class MoreScreen extends StatelessWidget {
  const MoreScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    return Scaffold(
      appBar: AppBar(title: Text(l.moreTitle)),
      body: GridView.extent(
        maxCrossAxisExtent: 200,
        padding: const EdgeInsets.all(12),
        mainAxisSpacing: 8,
        crossAxisSpacing: 8,
        childAspectRatio: 1.2,
        children: [
          for (final m in moreModules)
            Card(
              margin: EdgeInsets.zero,
              child: InkWell(
                borderRadius: BorderRadius.circular(22),
                onTap: () => context.push(m.route ?? Routes.soon(m.id)),
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                    Icon(m.icon, size: 32, color: Theme.of(context).extension<AppTones>()!.accentText),
                    const SizedBox(height: 8),
                    Text(m.label(l), textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.w800)),
                    if (m.route == null)
                      Text(l.comingSoon, style: Theme.of(context).textTheme.labelSmall),
                  ]),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
