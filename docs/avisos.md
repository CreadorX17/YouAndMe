# Avisos (notificaciones)

Android, con Firebase Cloud Messaging. Se activan en cada móvil en **Ajustes → Avisos en este móvil**.

## Qué avisa

| Suceso | A quién |
|---|---|
| Mensaje nuevo | A las demás personas |
| Tarea nueva | A quien la tiene asignada |
| Tarea propuesta | A quien guía |
| Tarea o foto pendiente de revisar | A quien guía |
| Check-in nuevo | A quien guía |

Como mucho un aviso cada 30 segundos por móvil, y los nuevos sustituyen al anterior.

## Privacidad

El aviso solo dice «YouAndMe: tienes una novedad». No lleva texto del chat, nombres de tareas ni fotos, y el icono es un corazón. Google solo recibe el identificador del dispositivo y ese texto. Analytics está desactivado.

## Piezas

- App: `lib/Services/push_service.dart`.
- Base de datos: migración `20261207000002_push.sql` (tabla `push_tokens`, disparador `records_notify`); `20261208000001_checkin_push.sql` añade el check-in.
- Envío: función `supabase/functions/notify`. Solo la acepta la base de datos (contraseña generada en `push_config`).

## Puesta en marcha

1. `android/app/google-services.json` (de Firebase, no va en el repositorio). Sin él la app compila, pero sin avisos.
2. En Supabase, **Edge Functions → Secrets**: `FCM_SERVICE_ACCOUNT` con el JSON de la cuenta de servicio (Firebase → Configuración del proyecto → Cuentas de servicio → Generar nueva clave privada). Es secreto: no se guarda en el repositorio ni se comparte.

## Pendiente

Avisos en la web (iPhone y PC).
