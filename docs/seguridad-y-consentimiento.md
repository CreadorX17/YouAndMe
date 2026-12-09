# Seguridad y consentimiento

La app maneja información íntima. Estas decisiones son de diseño, no opcionales:

## Semáforo de pausa

- **Verde:** todo normal.
- **Amarillo:** se detienen correcciones y descuentos.
- **Rojo:** se detiene casi todo (tareas, canjes, entrenamiento) y se prioriza el cuidado.
- Cualquier persona lo activa en un toque, sin explicar nada. Reanudar es una acción consciente.
- La palabra de seguridad dentro de la app **no sustituye** la acordada para cuando no hay teléfono.

## Descuentos

Ver [producto.md](producto.md): visibles de antemano, perdonables, sin efecto durante una pausa.

## Privacidad

- Bloqueo con PIN. El PIN se guarda con sal + SHA-256 y **no** viaja en las copias exportadas.
- Huella o rostro al abrir y al volver a la app (Android, opcional, por dispositivo). La app solo recibe sí o no. Si hay PIN, es la alternativa; si no, vale el bloqueo del móvil. Salir un momento a la cámara o la galería no bloquea (límite: 2 minutos).
- En Android la lista de apps recientes no muestra el contenido. Desde Android 13 las capturas siguen funcionando (y al abrir recientes desde dentro de la app, la tarjeta aún se ve en ese momento); en versiones anteriores quedan bloqueadas.
- Quien guía ve las estadísticas y los check-ins de su sub (incluida la nota); la pantalla de check-in se lo recuerda a quien lo escribe. El diario privado sigue sin verse.
- Permisos de Android: internet; avisos (se piden al activarlos) y biometría. La cámara y la galería se abren con las apps del sistema, así que no se piden esos permisos.
- Sin analíticas ni anuncios; los datos viven en el dispositivo hasta la fase de sincronización.
- Notificaciones discretas (sin detalles en pantalla bloqueada) previstas para la fase de recordatorios.
- Android: la app queda fuera de las copias de seguridad y del traspaso entre móviles (`data_extraction_rules.xml`), porque ahí viven la sesión y la clave de las fotos.
- Borrar la cuenta quita antes los archivos de las dinámicas en las que no queda nadie más.
- Solo para mayores de 18 años.

## Pruebas en foto (fase 3)

- Quien guía marca qué tareas piden foto; siempre pasan por su revisión. Solo se hace con la cámara, no se elige de la galería.
- **Cifrado de extremo a extremo:** la foto se cifra en el móvil (AES-256-GCM) y su clave se entrega a cada dispositivo con X25519. Cada dispositivo tiene su clave privada, que nunca sale de él; en el servidor solo hay claves públicas y datos que no puede abrir.
- **Caducidad de 24 horas:** el servidor borra las claves de la foto (trabajo `expire-photo-proofs`, cada 10 minutos), así que ya no se puede abrir; la app elimina el archivo la siguiente vez que se abre. Quien la envió puede borrarla antes.
- La app no la guarda en la galería y borra las copias temporales de la cámara.

### Límites

- No impide capturas de pantalla ni fotografiar la pantalla.
- Las claves públicas se reparten a través del servidor. Para descartar una clave falsa, en Ajustes → Verificar claves se comparan en persona los códigos de los dos móviles; lo verificado se guarda solo en el dispositivo y, desde entonces, se avisa antes de enviar una foto si hay un destinatario sin verificar. Quien no verifica confía en el servidor.
- Un dispositivo nuevo (o una reinstalación) no puede abrir fotos enviadas antes de tener su clave.
- El vídeo queda pendiente.
