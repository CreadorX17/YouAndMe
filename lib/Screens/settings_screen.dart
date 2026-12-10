import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../Widgets/narrow.dart';

import 'package:provider/provider.dart';

import '../Controllers/auth_controller.dart';
import '../Models/presets.dart';
import '../Services/biometric_service.dart';
import '../Services/dynamics_service.dart';
import '../Services/push_service.dart';
import '../Services/sync_engine.dart';
import '../Theme/app_theme.dart';
import '../Widgets/app_scope.dart';
import '../Widgets/form_sheet.dart';
import '../Widgets/pin_pad.dart';
import '../l10n/app_localizations.dart';
import '../l10n/l10n_x.dart';
import 'keys_screen.dart';
import 'reminders_settings.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  String _paletteName(AppLocalizations l, String id) => switch (id) {
        'lavender' => l.palette_lavender,
        'rose' => l.palette_rose,
        'mint' => l.palette_mint,
        'peach' => l.palette_peach,
        'sky' => l.palette_sky,
        _ => l.palette_butter,
      };

  Future<void> _signOut(BuildContext context) async {
    final auth = context.read<AuthController>();
    // sin sesión no se podría dar de baja el dispositivo
    if (context.appRead.settings.push) await context.read<PushService>().disable();
    await auth.signOut();
  }

  Future<void> _setPush(BuildContext context, bool on) async {
    final app = context.appRead;
    final push = context.read<PushService>();
    final l = context.l;
    if (!on) {
      app.settings.push = false;
      app.commit();
      return push.disable();
    }
    final locale = app.localeCode ?? Localizations.localeOf(context).languageCode;
    if (!await push.enable(app.settings.dynamicId, locale)) {
      if (context.mounted) toast(context, l.pushFailed);
      return;
    }
    app.settings.push = true;
    app.commit();
  }

  String _myRole(BuildContext context) => context.appRead.activeIsHandler ? 'handler' : 'pet';

  Future<void> _run(BuildContext context, Future<void> Function() action) async {
    final l = context.l;
    try {
      await action();
    } on DynamicsException catch (e) {
      if (context.mounted) toast(context, dynamicsFailureText(l, e.failure));
    }
  }

  Future<void> _link(BuildContext context) => _run(context, () async {
        final app = context.appRead;
        final me = app.activeMember;
        if (me == null) return;
        final id = await context.read<DynamicsService>().createDynamic(app.settings.dynamicName, me.id, _myRole(context));
        app.linkDynamic(id);
      });

  Future<void> _invite(BuildContext context) async {
    final l = context.l;
    final mine = _myRole(context);
    final r = await showFormSheet(context, title: l.inviteTitle, saveLabel: l.inviteCreate, fields: [
      FieldSpec('role', l.inviteRoleQ, FieldKind.choice,
          initial: mine == 'handler' ? 'pet' : 'handler',
          options: [Opt('handler', l.roleDom), Opt('pet', l.roleSub)]),
    ]);
    if (r == null || !context.mounted) return;
    final app = context.appRead;
    final service = context.read<DynamicsService>();
    await _run(context, () async {
      final code = await service.createInvite(app.settings.dynamicId, r['role'] as String);
      if (!context.mounted) return;
      await showDialog<void>(
        context: context,
        builder: (c) => AlertDialog(
          title: Text(l.inviteCodeTitle),
          content: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            SelectableText(code,
                style: Theme.of(c).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w800, letterSpacing: 4)),
            const SizedBox(height: 12),
            Text(l.inviteCodeBody),
          ]),
          actions: [
            TextButton(
              onPressed: () async {
                await Clipboard.setData(ClipboardData(text: code));
                if (c.mounted) toast(c, l.codeCopied);
              },
              child: Text(l.copyCode),
            ),
            FilledButton(onPressed: () => Navigator.pop(c), child: Text(l.close)),
          ],
        ),
      );
    });
  }

  /// Las pantallas probadas sueltas no traen el servicio: se tratan como sin avisos.
  bool _pushAvailable(BuildContext context) => context.read<PushService?>()?.available ?? false;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final app = context.app;
    final s = app.settings;
    Widget title(String t) => Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
          child: Text(t, style: context.text.titleSmall?.copyWith(fontWeight: FontWeight.w800, color: context.tones.accentText)),
        );

    return Scaffold(
      appBar: AppBar(title: Text(l.settingsTitle)),
      body: ListView(padding: pagePad(context, bottom: 24), children: [
        title(l.accountTitle),
        ListTile(
          leading: const Icon(Icons.account_circle_outlined),
          title: Text(l.signedInAs(context.watch<AuthController>().email ?? '')),
          trailing: TextButton(onPressed: () => _signOut(context), child: Text(l.signOut)),
        ),
        title(l.dynamicSection),
        if (s.dynamicId.isEmpty)
          ListTile(
            leading: const Icon(Icons.link_rounded),
            title: Text(l.linkTitle),
            subtitle: Text(l.linkSubtitle),
            onTap: () => _link(context),
          )
        else ...[
          ListTile(
            leading: const Icon(Icons.cloud_done_outlined),
            title: Text(l.dynamicLinked),
          ),
          _SyncTile(),
          if (_pushAvailable(context))
            SwitchListTile(
              secondary: const Icon(Icons.notifications_outlined),
              title: Text(l.pushTitle),
              subtitle: Text(l.pushSubtitle),
              value: s.push,
              onChanged: (v) => _setPush(context, v),
            ),
          ListTile(
            leading: const Icon(Icons.person_add_alt_1_rounded),
            title: Text(l.inviteTitle),
            subtitle: Text(l.inviteSubtitle),
            onTap: () => _invite(context),
          ),
        ],
        ...reminderSettings(context),
        title(l.language),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: SegmentedButton<String>(
            segments: [
              ButtonSegment(value: 'es', label: Text(l.langEs)),
              ButtonSegment(value: 'en', label: Text(l.langEn)),
            ],
            selected: {s.locale.isEmpty ? Localizations.localeOf(context).languageCode : s.locale},
            onSelectionChanged: (v) => app.setLocale(v.first),
          ),
        ),
        title(l.appearance),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Text(l.paletteTitle, style: context.text.bodySmall),
        ),
        Padding(
          padding: const EdgeInsets.all(16),
          child: Wrap(spacing: 12, runSpacing: 12, children: [
            for (final p in palettes)
              Semantics(
                button: true,
                selected: s.seed == p.seed,
                label: _paletteName(l, p.id),
                child: InkResponse(
                  onTap: () => app.setSeed(p.seed),
                  child: Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: Color(p.seed),
                      shape: BoxShape.circle,
                      border: Border.all(color: s.seed == p.seed ? context.scheme.onSurface : Colors.transparent, width: 3),
                    ),
                    child: s.seed == p.seed ? Icon(Icons.check_rounded, color: context.scheme.onPrimary) : null,
                  ),
                ),
              ),
          ]),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
          child: Text(l.themeMode, style: context.text.bodySmall),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: SegmentedButton<String>(
            segments: [
              ButtonSegment(value: 'system', label: Text(l.themeSystem)),
              ButtonSegment(value: 'light', label: Text(l.themeLight)),
              ButtonSegment(value: 'dark', label: Text(l.themeDark)),
            ],
            selected: {s.themeMode},
            onSelectionChanged: (v) => app.setThemeMode(v.first),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
          child: Text(l.fontTitle, style: context.text.bodySmall),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: SegmentedButton<String>(
            segments: [
              ButtonSegment(value: 'default', label: Text(l.fontDefault)),
              ButtonSegment(value: 'pixel', label: Text(l.fontPixel)),
            ],
            selected: {s.fontStyle},
            onSelectionChanged: (v) => app.setFontStyle(v.first),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 6, 20, 0),
          child: Text(l.fontPixelNote, style: context.text.bodySmall),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
          child: Text(l.textSizeTitle, style: context.text.bodySmall),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: SegmentedButton<String>(
            showSelectedIcon: false,
            segments: [
              ButtonSegment(value: 'normal', label: Text(l.textSizeNormal)),
              ButtonSegment(value: 'large', label: Text(l.textSizeLarge)),
              ButtonSegment(value: 'xlarge', label: Text(l.textSizeXLarge)),
            ],
            selected: {s.textSize},
            onSelectionChanged: (v) => app.setTextSize(v.first),
          ),
        ),
        title(l.security),
        ListTile(
          leading: const Icon(Icons.lock_outline_rounded),
          title: Text(l.pinTitle),
          subtitle: Text(s.pinHash == null ? l.pinOff : l.pinOn),
          trailing: s.pinHash == null ? null : TextButton(onPressed: () => app.setPin(null), child: Text(l.pinRemove)),
          onTap: () => _setPin(context),
        ),
        const _BiometricTile(),
        if (s.dynamicId.isNotEmpty)
          ListTile(
            leading: const Icon(Icons.verified_user_outlined),
            title: Text(l.keysTitle),
            subtitle: Text(l.keysTileHint),
            onTap: () => Navigator.push(context, MaterialPageRoute<void>(builder: (_) => const KeysScreen())),
          ),
        ListTile(
          leading: const Icon(Icons.record_voice_over_outlined),
          title: Text('${l.safewordRed} / ${l.safewordYellow}'),
          subtitle: Text('${s.safeword} · ${s.safewordYellow}'),
          onTap: () => _safewords(context),
        ),
        title(l.vocabulary),
        ListTile(
          leading: const Icon(Icons.edit_note_rounded),
          title: Text(l.vocabulary),
          subtitle: Text(l.vocabularyHint),
          onTap: () => _vocabulary(context),
        ),
        title(l.data),
        ListTile(
          leading: const Icon(Icons.copy_rounded),
          title: Text(l.exportData),
          subtitle: Text(l.exportHint),
          onTap: () async {
            await Clipboard.setData(ClipboardData(text: app.exportJson()));
            if (context.mounted) toast(context, l.copied);
          },
        ),
        title(l.dangerZone),
        ListTile(
          leading: Icon(Icons.delete_forever_outlined, color: context.scheme.error),
          title: Text(l.deleteAccountTitle, style: TextStyle(color: context.scheme.error)),
          subtitle: Text(l.deleteAccountHint),
          onTap: () => _deleteAccount(context),
        ),
        const SizedBox(height: 24),
      ]),
    );
  }

  Future<void> _deleteAccount(BuildContext context) async {
    final l = context.l;
    final auth = context.read<AuthController>();
    final app = context.appRead;
    final email = auth.email ?? '';
    final ok = await showDialog<bool>(context: context, builder: (_) => _DeleteAccountDialog(email: email));
    if (ok != true) return;
    if (await auth.deleteAccount()) {
      await app.wipeAll();
    } else if (context.mounted) {
      toast(context, auth.error == null ? l.errUnknown : authFailureText(l, auth.error!));
    }
  }

  Future<void> _setPin(BuildContext context) async {
    final l = context.l;
    final app = context.appRead;
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (ctx) => Padding(
        padding: const EdgeInsets.only(bottom: 24),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Text(l.pinSetTitle, style: Theme.of(ctx).textTheme.titleMedium),
          const SizedBox(height: 12),
          PinPad(onSubmit: (pin) {
            app.setPin(pin);
            Navigator.pop(ctx);
          }),
        ]),
      ),
    );
  }

  Future<void> _safewords(BuildContext context) async {
    final l = context.l;
    final app = context.appRead;
    final r = await showFormSheet(context, title: l.safewordRed, fields: [
      FieldSpec('red', l.safewordRed, FieldKind.text, initial: app.settings.safeword),
      FieldSpec('yellow', l.safewordYellow, FieldKind.text, initial: app.settings.safewordYellow),
    ]);
    if (r != null) app.setSafewords(red: r['red'] as String, yellow: r['yellow'] as String);
  }

  Future<void> _vocabulary(BuildContext context) async {
    final l = context.l;
    final app = context.appRead;
    final t = app.settings.terms;
    final r = await showFormSheet(context, title: l.vocabulary, fields: [
      FieldSpec('dyn', l.dynamicNameLabel, FieldKind.text, initial: app.settings.dynamicName),
      FieldSpec('points', l.pointsLabel, FieldKind.text, initial: t['points'], hint: l.pointsAbbr),
      FieldSpec('handler', l.handlerLabel, FieldKind.text, initial: t['handler'], hint: l.roleHandler),
      FieldSpec('pet', l.petLabel, FieldKind.text, initial: t['pet'], hint: l.rolePet),
    ]);
    if (r == null) return;
    app.rename(
        dynamicName: r['dyn'] as String,
        points: r['points'] as String,
        handler: r['handler'] as String,
        pet: r['pet'] as String);
  }
}

