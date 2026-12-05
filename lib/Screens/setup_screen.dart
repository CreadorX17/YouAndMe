import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../Models/entities.dart';
import '../Models/member.dart';
import '../Models/presets.dart';
import '../Services/dynamics_service.dart';
import '../Services/sync_engine.dart';
import '../Theme/app_theme.dart';
import '../Widgets/app_scope.dart';
import '../Widgets/star_badge.dart';
import '../l10n/l10n_x.dart';

const _custom = '__custom';

/// Respuestas de una persona durante la configuración inicial.
class _Draft {
  _Draft({required this.isDom});
  final name = TextEditingController();
  final nickname = TextEditingController();
  final customDom = TextEditingController();
  final customPet = TextEditingController();
  bool isDom;
  String domTitle = 'dominant';
  bool isPet = false;
  String petKind = 'puppy';

  void dispose() {
    name.dispose();
    nickname.dispose();
    customDom.dispose();
    customPet.dispose();
  }

  Member toMember(int index, String fallbackName) {
    final n = name.text.trim().isEmpty ? fallbackName : name.text.trim();
    if (isDom) {
      final t = domTitle == _custom ? customDom.text.trim() : domTitle;
      return Member(
        name: n,
        role: MemberRole.handler,
        title: t.isEmpty ? 'dominant' : t,
        petName: nickname.text.trim(),
        emoji: '🌙',
        color: memberColors[index % memberColors.length],
      );
    }
    var kind = '';
    if (isPet) {
      kind = petKind == _custom ? customPet.text.trim() : petKind;
      if (kind.isEmpty) kind = 'puppy';
    }
    return Member(
      name: n,
      role: MemberRole.pet,
      title: 'sub',
      species: kind,
      petName: nickname.text.trim(),
      emoji: isPet ? '🐾' : '💜',
      color: memberColors[index % memberColors.length],
    );
  }
}

/// Configuración inicial: idioma, nombre de la dinámica y las dos primeras personas.
class SetupScreen extends StatefulWidget {
  const SetupScreen({super.key});
  @override
  State<SetupScreen> createState() => _SetupScreenState();
}

class _SetupScreenState extends State<SetupScreen> {
  final dynamicCtl = TextEditingController();
  final codeCtl = TextEditingController();
  final you = _Draft(isDom: true);
  bool joining = false;
  bool busy = false;
  String? error;
  LinkedDynamic? existing; // la cuenta ya pertenece a una dinámica (otro dispositivo)
  late String locale = _initialLocale();

  String _initialLocale() {
    final c = WidgetsBinding.instance.platformDispatcher.locale.languageCode;
    return c == 'en' ? 'en' : 'es';
  }

  @override
  void initState() {
    super.initState();
    _findExisting();
  }

  Future<void> _findExisting() async {
    try {
      final found = await context.read<DynamicsService>().myDynamic();
      if (mounted) setState(() => existing = found);
    } on DynamicsException {
      // sin conexión: se puede crear o unirse igualmente
    }
  }

  Future<void> _restore() async {
    final found = existing;
    if (found == null) return;
    final app = context.appRead;
    final sync = context.read<SyncEngine>();
    setState(() => busy = true);
    app.restoreFromDynamic(dynamicId: found.id, dynamicName: found.name, memberId: found.memberId, locale: locale);
    await sync.syncNow();
  }

  @override
  void dispose() {
    dynamicCtl.dispose();
    codeCtl.dispose();
    you.dispose();
    super.dispose();
  }

  void _setLocale(String code) {
    setState(() => locale = code);
    context.appRead.setLocale(code);
  }

