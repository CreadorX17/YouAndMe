import 'package:flutter/material.dart';

import '../Models/member.dart';
import '../Models/entities.dart';
import '../Models/presets.dart';
import '../Theme/app_theme.dart';
import '../Widgets/app_scope.dart';
import '../Widgets/star_badge.dart';
import '../l10n/l10n_x.dart';

/// Configuración inicial: idioma, nombre de la dinámica y las dos primeras personas.
class SetupScreen extends StatefulWidget {
  const SetupScreen({super.key});
  @override
  State<SetupScreen> createState() => _SetupScreenState();
}

class _SetupScreenState extends State<SetupScreen> {
  final dynamicCtl = TextEditingController();
  final youCtl = TextEditingController();
  final partnerCtl = TextEditingController();
  MemberRole youRole = MemberRole.handler;
  MemberRole partnerRole = MemberRole.pet;
  late String locale = _initialLocale();

  String _initialLocale() {
    final c = WidgetsBinding.instance.platformDispatcher.locale.languageCode;
    return c == 'en' ? 'en' : 'es';
  }

  @override
  void dispose() {
    dynamicCtl.dispose();
    youCtl.dispose();
    partnerCtl.dispose();
    super.dispose();
  }

  void _setLocale(String code) {
    setState(() => locale = code);
    context.appRead.setLocale(code);
  }

  void _start() {
    final l = context.l;
    final you = youCtl.text.trim().isEmpty ? l.setupYou : youCtl.text.trim();
    final partner = partnerCtl.text.trim().isEmpty ? l.setupPartner : partnerCtl.text.trim();
    context.appRead.completeSetup(
      dynamicName: dynamicCtl.text.trim().isEmpty ? l.setupDynamicDefault : dynamicCtl.text,
      people: [
        Member(name: you, role: youRole, color: memberColors[0], emoji: _emoji(youRole)),
        Member(name: partner, role: partnerRole, color: memberColors[1], emoji: _emoji(partnerRole)),
      ],
      starterRewards: [
        Reward(title: l.rewardFavTreat, emoji: '🍪', cost: 5),
        Reward(title: l.rewardCuddle, emoji: '🫶', cost: 8),
        Reward(title: l.rewardMovie, emoji: '🎬', cost: 10),
        Reward(title: l.rewardPlayTime, emoji: '🎾', cost: 12),
        Reward(title: l.rewardDinner, emoji: '🍽️', cost: 15),
      ],
      locale: locale,
      safewordRed: l.safewordRedDefault,
      safewordYellow: l.safewordYellowDefault,
    );
  }

  String _emoji(MemberRole r) => switch (r) {
        MemberRole.handler => '🌙',
        MemberRole.pet => '🐾',
        MemberRole.switcher => '🔄',
        MemberRole.other => '✨',
      };

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: ListView(padding: const EdgeInsets.all(24), children: [
              const Center(child: StarBadge(size: 84)),
              const SizedBox(height: 16),
              Text(l.setupTitle, textAlign: TextAlign.center, style: context.text.headlineMedium?.copyWith(fontWeight: FontWeight.w800)),
              const SizedBox(height: 8),
              Text(l.setupSubtitle, textAlign: TextAlign.center, style: context.text.bodyMedium),
              const SizedBox(height: 24),
              Text(l.setupLanguage, style: context.text.labelLarge),
              const SizedBox(height: 8),
              SegmentedButton<String>(
                segments: [
                  ButtonSegment(value: 'es', label: Text(l.langEs)),
                  ButtonSegment(value: 'en', label: Text(l.langEn)),
                ],
                selected: {locale},
                onSelectionChanged: (s) => _setLocale(s.first),
              ),
              const SizedBox(height: 16),
              TextField(controller: dynamicCtl, decoration: InputDecoration(labelText: l.setupDynamicName, hintText: l.setupDynamicDefault)),
              const SizedBox(height: 16),
              _PersonCard(
                title: l.setupYou,
                ctl: youCtl,
                role: youRole,
                onRole: (r) => setState(() => youRole = r),
              ),
              _PersonCard(
                title: l.setupPartner,
                ctl: partnerCtl,
                role: partnerRole,
                onRole: (r) => setState(() => partnerRole = r),
              ),
              const SizedBox(height: 8),
              Text(l.setupPrivacy, textAlign: TextAlign.center, style: context.text.bodySmall),
              const SizedBox(height: 16),
              FilledButton(onPressed: _start, child: Text(l.setupStart)),
            ]),
          ),
        ),
      ),
    );
  }
}

class _PersonCard extends StatelessWidget {
  const _PersonCard({required this.title, required this.ctl, required this.role, required this.onRole});
  final String title;
  final TextEditingController ctl;
  final MemberRole role;
  final ValueChanged<MemberRole> onRole;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final labels = {
      MemberRole.handler: l.roleHandler,
      MemberRole.pet: l.rolePet,
      MemberRole.switcher: l.roleSwitch,
      MemberRole.other: l.roleOther,
    };
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 6),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title, style: context.text.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
          const SizedBox(height: 10),
          TextField(controller: ctl, decoration: InputDecoration(labelText: l.setupName)),
          const SizedBox(height: 10),
          Wrap(spacing: 8, runSpacing: 4, children: [
            for (final e in labels.entries)
              ChoiceChip(label: Text(e.value), selected: role == e.key, onSelected: (_) => onRole(e.key)),
          ]),
        ]),
      ),
    );
  }
}
