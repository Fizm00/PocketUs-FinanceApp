import 'package:flutter/material.dart';

class SubtleCirclePainter extends CustomPainter {
  final bool isDark;

  const SubtleCirclePainter({required this.isDark});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    
    final paint1 = Paint()
      ..color = isDark ? Colors.white.withOpacity(0.03) : Colors.black.withOpacity(0.02)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;

    final paint2 = Paint()
      ..color = isDark ? Colors.white.withOpacity(0.015) : Colors.black.withOpacity(0.01)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;

    canvas.drawCircle(center, 60, paint1);
    canvas.drawCircle(center, 110, paint2);
    canvas.drawCircle(center, 150, paint2);
  }

  @override
  bool shouldRepaint(covariant SubtleCirclePainter oldDelegate) => oldDelegate.isDark != isDark;
}
