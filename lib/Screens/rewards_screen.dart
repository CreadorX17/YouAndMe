import 'package:flutter/material.dart';

import '../Models/entities.dart';
import '../Models/util.dart';
import '../Theme/app_theme.dart';
import '../Widgets/app_scope.dart';
import '../Widgets/form_sheet.dart';
import '../Widgets/star_badge.dart';
import '../l10n/l10n_x.dart';

class RewardsScreen extends StatelessWidget {
  const RewardsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final app = context.app;
    final pet = app.focusPet;
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(title: Text(l.rewardsTitle), bottom: TabBar(tabs: [Tab(text: l.tabRewards), Tab(text: l.tabLedger)])),
        floatingActionButton: app.activeIsHandler
            ? FloatingActionButton.extended(onPressed: () => _add(context), icon: const Icon(Icons.add_rounded), label: Text(l.newReward))
            : null,
        body: pet == null
            ? Center(child: Text(l.homeNoPets))
            : TabBarView(children: [_Rewards(petId: pet.id), _Ledger(petId: pet.id)]),
      ),
    );
  }

  Future<void> _add(BuildContext context) async {
    final l = context.l;
    final r = await showFormSheet(context, title: l.newReward, fields: [
      FieldSpec('title', l.rewardTitleField, FieldKind.text, required: true),
      FieldSpec('cost', l.rewardCostField, FieldKind.number, initial: 5),
    ]);
    if (r == null || !context.mounted) return;
    context.appRead.addReward(Reward(title: r['title'] as String, cost: (r['cost'] as int).clamp(1, 9999)));
  }
}

class _Rewards extends StatelessWidget {
  const _Rewards({required this.petId});
  final String petId;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final app = context.app;
    final bal = app.balance(petId);
    final unit = context.unit;
    if (app.data.rewards.isEmpty) return Center(child: Text(l.rewardsEmpty));
    return ListView(padding: const EdgeInsets.only(bottom: 96), children: [
      Padding(
        padding: const EdgeInsets.all(16),
        child: Row(children: [
          StarBadge(size: 48, label: '$bal'),
          const SizedBox(width: 12),
          Text(l.ptsAmount(bal, unit), style: context.text.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
        ]),
      ),
      for (final r in app.data.rewards)
        Card(
          child: ListTile(
            leading: Text(r.emoji, style: const TextStyle(fontSize: 28)),
            title: Text(r.title, style: const TextStyle(fontWeight: FontWeight.w800)),
            subtitle: Text(bal >= r.cost ? l.ptsAmount(r.cost, unit) : '${l.ptsAmount(r.cost, unit)} · ${l.missingPoints(r.cost - bal)}'),
            trailing: FilledButton(
              onPressed: bal < r.cost
                  ? null
                  : () {
                      final err = app.redeem(petId, r);
                      err != null ? context.showError(err) : toast(context, l.redeemedToast(r.title));
                    },
              child: Text(l.redeem),
            ),
            onLongPress: app.activeIsHandler ? () => app.deleteReward(r.id) : null,
          ),
        ),
    ]);
  }
}

class _Ledger extends StatelessWidget {
  const _Ledger({required this.petId});
  final String petId;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final app = context.app;
    final unit = context.unit;
    final entries = app.ledgerOf(petId);
    if (entries.isEmpty) return Center(child: Text(l.ledgerEmpty));
    String kind(String k) => switch (k) {
          'task' => l.kindTask,
          'extra' => l.kindExtraLedger,
          'training' => l.kindTraining,
          'penalty' => l.kindPenalty,
          'redeem' => l.kindRedeem,
          _ => l.kindManual,
        };
    return ListView(children: [
      for (final e in entries)
        ListTile(
          title: Text(e.reason),
          subtitle: Text('${kind(e.kind)} · ${fmtDateTime(e.at)}'),
          trailing: Text(e.delta >= 0 ? l.ptsPlus(e.delta, unit) : l.ptsMinus(e.delta.abs(), unit),
              style: TextStyle(fontWeight: FontWeight.w800, color: e.delta >= 0 ? context.tones.mint.fg : context.tones.red.fg)),
        ),
    ]);
  }
}
