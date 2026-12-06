import 'package:flutter/material.dart';
import '../Widgets/narrow.dart';

import '../Models/entities.dart';
import '../Models/util.dart';
import '../Theme/app_theme.dart';
import '../Widgets/app_scope.dart';
import '../Widgets/form_sheet.dart';
import '../l10n/app_localizations.dart';
import '../l10n/l10n_x.dart';

String _intensity(AppLocalizations l, int i) => switch (i) { 1 => l.intensity1, 2 => l.intensity2, _ => l.intensity3 };

class ScenesScreen extends StatelessWidget {
  const ScenesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final app = context.app;
    final upcoming = app.upcomingScenes();
    final past = app.pastScenes();
    Widget header(String t) => Padding(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 4),
          child: Text(t, style: context.text.titleSmall?.copyWith(fontWeight: FontWeight.w800)),
        );
    return Scaffold(
      appBar: AppBar(title: Text(l.scenesTitle)),
      floatingActionButton: FloatingActionButton.extended(
          heroTag: null,
          onPressed: () => editScene(context),
        icon: const Icon(Icons.add_rounded),
        label: Text(l.newScene),
      ),
      body: upcoming.isEmpty && past.isEmpty
          ? Center(child: Text(l.sceneEmpty))
          : ListView(padding: pagePad(context, bottom: 96), children: [
              Padding(padding: const EdgeInsets.fromLTRB(20, 8, 20, 0), child: Text(l.sceneSafetyNote, style: context.text.bodySmall)),
              if (upcoming.isNotEmpty) header(l.sceneUpcoming),
              for (final s in upcoming) _SceneCard(scene: s),
              if (past.isNotEmpty) header(l.scenePast),
              for (final s in past) _SceneCard(scene: s),
            ]),
    );
  }
}

class _SceneCard extends StatelessWidget {
  const _SceneCard({required this.scene});
  final Scene scene;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final app = context.app;
    final s = scene;
    final status = switch (s.status) { 'done' => l.statusDone, 'cancelled' => l.statusCancelled, _ => l.statusPlanned };
    final tone = switch (s.status) { 'done' => context.tones.mint, 'cancelled' => context.tones.red, _ => context.tones.yellow };
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(22),
        onTap: () => editScene(context, scene: s),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Expanded(child: Text(s.title, style: context.text.titleMedium?.copyWith(fontWeight: FontWeight.w800))),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                decoration: BoxDecoration(color: tone.bg, borderRadius: BorderRadius.circular(999)),
                child: Text(status, style: TextStyle(color: tone.fg, fontWeight: FontWeight.w700, fontSize: 12)),
              ),
            ]),
            Text('${fmtDate(s.date)} · ${_intensity(l, s.intensity)}'
                '${s.participants.isEmpty ? '' : ' · ${s.participants.map(app.nameOf).join(', ')}'}'),
            if (s.plan.isNotEmpty) Padding(padding: const EdgeInsets.only(top: 6), child: Text(s.plan)),
            if (s.status == 'done') ...[
              if (s.rating > 0)
                Semantics(
                  label: l.sceneRatingOf(s.rating),
                  child: ExcludeSemantics(
                    child: Row(children: [
                      for (var i = 1; i <= 5; i++)
                        Icon(i <= s.rating ? Icons.star_rounded : Icons.star_border_rounded,
                            size: 22, color: context.tones.accentText),
                    ]),
                  ),
                ),
              if (s.log.isNotEmpty) Text(s.log),
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                controlAffinity: ListTileControlAffinity.leading,
                title: Text(l.sceneAftercareDone),
                value: s.aftercareDone,
                onChanged: (v) => app.setAftercareDone(s, v ?? false),
              ),
            ],
            if (s.status == 'planned')
              OverflowBar(alignment: MainAxisAlignment.end, spacing: 8, overflowSpacing: 8, overflowAlignment: OverflowBarAlignment.end, children: [
                TextButton(
                    onPressed: () async {
                      if (await confirm(context, l.sceneCancelTitle, l.sceneCancelBody, ok: l.sceneCancel)) app.cancelScene(s);
                    },
                    child: Text(l.sceneCancel)),
                FilledButton(onPressed: () => _done(context, s), child: Text(l.sceneMarkDone)),
              ]),
          ]),
        ),
      ),
    );
  }

  Future<void> _done(BuildContext context, Scene s) async {
    final l = context.l;
    final app = context.appRead;
    final r = await showFormSheet(context, title: s.title, saveLabel: l.sceneMarkDone, fields: [
      FieldSpec('rating', l.sceneRatingField, FieldKind.choice,
          initial: '5', options: [for (var i = 0; i <= 5; i++) Opt('$i', '$i')]),
      FieldSpec('log', l.sceneLogField, FieldKind.multiline),
    ]);
    if (r == null || !context.mounted) return;
    final err = app.completeScene(s, rating: int.parse(r['rating'] as String), log: r['log'] as String);
    if (err != null) context.showError(err);
  }
}

Future<void> editScene(BuildContext context, {Scene? scene, DateTime? date}) async {
  final l = context.l;
  final app = context.appRead;
  final r = await showFormSheet(context, title: scene == null ? l.newScene : l.editScene, canDelete: scene != null, fields: [
    FieldSpec('title', l.sceneTitleField, FieldKind.text, initial: scene?.title, required: true),
    FieldSpec('date', l.sceneDateField, FieldKind.date, initial: scene?.date ?? date ?? DateTime.now()),
    FieldSpec('participants', l.sceneParticipants, FieldKind.chips,
        initial: scene?.participants ?? [for (final m in app.members) m.id],
        options: [for (final m in app.members) Opt(m.id, m.display)]),
    FieldSpec('intensity', l.consIntensityField, FieldKind.choice,
        initial: '${scene?.intensity ?? 2}', options: [for (var i = 1; i <= 3; i++) Opt('$i', _intensity(l, i))]),
    FieldSpec('plan', l.scenePlanField, FieldKind.multiline, initial: scene?.plan),
    FieldSpec('aftercare', l.sceneAftercareField, FieldKind.multiline, initial: scene?.aftercarePlan),
  ]);
  if (r == null) return;
  if (r[deleteKey] == true) return app.deleteScene(scene!.id);
  final when = (r['date'] as DateTime?) ?? DateTime.now();
  if (scene == null) {
    app.addScene(Scene(
      title: r['title'] as String,
      date: when,
      participants: r['participants'] as List<String>,
      intensity: int.parse(r['intensity'] as String),
      plan: r['plan'] as String,
      aftercarePlan: r['aftercare'] as String,
    ));
  } else {
    scene
      ..title = r['title'] as String
      ..date = when
      ..participants = r['participants'] as List<String>
      ..intensity = int.parse(r['intensity'] as String)
      ..plan = r['plan'] as String
      ..aftercarePlan = r['aftercare'] as String;
    app.commit();
  }
}
