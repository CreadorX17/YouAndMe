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

- Bloqueo con PIN (la fase de huella usará `local_auth`). El PIN se guarda con sal + SHA-256 y **no** viaja en las copias exportadas.
- Sin analíticas ni anuncios; los datos viven en el dispositivo hasta la fase de sincronización.
- Notificaciones discretas (sin detalles en pantalla bloqueada) previstas para la fase de recordatorios.
- Solo para mayores de 18 años.

## Pruebas en foto y vídeo (fase 3)

Cifradas de extremo a extremo, con borrado automático (por defecto 24 h) y sin guardarse en la galería.
