import 'package:flutter/material.dart';
import '../Widgets/narrow.dart';

import '../Models/entities.dart';
import '../Models/util.dart';
import '../Theme/app_theme.dart';
import '../Widgets/app_scope.dart';
import '../Widgets/form_sheet.dart';
import '../l10n/l10n_x.dart';

class RulesScreen extends StatelessWidget {
  const RulesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final app = context.app;
    final me = app.activeMember;
    final handler = app.activeIsHandler;
    return Scaffold(
      appBar: AppBar(title: Text(l.rulesTitle)),
      floatingActionButton: handler
          ? FloatingActionButton.extended(
          heroTag: null,
          onPressed: () => _edit(context), icon: const Icon(Icons.add_rounded), label: Text(l.newRule))
          : null,
      body: ListView(padding: pagePad(context, bottom: 96), children: [
        Padding(padding: const EdgeInsets.fromLTRB(20, 8, 20, 8), child: Text(l.rulesIntro)),
        if (app.data.rules.isEmpty) Padding(padding: const EdgeInsets.all(20), child: Text(l.ruleEmpty)),
        for (final r in app.data.rules)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  Expanded(child: Text(r.title, style: context.text.titleMedium?.copyWith(fontWeight: FontWeight.w800))),
                  Text(l.ruleVersion(r.version), style: context.text.labelMedium),
                  if (handler) IconButton(tooltip: l.edit, icon: const Icon(Icons.edit_outlined), onPressed: () => _edit(context, r)),
                ]),
                const SizedBox(height: 6),
                Text(r.text),
                const SizedBox(height: 10),
                _Status(rule: r, meId: me?.id ?? ''),
              ]),
            ),
          ),
      ]),
    );
  }

  Future<void> _edit(BuildContext context, [Rule? r]) async {
    final l = context.l;
    final app = context.appRead;
    final res = await showFormSheet(context, title: r == null ? l.newRule : l.editRule, canDelete: r != null, fields: [
      FieldSpec('title', l.ruleTitleField, FieldKind.text, initial: r?.title, required: true),
      FieldSpec('text', l.ruleTextField, FieldKind.multiline, initial: r?.text, required: true),
    ]);
    if (res == null) return;
    if (res[deleteKey] == true) return app.deleteRule(r!.id);
    final err = r == null
        ? app.addRule(Rule(title: res['title'] as String, text: res['text'] as String))
        : app.editRule(r, title: res['title'] as String, text: res['text'] as String);
    if (err != null && context.mounted) context.showError(err);
  }
}

class _Status extends StatelessWidget {
  const _Status({required this.rule, required this.meId});
  final Rule rule;
  final String meId;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final app = context.app;
    final waiting = [for (final m in app.members) if (!rule.acceptedBy.contains(m.id)) m];
    final iAccepted = rule.acceptedBy.contains(meId);
    return Row(children: [
      Expanded(
        child: waiting.isEmpty
            ? Text(l.ruleAccepted, style: TextStyle(color: context.tones.mint.fg, fontWeight: FontWeight.w800))
            : Text(l.ruleWaiting(waiting.map((m) => m.display).join(', ')), style: context.text.bodySmall),
      ),
      if (!iAccepted && meId.isNotEmpty) FilledButton(onPressed: () => app.acceptRule(rule, meId), child: Text(l.ruleAccept)),
      if (rule.history.isNotEmpty)
        IconButton(
          tooltip: l.ruleHistory,
          icon: const Icon(Icons.history_rounded),
          onPressed: () => showModalBottomSheet<void>(
            context: context,
            showDragHandle: true,
            builder: (_) => ListView(padding: const EdgeInsets.all(16), children: [
              Text(l.ruleHistory, style: context.text.titleMedium),
              for (final h in rule.history.reversed)
                ListTile(title: Text(l.ruleVersion(h.version)), subtitle: Text('${fmtDate(h.at)}\n${h.text}'), isThreeLine: true),
            ]),
          ),
        ),
    ]);
  }
}
