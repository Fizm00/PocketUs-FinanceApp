import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../core/constants/colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../models/transaction.dart';
import '../utils/analytics_calculator.dart';

class TrendsCandleChart extends StatefulWidget {
  final List<CandleData> candles;
  final List<Transaction> transactions;
  final DateTime selectedDate;

  const TrendsCandleChart({
    super.key,
    required this.candles,
    required this.transactions,
    required this.selectedDate,
  });

  @override
  State<TrendsCandleChart> createState() => _TrendsCandleChartState();
}

class _TrendsCandleChartState extends State<TrendsCandleChart> {
  int? _hoveredIndex;

  void _handleTouch(Offset localPosition, Size size) {
    if (widget.candles.isEmpty) return;

    final double colWidth = size.width / (widget.candles.length + 1);

    int nearestIndex = -1;
    double minDistance = double.infinity;

    for (int i = 0; i < widget.candles.length; i++) {
      final double cx = colWidth * (i + 1);
      final double distance = (localPosition.dx - cx).abs();
      if (distance < minDistance) {
        minDistance = distance;
        nearestIndex = i;
      }
    }

    if (minDistance < colWidth * 0.6) {
      if (_hoveredIndex != nearestIndex) {
        setState(() {
          _hoveredIndex = nearestIndex;
        });
        HapticFeedback.selectionClick();
      }
    }
  }

