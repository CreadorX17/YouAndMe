# Hoja de ruta

| Fase | Contenido | Estado |
|---|---|---|
| 0 | Mockup (25 pantallas) y decisiones de producto | Hecho |
| 1 | Núcleo local: tema, i18n es/en, tareas obligatorias/extra, puntos, entrenamiento, premios, resumen, seguridad | En curso |
| 2 | Cuentas y sincronización entre dispositivos (Supabase) | Hecho y probado con simulaciones y con dos móviles reales |
| 3 | Juego a distancia: órdenes con hora límite, chat y pruebas en foto cifradas (hecho); vídeo (pendiente) | Hecho salvo vídeo |
| 4 | Resto de módulos: protocolos, consentimiento, escenas, diario, check-in, accesorios, calendario, perfil | Hecho (protocolos, consentimiento, diario, check-in, perfiles, consecuencias, escenas, accesorios, calendario); falta el perfil de mascota con dibujos |
| 5 | Publicación (PWA para iPhone y PC; tiendas si se decide) | Pendiente |

## Fase 1 en detalle

- [x] Modelos y persistencia local
- [x] Controlador con descuentos automáticos y propuestas
- [x] Tema pastel y estrella de puntos
- [x] Gráficas propias (línea, barras, anillo)
- [x] Localización es/en
- [x] Navegación adaptable (barra inferior / lateral desde 840 px)
- [x] Inicio, Tareas, Entrenar, Premios, Resumen, Seguridad, Ajustes
- [x] Pruebas de lógica y de arranque
- [x] Gestión de perfiles (editar personas, añadir más)
- [ ] Probar en Android y pulir detalles visuales

## Publicación web

La web se construye con `flutter build web --release --base-href /YouAndMe/` y se publica en GitHub Pages con el flujo `.github/workflows/web.yml` (solo se lanza a mano). Requisitos antes de lanzarlo: activar Pages con origen «GitHub Actions» en el repositorio y poner en Supabase (Authentication > URL Configuration) la Site URL `https://creadorx17.github.io/YouAndMe/` y esa misma dirección en las Redirect URLs.
