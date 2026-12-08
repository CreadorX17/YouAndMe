# Widgets de Android

Se añaden desde **Más → Widgets** (o manteniendo pulsada la pantalla de inicio). Esa pantalla enseña en una columna una vista previa de cada
uno con datos de ejemplo.

| Widget | Qué muestra | Al tocar |
|---|---|---|
| Tareas | Pendientes y sus horas | Tareas |
| Siguiente | Próxima tarea y cuenta atrás | Tareas |
| Check-in | Cinco caritas | Check-in con ese ánimo |
| Puntos | Saldo, nivel y progreso | Resumen |
| Premio | Cuánto falta | Premios |
| Tu sub (quien guía) | Último check-in del sub | Check-in |
| Por revisar (quien guía) | Tareas y propuestas en espera | Tareas |
| Progreso | Obligatorias hechas | Tareas |
| Cuenta atrás | Días para la próxima escena o tarea con fecha | Calendario |

## Privacidad

Un widget se ve sin huella ni PIN. Por defecto **no** muestra nombres, títulos ni notas; se activan con
«Mostrar nombres y notas», en cada móvil. Al cerrar sesión se vacían. Al tocar un widget, el bloqueo
de la app sigue pidiéndose.

## Cuándo se actualizan

Cuando la app está abierta o se vuelve a abrir. Lo que depende del día (tareas, progreso) avisa si está
desactualizado, y las cuentas atrás se recalculan solas cada media hora. No se refrescan en segundo plano
cuando la pareja cambia algo.

## Piezas

- App: `lib/Services/home_widgets.dart` (calcula los textos) y `lib/Screens/widgets_screen.dart`.
- Android: `Widgets.kt`, `res/layout/widget_*.xml`, `res/xml/widget_*.xml`.

Cada widget tiene su pastel y su icono, en claro y oscuro; en una fila baja deja solo título y dato principal.
Los colores e iconos se repiten en `widgets_screen.dart` y en `res/`: si cambia uno, cambiar el otro.

Solo Android (no web ni iPhone).
