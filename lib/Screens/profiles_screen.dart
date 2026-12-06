import 'package:flutter/material.dart';
import '../Widgets/narrow.dart';

import '../Models/member.dart';
import '../Models/presets.dart';
import '../Widgets/app_scope.dart';
import '../Widgets/form_sheet.dart';
import '../l10n/l10n_x.dart';

const _emojis = ['🐾', '🐶', '🐱', '🐰', '🐴', '🦊', '🐺', '🌙', '👑', '✨', '🔄', '💜'];

class ProfilesScreen extends StatelessWidget {
  const ProfilesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final app = context.app;
    String role(MemberRole r) => switch (r) {
          MemberRole.handler => l.roleHandler,
          MemberRole.pet => l.rolePet,
          MemberRole.switcher => l.roleSwitch,
          MemberRole.other => l.roleOther,
        };
    return Scaffold(
      appBar: AppBar(title: Text(l.profilesTitle)),
      floatingActionButton: FloatingActionButton.extended(
          heroTag: null,
          onPressed: () => _edit(context),
        icon: const Icon(Icons.person_add_alt_1_rounded),
        label: Text(l.addPerson),
      ),
      body: ListView(padding: pagePad(context, bottom: 96), children: [
        for (final m in app.members)
          Card(
            child: ListTile(
              leading: CircleAvatar(backgroundColor: Color(m.color).withValues(alpha: 0.3), child: Text(m.emoji)),
              title: Text(m.display, style: const TextStyle(fontWeight: FontWeight.w800)),
              subtitle: Text([if (m.id == app.settings.activeMemberId) l.setupYou, ...{role(m.role), memberTitle(l, m)}].join(' · ')),
              trailing: const Icon(Icons.edit_outlined),
              onTap: () => _edit(context, m),
            ),
          ),
      ]),
    );
  }

  Future<void> _edit(BuildContext context, [Member? m]) async {
    final l = context.l;
    final app = context.appRead;
    final roles = {
      MemberRole.handler: l.roleHandler,
      MemberRole.pet: l.rolePet,
      MemberRole.switcher: l.roleSwitch,
      MemberRole.other: l.roleOther,
    };
    final r = await showFormSheet(context, title: m == null ? l.addPerson : l.editPerson, canDelete: m != null && app.members.length > 1, confirmDelete: false, fields: [
      FieldSpec('name', l.personName, FieldKind.text, initial: m?.name, required: true),
      FieldSpec('emoji', l.personEmoji, FieldKind.choice,
          initial: m?.emoji ?? '🐾', options: [for (final e in {..._emojis, if (m != null) m.emoji}) Opt(e, e)]),
      FieldSpec('role', l.personRole, FieldKind.choice,
          initial: (m?.role ?? MemberRole.pet).name, options: [for (final e in roles.entries) Opt(e.key.name, e.value)]),
      FieldSpec('title', l.personTitle, FieldKind.text, initial: m?.title),
      FieldSpec('petName', l.personPetName, FieldKind.text, initial: m?.petName),
      FieldSpec('species', l.personSpecies, FieldKind.text, initial: m?.species),
      FieldSpec('pronouns', l.personPronouns, FieldKind.text, initial: m?.pronouns),
      FieldSpec('address', l.personAddress, FieldKind.text, initial: m?.address),
      FieldSpec('traits', l.personTraits, FieldKind.tags, initial: m?.traits, hint: l.commaHint),
      FieldSpec('treats', l.personTreats, FieldKind.tags, initial: m?.treats, hint: l.commaHint),
      FieldSpec('aftercare', l.personAftercare, FieldKind.multiline, initial: m?.aftercare),
      FieldSpec('notes', l.personNotes, FieldKind.multiline, initial: m?.notes),
    ]);
    if (r == null || !context.mounted) return;
    if (r[deleteKey] == true) {
      final ok = await confirm(context, l.removePersonTitle, l.removePersonBody, ok: l.delete);
      if (ok) app.removeMember(m!.id);
      return;
    }
    final role = MemberRole.values.firstWhere((e) => e.name == r['role']);
    if (m == null) {
      app.addMember(Member(
        name: r['name'] as String,
        emoji: r['emoji'] as String,
        role: role,
        color: memberColors[app.members.length % memberColors.length],
        title: r['title'] as String,
        petName: r['petName'] as String,
        species: r['species'] as String,
        pronouns: r['pronouns'] as String,
        address: r['address'] as String,
        traits: r['traits'] as List<String>,
        treats: r['treats'] as List<String>,
        aftercare: r['aftercare'] as String,
        notes: r['notes'] as String,
      ));
    } else {
      m
        ..name = r['name'] as String
        ..emoji = r['emoji'] as String
        ..role = role
        ..title = r['title'] as String
        ..petName = r['petName'] as String
        ..species = r['species'] as String
        ..pronouns = r['pronouns'] as String
        ..address = r['address'] as String
        ..traits = r['traits'] as List<String>
        ..treats = r['treats'] as List<String>
        ..aftercare = r['aftercare'] as String
        ..notes = r['notes'] as String;
      app.updateMember(m);
    }
  }
}
