# Lanzamientos

- **Un solo release vigente.** Cada versión nueva sustituye a la anterior: se borra el release viejo (en GitHub y la carpeta `release/` del PC) y se sube el nuevo con el **mismo nombre**. Solo se abre un número nuevo (2.0, 3.0…) si hay cambios grandes y sustanciales.
- **Versión actual: 2.0** (`pubspec.yaml`: `2.0.0+19`; el número tras el `+` sube en cada compilación para que Android instale encima).
- Compilar: `flutter build apk --release --split-per-abi --obfuscate --split-debug-info=../release/v2.0/symbols`. Los símbolos se guardan fuera del repositorio.
- Archivos del release: `YouAndMe-2.0-arm64.apk` (casi todos los móviles), `YouAndMe-2.0-arm32.apk` (móviles antiguos) y `YouAndMe-2.0-x86_64.apk` (emuladores).
- El APK va firmado con la clave propia de YouAndMe (desde `1.0.0+8`; las notas de cada versión están en `docs/novedades-*.md`). La clave y su contraseña están en la carpeta `firma/`, junto a este proyecto pero fuera del repositorio; `android/key.properties` apunta a ella. **Guarda una copia fuera del PC**: sin ella no se puede actualizar la app instalada.
- Sin `android/key.properties` se firma con la clave de depuración, y ese APK no se instala encima del oficial.
- Al pasar de una compilación anterior a la `+8` hay que desinstalar una vez la app.
- La web se publica sola en GitHub Pages con cada subida a `main` (`.github/workflows/web.yml`).
