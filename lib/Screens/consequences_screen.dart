import 'package:flutter/material.dart';
import '../Widgets/narrow.dart';

import '../Models/entities.dart';
import '../Theme/app_theme.dart';
import '../Widgets/app_scope.dart';
import '../Widgets/form_sheet.dart';
import '../Widgets/notes_sheet.dart';
import '../l10n/app_localizations.dart';
import '../l10n/l10n_x.dart';

String _intensity(AppLocalizations l, int i) => switch (i) { 1 => l.intensity1, 2 => l.intensity2, _ => l.intensity3 };

class ConsequencesScreen extends StatelessWidget {
  const ConsequencesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final app = context.app;
    final handler = app.activeIsHandler;
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: Text(l.modConsequences),
          bottom: TabBar(tabs: [Tab(text: l.tabAgreed), Tab(text: l.tabIdeas), Tab(text: l.tabSuggestions)]),
        ),
        floatingActionButton: FloatingActionButton.extended(
          heroTag: null,
          onPressed: () => addConsequence(context),
          icon: const Icon(Icons.add_rounded),
          label: Text(handler ? l.newConsequence : l.suggestConsequence),
        ),
        body: TabBarView(children: [const _Agreed(), const _Ideas(), const _Suggestions()]),
      ),
    );
  }
}

Future<void> addConsequence(BuildContext context, {String title = ''}) async {
  final l = context.l;
  final app = context.appRead;
  final handler = app.activeIsHandler;
  final r = await showFormSheet(context, title: handler ? l.newConsequence : l.suggestConsequence, fields: [
    FieldSpec('title', l.consTitleField, FieldKind.text, initial: title, required: true),
    FieldSpec('description', l.consDescField, FieldKind.multiline),
    if (handler) FieldSpec('penalty', l.consPenaltyField, FieldKind.number, initial: 0),
    if (handler)
      FieldSpec('intensity', l.consIntensityField, FieldKind.choice,
          initial: '1', options: [for (var i = 1; i <= 3; i++) Opt('$i', _intensity(l, i))]),
  ]);
  if (r == null || !context.mounted) return;
  app.addConsequence(Consequence(
    title: r['title'] as String,
    description: r['description'] as String,
    penalty: handler ? (r['penalty'] as int).clamp(0, 9999) : 0,
    intensity: handler ? int.parse(r['intensity'] as String) : 1,
  ));
  if (!handler) toast(context, l.rewardSuggested);
}

/// Quien guía cambia o borra una consecuencia.
Future<void> editConsequence(BuildContext context, Consequence c) async {
  final l = context.l;
  final app = context.appRead;
  final r = await showFormSheet(context, title: l.editConsequence, canDelete: true, fields: [
    FieldSpec('title', l.consTitleField, FieldKind.text, initial: c.title, required: true),
    FieldSpec('description', l.consDescField, FieldKind.multiline, initial: c.description),
    FieldSpec('penalty', l.consPenaltyField, FieldKind.number, initial: c.penalty),
    FieldSpec('intensity', l.consIntensityField, FieldKind.choice,
        initial: '${c.intensity}', options: [for (var i = 1; i <= 3; i++) Opt('$i', _intensity(l, i))]),
  ]);
  if (r == null) return;
  if (r[deleteKey] == true) return app.deleteConsequence(c.id);
  final revoked = app.editConsequence(c,
      title: r['title'] as String,
      description: r['description'] as String,
      penalty: (r['penalty'] as int).clamp(0, 9999),
      intensity: int.parse(r['intensity'] as String));
  if (revoked && context.mounted) toast(context, l.consAgreeAgain);
}

