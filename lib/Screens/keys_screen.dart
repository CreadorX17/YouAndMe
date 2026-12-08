import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../Models/entities.dart';
import '../Services/proof_crypto.dart';
import '../Services/proof_service.dart';
import '../Theme/app_theme.dart';
import '../Widgets/app_scope.dart';
import '../Widgets/narrow.dart';
import '../l10n/l10n_x.dart';

/// Comparar en persona el código de cada móvil: así se sabe que las fotos se cifran
/// para el teléfono de la pareja y no para una clave colada por el camino.
class KeysScreen extends StatefulWidget {
  const KeysScreen({super.key});
  @override
  State<KeysScreen> createState() => _KeysScreenState();
}

class _KeysScreenState extends State<KeysScreen> {
  late final Future<DeviceIdentity> _me = context.read<ProofKit>().crypto.identity();

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final app = context.app;
    return Scaffold(
      appBar: AppBar(title: Text(l.keysTitle)),
      body: Narrow(
        child: FutureBuilder<DeviceIdentity>(
          future: _me,
          builder: (context, snapshot) {
            final me = snapshot.data;
            if (me == null) return const Center(child: CircularProgressIndicator());
            // Un mismo móvil puede figurar con varios perfiles: cuenta una sola vez.
            final others = <String, DeviceKey>{
              for (final k in app.data.deviceKeys)
                if (k.publicKey != me.publicKey) k.publicKey: k,
            }.values.toList();
            return Builder(builder: (context) => ListView(padding: pagePad(context, h: 16, top: 16, bottom: 24), children: [
              Text(l.keysHint),
              const SizedBox(height: 12),
              _KeyCard(title: l.keysThisPhone, publicKey: me.publicKey),
              if (others.isEmpty)
                Padding(padding: const EdgeInsets.all(16), child: Text(l.keysNone, textAlign: TextAlign.center)),
              for (final k in others) _OtherKey(k),
            ]));
          },
        ),
      ),
    );
  }
}

class _OtherKey extends StatelessWidget {
  const _OtherKey(this.deviceKey);
  final DeviceKey deviceKey;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final app = context.app;
    final mine = deviceKey.authorId == app.activeMember?.id;
    final verified = app.settings.trustedKeys.contains(deviceKey.publicKey);
    return _KeyCard(
      title: mine ? l.keysMyOther : l.keysOf(app.memberById(deviceKey.authorId)?.name ?? '?'),
      publicKey: deviceKey.publicKey,
      status: verified ? l.keysVerified : l.keysUnverified,
      verified: verified,
      actions: [
        // El servidor solo deja borrar las claves propias.
        if (mine) TextButton(onPressed: () => app.removeDeviceKey(deviceKey), child: Text(l.keysRemoveDevice)),
        if (verified)
          TextButton(onPressed: () => app.setKeyTrusted(deviceKey.publicKey, false), child: Text(l.keysUnverify))
        else
          FilledButton(onPressed: () => app.setKeyTrusted(deviceKey.publicKey, true), child: Text(l.keysMatch)),
      ],
    );
  }
}

class _KeyCard extends StatelessWidget {
  const _KeyCard({required this.title, required this.publicKey, this.status, this.verified = false, this.actions = const []});
  final String title;
  final String publicKey;
  final String? status;
  final bool verified;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title, style: context.text.titleMedium),
          const SizedBox(height: 8),
          FutureBuilder<String>(
            future: securityCode(publicKey),
            builder: (_, s) => Text(s.data ?? '…',
                style: context.text.titleLarge?.copyWith(fontFeatures: const [FontFeature.tabularFigures()])),
          ),
          if (status != null) ...[
            const SizedBox(height: 8),
            Row(mainAxisSize: MainAxisSize.min, children: [
              Icon(verified ? Icons.verified_user_rounded : Icons.help_outline_rounded, size: 18),
              const SizedBox(width: 6),
              Flexible(child: Text(status!)),
            ]),
          ],
          if (actions.isNotEmpty) ...[
            const SizedBox(height: 8),
            Align(alignment: Alignment.centerRight, child: Wrap(spacing: 8, runSpacing: 4, children: actions)),
          ],
        ]),
      ),
    );
  }
}
