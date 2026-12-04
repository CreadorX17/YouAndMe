import 'package:flutter/material.dart';

import '../Models/entities.dart';
import '../Models/util.dart';
import '../Theme/app_theme.dart';
import '../l10n/l10n_x.dart';
import 'app_scope.dart';

/// Hoja con los comentarios de un premio o una consecuencia y un campo para añadir otro.
Future<void> showNotesSheet(BuildContext context,
    {required String title, required List<Note> Function() notes, required void Function(String) onAdd}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (_) => _NotesSheet(title: title, notes: notes, onAdd: onAdd),
  );
}

class _NotesSheet extends StatefulWidget {
  const _NotesSheet({required this.title, required this.notes, required this.onAdd});
  final String title;
  final List<Note> Function() notes;
  final void Function(String) onAdd;
  @override
  State<_NotesSheet> createState() => _NotesSheetState();
}

class _NotesSheetState extends State<_NotesSheet> {
  final ctl = TextEditingController();

  @override
  void dispose() {
    ctl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final app = context.app;
    final list = widget.notes();
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(widget.title, style: context.text.titleLarge),
          const SizedBox(height: 4),
          Text(l.notesTitle, style: context.text.labelLarge),
          const SizedBox(height: 8),
          Flexible(
            child: list.isEmpty
                ? Padding(padding: const EdgeInsets.symmetric(vertical: 12), child: Text(l.noNotes))
                : ListView(shrinkWrap: true, children: [
                    for (final n in list)
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(n.text),
                        subtitle: Text('${app.nameOf(n.authorId)} · ${fmtDateTime(n.at)}'),
                      ),
                  ]),
          ),
          const SizedBox(height: 8),
          Row(children: [
            Expanded(child: TextField(controller: ctl, decoration: InputDecoration(labelText: l.noteField))),
            const SizedBox(width: 8),
            IconButton.filled(
              tooltip: l.addNote,
              icon: const Icon(Icons.send_rounded),
              onPressed: () {
                widget.onAdd(ctl.text);
                ctl.clear();
                setState(() {});
              },
            ),
          ]),
        ]),
      ),
    );
  }
}
