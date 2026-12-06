import 'package:flutter/material.dart';
import '../Widgets/narrow.dart';

import '../Models/entities.dart';
import '../Models/util.dart';
import '../Theme/app_theme.dart';
import '../Widgets/app_scope.dart';
import '../Widgets/form_sheet.dart';
import '../l10n/l10n_x.dart';

class GearScreen extends StatelessWidget {
  const GearScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final app = context.app;
    final list = [...app.data.gear]..sort((a, b) => (b.favorite ? 1 : 0).compareTo(a.favorite ? 1 : 0));
    return Scaffold(
      appBar: AppBar(title: Text(l.gearTitle)),
      floatingActionButton: FloatingActionButton.extended(
          heroTag: null,
          onPressed: () => _edit(context),
        icon: const Icon(Icons.add_rounded),
        label: Text(l.newGear),
      ),
      body: list.isEmpty
          ? Center(child: Text(l.gearEmpty))
          : ListView(padding: pagePad(context, bottom: 96), children: [
              for (final g in list)
                Card(
                  child: ListTile(
                    leading: Icon(g.favorite ? Icons.star_rounded : Icons.checkroom_rounded,
                        color: g.favorite ? context.scheme.primary : null, semanticLabel: g.favorite ? l.gearFavorite : null),
                    title: Text(g.name, style: const TextStyle(fontWeight: FontWeight.w800)),
                    subtitle: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text([
                        gearTypeLabel(l, g.type),
                        if (g.ownerId.isNotEmpty) app.nameOf(g.ownerId),
                        g.lastCleaned == null ? l.gearNeverCleaned : fmtDate(g.lastCleaned!),
                      ].join(' · ')),
                      const SizedBox(height: 6),
                      if (app.needsCleaning(g))
                        ActionChip(
                          avatar: Icon(Icons.cleaning_services_rounded, size: 18, color: context.tones.peach.fg),
                          label: Text(l.gearMarkCleaned, style: TextStyle(color: context.tones.peach.fg)),
                          backgroundColor: context.tones.peach.bg,
                          onPressed: () => app.markCleaned(g),
                        )
                      else
                        Text(l.gearClean, style: TextStyle(color: context.tones.mint.fg, fontWeight: FontWeight.w800)),
                    ]),
                    onTap: () => _edit(context, g),
                  ),
                ),
            ]),
    );
  }

  Future<void> _edit(BuildContext context, [GearItem? g]) async {
    final l = context.l;
    final app = context.appRead;
    final r = await showFormSheet(context, title: g == null ? l.newGear : l.editGear, canDelete: g != null, fields: [
      FieldSpec('name', l.gearName, FieldKind.text, initial: g?.name, required: true),
      FieldSpec('type', l.gearType, FieldKind.choice,
          initial: gearTypeIds.contains(g?.type) ? g!.type : 'other',
          options: [for (final t in gearTypeIds) Opt(t, gearTypeLabel(l, t))]),
      FieldSpec('owner', l.gearOwner, FieldKind.choice,
          initial: g?.ownerId ?? '', options: [Opt('', l.gearNobody), for (final m in app.members) Opt(m.id, m.display)]),
      FieldSpec('favorite', l.gearFavorite, FieldKind.switcher, initial: g?.favorite ?? false),
      FieldSpec('notes', l.gearNotes, FieldKind.multiline, initial: g?.notes),
    ]);
    if (r == null) return;
    if (r[deleteKey] == true) return app.deleteGear(g!.id);
    if (g == null) {
      app.addGear(GearItem(
          name: r['name'] as String,
          type: r['type'] as String,
          ownerId: (r['owner'] as String?) ?? '',
          favorite: r['favorite'] == true,
          notes: r['notes'] as String));
    } else {
      g
        ..name = r['name'] as String
        ..type = r['type'] as String
        ..ownerId = (r['owner'] as String?) ?? ''
        ..favorite = r['favorite'] == true
        ..notes = r['notes'] as String;
      app.commit();
    }
  }
}
