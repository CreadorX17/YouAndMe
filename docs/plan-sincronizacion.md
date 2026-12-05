# Plan de sincronización (fase 2)

Objetivo: que cada persona use su móvil (o el navegador en PC) y vean los mismos datos casi al instante, sin perder el uso sin conexión.

## Servicio: Supabase

- **Auth** con correo y contraseña **y con Google** (inicio de sesión social). **Postgres** con seguridad por filas (RLS). **Realtime** para cambios en vivo. **Storage** para fotos y vídeos de prueba (fase 3).
- Plan **gratuito** de la organización actual: sin coste. Límites relevantes: 500 MB de base de datos, 1 GB de archivos y la pausa automática del proyecto tras una semana sin actividad (con uso diario no ocurre; si pasa, se reactiva con un clic).
- Solo la clave pública (anon/publishable) va en la app. La clave de servicio no sale nunca del servidor.

## Modelo de datos

| Tabla | Contenido |
|---|---|
| `dynamics` | Una dinámica (grupo): nombre, creador. |
| `memberships` | Cuenta ↔ dinámica ↔ persona del grupo, con su rol (Dom, sub…). Un Dom puede tener varios subs y al revés. |
| `invites` | Código de invitación de un solo uso con caducidad. |
| `records` | Un registro por elemento: `dynamic_id`, `collection`, `id`, `data jsonb`, `updated_at`, `updated_by`, `deleted`. |

Usar `records` genérico evita una migración por cada campo nuevo y encaja con los modelos JSON que ya existen.

## Sincronización (primero local, luego nube)

- La app sigue siendo la fuente de verdad en el dispositivo: todo funciona sin red y los cambios se encolan.
- **Subida:** los registros modificados desde la última sincronización. **Bajada:** cambios del servidor desde el último cursor, más Realtime para los nuevos.
- **Conflictos:** gana la última escritura por registro (hora del servidor). Los borrados son marcas (`deleted`) para que se propaguen.

### Cambios previos en la app (sin ellos habría errores)

1. **Libro de puntos solo añade.** Ya es así; se fusiona por `id` y el saldo se calcula, nunca se guarda.
2. **Descuentos automáticos con `id` determinista** (`penalty:{tarea}:{día}`): hoy cada móvil ejecutaría `processMissed` y se duplicarían los descuentos. Con id fijo, el segundo se descarta al fusionar.
3. **Cumplimientos como registros propios** al sincronizar: dentro de la app siguen en la tarea, pero `SyncCodec` los separa al subir y los reensambla al bajar, así no se pisan si el Dom edita la tarea mientras el sub la marca.
4. **Sin tocar los modelos:** los cambios se detectan comparando con la última sincronización (`SyncCodec.diff`); la hora y las marcas de borrado las pone el servidor.

## Seguridad y privacidad

- RLS en todas las tablas: solo ven y escriben las personas de esa dinámica.
- Permisos en el servidor, no solo en la app: el sub solo puede **insertar propuestas** (tareas, premios, consecuencias); el resto solo lo escribe quien guía. Las consecuencias solo se aplican si la persona las aceptó (ya lo comprueba la app; se repite en el servidor).
- **Diario compartido:** las notas se sincronizan y las ven las personas de la dinámica (decisión de la pareja). Seguirá existiendo la opción de marcar una nota como privada: esa solo la lee su autora, protegida por RLS en el servidor.
- El PIN y la huella nunca salen del dispositivo. La sesión se guarda en el almacén seguro del sistema.
- Invitaciones: código aleatorio de un solo uso, caduca en 48 h, se canjea con una función del servidor.
- Derechos: **exportar** todos mis datos y **borrar la cuenta** (borra también sus datos de la dinámica).
- Solo mayores de 18 años (aviso ya presente en la configuración inicial).
- **La cuenta es obligatoria:** no hay modo local sin cuenta. Los datos que ya existan en un dispositivo se suben a la dinámica al crear la cuenta por primera vez.

## Inicio de sesión con Google

- Se activa en Supabase como proveedor. Requiere que tú crees en Google Cloud Console un cliente OAuth (web y Android) y me pases solo los identificadores públicos; el secreto se pega en el panel de Supabase, nunca en el código.
- Android: inicio nativo con Google (más fluido). Web, PC y iPhone (PWA): redirección OAuth.
- Quien entre con Google también puede poner una contraseña después. El correo de Google se usa solo como identificador.

## Fases y commits previstos

