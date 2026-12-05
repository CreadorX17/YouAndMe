import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

/// Línea con área suave. Sin datos externos: solo la lista de valores.
class LineChart extends StatelessWidget {
  const LineChart({super.key, required this.values, required this.semanticsLabel, this.height = 130, this.color});

  final List<num> values;
  final String semanticsLabel;
  final double height;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final c = color ?? Theme.of(context).colorScheme.primary;
    return Semantics(
      label: semanticsLabel,
      image: true,
      child: ExcludeSemantics(
        child: SizedBox(
          height: height,
          width: double.infinity,
          child: CustomPaint(
            painter: _LinePainter(values, c, Theme.of(context).colorScheme.outlineVariant,
                Theme.of(context).colorScheme.surfaceContainerHigh),
          ),
        ),
      ),
    );
  }
}

class _LinePainter extends CustomPainter {
  _LinePainter(this.values, this.color, this.grid, this.dotFill);
  final List<num> values;
  final Color color, grid, dotFill;

  final Paint _grid = Paint()..strokeWidth = 1;
  final Paint _area = Paint()..style = PaintingStyle.fill;
  final Paint _line = Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = 3.5
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;
  final Paint _dotFill = Paint();
  final Paint _dotRing = Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = 3.5;

  @override
  void paint(Canvas canvas, Size size) {
    const pad = 12.0;
    _grid.color = grid;
    for (final y in [pad, size.height / 2, size.height - pad]) {
      canvas.drawLine(Offset(pad, y), Offset(size.width - pad, y), _grid);
    }
    if (values.length < 2) return;
    final nums = [for (final v in values) v.toDouble()];
    final mx = nums.reduce(math.max);
    final mn = nums.reduce(math.min);
    final span = (mx - mn) == 0 ? 1.0 : mx - mn;
    Offset at(int i) => Offset(
          pad + i * (size.width - 2 * pad) / (values.length - 1),
          size.height - pad - (values[i] - mn) / span * (size.height - 2 * pad),
        );
    final line = Path()..moveTo(at(0).dx, at(0).dy);
    for (var i = 1; i < values.length; i++) {
      line.lineTo(at(i).dx, at(i).dy);
    }
    final area = Path.from(line)
      ..lineTo(at(values.length - 1).dx, size.height - pad)
      ..lineTo(at(0).dx, size.height - pad)
      ..close();
    _area.color = color.withValues(alpha: 0.28);
    _line.color = color;
    _dotFill.color = dotFill;
    _dotRing.color = color;
    canvas
      ..drawPath(area, _area)
      ..drawPath(line, _line)
      ..drawCircle(at(values.length - 1), 5.5, _dotFill)
      ..drawCircle(at(values.length - 1), 5.5, _dotRing);
  }

  @override
  bool shouldRepaint(_LinePainter old) =>
      !listEquals(old.values, values) || old.color != color || old.grid != grid || old.dotFill != dotFill;
}

class DonutSlice {
  const DonutSlice(this.value, this.color);
  final double value;
  final Color color;
}

class DonutChart extends StatelessWidget {
  const DonutChart({super.key, required this.slices, required this.semanticsLabel, this.size = 120});

  final List<DonutSlice> slices;
  final String semanticsLabel;
  final double size;

  @override
  Widget build(BuildContext context) => Semantics(
        label: semanticsLabel,
        image: true,
        child: ExcludeSemantics(
          child: SizedBox.square(
            dimension: size,
            child: CustomPaint(painter: _DonutPainter(slices, Theme.of(context).colorScheme.surfaceContainerHighest)),
          ),
        ),
      );
}

class _DonutPainter extends CustomPainter {
  _DonutPainter(this.slices, this.track);
  final List<DonutSlice> slices;
  final Color track;

  final Paint _p = Paint()..style = PaintingStyle.stroke;

  @override
  void paint(Canvas canvas, Size size) {
    final stroke = size.width * 0.15;
    final rect = Rect.fromCircle(center: size.center(Offset.zero), radius: size.width / 2 - stroke / 2);
    _p
      ..strokeWidth = stroke
      ..color = track;
    canvas.drawArc(rect, 0, math.pi * 2, false, _p);
    final total = slices.fold<double>(0, (a, s) => a + s.value);
    if (total <= 0) return;
    var start = -math.pi / 2;
    for (final s in slices) {
      final sweep = s.value / total * math.pi * 2;
      _p.color = s.color;
      canvas.drawArc(rect, start, sweep, false, _p);
      start += sweep;
    }
  }

  @override
  bool shouldRepaint(_DonutPainter old) => !listEquals(old.slices, slices) || old.track != track;
}

/// Barras verticales por día; las que no llegan al umbral se destacan en otro tono.
class BarChart extends StatelessWidget {
  const BarChart({
    super.key,
    required this.values,
    required this.labels,
    required this.semanticsLabel,
    this.height = 100,
    this.threshold = 70,
    this.goodColor,
    this.lowColor,
  });

  final List<double?> values; // 0..100, null = sin datos
  final List<String> labels;
  final String semanticsLabel;
  final double height, threshold;
  final Color? goodColor, lowColor;

  @override
  Widget build(BuildContext context) {
    final s = Theme.of(context).colorScheme;
    final good = goodColor ?? s.primary;
    final low = lowColor ?? const Color(0xFFFFB38A);
    return Semantics(
      label: semanticsLabel,
      image: true,
      child: ExcludeSemantics(
        child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
          for (var i = 0; i < values.length; i++)
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Column(mainAxisAlignment: MainAxisAlignment.end, children: [
                  SizedBox(
                    height: height,
                    child: Align(
                      alignment: Alignment.bottomCenter,
                      child: values[i] == null
                          ? Container(height: 3, decoration: BoxDecoration(color: s.outlineVariant, borderRadius: BorderRadius.circular(2)))
                          : FractionallySizedBox(
                              heightFactor: (values[i]! / 100).clamp(0.04, 1),
                              child: Container(
                                  decoration: BoxDecoration(
                                      color: values[i]! >= threshold ? good : low, borderRadius: BorderRadius.circular(8))),
                            ),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(labels[i], style: Theme.of(context).textTheme.labelSmall),
                ]),
              ),
            ),
        ]),
      ),
    );
  }
}
