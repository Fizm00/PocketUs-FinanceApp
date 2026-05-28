import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/colors.dart';
import '../../providers/finance_provider.dart';
import '../widgets/fade_in_slide.dart';
import 'widgets/monthly_selector.dart';
import 'widgets/cash_flow_summary_cards.dart';
import 'widgets/financial_trends_card.dart';
import 'widgets/asset_allocation_chart.dart';
import 'widgets/expense_donut_chart.dart';
import 'widgets/top_categories_list.dart';
import 'widgets/export_report_dialog.dart';
import '../../models/category.dart';
import '../../models/transaction.dart';

class AnalyticsView extends StatefulWidget {
  const AnalyticsView({super.key});

  @override
  State<AnalyticsView> createState() => _AnalyticsViewState();
}

class _AnalyticsViewState extends State<AnalyticsView> {
  late DateTime _selectedDate;

  @override
  void initState() {
    super.initState();
    _selectedDate = DateTime.now();
  }

  void _previousMonth() {
    setState(() {
      _selectedDate = DateTime(_selectedDate.year, _selectedDate.month - 1);
    });
  }

  void _nextMonth() {
    setState(() {
      _selectedDate = DateTime(_selectedDate.year, _selectedDate.month + 1);
    });
  }

  void _showExportDialog(
    BuildContext context,
    List<Transaction> transactions,
    List<Category> categories,
  ) {
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (context) => ExportReportDialog(
        transactions: transactions,
        categories: categories,
        selectedDate: _selectedDate,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final financeProvider = Provider.of<FinanceProvider>(context);

    final transactions = financeProvider.transactions;
    final categories = financeProvider.categories;

    // Filter calculations for the selected month
    final income = transactions
        .where((tx) =>
            tx.type == 'income' &&
            tx.date.year == _selectedDate.year &&
            tx.date.month == _selectedDate.month)
        .fold(0.0, (sum, tx) => sum + tx.amount);

    final expense = transactions
        .where((tx) =>
            tx.type == 'expense' &&
            tx.date.year == _selectedDate.year &&
            tx.date.month == _selectedDate.month)
        .fold(0.0, (sum, tx) => sum + tx.amount);

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBg : AppColors.lightBg,
      body: SafeArea(
        bottom: false,
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              FadeInSlide(
                delay: Duration.zero,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Analisis Keuangan',
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w900,
                        fontSize: 22,
                        letterSpacing: -0.5,
                        color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
                      ),
                    ),
                    IconButton(
                      onPressed: () => _showExportDialog(context, transactions, categories),
                      icon: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: isDark ? AppColors.darkSurface : Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
                            width: 1.5,
                          ),
                        ),
                        child: Icon(
                          Icons.share_rounded,
                          size: 18,
                          color: isDark ? Colors.white : Colors.black,
                        ),
                      ),
                      tooltip: 'Ekspor Laporan Estetik',
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              FadeInSlide(
                delay: const Duration(milliseconds: 50),
                child: MonthlySelector(
                  selectedDate: _selectedDate,
                  onPrevious: _previousMonth,
                  onNext: _nextMonth,
                ),
              ),
              const SizedBox(height: 16),
              FadeInSlide(
                delay: const Duration(milliseconds: 100),
                child: CashFlowSummaryCards(
                  income: income,
                  expense: expense,
                ),
              ),
              const SizedBox(height: 16),
              FadeInSlide(
                delay: const Duration(milliseconds: 200),
                child: FinancialTrendsCard(
                  transactions: transactions,
                  selectedDate: _selectedDate,
                ),
              ),
              const SizedBox(height: 16),
              const FadeInSlide(
                delay: Duration(milliseconds: 300),
                child: AssetAllocationChart(),
              ),
              const SizedBox(height: 16),
              FadeInSlide(
                delay: const Duration(milliseconds: 400),
                child: ExpenseDonutChart(
                  transactions: transactions,
                  categories: categories,
                  selectedDate: _selectedDate,
                ),
              ),
              const SizedBox(height: 16),
              FadeInSlide(
                delay: const Duration(milliseconds: 500),
                child: TopCategoriesList(
                  transactions: transactions,
                  categories: categories,
                  selectedDate: _selectedDate,
                ),
              ),
              const SizedBox(height: 80), // Spacer for bottom navigation bar
            ],
          ),
        ),
      ),
    );
  }
}
