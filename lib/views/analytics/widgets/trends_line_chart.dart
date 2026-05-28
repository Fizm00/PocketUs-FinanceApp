import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../../core/constants/colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../models/transaction.dart';

class TrendsLineChart extends StatelessWidget {
  final Map<int, double> dailyBalances;
  final int totalDays;
  final double startMonthBalance;
  final List<Transaction> transactions;
  final DateTime selectedDate;

  const TrendsLineChart({
    super.key,
    required this.dailyBalances,
    required this.totalDays,
    required this.startMonthBalance,
    required this.transactions,
    required this.selectedDate,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final spots = <FlSpot>[];
    for (int day = 1; day <= totalDays; day++) {
      final val = dailyBalances[day] ?? startMonthBalance;
      spots.add(FlSpot(day.toDouble(), val));
    }

    final checkEmpty = transactions.every((tx) =>
      tx.date.year != selectedDate.year || tx.date.month != selectedDate.month
    );

    if (spots.isEmpty || checkEmpty) {
      return SizedBox(
        height: 180,
        child: Center(
          child: Text(
            'Tidak ada perubahan aset di bulan ini',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted,
            ),
          ),
        ),
      );
    }

    double minAsset = spots.map((s) => s.y).reduce(min);
    double maxAsset = spots.map((s) => s.y).reduce(max);
    if (minAsset == maxAsset) {
      minAsset -= 100000;
      maxAsset += 100000;
    } else {
      final diff = maxAsset - minAsset;
      minAsset = (minAsset - (diff * 0.1)).clamp(0, double.infinity);
      maxAsset += (diff * 0.1);
    }

    final lineColor = isDark ? const Color(0xFFC4F232) : const Color(0xFF15803D);

    return Column(
      children: [
        SizedBox(
          height: 180,
          child: LineChart(
            LineChartData(
              minX: 1,
              maxX: totalDays.toDouble(),
              minY: minAsset,
              maxY: maxAsset,
              lineTouchData: LineTouchData(
                touchCallback: (FlTouchEvent event, LineTouchResponse? touchResponse) {
                  if (event is FlPanStartEvent || event is FlTapDownEvent) {
                    HapticFeedback.lightImpact();
                  } else if (event is FlPanUpdateEvent) {
                    if (touchResponse != null && touchResponse.lineBarSpots != null && touchResponse.lineBarSpots!.isNotEmpty) {
                      HapticFeedback.selectionClick();
                    }
                  }
                },
                touchTooltipData: LineTouchTooltipData(
                  getTooltipColor: (_) => const Color(0xFF09090B),
                  tooltipBorder: const BorderSide(color: Colors.white10),
                  tooltipPadding: const EdgeInsets.all(8),
                  getTooltipItems: (touchedSpots) {
                    return touchedSpots.map((spot) {
                      return LineTooltipItem(
                        'Hari ${spot.x.toInt()}\n${Formatters.formatCurrency(spot.y)}',
                        TextStyle(
                          color: lineColor,
                          fontWeight: FontWeight.bold,
                          fontSize: 11,
                        ),
                      );
                    }).toList();
                  },
                ),
              ),
              titlesData: FlTitlesData(
                show: true,
                topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                bottomTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: 22,
                    interval: 7,
                    getTitlesWidget: (value, meta) {
                      return SideTitleWidget(
                        axisSide: meta.axisSide,
                        child: Text(
                          'H${value.toInt()}',
                          style: TextStyle(
                            color: isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
              gridData: const FlGridData(show: false),
              borderData: FlBorderData(show: false),
              lineBarsData: [
                LineChartBarData(
                  spots: spots,
                  isCurved: true,
                  color: lineColor,
                  barWidth: 3,
                  isStrokeCapRound: true,
                  dotData: const FlDotData(show: false),
                  belowBarData: BarAreaData(
                    show: true,
                    gradient: LinearGradient(
                      colors: [
                        lineColor.withOpacity(0.2),
                        lineColor.withOpacity(0.0),
                      ],
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 14,
              height: 3,
              decoration: BoxDecoration(
                color: lineColor,
                borderRadius: BorderRadius.circular(1.5),
              ),
            ),
            const SizedBox(width: 8),
            Text(
              'Tren Total Saldo Aset Harian',
              style: theme.textTheme.bodyMedium?.copyWith(
                fontSize: 11,
                color: isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
