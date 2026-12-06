import 'package:flutter/material.dart';

/// Hace que una pantalla ancha (web / PC) se vea como una página: el contenido queda centrado con un ancho
/// cómodo de lectura, pero el área de desplazamiento ocupa toda la ventana, así que la barra de scroll queda
/// en el borde derecho y no pegada a la columna central.
///
/// Las listas y cuadrículas de cada pantalla usan [pagePad] como `padding` para reservar los márgenes.
class Narrow extends StatelessWidget {
  const Narrow({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
        builder: (context, c) => _PageWidth(width: c.maxWidth.isFinite ? c.maxWidth : 0, child: child),
      );
}

class _PageWidth extends InheritedWidget {
  const _PageWidth({required this.width, required super.child});
  final double width;

  @override
  bool updateShouldNotify(_PageWidth old) => old.width != width;
}

/// Ancho disponible de la página (0 si la pantalla no está dentro de [Narrow], como en un diálogo).
double pageWidth(BuildContext context) => context.dependOnInheritedWidgetOfExactType<_PageWidth>()?.width ?? 0;

/// Ancho máximo del contenido en listas y formularios (≈ 70 caracteres por línea).
const double pageColumn = 900;

/// Ancho máximo de los paneles tipo escritorio (Inicio y Resumen), que reparten el contenido en columnas.
const double pageWide = 1120;

/// Relleno de una lista o cuadrícula: el margen lateral que centra el contenido (0 en el móvil)
/// más el relleno propio de la pantalla.
EdgeInsets pagePad(BuildContext context, {double h = 0, double top = 0, double bottom = 0, double max = pageColumn}) {
  final inset = ((pageWidth(context) - max) / 2).clamp(0.0, double.infinity);
  return EdgeInsets.fromLTRB(inset + h, top, inset + h, bottom);
}
