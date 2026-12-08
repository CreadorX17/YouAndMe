# YouAndMe

App móvil para parejas y grupos que viven una dinámica BDSM, pensada para el **petplay**: tareas, puntos, premios, entrenamiento, seguridad y consentimiento en un solo sitio, con cada persona en su propio móvil y todo sincronizado.

- **Dos roles:** Dom / Handler y sub / pet. Cada rol ve y puede hacer cosas distintas.
- **Moneda propia:** los *Good puppy points* (GPP).
- **Bilingüe:** español e inglés.
- **Tema pastel lila personalizable**, claro u oscuro, con una tipografía pixel opcional.
- **Android, web y PC** desde el mismo código. iPhone llegará como PWA.
- **Solo para personas adultas.** La app pide confirmar la mayoría de edad al crear la cuenta.

> Estado: uso personal en pruebas (versión 2.0). Las novedades están en [`docs/novedades-2.0.md`](docs/novedades-2.0.md).

## Qué incluye

| Área | Qué se puede hacer |
|---|---|
| **Inicio** | Resumen del día, saldo de puntos y tareas pendientes. |
| **Tareas** | Obligatorias o extra, diarias, semanales, mensuales o de una sola vez. Con descuento automático si no se cumplen, aprobación opcional, propuestas de quien obedece e **imagen** en cada tarea. |
| **Puntos** | Se ganan con tareas y se gastan en premios. El Dom también puede subir o bajar puntos a mano, con motivo. Historial completo. |
| **Recompensas** | Premios con coste, ideas y sugerencias de quien obedece. |
| **Entrenamiento** | Comandos y seguimiento. |
| **Resumen** | Saldo en el tiempo, cumplimiento, dónde se ganan los puntos y un **calendario de ánimo** coloreado por los check-in. |
| **Check-in** | Ánimo, energía, estado mental y necesidades de cada día. |
| **Diario** | Notas compartidas o privadas; se pueden editar y volver privadas. |
| **Consentimiento y seguridad** | Temas con respuesta de cada persona, palabras de seguridad y un semáforo de pausa que frena el juego al instante. |
| **Chat** | Mensajes entre quienes forman la dinámica y órdenes con hora límite. |
| **Pruebas en foto** | Cifradas de extremo a extremo, con verificación de claves en persona. |
| **Avisos y widgets** | Avisos sin contenido y nueve widgets de pantalla de inicio (Android). |
| **Más** | Consecuencias, normas, escenas, accesorios, calendario y perfiles. |
| **Ajustes** | Idioma, tema, tipografía, bloqueo con PIN, invitar a tu pareja, copia de seguridad y borrar la cuenta. |

## Cómo funciona la dinámica

1. Cada persona **crea su propia cuenta** (correo y contraseña, o Google) y confirma el correo.
2. Una de las dos **crea la dinámica** y genera un **código de invitación** en *Ajustes → Invitar a tu pareja*. Sirve una vez y caduca a las 48 horas.
3. La otra crea su cuenta, elige *«Unirme con un código»* y lo escribe.
4. Desde ese momento comparten tareas, puntos, premios y el resto. Los cambios viajan al otro móvil en segundos y la app funciona sin conexión: lo pendiente se envía al volver.

Las notas privadas del diario solo las ve quien las escribe, y el servidor lo garantiza, no solo la app.

## Tecnología

