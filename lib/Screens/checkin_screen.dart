import 'package:flutter/material.dart';
import '../Widgets/narrow.dart';

import '../Models/entities.dart';
import '../Models/util.dart';
import '../Theme/app_theme.dart';
import '../Widgets/app_scope.dart';
import '../Widgets/form_sheet.dart';
import '../l10n/app_localizations.dart';
import '../l10n/l10n_x.dart';

const _faces = ['😞', '🙁', '😐', '🙂', '😄'];
const _headspaces = ['calm', 'playful', 'low', 'deep'];
const _needs = ['cuddles', 'space', 'talk', 'food', 'rest'];

String _hs(AppLocalizations l, String id) => switch (id) {
      'calm' => l.hsCalm,
      'playful' => l.hsPlayful,
      'low' => l.hsLow,
      'deep' => l.hsDeep,
      _ => id,
    };

String _need(AppLocalizations l, String id) => switch (id) {
      'cuddles' => l.needCuddles,
      'space' => l.needSpace,
      'talk' => l.needTalk,
      'food' => l.needFood,
      'rest' => l.needRest,
      _ => id,
    };

class CheckinScreen extends StatelessWidget {
  const CheckinScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final app = context.app;
    final me = app.activeMember;
    final list = me == null ? <CheckIn>[] : app.checkInsOf(me.id);
    return Scaffold(
      appBar: AppBar(title: Text(l.checkinTitle)),
      floatingActionButton: FloatingActionButton.extended(
          heroTag: null,
          onPressed: () => _add(context),
        icon: const Icon(Icons.favorite_rounded),
        label: Text(l.checkinNew),
      ),
      body: list.isEmpty
          ? Center(child: Text(l.checkinEmpty))
          : ListView(padding: pagePad(context, bottom: 96), children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 4),
                child: Text(l.checkinHistory, style: context.text.titleSmall?.copyWith(fontWeight: FontWeight.w800)),
              ),
              for (final c in list)
                Card(
                  child: ListTile(
                    leading: Text(_faces[(c.mood - 1).clamp(0, 4)], style: const TextStyle(fontSize: 30)),
                    title: Text('${_hs(l, c.headspace)} · ${l.energyLabel} ${c.energy}/5',
                        style: const TextStyle(fontWeight: FontWeight.w800)),
                    subtitle: Text([
                      fmtDateTime(c.at),
                      if (c.needs.isNotEmpty) c.needs.map((n) => _need(l, n)).join(', '),
                      if (c.note.isNotEmpty) c.note,
                    ].join('\n')),
                    isThreeLine: true,
                  ),
                ),
            ]),
    );
  }

  Future<void> _add(BuildContext context) async {
    final l = context.l;
    final app = context.appRead;
    final me = app.activeMember;
    if (me == null) return;
    final scale = [for (var i = 1; i <= 5; i++) Opt('$i', '${_faces[i - 1]}  $i')];
    final r = await showFormSheet(context, title: l.checkinNew, fields: [
      FieldSpec('mood', l.moodLabel, FieldKind.choice, initial: '3', options: scale),
      FieldSpec('energy', l.energyLabel, FieldKind.choice, initial: '3', options: [for (var i = 1; i <= 5; i++) Opt('$i', '$i / 5')]),
      FieldSpec('headspace', l.headspaceLabel, FieldKind.choice,
          initial: 'calm', options: [for (final h in _headspaces) Opt(h, _hs(l, h))]),
      FieldSpec('needs', l.needsLabel, FieldKind.chips, options: [for (final n in _needs) Opt(n, _need(l, n))]),
      FieldSpec('note', l.noteLabel, FieldKind.multiline),
    ]);
    if (r == null || !context.mounted) return;
    final mood = int.parse(r['mood'] as String);
    app.addCheckIn(CheckIn(
      memberId: me.id,
      mood: mood,
      energy: int.parse(r['energy'] as String),
      headspace: r['headspace'] as String,
      needs: r['needs'] as List<String>,
      note: r['note'] as String,
    ));
    toast(context, mood <= 2 ? l.lowMoodNote : l.checkinSaved);
  }
}
