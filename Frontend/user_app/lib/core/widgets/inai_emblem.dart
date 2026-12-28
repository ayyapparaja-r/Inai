import 'package:flutter/material.dart';

import '../theme/inai_theme.dart';

/// Intertwined sacred wedding bands crowned by a 3-petal Indian Padma (lotus)
/// and auspicious Kumkum Bindu diamond — matching the Inai Matrimony launcher icon.
class InaiEmblem extends StatelessWidget {
  const InaiEmblem({
    super.key,
    this.size = 64,
    this.ringColor = InaiColors.accentGold,
    this.secondaryColor = Colors.white,
    this.backgroundColor,
  });

  final double size;
  final Color ringColor;
  final Color secondaryColor;
  final Color? backgroundColor;

  @override
  Widget build(BuildContext context) {
    final painter = SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _IntertwinedRingsPainter(
          ringColor: ringColor,
          secondaryColor: secondaryColor,
        ),
      ),
    );
    if (backgroundColor == null) return painter;
    return Container(
      width: size * 1.42,
      height: size * 1.42,
      decoration: BoxDecoration(
        color: backgroundColor,
        shape: BoxShape.circle,
        border: Border.all(color: ringColor.withValues(alpha: 0.38), width: 1.6),
      ),
      alignment: Alignment.center,
      child: painter,
    );
  }
}

class _IntertwinedRingsPainter extends CustomPainter {
  _IntertwinedRingsPainter({required this.ringColor, required this.secondaryColor});

  final Color ringColor;
  final Color secondaryColor;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final stroke = w * 0.082;
    final r = w * 0.225;
    final cy = h * 0.63;

    final leftCenter = Offset(w * 0.365, cy);
    final rightCenter = Offset(w * 0.635, cy);

    final goldStroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round
      ..color = ringColor
      ..isAntiAlias = true;

    final ivoryStroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round
      ..color = secondaryColor
      ..isAntiAlias = true;

    // Interlocked bands woven over-and-under
    canvas.drawCircle(leftCenter, r, ivoryStroke);
    canvas.drawCircle(rightCenter, r, goldStroke);
    final leftRect = Rect.fromCircle(center: leftCenter, radius: r);
    canvas.drawArc(leftRect, 0.25, 0.85, false, ivoryStroke);

    // 3-petal sacred Padma (Lotus) rising above the union
    final lotusStroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.042
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..color = ringColor
      ..isAntiAlias = true;

    final base = Offset(w * 0.50, h * 0.385);
    final tip = Offset(w * 0.50, h * 0.175);
    final centerPetal = Path()
      ..moveTo(base.dx, base.dy)
      ..quadraticBezierTo(w * 0.415, h * 0.275, tip.dx, tip.dy)
      ..quadraticBezierTo(w * 0.585, h * 0.275, base.dx, base.dy)
      ..close();
    canvas.drawPath(centerPetal, lotusStroke);

    final leftPetal = Path()
      ..moveTo(w * 0.465, h * 0.38)
      ..quadraticBezierTo(w * 0.345, h * 0.345, w * 0.34, h * 0.225)
      ..quadraticBezierTo(w * 0.415, h * 0.23, w * 0.44, h * 0.265);
    canvas.drawPath(leftPetal, lotusStroke);

    final rightPetal = Path()
      ..moveTo(w * 0.535, h * 0.38)
      ..quadraticBezierTo(w * 0.655, h * 0.345, w * 0.66, h * 0.225)
      ..quadraticBezierTo(w * 0.585, h * 0.23, w * 0.56, h * 0.265);
    canvas.drawPath(rightPetal, lotusStroke);

    // Auspicious Kumkum Bindu diamond jewel at apex
    final gemFill = Paint()
      ..style = PaintingStyle.fill
      ..color = ringColor
      ..isAntiAlias = true;
    final gemCenter = Offset(w * 0.50, h * 0.085);
    final d = w * 0.048;
    final gem = Path()
      ..moveTo(gemCenter.dx, gemCenter.dy - d)
      ..lineTo(gemCenter.dx + d, gemCenter.dy)
      ..lineTo(gemCenter.dx, gemCenter.dy + d)
      ..lineTo(gemCenter.dx - d, gemCenter.dy)
      ..close();
    canvas.drawPath(gem, gemFill);
  }

  @override
  bool shouldRepaint(covariant _IntertwinedRingsPainter oldDelegate) =>
      oldDelegate.ringColor != ringColor || oldDelegate.secondaryColor != secondaryColor;
}
