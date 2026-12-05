import 'dart:typed_data';

import 'package:supabase_flutter/supabase_flutter.dart' as sb;

import '../Models/util.dart';

/// Máximo de una imagen de tarea (el bucket de Supabase lo exige también).
const maxTaskImageBytes = 3 * 1024 * 1024;

enum TaskImageFailure { tooBig, offline, denied }

class TaskImageException implements Exception {
  TaskImageException(this.failure);
  final TaskImageFailure failure;
}

/// Imagen elegida en el selector, aún sin subir.
class PickedImage {
  PickedImage(this.bytes, this.ext);
  final Uint8List bytes;
  final String ext; // jpg | png | webp
}

abstract class TaskImageService {
  /// Sube la imagen a la carpeta de la dinámica y devuelve la ruta que se guarda en la tarea.
  Future<String> upload(String dynamicId, PickedImage image);

  /// Dirección temporal para mostrar la imagen.
  Future<String> urlFor(String path);

  /// Borra la imagen. Si falla no pasa nada: queda un archivo huérfano.
  Future<void> remove(String path);
}

class SupabaseTaskImageService implements TaskImageService {
  SupabaseTaskImageService(this._client);
  final sb.SupabaseClient _client;

  static const _bucket = 'task-images';

  sb.StorageFileApi get _files => _client.storage.from(_bucket);

  static String _mime(String ext) => switch (ext) {
        'png' => 'image/png',
        'webp' => 'image/webp',
        _ => 'image/jpeg',
      };

  Future<T> _guard<T>(Future<T> Function() run) async {
    try {
      return await run();
    } on sb.StorageException catch (e) {
      final code = e.statusCode;
      if (code == '413') throw TaskImageException(TaskImageFailure.tooBig);
      if (code == '401' || code == '403') throw TaskImageException(TaskImageFailure.denied);
      throw TaskImageException(TaskImageFailure.offline);
    } on TaskImageException {
      rethrow;
    } catch (_) {
      throw TaskImageException(TaskImageFailure.offline);
    }
  }

  @override
  Future<String> upload(String dynamicId, PickedImage image) => _guard(() async {
        if (image.bytes.length > maxTaskImageBytes) throw TaskImageException(TaskImageFailure.tooBig);
        final path = '$dynamicId/${newId()}.${image.ext}';
        await _files.uploadBinary(path, image.bytes, fileOptions: sb.FileOptions(contentType: _mime(image.ext)));
        return path;
      });

  @override
  Future<String> urlFor(String path) => _guard(() => _files.createSignedUrl(path, 3600));

  @override
  Future<void> remove(String path) async {
    try {
      await _files.remove([path]);
    } catch (_) {
      // best effort
    }
  }
}

/// Sin conexión al servidor (pruebas y arranque sin Supabase): nada se sube ni se muestra.
class OfflineTaskImageService implements TaskImageService {
  @override
  Future<String> upload(String dynamicId, PickedImage image) => Future.error(TaskImageException(TaskImageFailure.offline));
  @override
  Future<String> urlFor(String path) => Future.error(TaskImageException(TaskImageFailure.offline));
  @override
  Future<void> remove(String path) async {}
}
