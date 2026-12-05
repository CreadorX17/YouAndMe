import 'package:flutter/material.dart';

/// Limita el ancho de las pantallas que se abren fuera de la barra lateral, igual que el contenido principal,
/// para que en una pantalla grande las listas y los selectores no se estiren de lado a lado.
class Narrow extends StatelessWidget {
  const Narrow({super.key, required this.child, this.maxWidth = 900});
  final Widget child;
  final double maxWidth;

  @override
  Widget build(BuildContext context) =>
      Align(alignment: Alignment.topCenter, child: ConstrainedBox(constraints: BoxConstraints(maxWidth: maxWidth), child: child));
}
