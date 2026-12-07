import 'dart:io';

/// La cámara deja copias de la foto en la carpeta temporal de la app: se borran en cuanto se leen.
Future<void> discardCapturedPhotos() async {
  if (!Platform.isAndroid && !Platform.isIOS) return;
  try {
    await for (final f in Directory.systemTemp.list(recursive: true, followLinks: false)) {
      final p = f.path.toLowerCase();
      if (f is File && (p.endsWith('.jpg') || p.endsWith('.jpeg') || p.endsWith('.png'))) await f.delete();
    }
  } catch (_) {
    // si no se puede, el sistema limpia la caché por su cuenta
  }
}
