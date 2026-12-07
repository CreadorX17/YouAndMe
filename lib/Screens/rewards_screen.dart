import 'package:flutter/material.dart';
import '../Widgets/narrow.dart';

import '../Models/entities.dart';
import '../Models/util.dart';
import '../Theme/app_theme.dart';
import '../Widgets/app_scope.dart';
import '../Widgets/pet_switcher.dart';
import '../Widgets/form_sheet.dart';
import '../Widgets/notes_sheet.dart';
import '../Widgets/star_badge.dart';
import '../l10n/l10n_x.dart';

class RewardsScreen extends StatelessWidget {
  const RewardsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final app = context.app;
    final pet = app.focusPet;
    final handler = app.activeIsHandler;
    return DefaultTabController(
      length: 4,
      child: Scaffold(
        appBar: AppBar(
          title: Text(l.rewardsTitle),
          actions: const [PetSwitcher()],
          bottom: TabBar(isScrollable: true, tabAlignment: TabAlignment.start, tabs: [
            Tab(text: l.tabRewards),
            Tab(text: l.tabIdeas),
            Tab(text: l.tabSuggestions),
            Tab(text: l.tabLedger),
          ]),
        ),
        floatingActionButton: FloatingActionButton.extended(
          heroTag: null,
          onPressed: () => addReward(context),
          icon: const Icon(Icons.add_rounded),
          label: Text(handler ? l.newReward : l.suggestReward),
        ),
        body: pet == null
            ? Center(child: Text(l.homeNoPets))
            : TabBarView(children: [
                _Rewards(petId: pet.id),
                const _Ideas(),
                const _Suggestions(),
                _Ledger(petId: pet.id),
              ]),
      ),
    );
  }
}

const _rewardEmojis = ['🎁', '🦴', '🍫', '🍬', '🎮', '🎬', '💋', '🤗', '💆', '🛁', '⭐', '👑'];

FieldSpec _emojiField(BuildContext context, String initial) => FieldSpec('emoji', context.l.rewardEmoji, FieldKind.emoji,
    initial: initial, hint: context.l.rewardEmojiOther, options: [for (final e in _rewardEmojis) Opt(e, e)]);

/// Quien guía cambia o borra un premio.
Future<void> editReward(BuildContext context, Reward reward) async {
  final l = context.l;
  final app = context.appRead;
  final r = await showFormSheet(context, title: l.editReward, canDelete: true, fields: [
    FieldSpec('title', l.rewardTitleField, FieldKind.text, initial: reward.title, required: true),
    _emojiField(context, reward.emoji),
    FieldSpec('cost', l.rewardCostField, FieldKind.number, initial: reward.cost),
  ]);
  if (r == null) return;
  if (r[deleteKey] == true) return app.deleteReward(reward.id);
  app.editReward(reward, title: r['title'] as String, cost: (r['cost'] as int).clamp(1, 9999), emoji: r['emoji'] as String);
}

/// Crea un premio (Dom) o lo sugiere (sub). [title] precarga una idea.
Future<void> addReward(BuildContext context, {String title = ''}) async {
  final l = context.l;
  final app = context.appRead;
  final handler = app.activeIsHandler;
  final r = await showFormSheet(context, title: handler ? l.newReward : l.suggestReward, fields: [
    FieldSpec('title', l.rewardTitleField, FieldKind.text, initial: title, required: true),
    _emojiField(context, '🎁'),
    if (handler) FieldSpec('cost', l.rewardCostField, FieldKind.number, initial: 5),
  ]);
  if (r == null || !context.mounted) return;
  app.addReward(Reward(title: r['title'] as String, emoji: r['emoji'] as String, cost: handler ? (r['cost'] as int).clamp(1, 9999) : 5));
  if (!handler) toast(context, l.rewardSuggested);
}

Future<void> _askDelete(BuildContext context, String name, VoidCallback onYes) async {
  final l = context.l;
  if (await confirm(context, l.deleteItemTitle(name), l.deleteItemBody, ok: l.delete)) onYes();
}

