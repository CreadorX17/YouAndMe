import 'package:flutter/material.dart';
import '../Widgets/narrow.dart';

import '../Models/entities.dart';
import '../Models/util.dart';
import '../Theme/app_theme.dart';
import '../Widgets/app_scope.dart';
import '../Widgets/form_sheet.dart';
import '../Widgets/mood_calendar.dart';
import '../Widgets/pet_switcher.dart';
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

/// Una entrada del historial: carita, estado, energía, necesidades y nota.
class CheckInCard extends StatelessWidget {
  const CheckInCard(this.checkIn, {super.key, this.onTap});
  final CheckIn checkIn;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final c = checkIn;
    return Card(
      child: ListTile(
        onTap: onTap,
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
    );
  }
}

class CheckinScreen extends StatefulWidget {
  const CheckinScreen({super.key, this.quickMood});

  /// Ánimo elegido en el widget: abre el formulario con él ya marcado.
  final int? quickMood;

  @override
  State<CheckinScreen> createState() => _CheckinScreenState();
}

class _CheckinScreenState extends State<CheckinScreen> {
  @override
  void initState() {
    super.initState();
    final mood = widget.quickMood;
    if (mood != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _add(context, mood: mood.clamp(1, 5));
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final app = context.app;
    final me = app.activeMember;
    final watched = app.watchedSub;
    final mine = me == null ? <CheckIn>[] : app.checkInsOf(me.id);
    final fab = FloatingActionButton.extended(
      heroTag: null,
      onPressed: () => _add(context),
      icon: const Icon(Icons.favorite_rounded),
      label: Text(l.checkinNew),
    );
    // Quien se guía sabe que sus check-ins se ven.
    final seen = me != null && me.isPetLike && app.data.members.any((m) => m.id != me.id && m.isHandlerLike);

    Widget history(List<CheckIn> list, String empty, {Widget? top}) => list.isEmpty && top == null
        ? Center(child: Padding(padding: const EdgeInsets.all(24), child: Text(empty, textAlign: TextAlign.center)))
        : Builder(
            builder: (context) => ListView(padding: pagePad(context, bottom: 96), children: [
              ?top,
              if (list.isEmpty)
                Padding(padding: const EdgeInsets.all(24), child: Text(empty, textAlign: TextAlign.center))
              else
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 4),
                  child: Text(l.checkinHistory, style: context.text.titleSmall?.copyWith(fontWeight: FontWeight.w800)),
                ),
              for (final c in list) CheckInCard(c),
            ]),
          );

    final note = seen
        ? Padding(padding: const EdgeInsets.fromLTRB(20, 12, 20, 0), child: Text(l.checkinSharedNote))
        : null;

    if (watched == null) {
      return Scaffold(
        appBar: AppBar(title: Text(l.checkinTitle)),
        floatingActionButton: fab,
        body: history(mine, l.checkinEmpty, top: note),
      );
    }
    return DefaultTabController(
      length: 2,
      child: Builder(builder: (context) {
        final tabs = DefaultTabController.of(context);
        return Scaffold(
          appBar: AppBar(
            title: Text(l.checkinTitle),
            actions: const [PetSwitcher()],
            bottom: TabBar(tabs: [Tab(text: watched.display), Tab(text: l.checkinMine)]),
          ),
          // El botón de añadir es para el propio: solo en esa pestaña.
          floatingActionButton: ListenableBuilder(
            listenable: tabs,
            builder: (_, _) => tabs.index == 1 ? fab : const SizedBox.shrink(),
          ),
          body: TabBarView(children: [
            history(
              app.checkInsOf(watched.id),
              l.checkinSubEmpty(watched.display),
              top: Card(
                child: Padding(padding: const EdgeInsets.all(12), child: MoodCalendar(memberId: watched.id)),
              ),
            ),
            history(mine, l.checkinEmpty, top: note),
          ]),
        );
      }),
    );
  }

  Future<void> _add(BuildContext context, {int mood = 3}) async {
    final l = context.l;
    final app = context.appRead;
    final me = app.activeMember;
    if (me == null) return;
    final scale = [for (var i = 1; i <= 5; i++) Opt('$i', '${_faces[i - 1]}  $i')];
    final r = await showFormSheet(context, title: l.checkinNew, fields: [
      FieldSpec('mood', l.moodLabel, FieldKind.choice, initial: '$mood', options: scale),
      FieldSpec('energy', l.energyLabel, FieldKind.choice, initial: '3', options: [for (var i = 1; i <= 5; i++) Opt('$i', '$i / 5')]),
      FieldSpec('headspace', l.headspaceLabel, FieldKind.choice,
          initial: 'calm', options: [for (final h in _headspaces) Opt(h, _hs(l, h))]),
      FieldSpec('needs', l.needsLabel, FieldKind.chips, options: [for (final n in _needs) Opt(n, _need(l, n))]),
      FieldSpec('note', l.noteLabel, FieldKind.multiline),
    ]);
    if (r == null || !context.mounted) return;
    final chosen = int.parse(r['mood'] as String);
    app.addCheckIn(CheckIn(
      memberId: me.id,
      mood: chosen,
      energy: int.parse(r['energy'] as String),
      headspace: r['headspace'] as String,
      needs: r['needs'] as List<String>,
      note: r['note'] as String,
    ));
    toast(context, chosen <= 2 ? l.lowMoodNote : l.checkinSaved);
  }
}
