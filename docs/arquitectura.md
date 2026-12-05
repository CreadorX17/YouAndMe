# Arquitectura

## Capas y carpetas

El proyecto mantiene la estructura por capa que ya existía:

```
lib/
├── main.dart
├── Models/        entidades puras (JSON a mano, sin Flutter): miembros, tareas, puntos, ajustes
├── Services/      persistencia local y PIN
├── Controllers/   AppController (ChangeNotifier): toda la lógica de negocio
├── Navigation/    go_router y shell adaptable (móvil / PC)
├── Screens/       una pantalla por archivo
├── Widgets/       piezas reutilizables (estrella, gráficas, formularios)
├── Theme/         tema pastel y extensión de tonos
└── l10n/          ARB en español e inglés + código generado
```

Reglas:

- Las pantallas **no** contienen lógica de negocio: llaman al controlador.
- El controlador no conoce widgets; devuelve `ActionError` y la pantalla lo traduce.
- Ningún texto visible está escrito a mano: todo sale de `AppLocalizations`.
- Ningún color está escrito a mano en pantallas: se lee de `ColorScheme` o de `AppTones`.

## Estado y datos

- **Estado:** `provider` + `ChangeNotifier` (un `AppController`).
- **Persistencia (fase 1):** todo en local con `shared_preferences` (un JSON versionado). Sin cuentas ni analíticas.
- **Descuentos automáticos:** `processMissed()` evalúa los días terminados una sola vez (guarda el último día evaluado),
  así que puede llamarse al abrir la app sin duplicar descuentos.

## Sincronización (fase 2)

Cada persona usa su propio dispositivo, así que hace falta un servidor: **Supabase**
(Postgres + autenticación por correo + tiempo real + reglas de acceso por fila + Storage para las imágenes),
con invitación a la pareja mediante un código. Está implementada y probada con simulaciones; falta repetir las
pruebas con dos móviles reales. El detalle del motor está en [plan-sincronizacion.md](plan-sincronizacion.md).

- Datos íntimos y pruebas en foto/vídeo: cifrado de extremo a extremo y borrado automático opcional.
- El modelo de datos actual ya usa identificadores propios (`newId()`) pensados para fusionar entre dispositivos.
- Este paso requiere crear un proyecto en Supabase; se hará con confirmación previa.

## Plataformas

- **Android e iOS:** mismo código. En iPhone se empieza con la versión web instalable (PWA); compilar nativo exige una Mac o un servicio en la nube y la cuenta de desarrollador de Apple.
- **PC:** como sitio web (Flutter web). El shell cambia a barra lateral en pantallas anchas.
