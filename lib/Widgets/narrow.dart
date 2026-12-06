import 'package:flutter/material.dart';

/// Centra el contenido de una pantalla con un ancho cómodo de lectura, como una página web, pero deja
/// que el área de desplazamiento ocupe todo el ancho: así la barra de scroll queda en el borde derecho
/// de la ventana y no pegada a la columna central.
///
/// Las listas y cuadrículas de cada pantalla usan [pagePad] como `padding` para reservar los márgenes.
class Narrow extends StatelessWidget {
  const Narrow({super.key, required this.child, this.maxWidth = 900});
  final Widget child;
  final double maxWidth;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, c) => _PageInset(
      inset: c.maxWidth.isFinite
          ? ((c.maxWidth - maxWidth) / 2).clamp(0.0, double.infinity)
          : 0,
      child: child,
    ),
  );
}

class _PageInset extends InheritedWidget {
  const _PageInset({required this.inset, required super.child});
  final double inset;

  @override
  bool updateShouldNotify(_PageInset old) => old.inset != inset;
}

/// Relleno de una lista o cuadrícula: el margen lateral que centra la columna (0 en el móvil)
/// más el relleno propio de la pantalla.
EdgeInsets pagePad(
  BuildContext context, {
  double h = 0,
  double top = 0,
  double bottom = 0,
}) {
  final inset =
      context.dependOnInheritedWidgetOfExactType<_PageInset>()?.inset ?? 0;
  return EdgeInsets.fromLTRB(inset + h, top, inset + h, bottom);
}
