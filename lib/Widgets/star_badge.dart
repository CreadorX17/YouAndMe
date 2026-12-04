import 'package:flutter/material.dart';

import '../Theme/app_theme.dart';

/// Estrella gordita y redondeada de los good puppy points. Su color sigue la paleta de la app.
class StarBadge extends StatelessWidget {
  const StarBadge({super.key, this.label = '', this.size = 44, this.semanticsLabel});

  final String label;
  final double size;
  final String? semanticsLabel;

  @override
  Widget build(BuildContext context) {
    final fill = context.scheme.primary;
    return Semantics(
      label: semanticsLabel ?? (label.isEmpty ? null : label),
      excludeSemantics: true,
      child: SizedBox.square(
        dimension: size,
        child: Stack(alignment: Alignment.center, children: [
          CustomPaint(size: Size.square(size), painter: _StarPainter(fill)),
          if (label.isNotEmpty)
            Padding(
              padding: EdgeInsets.only(top: size * 0.05, left: size * 0.2, right: size * 0.2),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(label,
                    style: TextStyle(
                        fontWeight: FontWeight.w800, fontSize: size * 0.3, color: context.scheme.onPrimary, height: 1)),
              ),
            ),
        ]),
      ),
    );
  }
}

class _StarPainter extends CustomPainter {
  _StarPainter(this.color);
  final Color color;

  // Vértices de una estrella de 5 puntas sobre un lienzo de 24×24.
  static const List<Offset> _pts = [
    Offset(12, 2.5), Offset(14.8, 8.9), Offset(21.7, 9.5), Offset(16.5, 14.1), Offset(18.1, 20.9),
    Offset(12, 17.3), Offset(5.9, 20.9), Offset(7.5, 14.1), Offset(2.3, 9.5), Offset(9.2, 8.9),
  ];

  final Paint _fill = Paint()..style = PaintingStyle.fill;
  final Paint _stroke = Paint()
    ..style = PaintingStyle.stroke
    ..strokeJoin = StrokeJoin.round;

  @override
  void paint(Canvas canvas, Size size) {
    final k = size.width / 24;
    final path = Path()..moveTo(_pts.first.dx * k, _pts.first.dy * k);
    for (final p in _pts.skip(1)) {
      path.lineTo(p.dx * k, p.dy * k);
    }
    path.close();
    _fill.color = color;
    _stroke
      ..color = color
      ..strokeWidth = 2.6 * k; // el trazo grueso redondea las puntas
    canvas
      ..drawPath(path, _fill)
      ..drawPath(path, _stroke);
  }

  @override
  bool shouldRepaint(_StarPainter old) => old.color != color;
}
