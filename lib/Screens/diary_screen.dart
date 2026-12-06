import 'package:flutter/material.dart';
import '../Widgets/narrow.dart';

import '../Models/entities.dart';
import '../Models/util.dart';
import '../Theme/app_theme.dart';
import '../Widgets/app_scope.dart';
import '../Widgets/form_sheet.dart';
import '../l10n/l10n_x.dart';

class DiaryScreen extends StatelessWidget {
  const DiaryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final app = context.app;
    final me = app.activeMember;
    final entries = me == null ? <JournalEntry>[] : app.journalFor(me.id);
    return Scaffold(
      appBar: AppBar(title: Text(l.diaryTitle)),
      floatingActionButton: FloatingActionButton.extended(
          heroTag: null,
          onPressed: () => _add(context),
        icon: const Icon(Icons.edit_rounded),
        label: Text(l.newEntry),
      ),
      body: entries.isEmpty
          ? Center(child: Text(l.diaryEmpty))
          : ListView(padding: pagePad(context, bottom: 96), children: [
              for (final e in entries)
                Card(
                  child: ListTile(
                    title: Text(e.title, style: const TextStyle(fontWeight: FontWeight.w800)),
                    subtitle: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text('${app.nameOf(e.authorId)} · ${fmtDateTime(e.at)} · ${e.shared ? l.tagShared : l.tagPrivate}',
                          style: context.text.labelSmall),
                      const SizedBox(height: 6),
                      Text(e.text),
                    ]),
                    isThreeLine: true,
                    onTap: e.authorId == me?.id ? () => _edit(context, e) : null,
                    trailing: e.authorId == me?.id
                        ? IconButton(
                            tooltip: l.delete,
                            icon: const Icon(Icons.delete_outline),
                            onPressed: () async {
                              if (await confirm(context, l.deleteEntryTitle, e.title, ok: l.delete)) app.deleteJournal(e);
                            },
                          )
                        : null,
                  ),
                ),
            ]),
    );
  }

  Future<void> _edit(BuildContext context, JournalEntry e) async {
    final l = context.l;
    final app = context.appRead;
    final r = await showFormSheet(context, title: l.editEntry, fields: [
      FieldSpec('title', l.entryTitleField, FieldKind.text, initial: e.title, required: true),
      FieldSpec('text', l.entryTextField, FieldKind.multiline, initial: e.text),
      FieldSpec('shared', l.entrySharedSwitch, FieldKind.switcher, hint: l.entrySharedHint, initial: e.shared),
    ]);
    if (r == null) return;
    app.editJournal(e, title: r['title'] as String, text: r['text'] as String, shared: r['shared'] == true);
  }

  Future<void> _add(BuildContext context) async {
    final l = context.l;
    final app = context.appRead;
    final me = app.activeMember;
    if (me == null) return;
    final r = await showFormSheet(context, title: l.newEntry, fields: [
      FieldSpec('title', l.entryTitleField, FieldKind.text, required: true),
      FieldSpec('text', l.entryTextField, FieldKind.multiline),
      FieldSpec('shared', l.entrySharedSwitch, FieldKind.switcher, hint: l.entrySharedHint),
    ]);
    if (r == null) return;
    app.addJournal(JournalEntry(
        authorId: me.id, title: r['title'] as String, text: r['text'] as String, shared: r['shared'] == true));
  }
}