class _Agreed extends StatelessWidget {
  const _Agreed();

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final app = context.app;
    final unit = context.unit;
    final me = app.activeMember;
    final list = app.data.consequences.where((c) => !c.proposed).toList();
    final target = app.focusPet;
    return ListView(padding: pagePad(context, bottom: 96), children: [
      Padding(padding: const EdgeInsets.fromLTRB(20, 12, 20, 8), child: Text(l.consIntro)),
      if (list.isEmpty) Padding(padding: const EdgeInsets.all(20), child: Text(l.consEmpty)),
      for (final c in list)
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Expanded(child: Text(c.title, style: context.text.titleMedium?.copyWith(fontWeight: FontWeight.w800))),
                IconButton(
                  tooltip: l.notesTitle,
                  icon: Badge(isLabelVisible: c.notes.isNotEmpty, label: Text('${c.notes.length}'), child: const Icon(Icons.chat_bubble_outline_rounded)),
                  onPressed: () => showNotesSheet(context,
                      title: c.title, notes: () => c.notes, onAdd: (t) => context.appRead.addConsequenceNote(c, t)),
                ),
              ]),
              if (c.description.isNotEmpty) Text(c.description),
              const SizedBox(height: 8),
              Wrap(spacing: 6, runSpacing: 4, children: [
                _Pill(_intensity(l, c.intensity), context.tones.peach),
                if (c.penalty > 0) _Pill(l.ptsMinus(c.penalty, unit), context.tones.red),
                _Pill(
                  c.agreedBy.isEmpty
                      ? l.consWaiting
                      : c.agreedBy.map(app.nameOf).join(', '),
                  c.agreedBy.isEmpty ? context.tones.yellow : context.tones.mint,
                ),
              ]),
              const SizedBox(height: 8),
              Row(children: [
                if (me != null && me.isPetLike)
                  TextButton(
                    onPressed: () => app.setConsequenceAgreement(c, me.id, agree: !c.agreedBy.contains(me.id)),
                    child: Text(c.agreedBy.contains(me.id) ? l.consRevoke : l.consAgree),
                  ),
                const Spacer(),
                if (app.activeIsHandler)
                  IconButton(tooltip: l.edit, icon: const Icon(Icons.edit_outlined), onPressed: () => editConsequence(context, c)),
                if (app.activeIsHandler && target != null) ...[
                  FilledButton(
                    onPressed: () async {
                      final ok = await confirm(context, l.consApplyConfirmTitle, l.consApplyConfirmBody, ok: l.consApply);
                      if (!ok || !context.mounted) return;
                      final err = app.applyConsequence(c, target.id);
                      err != null ? context.showError(err) : toast(context, l.consApplied);
                    },
                    child: Text(l.consApply),
                  ),
                ],
              ]),
            ]),
          ),
        ),
    ]);
  }
}

class _Pill extends StatelessWidget {
  const _Pill(this.text, this.tone);
  final String text;
  final Tone tone;
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
        decoration: BoxDecoration(color: tone.bg, borderRadius: BorderRadius.circular(999)),
        child: Text(text, style: TextStyle(color: tone.fg, fontWeight: FontWeight.w700, fontSize: 12)),
      );
}

class _Ideas extends StatelessWidget {
  const _Ideas();
  @override
  Widget build(BuildContext context) {
    final l = context.l;
    return ListView(padding: pagePad(context, bottom: 96), children: [
      Padding(padding: const EdgeInsets.fromLTRB(20, 12, 20, 8), child: Text(l.ideasIntro)),
      for (final t in consequenceTips(l))
        Card(
          child: ListTile(
            title: Text(t),
            trailing: TextButton(onPressed: () => addConsequence(context, title: t), child: Text(l.addIdea)),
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
    final list = app.consequenceProposals;
    if (list.isEmpty) return Center(child: Text(l.homeNothingToday));
    return ListView(padding: pagePad(context, bottom: 96), children: [
      for (final c in list)
        Card(
          child: ListTile(
            title: Text(c.title, style: const TextStyle(fontWeight: FontWeight.w800)),
            subtitle: Text(l.consSuggested(app.nameOf(c.authorId))),
            trailing: app.activeIsHandler
                ? FilledButton(
                    onPressed: () async {
                      final res = await showFormSheet(context, title: c.title, fields: [
                        FieldSpec('penalty', l.consPenaltyField, FieldKind.number, initial: 0),
                        FieldSpec('intensity', l.consIntensityField, FieldKind.choice,
                            initial: '1', options: [for (var i = 1; i <= 3; i++) Opt('$i', _intensity(l, i))]),
                      ]);
                      if (res != null) {
                        app.acceptConsequenceProposal(c,
                            penalty: (res['penalty'] as int).clamp(0, 9999), intensity: int.parse(res['intensity'] as String));
                      }
                    },
                    child: Text(l.accept))
                : null,
            onTap: () => showNotesSheet(context,
                title: c.title, notes: () => c.notes, onAdd: (t) => context.appRead.addConsequenceNote(c, t)),
            onLongPress: app.activeIsHandler
                ? () async {
                    final l = context.l;
                    if (await confirm(context, l.deleteItemTitle(c.title), l.deleteItemBody, ok: l.delete)) {
                      app.deleteConsequence(c.id);
                    }
                  }
                : null,
          ),
        ),
    ]);
  }
}
