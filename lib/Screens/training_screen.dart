import 'package:flutter/material.dart';
import '../Widgets/narrow.dart';

import '../Models/entities.dart';
import '../Models/presets.dart';
import '../Theme/app_theme.dart';
import '../Widgets/app_scope.dart';
import '../Widgets/pet_switcher.dart';
import '../Widgets/form_sheet.dart';
import '../l10n/l10n_x.dart';

class TrainingScreen extends StatelessWidget {
  const TrainingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final app = context.app;
    final pet = app.focusPet;
    final handler = app.activeIsHandler;
    return Scaffold(
      appBar: AppBar(title: Text(l.trainTitle), actions: const [PetSwitcher()]),
      floatingActionButton: handler
          ? FloatingActionButton.extended(
          heroTag: null,
          onPressed: () => _editCommand(context),
              icon: const Icon(Icons.add_rounded),
              label: Text(l.newCommand))
          : null,
      body: pet == null
          ? Center(child: Text(l.trainNoPets))
          : _list(context, pet.id),
    );
  }

  Widget _list(BuildContext context, String petId) {
    final l = context.l;
    final app = context.app;
    final cmds = app.commandsFor(petId);
    if (cmds.isEmpty) {
      return Center(child: Padding(padding: const EdgeInsets.all(24), child: Text(l.trainEmpty, textAlign: TextAlign.center)));
    }
    final labels = [l.mastery0, l.mastery1, l.mastery2, l.mastery3, l.mastery4];
    return ListView(padding: pagePad(context, bottom: 96), children: [
      for (final c in cmds)
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Expanded(child: Text(c.name, style: context.text.titleMedium?.copyWith(fontWeight: FontWeight.w800))),
                if (app.activeIsHandler)
                  IconButton(icon: const Icon(Icons.edit_outlined), tooltip: l.edit, onPressed: () => _editCommand(context, c)),
              ]),
              if (c.cue.isNotEmpty) Text('“${c.cue}”', style: context.text.bodyMedium),
              const SizedBox(height: 8),
              Builder(builder: (_) {
                final m = app.mastery(c.id, petId);
                return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('${labels[(m * 4).round().clamp(0, 4)]} · ${commandCategoryLabel(l, c.category)}',
                      style: context.text.labelMedium),
                  const SizedBox(height: 4),
                  ClipRRect(borderRadius: BorderRadius.circular(8), child: LinearProgressIndicator(value: m, minHeight: 8)),
                ]);
              }),
              const SizedBox(height: 12),
              Row(children: [
                for (final (v, label, icon) in [
                  (0, l.resultFail, Icons.close_rounded),
                  (1, l.resultPartial, Icons.remove_rounded),
                  (2, l.resultSuccess, Icons.star_rounded),
                ])
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 3),
                      child: OutlinedButton(
                        style: OutlinedButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 4)),
                        child: Column(mainAxisSize: MainAxisSize.min, children: [
                          Icon(icon, size: 18),
                          Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12)),
                        ]),
                        onPressed: () {
                          final err = app.logTraining(c, petId, v);
                          if (err != null) return context.showError(err);
                          final log = app.data.trainingLogs.last;
                          toast(context, l.trainLogged, actionLabel: l.undo, onAction: () => app.undoTraining(log, c));
                        },
                      ),
                    ),
                  ),
              ]),
            ]),
          ),
        ),
    ]);
  }

  Future<void> _editCommand(BuildContext context, [Command? c]) async {
    final l = context.l;
    final app = context.appRead;
    final r = await showFormSheet(context, title: c == null ? l.newCommand : l.edit, canDelete: c != null, fields: [
      FieldSpec('name', l.cmdName, FieldKind.text, initial: c?.name, required: true),
      FieldSpec('cue', l.cmdCue, FieldKind.text, initial: c?.cue),
      FieldSpec('category', l.cmdCategory, FieldKind.choice,
          initial: c?.category ?? 'basic', options: [for (final id in commandCategoryIds) Opt(id, commandCategoryLabel(l, id))]),
      FieldSpec('points', l.cmdPoints, FieldKind.number, initial: c?.points ?? 1),
    ]);
    if (r == null) return;
    if (r[deleteKey] == true) return app.deleteCommand(c!.id);
    final pts = (r['points'] as int).clamp(0, 9999);
    if (c == null) {
      app.addCommand(Command(name: r['name'] as String, cue: r['cue'] as String, category: r['category'] as String, points: pts));
    } else {
      c
        ..name = r['name'] as String
        ..cue = r['cue'] as String
        ..category = r['category'] as String
        ..points = pts;
      app.commit();
    }
  }
}
