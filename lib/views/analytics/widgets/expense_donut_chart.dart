import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../../core/constants/colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../models/category.dart';
import '../../../models/transaction.dart';
import '../utils/analytics_calculator.dart';

class ExpenseDonutChart extends StatefulWidget {
  final List<Transaction> transactions;
  final List<Category> categories;
  final DateTime selectedDate;

  const ExpenseDonutChart({
    super.key,
    required this.transactions,
    required this.categories,
    required this.selectedDate,
  });

  @override
  State<ExpenseDonutChart> createState() => _ExpenseDonutChartState();
}

class _ExpenseDonutChartState extends State<ExpenseDonutChart> {
  int _touchedIndex = -1;

  @override
  void didUpdateWidget(covariant ExpenseDonutChart oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Reset selection when date changes
    if (oldWidget.selectedDate != widget.selectedDate) {
      _touchedIndex = -1;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final stats = AnalyticsCalculator.calculateCategorySpendingStats(
      transactions: widget.transactions,
      selectedDate: widget.selectedDate,
    );

    if (stats.totalExpense == 0.0) {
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
        child: SizedBox(
          height: 180,
          child: Center(
            child: Text(
              'Belum ada pengeluaran di bulan ini',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted,
              ),
            ),
          ),
        ),
      );
    }

    final sortedCategoryIds = stats.expenseMap.keys.toList()
      ..sort((a, b) => stats.expenseMap[b]!.compareTo(stats.expenseMap[a]!));

    final List<Color> donutPalette = AppColors.getCategoryPalette(isDark);

    final Map<String, double> displayExpenseMap = {};
    final List<String> displayCategoryIds = [];

    if (sortedCategoryIds.length <= 4) {
      for (var catId in sortedCategoryIds) {
        displayExpenseMap[catId] = stats.expenseMap[catId]!;
        displayCategoryIds.add(catId);
      }
    } else {
      for (int i = 0; i < 3; i++) {
        final catId = sortedCategoryIds[i];
        displayExpenseMap[catId] = stats.expenseMap[catId]!;
        displayCategoryIds.add(catId);
      }
      double othersSum = 0.0;
      for (int i = 3; i < sortedCategoryIds.length; i++) {
        othersSum += stats.expenseMap[sortedCategoryIds[i]]!;
      }
      if (othersSum > 0.0) {
        displayExpenseMap['cat_others'] = othersSum;
        displayCategoryIds.add('cat_others');
      }
    }

    final List<String> displayCategoryNames = [];
    final List<double> displayCategoryAmounts = [];
    final List<PieChartSectionData> sections = [];

    for (int i = 0; i < displayCategoryIds.length; i++) {
      final catId = displayCategoryIds[i];
      final amount = displayExpenseMap[catId]!;
      displayCategoryAmounts.add(amount);

      final category = widget.categories.firstWhere(
        (c) => c.id == catId,
        orElse: () => Category(
          id: 'cat_others',
          name: 'Lain-lain',
          iconName: 'category',
          colorValue: 0xFF6B7280,
          type: 'expense',
        ),
      );
      displayCategoryNames.add(category.name);

      final color = catId == 'cat_others'
          ? (isDark ? const Color(0xFF71717A) : const Color(0xFF94A3B8))
          : donutPalette[i % donutPalette.length];

      final isTouched = i == _touchedIndex;
      final radius = isTouched ? 24.0 : 16.0;

      sections.add(
        PieChartSectionData(
          color: color,
          value: amount,
          title: '',
          radius: radius,
          showTitle: false,
        ),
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
          Text(
            'Komparasi Kategori Belanja',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                flex: 5,
                child: SizedBox(
                  height: 170,
                  child: Stack(
                    children: [
                      PieChart(
                        PieChartData(
                          sectionsSpace: 3,
                          centerSpaceRadius: 54,
                          startDegreeOffset: -90,
                          sections: sections,
                          pieTouchData: PieTouchData(
                            touchCallback: (FlTouchEvent event, pieTouchResponse) {
                              setState(() {
                                if (!event.isInterestedForInteractions ||
                                    pieTouchResponse == null ||
                                    pieTouchResponse.touchedSection == null) {
                                  _touchedIndex = -1;
                                  return;
                                }
                                final index = pieTouchResponse.touchedSection!.touchedSectionIndex;
                                if (_touchedIndex != index) {
                                  _touchedIndex = index;
                                  if (_touchedIndex != -1) {
                                    HapticFeedback.selectionClick();
                                  }
                                }
                              });
                            },
                          ),
                        ),
                      ),
                      Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              _touchedIndex == -1
                                  ? 'Total Belanja'
                                  : displayCategoryNames[_touchedIndex],
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted,
                                fontWeight: FontWeight.bold,
                                fontSize: 10,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 2),
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 8.0),
                              child: Text(
                                _touchedIndex == -1
                                    ? Formatters.formatCurrency(stats.totalExpense)
                                    : Formatters.formatCurrency(displayCategoryAmounts[_touchedIndex]),
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w900,
                                  fontSize: 14,
                                  color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
                                ),
                                textAlign: TextAlign.center,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                flex: 6,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(displayCategoryIds.length, (index) {
                    final catId = displayCategoryIds[index];
                    final amount = displayExpenseMap[catId]!;
                    final pct = (amount / stats.totalExpense) * 100;
                    final color = catId == 'cat_others'
                        ? (isDark ? const Color(0xFF71717A) : const Color(0xFF94A3B8))
                        : donutPalette[index % donutPalette.length];

                    final isTouched = index == _touchedIndex;

                    return GestureDetector(
                      onTap: () {
                        setState(() {
                          if (_touchedIndex == index) {
                            _touchedIndex = -1;
                          } else {
                            _touchedIndex = index;
                            HapticFeedback.selectionClick();
                          }
                        });
                      },
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        padding: const EdgeInsets.symmetric(vertical: 4.0, horizontal: 4.0),
                        decoration: BoxDecoration(
                          color: isTouched
                              ? (isDark ? Colors.white.withOpacity(0.05) : Colors.black.withOpacity(0.03))
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              margin: const EdgeInsets.only(top: 5),
                              width: 8,
                              height: 8,
                              decoration: BoxDecoration(
                                color: color,
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    displayCategoryNames[index],
                                    style: theme.textTheme.bodyMedium?.copyWith(
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold,
                                      color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  const SizedBox(height: 1),
                                  Text(
                                    '${pct.toStringAsFixed(0)}% (${Formatters.formatCurrency(amount)})',
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      fontSize: 10,
                                      color: isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
