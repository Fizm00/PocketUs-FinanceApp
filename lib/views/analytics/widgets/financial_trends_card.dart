import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/colors.dart';
import '../../../models/transaction.dart';
import '../../../providers/finance_provider.dart';
import '../utils/analytics_calculator.dart';
import 'trends_line_chart.dart';
import 'trends_bar_chart.dart';
import 'trends_candle_chart.dart';

class FinancialTrendsCard extends StatefulWidget {
  final List<Transaction> transactions;
  final DateTime selectedDate;

  const FinancialTrendsCard({
    super.key,
    required this.transactions,
    required this.selectedDate,
  });

  @override
  State<FinancialTrendsCard> createState() => _FinancialTrendsCardState();
}

class _FinancialTrendsCardState extends State<FinancialTrendsCard> {
  String _activeChartType = 'line'; // 'line' | 'bar' | 'candle'

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final financeProvider = Provider.of<FinanceProvider>(context);
    final currentNetWorth = financeProvider.netWorth;

    final targetYear = widget.selectedDate.year;
    final targetMonth = widget.selectedDate.month;
    final lastDayDateTime = DateTime(targetYear, targetMonth + 1, 0);
    final totalDaysInMonth = lastDayDateTime.day;

    // Delegate calculation of daily balances and start balance to AnalyticsCalculator
    final dailyBalancesResult = AnalyticsCalculator.calculateDailyBalances(
      transactions: widget.transactions,
      selectedDate: widget.selectedDate,
      currentNetWorth: currentNetWorth,
      totalDays: totalDaysInMonth,
    );

    Widget activeChart;
    if (_activeChartType == 'line') {
      activeChart = TrendsLineChart(
        dailyBalances: dailyBalancesResult.balances,
        totalDays: totalDaysInMonth,
        startMonthBalance: dailyBalancesResult.startMonthBalance,
        transactions: widget.transactions,
        selectedDate: widget.selectedDate,
      );
    } else if (_activeChartType == 'bar') {
      activeChart = TrendsBarChart(
        transactions: widget.transactions,
        selectedDate: widget.selectedDate,
      );
    } else {
      final candles = AnalyticsCalculator.calculateWeeklyCandles(
        dailyBalances: dailyBalancesResult.balances,
        totalDays: totalDaysInMonth,
        startMonthBalance: dailyBalancesResult.startMonthBalance,
      );
      activeChart = TrendsCandleChart(
        candles: candles,
        transactions: widget.transactions,
        selectedDate: widget.selectedDate,
      );
    }

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
          width: 1.5,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Tren Finansial',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
              _buildChartSwitcher(),
            ],
          ),
          const SizedBox(height: 24),
          activeChart,
        ],
      ),
    );
  }

  // Segmented Switcher
  Widget _buildChartSwitcher() {
    return Container(
      padding: const EdgeInsets.all(2),
      decoration: BoxDecoration(
        color: const Color(0xFF09090B),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildSwitchItem('line', 'Garis'),
          _buildSwitchItem('bar', 'Batang'),
          _buildSwitchItem('candle', 'Lilin'),
        ],
      ),
    );
  }

  Widget _buildSwitchItem(String type, String label) {
    final isSelected = _activeChartType == type;
    return GestureDetector(
      onTap: () => setState(() => _activeChartType = type),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF27272A) : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.white : Colors.white54,
            fontWeight: FontWeight.bold,
            fontSize: 11,
          ),
        ),
      ),
    );
  }
}
