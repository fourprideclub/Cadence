import 'package:material_ui/material_ui.dart';

import '../theme/cadence_theme.dart';

class BreathWaveWidget extends StatelessWidget {
  const BreathWaveWidget({
    super.key,
    required this.samples,
    this.height = 176,
  });

  final List<double> samples;
  final double height;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: height,
      child: CustomPaint(
        painter: BreathWavePainter(samples: samples),
      ),
    );
  }
}

class BreathWavePainter extends CustomPainter {
  const BreathWavePainter({required this.samples});

  final List<double> samples;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;

    final baselineY = size.height * 0.66;
    final baseline = Paint()
      ..color = CadenceColors.border
      ..strokeWidth = 1;
    canvas.drawLine(
      Offset(0, baselineY),
      Offset(size.width, baselineY),
      baseline,
    );
    if (samples.isEmpty) return;

    final finiteSamples = samples.where((sample) => sample.isFinite).toList();
    if (finiteSamples.isEmpty) return;
    final minimum = finiteSamples.reduce((a, b) => a < b ? a : b);
    final maximum = finiteSamples.reduce((a, b) => a > b ? a : b);
    final range = maximum - minimum;
    const horizontalInset = 8.0;
    final graphWidth = (size.width - horizontalInset * 2).clamp(0.0, size.width);
    final amplitude = size.height * 0.38;
    final points = <Offset>[];

    for (var index = 0; index < finiteSamples.length; index++) {
      final x = finiteSamples.length == 1
          ? size.width - horizontalInset
          : horizontalInset + graphWidth * index / (finiteSamples.length - 1);
      final normalized = range <= 0
          ? 0.0
          : ((finiteSamples[index] - minimum) / range) - 0.5;
      points.add(Offset(x, baselineY - normalized * amplitude));
    }

    final wave = Path()..moveTo(points.first.dx, points.first.dy);
    if (points.length == 1) {
      wave.lineTo(points.single.dx, points.single.dy);
    } else {
      for (var index = 1; index < points.length - 1; index++) {
        final current = points[index];
        final next = points[index + 1];
        final midpoint = Offset(
          (current.dx + next.dx) / 2,
          (current.dy + next.dy) / 2,
        );
        wave.quadraticBezierTo(current.dx, current.dy, midpoint.dx, midpoint.dy);
      }
      wave.lineTo(points.last.dx, points.last.dy);
    }

    final fill = Path.from(wave)
      ..lineTo(points.last.dx, size.height)
      ..lineTo(points.first.dx, size.height)
      ..close();
    final fillPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Color.fromRGBO(5, 150, 105, 0.14),
          CadenceColors.softEmerald,
        ],
      ).createShader(Offset.zero & size);
    canvas.drawPath(fill, fillPaint);

    final linePaint = Paint()
      ..color = CadenceColors.primary
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    canvas.drawPath(wave, linePaint);

    final latest = points.last;
    canvas.drawCircle(
      latest,
      9,
      Paint()
        ..color = CadenceColors.accent.withValues(alpha: 0.2)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8),
    );
    canvas.drawCircle(latest, 5, Paint()..color = CadenceColors.primary);
    canvas.drawCircle(
      latest,
      2,
      Paint()..color = CadenceColors.surface,
    );
  }

  @override
  bool shouldRepaint(covariant BreathWavePainter oldDelegate) =>
      !identical(oldDelegate.samples, samples);
}