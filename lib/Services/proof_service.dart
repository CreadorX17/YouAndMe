import 'dart:typed_data';

import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart' as sb;

import '../Controllers/app_controller.dart';
import '../Models/entities.dart';
import '../Models/util.dart';
import 'proof_crypto.dart';
import 'temp_files.dart';

/// Archivos cifrados de las pruebas en el servidor.
abstract class ProofStorage {
  /// Devuelve la ruta guardada. Lanza si no se pudo subir.
  Future<String> upload(String dynamicId, Uint8List sealed);
  Future<Uint8List> download(String path);
  Future<void> remove(String path);

  /// Borra los archivos de la dinámica que ya han caducado.
  Future<void> purge(String dynamicId);
}

class SupabaseProofStorage implements ProofStorage {
  SupabaseProofStorage(this._client);
  final sb.SupabaseClient _client;

  sb.StorageFileApi get _files => _client.storage.from('task-proofs');

  @override
  Future<String> upload(String dynamicId, Uint8List sealed) async {
    final path = '$dynamicId/${newId()}.bin';
    await _files.uploadBinary(path, sealed, fileOptions: const sb.FileOptions(contentType: 'application/octet-stream'));
    return path;
  }

  @override
  Future<Uint8List> download(String path) => _files.download(path);

  @override
  Future<void> remove(String path) async {
    try {
      await _files.remove([path]);
    } catch (_) {
      // se limpiará al caducar
    }
  }

  @override
  Future<void> purge(String dynamicId) async {
    try {
      final limit = DateTime.now().toUtc().subtract(Proof.lifetime);
      final old = [
        for (final f in await _files.list(path: dynamicId))
          if (DateTime.tryParse(f.createdAt ?? '')?.isBefore(limit) ?? false) '$dynamicId/${f.name}',
      ];
      if (old.isNotEmpty) await _files.remove(old);
    } catch (_) {
      // sin conexión: se reintenta la próxima vez
    }
  }
}

class OfflineProofStorage implements ProofStorage {
  @override
  Future<String> upload(String dynamicId, Uint8List sealed) => Future.error(StateError('offline'));
  @override
  Future<Uint8List> download(String path) => Future.error(StateError('offline'));
  @override
  Future<void> remove(String path) async {}
  @override
  Future<void> purge(String dynamicId) async {}
}

/// Todo lo que necesitan las pruebas en foto: cámara, cifrado y almacenamiento.
class ProofKit {
  ProofKit(this.storage, {ProofCrypto? crypto, Future<Uint8List?> Function()? capture})
      : crypto = crypto ?? ProofCrypto(),
        capture = capture ?? _camera;

  final ProofStorage storage;
  final ProofCrypto crypto;

  /// Hace una foto; null si se cancela. Solo cámara: no se eligen fotos de la galería.
  final Future<Uint8List?> Function() capture;

  final _published = <String>{};

  static Future<Uint8List?> _camera() async {
    final x = await ImagePicker().pickImage(source: ImageSource.camera, maxWidth: 1280, imageQuality: 80);
    if (x == null) return null;
    final bytes = await x.readAsBytes();
    await discardCapturedPhotos();
    return bytes;
  }

  /// Publica la clave pública de este dispositivo para que la pareja pueda enviarle pruebas.
  Future<void> publishKey(AppController app) async {
    final me = app.activeMember;
    if (app.settings.dynamicId.isEmpty || me == null) return;
    final identity = await crypto.identity();
    final id = '${me.id}:${identity.deviceId}';
    // una vez por sesión: si el servidor la rechazara, no se reintenta en bucle
    if (!_published.add('${app.settings.dynamicId}:$id')) return;
    app.addDeviceKey(DeviceKey(id: id, authorId: me.id, deviceId: identity.deviceId, publicKey: identity.publicKey));
  }

  /// Cifra la foto, la sube y la deja enviada como prueba. Devuelve el motivo del bloqueo o null.
  /// Lanza si no hay conexión.
  Future<ActionError?> send(AppController app, TaskItem task, DateTime day, Uint8List photo) async {
    final id = newId();
    final sealed = await crypto.seal(photo, {for (final k in app.proofRecipients()) k.deviceId: k.publicKey}, id);
    final path = await storage.upload(app.settings.dynamicId, sealed.bytes);
    final error = app.submitProof(
        task, Proof(id: id, taskId: task.id, authorId: app.activeMember!.id, path: path, keys: sealed.keys), day: day);
    if (error != null) await storage.remove(path);
    return error;
  }

  /// La foto descifrada, o null si no se puede abrir en este dispositivo.
  Future<Uint8List?> open(Proof p) async => crypto.open(await storage.download(p.path), p.keys, p.id);
}
