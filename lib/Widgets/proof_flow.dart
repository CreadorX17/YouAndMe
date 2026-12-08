import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../Models/entities.dart';
import '../Services/proof_service.dart';
import '../l10n/l10n_x.dart';
import 'app_scope.dart';
import 'form_sheet.dart';

/// Hacer la foto, confirmarla y enviarla cifrada.
Future<void> sendProof(BuildContext context, TaskItem task, DateTime day) async {
  final l = context.l;
  final app = context.appRead;
  final kit = context.read<ProofKit>();
  final blocked = app.blocked();
  if (blocked != null) return context.showError(blocked);
  if (!app.partnerCanReceiveProof) return toast(context, l.proofNoRecipient);

  final Uint8List? photo;
  try {
    photo = await app.keepUnlocked(kit.capture);
  } catch (_) {
    if (context.mounted) toast(context, l.proofCameraError);
    return;
  }
  if (photo == null || !context.mounted) return;

  final bytes = photo;
  final unverified = app.settings.trustedKeys.isNotEmpty && app.hasUnverifiedRecipient((await kit.crypto.identity()).publicKey);
  if (!context.mounted) return;
  final ok = await showDialog<bool>(
    context: context,
    builder: (dialog) => AlertDialog(
      title: Text(l.proofSendTitle),
      content: SizedBox(
        width: 420,
        child: SingleChildScrollView(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.memory(bytes,
                  height: 260, fit: BoxFit.contain, errorBuilder: (_, _, _) => const Icon(Icons.image_rounded, size: 80)),
            ),
            const SizedBox(height: 12),
            Text(l.proofPrivacyNote),
            if (unverified) ...[
              const SizedBox(height: 12),
              Text(l.keysWarning,
                  style: TextStyle(color: Theme.of(dialog).colorScheme.error, fontWeight: FontWeight.w700)),
            ],
          ]),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(dialog, false), child: Text(l.cancel)),
        FilledButton(onPressed: () => Navigator.pop(dialog, true), child: Text(l.proofSend)),
      ],
    ),
  );
  MemoryImage(bytes).evict();
  if (ok != true || !context.mounted) return;

  // La fila de la tarea puede reconstruirse mientras se envía: se usa el navegador, que sigue vivo.
  final navigator = Navigator.of(context, rootNavigator: true);
  showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (_) => PopScope(
      canPop: false,
      child: AlertDialog(
        content: Row(children: [
          const SizedBox.square(dimension: 24, child: CircularProgressIndicator(strokeWidth: 3)),
          const SizedBox(width: 16),
          Expanded(child: Text(l.proofSending)),
        ]),
      ),
    ),
  );
  var message = l.proofSent;
  var failed = false;
  try {
    failed = await kit.send(app, task, day, bytes) != null;
  } catch (_) {
    message = l.proofSendError;
  }
  navigator.pop();
  if (failed) message = l.proofSendError;
  if (navigator.mounted) toast(navigator.context, message);
}

/// Ver una prueba. La foto solo vive en memoria mientras se mira.
Future<void> showProof(BuildContext context, Proof proof, String title) async {
  final l = context.l;
  final app = context.appRead;
  final kit = context.read<ProofKit>();
  final mine = proof.authorId == app.activeMember?.id;
  final photo = kit.open(proof);
  Uint8List? shown;
  final delete = await showDialog<bool>(
    context: context,
    builder: (dialog) => AlertDialog(
      title: Text(title),
      content: SizedBox(
        width: 420,
        height: 420,
        child: FutureBuilder<Uint8List?>(
          future: photo,
          builder: (_, s) {
            if (s.hasError) return Center(child: Text(l.proofLoadError, textAlign: TextAlign.center));
            if (s.connectionState != ConnectionState.done) return const Center(child: CircularProgressIndicator());
            shown = s.data;
            if (shown == null) return Center(child: Text(l.proofNotForDevice, textAlign: TextAlign.center));
            return InteractiveViewer(
              child: Image.memory(shown!, fit: BoxFit.contain, errorBuilder: (_, _, _) => Center(child: Text(l.proofLoadError))),
            );
          },
        ),
      ),
      actions: [
        if (mine) TextButton(onPressed: () => Navigator.pop(dialog, true), child: Text(l.proofDelete)),
        TextButton(onPressed: () => Navigator.pop(dialog, false), child: Text(l.proofClose)),
      ],
    ),
  );
  if (shown != null) MemoryImage(shown!).evict();
  if (delete == true) {
    app.deleteProof(proof);
    await kit.storage.remove(proof.path);
  }
}
