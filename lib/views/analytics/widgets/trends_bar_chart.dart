import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../../core/constants/colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../models/transaction.dart';

class TrendsBarChart extends StatelessWidget {
  final List<Transaction> transactions;
  final DateTime selectedDate;

  const TrendsBarChart({
    super.key,
    required this.transactions,
    required this.selectedDate,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final incomeColor = isDark ? const Color(0xFFC4F232) : const Color(0xFF15803D);
    final expenseColor = isDark ? const Color(0xFF52525B) : const Color(0xFF94A3B8);

    final weeklyIncome = List<double>.filled(5, 0.0);
    final weeklyExpense = List<double>.filled(5, 0.0);

    for (var tx in transactions) {
      if (tx.date.year == selectedDate.year && tx.date.month == selectedDate.month) {
        final day = tx.date.day;
        int weekIndex = (day - 1) ~/ 7;
        if (weekIndex > 4) weekIndex = 4;

        if (tx.type == 'income') {
          weeklyIncome[weekIndex] += tx.amount;
        } else if (tx.type == 'expense') {
          weeklyExpense[weekIndex] += tx.amount;
        }
      }
    }

    double maxVal = 0;
    for (int i = 0; i < 5; i++) {
      maxVal = max(maxVal, weeklyIncome[i]);
      maxVal = max(maxVal, weeklyExpense[i]);
    }
    final maxY = maxVal == 0 ? 100000.0 : maxVal * 1.2;

    List<BarChartGroupData> barGroups = List.generate(5, (index) {
      return BarChartGroupData(
        x: index,
        barRods: [
          BarChartRodData(
            toY: weeklyIncome[index],
            color: incomeColor,
            width: 8,
            borderRadius: const BorderRadius.only(topLeft: Radius.circular(4), topRight: Radius.circular(4)),
          ),
          BarChartRodData(
            toY: weeklyExpense[index],
            color: expenseColor,
            width: 8,
            borderRadius: const BorderRadius.only(topLeft: Radius.circular(4), topRight: Radius.circular(4)),
          ),
        ],
        barsSpace: 4,
      );
    });

    final checkEmpty = weeklyIncome.every((v) => v == 0) && weeklyExpense.every((v) => v == 0);

    if (checkEmpty) {
      return SizedBox(
        height: 180,
        child: Center(
          child: Text(
            'Tidak ada arus kas di minggu ini',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted,
            ),
          ),
        ),
      );
    }

    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            _buildLegendDot(incomeColor, 'Masuk (Inflow)'),
            const SizedBox(width: 12),
            _buildLegendDot(expenseColor, 'Keluar (Outflow)'),
          ],
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 180,
          child: BarChart(
            BarChartData(
              alignment: BarChartAlignment.spaceAround,
              maxY: maxY,
              barTouchData: BarTouchData(
                touchCallback: (FlTouchEvent event, BarTouchResponse? touchResponse) {
                  if (event is FlPanStartEvent || event is FlTapDownEvent) {
                    HapticFeedback.lightImpact();
                  } else if (event is FlPanUpdateEvent) {
                    if (touchResponse != null && touchResponse.spot != null) {
                      HapticFeedback.selectionClick();
                    }
                  }
                },
                touchTooltipData: BarTouchTooltipData(
                  getTooltipColor: (_) => const Color(0xFF09090B),
                  tooltipBorder: const BorderSide(color: Colors.white10),
                  tooltipPadding: const EdgeInsets.all(8),
                  getTooltipItem: (group, groupIndex, rod, rodIndex) {
                    final type = rodIndex == 0 ? 'Pemasukan' : 'Pengeluaran';
                    return BarTooltipItem(
                      '$type\n${Formatters.formatCurrency(rod.toY)}',
                      theme.textTheme.bodySmall!.copyWith(
                        color: rod.color,
                        fontWeight: FontWeight.bold,
                        fontSize: 11,
                      ),
                    );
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
                    getTitlesWidget: (double value, TitleMeta meta) {
                      final style = TextStyle(
                        color: isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted,
                        fontWeight: FontWeight.bold,
                        fontSize: 11,
                      );
                      switch (value.toInt()) {
                        case 0:
                          return SideTitleWidget(axisSide: meta.axisSide, child: Text('Mgg 1', style: style));
                        case 1:
                          return SideTitleWidget(axisSide: meta.axisSide, child: Text('Mgg 2', style: style));
                        case 2:
                          return SideTitleWidget(axisSide: meta.axisSide, child: Text('Mgg 3', style: style));
                        case 3:
                          return SideTitleWidget(axisSide: meta.axisSide, child: Text('Mgg 4', style: style));
                        case 4:
                          return SideTitleWidget(axisSide: meta.axisSide, child: Text('Mgg 5', style: style));
                        default:
                          return Container();
                      }
                    },
                  ),
                ),
              ),
              gridData: const FlGridData(show: false),
              borderData: FlBorderData(show: false),
              barGroups: barGroups,
            ),
          ),
        ),
        const SizedBox(height: 16),
        Text(
          'Membandingkan total uang masuk vs uang keluar per minggu',
          style: theme.textTheme.bodyMedium?.copyWith(
            fontSize: 11,
            color: isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildLegendDot(Color color, String label) {
    return Row(
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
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