- **Flutter 3.44** / Dart 3.12, Material 3.
- **Estado:** `provider` con `ChangeNotifier` (`AppController`, `AuthController`, `SyncEngine`).
- **Navegación:** `go_router`, con barra inferior en móvil y barra lateral desde 840 px.
- **Traducciones:** `gen-l10n` con archivos `.arb`.
- **Datos locales:** `shared_preferences`.
- **Servidor:** [Supabase](https://supabase.com) (Auth, Postgres con seguridad por filas, Realtime y Storage).
- **Imágenes:** `image_picker`, reducidas a 1280 px y hasta 3 MB, en un bucket privado.

### Sincronización

Cada dato (tarea, premio, nota…) es un registro en la tabla `records`. El motor de sincronización (`lib/Services/sync_engine.dart`) hace una **fusión de tres vías por registro**: si solo cambió en el servidor, lo adopta; si solo cambió aquí, lo envía; si cambió en los dos, gana lo local. Los borrados viajan como «tumbas». Escucha cambios en vivo y hace una consulta de seguridad cada 60 s. Los detalles están en [`docs/plan-sincronizacion.md`](docs/plan-sincronizacion.md).

## Estructura

```
lib/
  Controllers/   AppController (reglas y datos) y AuthController
  Models/        entidades, datos de la app y presets
  Services/      auth, dinámicas, sincronización, imágenes y almacenamiento local
  Screens/       una pantalla por archivo
  Widgets/       formularios, gráficas, calendario de ánimo, imagen de tarea…
  Navigation/    rutas y estructura adaptable
  Theme/         tema pastel y tonos de apoyo
  l10n/          traducciones (es/en)
supabase/
  migrations/    esquema, funciones y reglas de seguridad
  tests/         comprobaciones SQL de las reglas
docs/            producto, arquitectura, diseño, seguridad y hoja de ruta
test/            pruebas de lógica, de pantallas y de sincronización
```

## Ejecutar en local

Requisitos: Flutter estable (probado con 3.44). En **Windows** hay que activar el *Modo desarrollador* (`start ms-settings:developers`), o los plugins no compilan.

```powershell
flutter pub get
flutter gen-l10n          # tras editar los .arb
flutter analyze
flutter test
flutter run -d chrome     # web / PC
```

Si `flutter run -d edge` falla con un error de websocket, usa `flutter run -d web-server` y abre la dirección en el navegador.

## Preparar un Supabase propio

La app trae los datos públicos de un proyecto en [`lib/Services/supabase_config.dart`](lib/Services/supabase_config.dart). La clave que hay ahí es la *publishable*, pensada para ir en la app: la seguridad real la ponen las reglas de las tablas, no la clave. Para usar tu propio proyecto:

1. Crea un proyecto en Supabase y sustituye `url` y `publishableKey` en ese archivo.
2. Aplica las migraciones de `supabase/migrations/` **en orden** (crean las tablas, las funciones `create_dynamic`, `create_invite`, `redeem_invite` y `delete_my_account`, la seguridad por filas y el bucket `task-images`).
3. En *Authentication → Sign In / Providers*, deja el correo activado con **Confirm email** y pon **Minimum password length** en 8, igual que la app. Google es opcional. (*Prevent use of leaked passwords* solo existe en el plan Pro.)
4. En *Authentication → URL Configuration*, añade `io.supabase.youandme://login-callback/` a *Redirect URLs*. Sin esa línea, el enlace del correo no abre la app en el móvil.
5. Cuando publiques la versión web, cambia el *Site URL* por su dirección real.

Las reglas se pueden comprobar con los scripts de `supabase/tests/`.

## Generar el APK de Android

```powershell
flutter build apk --release --split-per-abi --obfuscate --split-debug-info=../release/symbols
```

Genera un APK por arquitectura (el de `arm64-v8a` sirve para casi todos los móviles actuales). Guarda la carpeta `symbols/` junto a cada versión: sirve para descifrar los errores del código ofuscado. La firma y el resto del proceso están en [`docs/lanzamientos.md`](docs/lanzamientos.md).

## Privacidad y seguridad

- Cada dinámica es privada: solo sus miembros pueden leer o escribir sus datos (seguridad por filas en Postgres).
- Las notas privadas del diario no las puede leer nadie más, ni siquiera la otra persona de la dinámica.
- Las imágenes viven en un bucket privado, por carpeta de dinámica, y se muestran con direcciones temporales.
- Se puede exportar una copia de los datos y borrar la cuenta desde *Ajustes*. Al borrar, la dinámica sigue con la otra persona; si estabas sola, se elimina.
- Más en [`docs/seguridad-y-consentimiento.md`](docs/seguridad-y-consentimiento.md).

## Documentación

Todo está en [`docs/`](docs/README.md): [producto](docs/producto.md), [arquitectura](docs/arquitectura.md), [diseño](docs/diseno.md), [hoja de ruta](docs/hoja-de-ruta.md), [plan de sincronización](docs/plan-sincronizacion.md), [desarrollo](docs/desarrollo.md) y [flujo de trabajo con git](docs/flujo-de-trabajo-git.md).

## Cómo se trabaja

Ramas pequeñas por tema, commits pequeños con prefijo (`feat:`, `fix:`, `test:`, `docs:`, `chore:`), fusión con `--no-ff` en `main` y nada se sube sin revisar. Detalle en [`docs/flujo-de-trabajo-git.md`](docs/flujo-de-trabajo-git.md).

## Qué falta

- Avisos en web y iPhone.
- Pruebas en vídeo.
- Política de privacidad.
- Perfil de mascota con dibujos.

## Licencias

- Proyecto personal, sin licencia de uso abierta: todos los derechos reservados.
- La tipografía **PKMN RBYGSC** (opción «Pixel (retro)») tiene licencia *FontStruct Non-Commercial*: vale para uso personal, pero hay que quitarla o pedir permiso a su autor antes de publicar la app en una tienda. Detalles en [`docs/fuentes.md`](docs/fuentes.md).
