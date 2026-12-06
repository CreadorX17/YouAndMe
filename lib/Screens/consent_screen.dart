import 'package:flutter/material.dart';
import '../Widgets/narrow.dart';

import '../Models/entities.dart';
import '../Theme/app_theme.dart';
import '../Widgets/app_scope.dart';
import '../Widgets/form_sheet.dart';
import '../l10n/l10n_x.dart';

class ConsentScreen extends StatelessWidget {
  const ConsentScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final app = context.app;
    final me = app.activeMember;
    return Scaffold(
      appBar: AppBar(title: Text(l.consentTitle), actions: [
        IconButton(icon: const Icon(Icons.add_rounded), tooltip: l.consentAddItem, onPressed: () => _add(context)),
      ]),
      body: me == null
          ? const SizedBox.shrink()
          : ListView(padding: pagePad(context, bottom: 32), children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
                child: Text(l.consentIntro, style: context.text.bodyMedium),
              ),
              if (app.data.consentItems.isEmpty)
                Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(children: [
                    Text(l.consentEmpty, textAlign: TextAlign.center),
                    const SizedBox(height: 12),
                    OutlinedButton(onPressed: () => _suggest(context), child: Text(l.consentSuggest)),
                  ]),
                ),
              for (final i in app.data.consentItems) _ItemCard(item: i, memberId: me.id),
            ]),
    );
  }

  Future<void> _add(BuildContext context) async {
    final l = context.l;
    final r = await showFormSheet(context, title: l.consentAddItem, fields: [
      FieldSpec('label', l.consentItemField, FieldKind.text, required: true),
    ]);
    if (r == null || !context.mounted) return;
    context.appRead.addConsentItem(ConsentItem(label: r['label'] as String, category: 'general'));
  }

  void _suggest(BuildContext context) {
    final l = context.l;
    final app = context.appRead;
    for (final s in [l.sugCollar, l.sugLeash, l.sugPetNames, l.sugCrawling, l.sugHeadspace, l.sugPhotos, l.sugPublic, l.sugTreats]) {
      app.addConsentItem(ConsentItem(label: s, category: 'general'));
    }
  }
}

class _ItemCard extends StatelessWidget {
  const _ItemCard({required this.item, required this.memberId});
  final ConsentItem item;
  final String memberId;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final app = context.app;
    final status = app.consentStatus(item.id);
    final (text, tone) = switch (status) {
      'yes' => (l.consentStatusYes, context.tones.mint),
      'maybe' => (l.consentStatusMaybe, context.tones.yellow),
      'no' => (l.consentStatusNo, context.tones.red),
      _ => (l.consentStatusPending, context.tones.peach),
    };
    final mine = app.consentOf(memberId, item.id);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Expanded(child: Text(item.label, style: context.text.titleSmall?.copyWith(fontWeight: FontWeight.w800))),
            IconButton(
              tooltip: l.delete,
              icon: const Icon(Icons.delete_outline),
              onPressed: () async {
                if (await confirm(context, l.deleteItemTitle(item.label), l.deleteItemBody, ok: l.delete)) {
                  app.deleteConsentItem(item.id);
                }
              },
            ),
          ]),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
            decoration: BoxDecoration(color: tone.bg, borderRadius: BorderRadius.circular(999)),
            child: Text(text, style: TextStyle(color: tone.fg, fontWeight: FontWeight.w700, fontSize: 12)),
          ),
          const SizedBox(height: 10),
          SegmentedButton<int>(
            emptySelectionAllowed: true,
            showSelectedIcon: false,
            segments: [
              ButtonSegment(value: 0, label: Text(l.consentNo)),
              ButtonSegment(value: 1, label: Text(l.consentMaybe)),
              ButtonSegment(value: 2, label: Text(l.consentYes)),
            ],
            selected: {?mine},
            onSelectionChanged: (s) {
              if (s.isNotEmpty) app.setConsent(memberId, item.id, s.first);
            },
          ),
        ]),
      ),
    );
  }
}
