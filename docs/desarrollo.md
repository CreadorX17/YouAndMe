# Desarrollo

## Requisitos

- Flutter estable (probado con 3.44) y Dart 3.12.
- En **Windows**, activar el *Modo desarrollador* (`start ms-settings:developers`); sin él, los plugins no compilan (symlinks).

## Comandos

```powershell
flutter pub get
flutter gen-l10n          # regenera AppLocalizations tras editar los .arb
flutter analyze
flutter test
flutter run -d chrome     # versión web / PC
```

## Traducciones

- Plantilla: `lib/l10n/app_es.arb`. Inglés: `lib/l10n/app_en.arb`.
- Cada clave con parámetros declara su `@clave` con `placeholders` en la plantilla.
- Nunca escribir texto visible en el código: añadir la clave en ambos `.arb` y ejecutar `flutter gen-l10n`.

## Estructura de datos

Un único JSON versionado (`AppData`) guardado con `shared_preferences`. Si el archivo está corrupto se guarda una copia
(`..._corrupt_backup`) y se arranca limpio.
