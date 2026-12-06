import 'package:flutter/material.dart';

/// El logo de YouAndMe (cabeza de perro con collar de pinchos) como icono cuadrado de esquinas redondeadas.
class LogoMark extends StatelessWidget {
  const LogoMark({super.key, this.size = 48});
  final double size;

  @override
  Widget build(BuildContext context) => Semantics(
        label: 'YouAndMe',
        image: true,
        child: ExcludeSemantics(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(size * 0.22),
            child: Image.asset('assets/images/Logo/Logo.png', width: size, height: size, fit: BoxFit.cover, filterQuality: FilterQuality.medium),
          ),
        ),
      );
}