class _SyncTile extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final sync = context.watch<SyncEngine>();
    final text = switch (sync.status) {
      SyncStatus.disabled => l.syncDisabled,
      SyncStatus.idle => l.syncIdle,
      SyncStatus.syncing => l.syncSyncing,
      SyncStatus.offline => l.syncOffline,
      SyncStatus.error => l.syncError,
    };
    final last = sync.lastSyncedAt;
    final lines = [
      if (sync.live && sync.status != SyncStatus.offline) l.syncLive,
      if (last != null && sync.status == SyncStatus.idle) l.syncLast(TimeOfDay.fromDateTime(last).format(context)),
      if (sync.rejectedCount > 0) l.syncRejected(sync.rejectedCount),
    ];
    final bad = sync.status == SyncStatus.offline || sync.status == SyncStatus.error;
    return ListTile(
      leading: Icon(bad ? Icons.cloud_off_outlined : Icons.cloud_sync_outlined),
      title: Text(l.syncTitle),
      subtitle: Text([text, ...lines].join(' · ')),
      trailing: TextButton(
        onPressed: sync.status == SyncStatus.syncing ? null : sync.syncNow,
        child: Text(l.syncNow),
      ),
    );
  }
}

/// Pide escribir el correo de la cuenta antes de permitir el borrado definitivo.
class _DeleteAccountDialog extends StatefulWidget {
  const _DeleteAccountDialog({required this.email});
  final String email;
  @override
  State<_DeleteAccountDialog> createState() => _DeleteAccountDialogState();
}

