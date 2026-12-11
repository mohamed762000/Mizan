import 'package:material_ui/material_ui.dart';

import 'colors.dart';

/// The MIZAN mark: a geometric "M" whose right stroke rises like a chart.
///
/// [progress] draws the mark from 0 to 1, used by the splash animation.
class MizanLogo extends StatelessWidget {
  const MizanLogo({super.key, this.size = 96, this.progress = 1, this.onDark = false});

  final double size;
  final double progress;
  final bool onDark;

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: size,
      child: CustomPaint(painter: _LogoPainter(progress: progress, onDark: onDark)),
    );
  }
}

class _LogoPainter extends CustomPainter {
  _LogoPainter({required this.progress, required this.onDark});

  final double progress;
  final bool onDark;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final background = RRect.fromRectAndRadius(Offset.zero & size, Radius.circular(w * 0.24));
    canvas.drawRRect(background, Paint()..color = onDark ? MizanColors.white : MizanColors.navy);

    // M with a rising final stroke and an arrow tip.
    final path = Path()
      ..moveTo(w * 0.22, w * 0.74)
      ..lineTo(w * 0.22, w * 0.30)
      ..lineTo(w * 0.42, w * 0.56)
      ..lineTo(w * 0.60, w * 0.40)
      ..lineTo(w * 0.78, w * 0.22);

    final stroke = Paint()
      ..color = onDark ? MizanColors.navy : MizanColors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.085
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final metric = path.computeMetrics().first;
    canvas.drawPath(metric.extractPath(0, metric.length * progress.clamp(0, 1)), stroke);

    if (progress >= 0.98) {
      final arrow = Path()
        ..moveTo(w * 0.62, w * 0.22)
        ..lineTo(w * 0.78, w * 0.22)
        ..lineTo(w * 0.78, w * 0.38);
      canvas.drawPath(arrow, stroke..color = MizanColors.blue);
      // Baseline of the "chart".
      canvas.drawLine(
        Offset(w * 0.22, w * 0.82),
        Offset(w * 0.78, w * 0.82),
        Paint()
          ..color = MizanColors.blue
          ..strokeWidth = w * 0.04
          ..strokeCap = StrokeCap.round,
      );
    }
  }

  @override
  bool shouldRepaint(_LogoPainter old) => old.progress != progress || old.onDark != onDark;
}
