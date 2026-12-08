import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../Widgets/narrow.dart';

import '../Models/entities.dart';
import '../Navigation/app_router.dart';
import '../Theme/app_theme.dart';
import '../Widgets/app_scope.dart';
import '../Widgets/pet_switcher.dart';
import '../Widgets/profile_menu.dart';
import '../Widgets/star_badge.dart';
import '../l10n/l10n_x.dart';
import 'checkin_screen.dart';
import 'task_tile.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final app = context.app;
    final me = app.activeMember;
    final pet = app.focusPet;
    final today = DateTime.now();
    final tasks = pet == null ? <TaskItem>[] : app.tasksOn(pet.id, today, extra: false);
    final extras = pet == null ? <TaskItem>[] : app.tasksOn(pet.id, today, extra: true);
    final dyn = app.settings.dynamicName.isEmpty ? l.homeDynamicFallback : app.settings.dynamicName;

    final header = Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 8, 4),
      child: Row(children: [
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(dyn, style: context.text.labelLarge?.copyWith(color: context.tones.accentText)),
            Text(l.homeGreeting(me?.display ?? ''), style: context.text.headlineSmall?.copyWith(fontWeight: FontWeight.w800)),
          ]),
        ),
        const PetSwitcher(),
        IconButton(
          tooltip: l.trafficLight,
          icon: Icon(app.isPaused ? Icons.pause_circle_rounded : Icons.traffic_rounded),
          onPressed: () => context.push(Routes.safety),
        ),
        const ProfileMenu(),
      ]),
    );
    final balance = pet == null ? Card(child: ListTile(title: Text(l.homeNoPets))) : _BalanceCard(petId: pet.id);
    final inbox = app.activeIsHandler && (app.pendingReviews.isNotEmpty || app.proposals.isNotEmpty)
        ? Card(
            color: context.tones.peach.bg,
            child: ListTile(
              leading: Icon(Icons.inbox_rounded, color: context.tones.peach.fg),
              title: Text(
                [
                  if (app.pendingReviews.isNotEmpty) l.homePendingReviews(app.pendingReviews.length),
                  if (app.proposals.isNotEmpty) l.homeProposals(app.proposals.length),
                ].join(' · '),
                style: TextStyle(color: context.tones.peach.fg, fontWeight: FontWeight.w800),
              ),
              trailing: Icon(Icons.chevron_right_rounded, color: context.tones.peach.fg),
              onTap: () => context.go(Routes.tasks),
            ),
          )
        : null;
    final watched = app.watchedSub;
    final subCard = watched == null ? null : _SubCard(subId: watched.id);
    final todayList = <Widget>[
      _SectionTitle(l.homeRituals, action: l.homeSeeAll, onAction: () => context.go(Routes.tasks)),
      if (tasks.isEmpty && extras.isEmpty) Padding(padding: const EdgeInsets.all(20), child: Text(l.homeNothingToday)),
      for (final t in tasks) TaskTile(task: t, day: today),
      if (extras.isNotEmpty) _SectionTitle(l.sectionExtra),
      for (final t in extras) TaskTile(task: t, day: today),
    ];

    // Pantalla ancha: panel de escritorio con las tareas a la izquierda y el saldo a la derecha.
    if (pageWidth(context) >= 1000) {
      return ListView(padding: pagePad(context, bottom: 24, max: pageWide), children: [
        header,
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(flex: 5, child: Column(children: todayList)),
          const SizedBox(width: 16),
          Expanded(flex: 3, child: Column(children: [balance, ?inbox, ?subCard])),
        ]),
      ]);
    }
    return ListView(padding: pagePad(context, bottom: 24), children: [header, balance, ?inbox, ?subCard, ...todayList]);
  }
}

/// Para quien guía: cómo está su sub y acceso a su historial y estadísticas.
class _SubCard extends StatelessWidget {
  const _SubCard({required this.subId});
  final String subId;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final app = context.app;
    final latest = app.checkInsOf(subId).firstOrNull;
    final name = app.nameOf(subId);
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      _SectionTitle(l.homeSubMood(name)),
      if (latest == null)
        Padding(padding: const EdgeInsets.symmetric(horizontal: 20), child: Text(l.checkinSubEmpty(name)))
      else
        CheckInCard(latest, onTap: () => context.push(Routes.checkin)),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: Wrap(spacing: 8, children: [
          TextButton.icon(
            onPressed: () => context.push(Routes.checkin),
            icon: const Icon(Icons.favorite_rounded),
            label: Text(l.homeSeeCheckins),
          ),
          TextButton.icon(
            onPressed: () => context.push(Routes.summary),
            icon: const Icon(Icons.insights_rounded),
            label: Text(l.homeSeeStats),
          ),
        ]),
      ),
    ]);
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.title, {this.action, this.onAction});
  final String title;
  final String? action;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 16, 12, 4),
        child: Row(children: [
          Expanded(child: Text(title, style: context.text.titleMedium?.copyWith(fontWeight: FontWeight.w800))),
          if (action != null) TextButton(onPressed: onAction, child: Text(action!)),
        ]),
      );
}

class _BalanceCard extends StatelessWidget {
  const _BalanceCard({required this.petId});
  final String petId;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final app = context.app;
    final bal = app.balance(petId);
    final lv = app.level(petId);
    final name = app.nameOf(petId);
    final unit = context.unit;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Row(children: [
          StarBadge(size: 76, label: '$bal', semanticsLabel: l.semPoints('$bal', unit)),
          const SizedBox(width: 16),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(l.homeBalanceOf(name), style: context.text.labelLarge),
              Text(l.ptsAmount(bal, unit), style: context.text.headlineSmall?.copyWith(fontWeight: FontWeight.w800)),
              const SizedBox(height: 8),
              Text(l.homeLevel(lv.level), style: context.text.labelLarge?.copyWith(color: context.tones.accentText)),
              const SizedBox(height: 4),
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(value: lv.progress, minHeight: 8),
              ),
              const SizedBox(height: 4),
              Text(l.homeXp(lv.xp, lv.xpForNext), style: context.text.bodySmall),
            ]),
          ),
        ]),
      ),
    );
  }
}