/// El Dom sube o baja puntos a mano, sin tarea de por medio.
Future<void> adjustPoints(BuildContext context, String petId) async {
  final l = context.l;
  final app = context.appRead;
  final r = await showFormSheet(context, title: l.adjustPoints, fields: [
    FieldSpec('dir', l.adjustAction, FieldKind.choice,
        initial: 'add', options: [Opt('add', l.adjustAdd), Opt('remove', l.adjustRemove)]),
    FieldSpec('amount', l.adjustAmount, FieldKind.number, initial: 1),
    FieldSpec('reason', l.adjustReason, FieldKind.text),
  ]);
  if (r == null || !context.mounted) return;
  final amount = (r['amount'] as int).clamp(0, 9999);
  if (amount == 0) return;
  final reason = (r['reason'] as String).trim();
  final delta = r['dir'] == 'remove' ? -amount : amount;
  if (app.adjustPoints(petId, delta, reason.isEmpty ? l.kindManual : reason)) {
    toast(context, delta > 0 ? l.ptsPlus(delta, context.unit) : l.ptsMinus(delta.abs(), context.unit));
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
    final rewards = app.activeRewards;
    if (rewards.isEmpty) return Center(child: Text(l.rewardsEmpty));
    return ListView(padding: pagePad(context, bottom: 96), children: [
      Padding(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            StarBadge(size: 48, label: '$bal'),
            const SizedBox(width: 12),
            Expanded(child: Text(l.ptsAmount(bal, unit), style: context.text.titleLarge?.copyWith(fontWeight: FontWeight.w800))),
          ]),
          if (app.activeIsHandler) ...[
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: () => adjustPoints(context, petId),
              icon: const Icon(Icons.tune_rounded),
              label: Text(l.adjustPoints),
            ),
          ],
        ]),
      ),
      for (final r in rewards)
        Card(
          child: ListTile(
            leading: Text(r.emoji, style: const TextStyle(fontSize: 28)),
            title: Text(r.title, style: const TextStyle(fontWeight: FontWeight.w800)),
            subtitle: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(
                '${bal >= r.cost ? l.ptsAmount(r.cost, unit) : '${l.ptsAmount(r.cost, unit)} · ${l.missingPoints(r.cost - bal)}'}'
                '${r.notes.isEmpty ? '' : ' · 💬 ${r.notes.length}'}',
              ),
              if (app.activeIsHandler)
                IconButton(tooltip: l.edit, icon: const Icon(Icons.edit_outlined), onPressed: () => editReward(context, r)),
            ]),
            trailing: FilledButton(
              onPressed: bal < r.cost
                  ? null
                  : () {
                      final err = app.redeem(petId, r);
                      if (err != null) return context.showError(err);
                      toast(context, l.redeemedToast(r.title), actionLabel: l.undo, onAction: () => app.undoRedeem(petId, r));
                    },
              child: Text(l.redeem),
            ),
            onTap: () => showNotesSheet(context,
                title: r.title, notes: () => r.notes, onAdd: (t) => context.appRead.addRewardNote(r, t)),
          ),
        ),
    ]);
  }
}

class _Ideas extends StatelessWidget {
  const _Ideas();
  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final tips = rewardTips(l);
    return ListView(padding: pagePad(context, bottom: 96), children: [
      Padding(padding: const EdgeInsets.fromLTRB(20, 12, 20, 8), child: Text(l.ideasIntro)),
      for (final t in tips)
        Card(
          child: ListTile(
            title: Text(t),
            trailing: TextButton(onPressed: () => addReward(context, title: t), child: Text(l.addIdea)),
          ),
        ),
    ]);
  }
}

class _Suggestions extends StatelessWidget {
  const _Suggestions();
  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final app = context.app;
    final list = app.rewardProposals;
    if (list.isEmpty) return Center(child: Text(l.homeNothingToday));
    return ListView(padding: pagePad(context, bottom: 96), children: [
      for (final r in list)
        Card(
          child: ListTile(
            leading: Text(r.emoji, style: const TextStyle(fontSize: 28)),
            title: Text(r.title, style: const TextStyle(fontWeight: FontWeight.w800)),
            subtitle: Text(l.proposalFrom(app.nameOf(r.authorId))),
            trailing: app.activeIsHandler
                ? FilledButton(
                    onPressed: () async {
                      final res = await showFormSheet(context, title: r.title, fields: [
                        FieldSpec('cost', l.rewardCostField, FieldKind.number, initial: 5),
                      ]);
                      if (res != null) app.acceptRewardProposal(r, cost: (res['cost'] as int).clamp(1, 9999));
                    },
                    child: Text(l.accept))
                : null,
            onTap: () => showNotesSheet(context,
                title: r.title, notes: () => r.notes, onAdd: (t) => context.appRead.addRewardNote(r, t)),
            onLongPress: app.activeIsHandler ? () => _askDelete(context, r.title, () => app.deleteReward(r.id)) : null,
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
    final adjust = app.activeIsHandler
        ? Padding(
            padding: const EdgeInsets.all(12),
            child: Align(
              alignment: Alignment.centerLeft,
              child: OutlinedButton.icon(
                onPressed: () => adjustPoints(context, petId),
                icon: const Icon(Icons.tune_rounded),
                label: Text(l.adjustPoints),
              ),
            ),
          )
        : const SizedBox.shrink();
    if (entries.isEmpty) return ListView(padding: pagePad(context), children: [adjust, Padding(padding: const EdgeInsets.all(24), child: Center(child: Text(l.ledgerEmpty)))]);
    String kind(String k) => switch (k) {
          'task' => l.kindTask,
          'extra' => l.kindExtraLedger,
          'training' => l.kindTraining,
          'penalty' => l.kindPenalty,
          'redeem' => l.kindRedeem,
          _ => l.kindManual,
        };
    return ListView(padding: pagePad(context), children: [
      adjust,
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