  Widget _buildTooltip(BoxConstraints constraints) {
    if (_hoveredIndex == null || _hoveredIndex! >= widget.candles.length) {
      return const SizedBox.shrink();
    }

    final candle = widget.candles[_hoveredIndex!];
    final double colWidth = constraints.maxWidth / (widget.candles.length + 1);
    final double cx = colWidth * (_hoveredIndex! + 1);

    final openStr = Formatters.formatCurrency(candle.open);
    final closeStr = Formatters.formatCurrency(candle.close);
    final highStr = Formatters.formatCurrency(candle.high);
    final lowStr = Formatters.formatCurrency(candle.low);

    return Positioned(
      left: (cx - 75).clamp(8.0, constraints.maxWidth - 158.0),
      top: -85,
      child: Container(
        width: 150,
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: const Color(0xFF09090B).withOpacity(0.95),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.white12, width: 1.0),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.4),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              candle.label,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 10,
              ),
            ),
            const SizedBox(height: 4),
            _buildTooltipRow('Buka', openStr, Colors.white70),
            _buildTooltipRow('Tutup', closeStr, Colors.white),
            _buildTooltipRow('Tinggi', highStr, const Color(0xFF818CF8)),
            _buildTooltipRow('Rendah', lowStr, Colors.white60),
          ],
        ),
      ),
    );
  }

  Widget _buildTooltipRow(String label, String val, Color valueColor) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 1.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: Colors.white38, fontSize: 9)),
          Text(val, style: TextStyle(color: valueColor, fontWeight: FontWeight.bold, fontSize: 9)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final checkEmpty = widget.transactions.every((tx) =>
      tx.date.year != widget.selectedDate.year || tx.date.month != widget.selectedDate.month
    );

    if (widget.candles.isEmpty || checkEmpty) {
      return SizedBox(
        height: 180,
        child: Center(
          child: Text(
            'Tidak ada fluktuasi aset di bulan ini',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted,
            ),
          ),
        ),
      );
    }

    final bullishColor = isDark ? const Color(0xFF818CF8) : const Color(0xFF4F46E5);
    final bearishColor = isDark ? const Color(0xFF52525B) : const Color(0xFF94A3B8);

    return Column(
      children: [
        LayoutBuilder(
          builder: (context, constraints) {
            final size = Size(constraints.maxWidth, 180);
            return Stack(
              clipBehavior: Clip.none,
              children: [
                GestureDetector(
                  onPanStart: (details) => _handleTouch(details.localPosition, size),
                  onPanUpdate: (details) => _handleTouch(details.localPosition, size),
                  onTapDown: (details) => _handleTouch(details.localPosition, size),
                  onPanEnd: (_) => setState(() {
                    _hoveredIndex = null;
                  }),
                  onTapUp: (_) => setState(() {
                    _hoveredIndex = null;
                  }),
                  child: SizedBox(
                    height: 180,
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: 20),
                      child: CustomPaint(
                        size: Size.infinite,
                        painter: CandlestickChartPainter(
                          candles: widget.candles,
                          isDark: isDark,
                          hoveredIndex: _hoveredIndex,
                        ),
                      ),
                    ),
                  ),
                ),
                _buildTooltip(constraints),
              ],
            );
          },
        ),
        const SizedBox(height: 16),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _buildCandleLegendItem(bullishColor, 'Surplus Aset'),
                const SizedBox(width: 16),
                _buildCandleLegendItem(bearishColor, 'Defisit Aset'),
              ],
            ),
            const SizedBox(height: 8),
            Center(
              child: Text(
                'Geser jari pada grafik lilin untuk melihat detail harga Open, High, Low, Close (OHLC).',
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontSize: 11,
                  color: isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted,
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildCandleLegendItem(Color color, String label) {
    return Row(
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: const TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }
}

class CandlestickChartPainter extends CustomPainter {
  final List<CandleData> candles;
  final bool isDark;
  final int? hoveredIndex;

  CandlestickChartPainter({
    required this.candles,
    required this.isDark,
    this.hoveredIndex,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (candles.isEmpty) return;

    double minVal = candles.first.low;
    double maxVal = candles.first.high;

    for (var candle in candles) {
      minVal = min(minVal, candle.low);
      maxVal = max(maxVal, candle.high);
    }

    final diff = maxVal - minVal;
    if (diff == 0) {
      minVal = minVal - 100000;
      maxVal = maxVal + 100000;
    } else {
      minVal = (minVal - (diff * 0.15)).clamp(0, double.infinity);
      maxVal = maxVal + (diff * 0.15);
    }

    final double range = maxVal - minVal;

    final textPainter = TextPainter(
      textDirection: TextDirection.ltr,
    );

    final gridPaint = Paint()
      ..color = isDark ? Colors.white10 : Colors.black.withOpacity(0.05)
      ..strokeWidth = 1
      ..style = PaintingStyle.stroke;

    const gridCount = 4;
    for (int i = 0; i < gridCount; i++) {
      final y = size.height * i / (gridCount - 1);
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);

      final val = maxVal - (range * i / (gridCount - 1));
      String label = '';
      if (val >= 1000000) {
        label = '${(val / 1000000).toStringAsFixed(1)}M';
      } else if (val >= 1000) {
        label = '${(val / 1000).toStringAsFixed(0)}rb';
      } else {
        label = val.toStringAsFixed(0);
      }

      textPainter.text = TextSpan(
        text: 'Rp $label',
        style: TextStyle(
          color: isDark ? Colors.white38 : Colors.black38,
          fontSize: 9,
          fontWeight: FontWeight.bold,
        ),
      );
      textPainter.layout();
      textPainter.paint(canvas, Offset(size.width - textPainter.width, y - 12));
    }

    final double colWidth = size.width / (candles.length + 1);

    // If hovered, draw vertical crosshair focus line
    if (hoveredIndex != null && hoveredIndex! < candles.length) {
      final double hoverCx = colWidth * (hoveredIndex! + 1);
      final crosshairPaint = Paint()
        ..color = isDark ? Colors.white24 : Colors.black.withOpacity(0.08)
        ..strokeWidth = 1.5
        ..style = PaintingStyle.stroke;
      
      // Draw vertical line from top to bottom of custom paint area
      canvas.drawLine(Offset(hoverCx, 0), Offset(hoverCx, size.height), crosshairPaint);
    }

    for (int i = 0; i < candles.length; i++) {
      final candle = candles[i];
      final double cx = colWidth * (i + 1);

      final double yHigh = size.height * (1 - (candle.high - minVal) / range);
      final double yLow = size.height * (1 - (candle.low - minVal) / range);
      final double yOpen = size.height * (1 - (candle.open - minVal) / range);
      final double yClose = size.height * (1 - (candle.close - minVal) / range);

      final isBullish = candle.close >= candle.open;
      final color = isBullish 
          ? (isDark ? const Color(0xFF818CF8) : const Color(0xFF4F46E5)) 
          : (isDark ? const Color(0xFF52525B) : const Color(0xFF94A3B8));

      final bodyPaint = Paint()
        ..color = color
        ..style = PaintingStyle.fill;

      final wickPaint = Paint()
        ..color = color
        ..strokeWidth = 2
        ..style = PaintingStyle.stroke;

      canvas.drawLine(Offset(cx, yHigh), Offset(cx, yLow), wickPaint);

      final double bodyWidth = colWidth * 0.4;
      final double top = min(yOpen, yClose);
      final double bottom = max(yOpen, yClose);
      final double bodyHeight = max(3.0, bottom - top);

      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: Offset(cx, top + bodyHeight / 2),
            width: bodyWidth,
            height: bodyHeight,
          ),
          const Radius.circular(4),
        ),
        bodyPaint,
      );

      textPainter.text = TextSpan(
        text: candle.label,
        style: TextStyle(
          color: isDark ? Colors.white54 : Colors.black54,
          fontSize: 10,
          fontWeight: FontWeight.bold,
        ),
      );
      textPainter.layout();
      textPainter.paint(canvas, Offset(cx - textPainter.width / 2, size.height + 6));
    }
  }

  @override
  bool shouldRepaint(covariant CandlestickChartPainter oldDelegate) {
    return oldDelegate.candles != candles || oldDelegate.isDark != isDark || oldDelegate.hoveredIndex != hoveredIndex;
  }
}
