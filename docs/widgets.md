# Widgets de Android

Se añaden desde **Más → Widgets** (o manteniendo pulsada la pantalla de inicio). Esa pantalla enseña en una columna una vista previa de cada
uno con datos de ejemplo.

| Widget | Qué muestra | Al tocar |
|---|---|---|
| Tareas | Las tres primeras de hoy con su hora, hechas tachadas, avance | Tareas |
| Siguiente | Cuenta atrás, plazo y puntos que da | Tareas |
| Check-in | Cinco caritas; marcada la de hoy | Check-in con ese ánimo |
| Puntos | Saldo, nivel, lo que falta y gráfica de la semana | Resumen |
| Premio | Emoji, porcentaje y cuánto falta | Premios |
| Tu sub (quien guía) | Ánimo, energía y la semana | Check-in |
| Por revisar (quien guía) | Tareas y propuestas en espera | Tareas |
| Progreso | Anillo del día, semana y racha | Tareas |
| Cuenta atrás | Hoja de calendario y días que faltan | Calendario |

## Privacidad

Un widget se ve sin huella ni PIN. Por defecto **no** muestra nombres, títulos ni notas; se activan con
«Mostrar nombres y notas», en cada móvil. Al cerrar sesión se vacían. Al tocar un widget, el bloqueo
de la app sigue pidiéndose.

## Cuándo se actualizan

Solos, con la app abierta o cerrada: un trabajo de Android (WorkManager) corre cada 30 minutos aproximadamente
y poco después de medianoche. Con la app viva en segundo plano sincroniza ella misma; con la app cerrada
arranca un motor de Flutter sin pantalla (`widgetsBackground` en `main.dart`), sincroniza y pinta los widgets.
Android puede retrasarlo con el ahorro de batería o el reposo, y 30 minutos es el mínimo que permite. Solo hay
trabajo programado si hay algún widget colocado o recordatorios activos. Lo que depende del día avisa si está
desactualizado. Los cambios de la pareja aparecen en la siguiente actualización, no al instante.

## Piezas

- App: `lib/Services/home_widgets.dart` (calcula los textos y cifras), `widget_samples.dart` (datos de
  ejemplo) y `lib/Screens/widgets_screen.dart`.
- Android: `Widgets.kt`, `WidgetArt.kt` (anillo, barras y puntos en un color, teñidos por el layout),
  `res/layout/widget_*.xml`, `res/xml/widget_*.xml`.
- Las vistas previas dentro de la app son el widget real pintado por Android con datos de ejemplo, así que
  no hay un segundo diseño que mantener. Las del selector del sistema (`widget_preview_*.xml`) son fijas.

En una fila baja cada widget deja solo título y dato principal. Solo Android (no web ni iPhone).
