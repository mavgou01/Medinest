import 'dart:math';

import 'package:flutter/material.dart';

import '../models/measurement.dart';
import '../utils/measurement_format.dart';

class MeasurementChart extends StatelessWidget {
  const MeasurementChart({super.key, required this.measurements});

  final List<Measurement> measurements;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    if (measurements.length < 2) {
      return const Padding(
        padding: EdgeInsets.all(16),
        child: Text('Add at least two measurements to see the chart.'),
      );
    }
    return SizedBox(
      height: 180,
      child: CustomPaint(
        size: Size.infinite,
        painter: _ChartPainter(
          measurements: measurements,
          lineColor: theme.colorScheme.primary,
          secondColor: theme.colorScheme.tertiary,
          gridColor: theme.colorScheme.outlineVariant,
          labelStyle: theme.textTheme.bodySmall!,
        ),
      ),
    );
  }
}

class _ChartPainter extends CustomPainter {
  _ChartPainter({
    required this.measurements,
    required this.lineColor,
    required this.secondColor,
    required this.gridColor,
    required this.labelStyle,
  });

  final List<Measurement> measurements;
  final Color lineColor;
  final Color secondColor;
  final Color gridColor;
  final TextStyle labelStyle;

  static const double _left = 40;
  static const double _padding = 8;

  @override
  void paint(Canvas canvas, Size size) {
    final values = <double>[
      for (final m in measurements) m.value,
      for (final m in measurements)
        if (m.secondaryValue != null) m.secondaryValue!,
    ];
    var low = values.reduce(min);
    var high = values.reduce(max);
    if (high - low < 1) {
      low -= 1;
      high += 1;
    }

    final width = size.width - _left - _padding;
    final height = size.height - 2 * _padding;
    double x(int i) => _left + width * i / (measurements.length - 1);
    double y(double v) => _padding + height * (1 - (v - low) / (high - low));

    final grid = Paint()
      ..color = gridColor
      ..strokeWidth = 1;
    for (final v in [low, high]) {
      canvas.drawLine(Offset(_left, y(v)), Offset(size.width - _padding, y(v)), grid);
      final label = TextPainter(
        text: TextSpan(text: formatNumber(v), style: labelStyle),
        textDirection: TextDirection.ltr,
      )..layout();
      label.paint(canvas, Offset(0, y(v) - label.height / 2));
    }

    void drawLine(List<double?> points, Color color) {
      final line = Paint()
        ..color = color
        ..strokeWidth = 3
        ..style = PaintingStyle.stroke;
      final dot = Paint()..color = color;
      final path = Path();
      var started = false;
      for (var i = 0; i < points.length; i++) {
        final v = points[i];
        if (v == null) continue;
        final point = Offset(x(i), y(v));
        if (started) {
          path.lineTo(point.dx, point.dy);
        } else {
          path.moveTo(point.dx, point.dy);
          started = true;
        }
        canvas.drawCircle(point, 4, dot);
      }
      canvas.drawPath(path, line);
    }

    drawLine([for (final m in measurements) m.value], lineColor);
    if (measurements.any((m) => m.secondaryValue != null)) {
      drawLine([for (final m in measurements) m.secondaryValue], secondColor);
    }
  }

  @override
  bool shouldRepaint(covariant _ChartPainter oldDelegate) {
    return oldDelegate.measurements != measurements;
  }
}
