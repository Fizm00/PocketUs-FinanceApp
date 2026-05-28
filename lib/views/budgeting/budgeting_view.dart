import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../core/constants/colors.dart';
import '../../models/budget.dart';
import '../../providers/finance_provider.dart';
import '../widgets/fade_in_slide.dart';
import 'widgets/budget_card.dart';
import 'widgets/budget_summary_card.dart';

class BudgetingView extends StatefulWidget {
  const BudgetingView({super.key});

  @override
  State<BudgetingView> createState() => _BudgetingViewState();
}

class _BudgetingViewState extends State<BudgetingView> {
  final String _currentMonthStr = DateFormat('yyyy-MM').format(DateTime.now());

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final provider = Provider.of<FinanceProvider>(context);

    // Only expense categories can have budgets
    final expenseCategories = provider.categories.where((c) => c.type == 'expense').toList();

    // Calculate aggregate totals for the summary card
    double totalLimit = 0.0;
    double totalSpent = 0.0;
    for (final cat in expenseCategories) {
      final budget = provider.budgets.firstWhere(
        (b) => b.categoryId == cat.id && b.month == _currentMonthStr,
        orElse: () => Budget(id: '', categoryId: cat.id, limitAmount: 0.0, month: _currentMonthStr),
      );
      if (budget.limitAmount > 0) {
        totalLimit += budget.limitAmount;
        totalSpent += provider.getSpentForCategory(cat.id, _currentMonthStr);
      }
    }

    // Get current month name in Indonesian (e.g. Mei 2026)
    final String formattedMonthLabel = DateFormat('MMMM yyyy', 'id_ID').format(DateTime.now());

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBg : AppColors.lightBg,
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            // Header Section
            SliverPadding(
              padding: const EdgeInsets.only(left: 20, right: 20, top: 24, bottom: 8),
              sliver: SliverToBoxAdapter(
                child: FadeInSlide(
                  delay: Duration.zero,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Alokasi Pos Uang',
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontSize: 26,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Rencana pengeluaran untuk periode $formattedMonthLabel',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // Summary Card Section
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              sliver: SliverToBoxAdapter(
                child: FadeInSlide(
                  delay: const Duration(milliseconds: 100),
                  child: BudgetSummaryCard(
                    totalLimit: totalLimit,
                    totalSpent: totalSpent,
                  ),
                ),
              ),
            ),

            // Budgets list
            SliverPadding(
              padding: const EdgeInsets.only(left: 20, right: 20, top: 12, bottom: 20),
              sliver: SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    final cat = expenseCategories[index];

                    // Find if there is an active budget for this category
                    final budget = provider.budgets.firstWhere(
                      (b) => b.categoryId == cat.id && b.month == _currentMonthStr,
                      orElse: () => Budget(id: '', categoryId: cat.id, limitAmount: 0.0, month: _currentMonthStr),
                    );

                    final double spent = provider.getSpentForCategory(cat.id, _currentMonthStr);

                    return FadeInSlide(
                      delay: Duration(milliseconds: 200 + index * 50),
                      child: BudgetCard(
                        category: cat,
                        budget: budget,
                        spent: spent,
                        currentMonthStr: _currentMonthStr,
                      ),
                    );
                  },
                  childCount: expenseCategories.length,
                ),
              ),
            ),
            const SliverToBoxAdapter(
              child: SizedBox(height: 100), // padding bottom for fab
            ),
          ],
        ),
      ),
    );
  }
}