  Future<void> _start() async {
    final l = context.l;
    final app = context.appRead;
    final dynamics = context.read<DynamicsService>();
    final code = codeCtl.text.trim();
    if (joining && code.isEmpty) return setState(() => error = l.joinCodeMissing);
    final me = you.toMember(0, l.setupYou);
    setState(() {
      busy = true;
      error = null;
    });
    var dynamicName = dynamicCtl.text.trim().isEmpty ? l.setupDynamicDefault : dynamicCtl.text.trim();
    String dynamicId;
    try {
      if (joining) {
        final j = await dynamics.redeemInvite(code, me.id);
        dynamicId = j.id;
        if (j.name.isNotEmpty) dynamicName = j.name;
      } else {
        dynamicId = await dynamics.createDynamic(dynamicName, me.id, me.role == MemberRole.handler ? 'handler' : 'pet');
      }
    } on DynamicsException catch (e) {
      if (mounted) {
        setState(() {
          busy = false;
          error = dynamicsFailureText(l, e.failure);
        });
      }
      return;
    }
    app.completeSetup(
      dynamicName: dynamicName,
      people: [me],
      dynamicId: dynamicId,
      // Quien se une recibe las recompensas que ya creó su pareja.
      starterRewards: joining
          ? []
          : [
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
              Text(l.setupTitle,
                  textAlign: TextAlign.center,
                  style: context.text.headlineMedium?.copyWith(fontWeight: FontWeight.w800)),
              const SizedBox(height: 8),
              Text(l.setupSubtitle, textAlign: TextAlign.center, style: context.text.bodyMedium),
              const SizedBox(height: 24),
              if (existing != null)
                Card(
                  margin: const EdgeInsets.only(bottom: 16),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(l.restoreTitle(existing!.name.isEmpty ? l.setupDynamicDefault : existing!.name),
                          style: context.text.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
                      const SizedBox(height: 6),
                      Text(l.restoreBody),
                      const SizedBox(height: 12),
                      FilledButton(onPressed: busy ? null : _restore, child: Text(l.restoreAction)),
                    ]),
                  ),
                ),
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
              const SizedBox(height: 28),
              SegmentedButton<bool>(
                showSelectedIcon: false,
                segments: [
                  ButtonSegment(value: false, label: Text(l.setupModeCreate)),
                  ButtonSegment(value: true, label: Text(l.setupModeJoin)),
                ],
                selected: {joining},
                onSelectionChanged: (v) => setState(() {
                  joining = v.first;
                  error = null;
                }),
              ),
              const SizedBox(height: 16),
              if (joining)
                TextField(
                  controller: codeCtl,
                  textCapitalization: TextCapitalization.characters,
                  decoration: InputDecoration(labelText: l.joinCodeField, helperText: l.joinCodeHelp, helperMaxLines: 2),
                )
              else
                TextField(
                  controller: dynamicCtl,
                  decoration: InputDecoration(
                      labelText: l.setupDynamicName,
                      hintText: l.setupDynamicDefault,
                      helperText: l.setupDynamicHelp,
                      helperMaxLines: 2),
                ),
              const SizedBox(height: 16),
              _PersonCard(title: l.setupYou, draft: you, onChanged: () => setState(() {})),
              const SizedBox(height: 8),
              Text(l.setupMorePeople, textAlign: TextAlign.center, style: context.text.bodySmall),
              const SizedBox(height: 4),
              Text(l.setupPrivacy, textAlign: TextAlign.center, style: context.text.bodySmall),
              const SizedBox(height: 16),
              if (error != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Text(error!, textAlign: TextAlign.center, style: TextStyle(color: context.scheme.error)),
                ),
              FilledButton(onPressed: busy ? null : _start, child: Text(l.setupStart)),
            ]),
          ),
        ),
      ),
    );
  }
}

class _PersonCard extends StatelessWidget {
  const _PersonCard({required this.title, required this.draft, required this.onChanged});
  final String title;
  final _Draft draft;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final d = draft;

    Widget question(String q) => Padding(
          padding: const EdgeInsets.only(top: 14, bottom: 6),
          child: Text(q, style: context.text.labelLarge),
        );

    Widget chips(List<String> ids, String selected, ValueChanged<String> onPick) => Wrap(spacing: 8, runSpacing: 4, children: [
          for (final id in ids)
            ChoiceChip(
                label: Text(id == _custom ? l.titleCustom : titleLabel(l, id)),
                labelStyle: context.chipLabel(selected == id),
                selected: selected == id,
                onSelected: (_) {
                  onPick(id);
                  onChanged();
                }),
        ]);

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 6),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title, style: context.text.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
          const SizedBox(height: 10),
          TextField(controller: d.name, decoration: InputDecoration(labelText: l.setupName)),
          question(l.setupAreYou),
          SegmentedButton<bool>(
            showSelectedIcon: false,
            segments: [
              ButtonSegment(value: true, label: Text(l.roleDom)),
              ButtonSegment(value: false, label: Text(l.roleSub)),
            ],
            selected: {d.isDom},
            onSelectionChanged: (s) {
              d.isDom = s.first;
              onChanged();
            },
          ),
          if (d.isDom) ...[
            question(l.setupDomTitleQ),
            chips([...domTitleIds, _custom], d.domTitle, (id) => d.domTitle = id),
            if (d.domTitle == _custom)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: TextField(controller: d.customDom, decoration: InputDecoration(labelText: l.titleCustomField)),
              ),
          ] else ...[
            question(l.setupSubKindQ),
            SegmentedButton<bool>(
              showSelectedIcon: false,
              segments: [
                ButtonSegment(value: false, label: Text(l.subOnly)),
                ButtonSegment(value: true, label: Text(l.subPet)),
              ],
              selected: {d.isPet},
              onSelectionChanged: (s) {
                d.isPet = s.first;
                onChanged();
              },
            ),
            if (d.isPet) ...[
              question(l.setupPetKindQ),
              chips([...petKindIds, _custom], d.petKind, (id) => d.petKind = id),
              if (d.petKind == _custom)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: TextField(controller: d.customPet, decoration: InputDecoration(labelText: l.titleCustomField)),
                ),
            ],
          ],
          const SizedBox(height: 12),
          TextField(controller: d.nickname, decoration: InputDecoration(labelText: l.setupNickname)),
        ]),
      ),
    );
  }
}
