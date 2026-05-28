import 'package:flutter/material.dart';

class GeometricGridBackground extends StatelessWidget {
  final bool isDark;

  const GeometricGridBackground({super.key, required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Positioned.fill(
      child: CustomPaint(
        painter: _GeometricGridPainter(isDark: isDark),
      ),
    );
  }
}

class _GeometricGridPainter extends CustomPainter {
  final bool isDark;

  _GeometricGridPainter({required this.isDark});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = isDark ? Colors.white.withOpacity(0.02) : Colors.black.withOpacity(0.015)
      ..strokeWidth = 1.0;

    const double step = 40.0;
    
    // Draw vertical lines
    for (double x = 0; x < size.width; x += step) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
    
    // Draw horizontal lines
    for (double y = 0; y < size.height; y += step) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }

    // Draw a subtle border accent frame
    final framePaint = Paint()
      ..color = isDark ? Colors.white.withOpacity(0.03) : Colors.black.withOpacity(0.02)
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke;
    
    canvas.drawRect(
      Rect.fromLTWH(24, 24, size.width - 48, size.height - 48),
      framePaint,
    );
  }

  @override
  bool shouldRepaint(covariant _GeometricGridPainter oldDelegate) => oldDelegate.isDark != isDark;
}
