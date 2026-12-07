# Lanzamientos

- **Un solo release vigente.** Cada versión nueva sustituye a la anterior: se borra el release viejo (en GitHub y la carpeta `release/` del PC) y se sube el nuevo con el **mismo nombre**. Solo se abre un número nuevo (2.0, 3.0…) si hay cambios grandes y sustanciales.
- **Versión actual: 1.0** (`pubspec.yaml`: `1.0.0+3`; el número tras el `+` sube en cada compilación para que Android instale encima).
- Compilar: `flutter build apk --release --split-per-abi --obfuscate --split-debug-info=../release/v1.0/symbols`. Los símbolos se guardan fuera del repositorio.
- Archivos del release: `YouAndMe-1.0-arm64.apk` (casi todos los móviles), `YouAndMe-1.0-arm32.apk` (móviles antiguos) y `YouAndMe-1.0-x86_64.apk` (emuladores).
- El APK va firmado con la clave de depuración: sirve para instalar entre vosotros, pero no para Google Play.
- La web se publica sola en GitHub Pages con cada subida a `main` (`.github/workflows/web.yml`).