| Paso | Contenido |
|---|---|
| 2.1 | **Hecho:** ids deterministas de descuentos y `SyncCodec` (aplanar, reensamblar, diferencias) con tests. |
| 2.2 | **Hecho:** esquema SQL, RLS y comprobación de políticas en `supabase/`. |
| 2.3 | **Hecho:** cuenta obligatoria con registro, entrada con correo y con Google, recuperar contraseña y cerrar sesión. |
| 2.4 | **Hecho:** crear la dinámica al configurar, invitar desde Ajustes (código de un solo uso, 48 h) y unirse con el código. Pendiente para 2.5: al entrar en otro dispositivo con una cuenta ya vinculada, descargar la dinámica en lugar de pedir la configuración. |
| 2.5 | **Hecho:** motor de sincronización. Compara cada registro con su huella de la última sincronización (3 vías): si solo cambió en el servidor se adopta, si solo cambió aquí se sube y si cambió en ambos gana el último en sincronizar; en la primera sincronización de un móvil gana el servidor. Sin conexión los cambios quedan pendientes. Los cambios que el servidor rechaza por permisos se revierten y se avisa en Ajustes. Se lanza 2 s después de un cambio, al volver a abrir la app y con el botón «Sincronizar ahora». |
| 2.6 | **Hecho:** escucha en vivo de la tabla `records` (cambios de la pareja al momento, con una consulta de seguridad cada 60 s), indicador «En vivo» en Ajustes y recuperar la dinámica al entrar con la misma cuenta en otro dispositivo. |
| 2.7 | **Hecho en pruebas automáticas:** ediciones distintas, mismo registro, borrar contra editar y puntos sumados a la vez (`test/sync_engine_test.dart`). Probado además con dos móviles reales (diciembre de 2026): funciona y las pantallas se ven bien. |
| 2.8 | **Hecho:** exportar datos (copia de seguridad en Ajustes → Datos) y borrar la cuenta (Ajustes → Zona de peligro, pide escribir el correo). Al borrar, la dinámica sigue con la pareja y la propiedad pasa a ella; si estabas solo, se borra la dinámica entera; tus notas privadas del diario se borran siempre. Función `delete_my_account` verificada en `supabase/tests/delete_account_check.sql`. |

## Decisiones pendientes (propuesta entre paréntesis)

1. Crear el proyecto de Supabase en la organización actual, plan gratuito (**sí**).
2. Región del servidor (la más cercana a vosotras).
3. Confirmación del correo al registrarse (**activada**).
4. ~~Diario privado~~ **Resuelto:** el diario se sincroniza y es compartido.
5. Una cuenta puede estar en una o en varias dinámicas (**una**, por simplicidad).
6. ~~Modo sin cuenta~~ **Resuelto:** la cuenta es obligatoria, con correo o Google.
7. Crear el cliente OAuth de Google en Google Cloud Console (lo haces tú; te guío paso a paso).

## Requisitos técnicos

- Para compilar con plugins en Windows hay que activar el **Modo de desarrollador** (ajuste de Windows).
- Dependencias nuevas: `supabase_flutter` y almacenamiento seguro de la sesión.

## Estado del servidor (paso 2.2, hecho)

Proyecto `YouAndMe` en Supabase (São Paulo, plan gratuito). Migración en `supabase/migrations/20261204000001_init.sql`, ya aplicada. Comprobación de políticas en `supabase/tests/rls_check.sql` (pasa entera).

Garantías verificadas: quien no está en la dinámica no ve ni escribe nada; las notas privadas solo las lee su autora; la pareja no puede escribir protocolos ni notas con el nombre de otra persona; una invitación solo se canjea una vez.

Límite conocido: como los datos viajan como JSON en `records`, el servidor no puede validar cada regla de negocio (por ejemplo, que un sub no cambie el coste de un premio). Esas reglas las aplica la app; el servidor garantiza aislamiento entre dinámicas, autoría del diario y protocolos solo de quien guía. Si algún día hace falta más rigor, se pasa a tablas tipadas.

El aviso del analizador de Supabase sobre funciones `SECURITY DEFINER` es esperado: son las tres funciones de la app (crear dinámica, invitar, canjear) y tres ayudantes que las políticas necesitan; solo responden sobre la propia cuenta.

## Ajustes pendientes en el panel de Supabase (los haces tú)

En *Authentication → URL Configuration*:
- **Site URL:** la dirección final de la web cuando exista. Mientras tanto, `http://localhost:8099` sirve para probar.
- **Redirect URLs:** añade `http://localhost:8099/**` y `io.supabase.youandme://login-callback/` (vuelta del inicio de sesión en el móvil).

En *Authentication → Sign In / Providers → Email*: deja activada la confirmación de correo.