class _DeleteAccountDialogState extends State<_DeleteAccountDialog> {
  final typed = TextEditingController();

  @override
  void dispose() {
    typed.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final scheme = Theme.of(context).colorScheme;
    final matches = widget.email.isNotEmpty && typed.text.trim().toLowerCase() == widget.email.toLowerCase();
    return AlertDialog(
      title: Text(l.deleteAccountTitle),
      content: SingleChildScrollView(
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(l.deleteAccountBody),
          const SizedBox(height: 12),
          Text(l.deleteAccountType(widget.email), style: Theme.of(context).textTheme.bodySmall),
          const SizedBox(height: 8),
          TextField(
            controller: typed,
            keyboardType: TextInputType.emailAddress,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(labelText: l.emailField),
          ),
        ]),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context, false), child: Text(l.cancel)),
        FilledButton(
          style: FilledButton.styleFrom(backgroundColor: scheme.error, foregroundColor: scheme.onError),
          onPressed: matches ? () => Navigator.pop(context, true) : null,
          child: Text(l.deleteAccountAction),
        ),
      ],
    );
  }
}

/// Pedir huella o rostro al abrir. Solo aparece en móviles con sensor.
class _BiometricTile extends StatefulWidget {
  const _BiometricTile();
  @override
  State<_BiometricTile> createState() => _BiometricTileState();
}

class _BiometricTileState extends State<_BiometricTile> {
  late final Future<bool> _supported = context.read<BiometricService?>()?.supported() ?? Future.value(false);

  Future<void> _toggle(bool on) async {
    final app = context.appRead;
    if (!on) return app.setBiometric(false);
    final l = context.l;
    final bio = context.read<BiometricService>();
    if (!await bio.enrolled()) {
      if (mounted) toast(context, l.biometricNotSet);
      return;
    }
    // Se comprueba antes de activarlo, para no dejar a nadie fuera.
    if (await bio.authenticate(l.biometricReason, biometricOnly: true)) app.setBiometric(true);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final on = context.app.settings.biometric;
    return FutureBuilder<bool>(
      future: _supported,
      builder: (_, s) => s.data != true && !on
          ? const SizedBox.shrink()
          : SwitchListTile(
              secondary: const Icon(Icons.fingerprint_rounded),
              title: Text(l.biometricTitle),
              subtitle: Text(l.biometricHint),
              value: on,
              onChanged: _toggle,
            ),
    );
  }
}
