import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../core/constants/colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/utils/icon_helper.dart';
import '../../../core/utils/report_exporter.dart';
import '../../../models/category.dart';
import '../../../models/transaction.dart';
import '../utils/analytics_calculator.dart';

class ExportReportDialog extends StatefulWidget {
  final List<Transaction> transactions;
  final List<Category> categories;
  final DateTime selectedDate;

  const ExportReportDialog({
    super.key,
    required this.transactions,
    required this.categories,
    required this.selectedDate,
  });

  @override
  State<ExportReportDialog> createState() => _ExportReportDialogState();
}

class _ExportReportDialogState extends State<ExportReportDialog> {
  final GlobalKey _boundaryKey = GlobalKey();
  bool _isExporting = false;

  void _shareReport() async {
    setState(() {
      _isExporting = true;
    });

    final monthStr = DateFormat('MMMM_yyyy', 'id_ID').format(widget.selectedDate);
    final fileName = 'pocketus_laporan_$monthStr';

    final success = await ReportExporter.exportWidgetToImage(
      boundaryKey: _boundaryKey,
      fileNamePrefix: fileName,
    );

    if (mounted) {
      setState(() {
        _isExporting = false;
      });
      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Laporan berhasil dibagikan!', style: TextStyle(color: Colors.black)),
            backgroundColor: AppColors.accent,
            behavior: SnackBarBehavior.floating,
          ),
        );
        Navigator.pop(context);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Gagal mengekspor laporan. Silakan coba lagi.'),
            backgroundColor: AppColors.danger,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final income = widget.transactions
        .where((tx) =>
            tx.type == 'income' &&
            tx.date.year == widget.selectedDate.year &&
            tx.date.month == widget.selectedDate.month)
        .fold(0.0, (sum, tx) => sum + tx.amount);

    final expense = widget.transactions
        .where((tx) =>
            tx.type == 'expense' &&
            tx.date.year == widget.selectedDate.year &&
            tx.date.month == widget.selectedDate.month)
        .fold(0.0, (sum, tx) => sum + tx.amount);

    final netFlow = income - expense;
    final isNetPositive = netFlow >= 0;

    final stats = AnalyticsCalculator.calculateCategorySpendingStats(
      transactions: widget.transactions,
      selectedDate: widget.selectedDate,
    );

    final sortedCategoryIds = stats.expenseMap.keys.toList()
      ..sort((a, b) => stats.expenseMap[b]!.compareTo(stats.expenseMap[a]!));

    final topCategoryIds = sortedCategoryIds.take(3).toList();
    final monthName = DateFormat('MMMM yyyy', 'id_ID').format(widget.selectedDate);

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      child: Container(
        constraints: const BoxConstraints(maxWidth: 400),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF121214) : Colors.white,
          borderRadius: BorderRadius.circular(28),
          border: Border.all(
            color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
            width: 1.5,
          ),
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Header
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 20, 24, 12),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Ekspor Infografis',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w900,
                            fontSize: 18,
                            letterSpacing: -0.5,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Pratinjau laporan estetik',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted,
                          ),
                        ),
                      ],
                    ),
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.close_rounded),
                    ),
                  ],
                ),
              ),

              // Repaint Boundary Preview (wrapped inside a beautiful shadow frame)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(isDark ? 0.4 : 0.1),
                        blurRadius: 20,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: RepaintBoundary(
                    key: _boundaryKey,
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [
                            Color(0xFF09090B), // Zinc 950
                            Color(0xFF1E1B4B), // Deep Indigo 900
                          ],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(
                          color: AppColors.accent.withOpacity(0.3),
                          width: 1.5,
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Top Header Logo & Period
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(6),
                                    decoration: BoxDecoration(
                                      color: AppColors.accent,
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: const Icon(
                                      Icons.wallet_rounded,
                                      size: 16,
                                      color: Colors.black,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  const Text(
                                    'PocketUs',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w900,
                                      fontSize: 16,
                                      letterSpacing: -0.5,
                                    ),
                                  ),
                                ],
                              ),
                              Text(
                                monthName.toUpperCase(),
                                style: const TextStyle(
                                  color: AppColors.accent,
                                  fontWeight: FontWeight.w800,
                                  fontSize: 11,
                                  letterSpacing: 1.0,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 20),
                          Container(
                            height: 1,
                            color: Colors.white10,
                          ),
                          const SizedBox(height: 20),

                          // Summary Title
                          const Text(
                            'RINGKASAN ARUS KAS',
                            style: TextStyle(
                              color: Colors.white60,
                              fontWeight: FontWeight.bold,
                              fontSize: 10,
                              letterSpacing: 0.8,
                            ),
                          ),
                          const SizedBox(height: 12),

                          // Cashflow Details
                          Row(
                            children: [
                              Expanded(
                                child: _buildFlowSummaryItem(
                                  label: 'Total Pemasukan',
                                  amount: income,
                                  isIncome: true,
                                ),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: _buildFlowSummaryItem(
                                  label: 'Total Pengeluaran',
                                  amount: expense,
                                  isIncome: false,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),

                          // Net Flow Box
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.04),
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: Colors.white.withOpacity(0.08),
                                width: 1,
                              ),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text(
                                  'Selisih Bersih (Net)',
                                  style: TextStyle(
                                    color: Colors.white70,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                Text(
                                  '${isNetPositive ? "+" : ""}${Formatters.formatCurrency(netFlow)}',
                                  style: TextStyle(
                                    color: isNetPositive ? AppColors.accent : const Color(0xFFFF5252),
                                    fontSize: 15,
                                    fontWeight: FontWeight.w900,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 28),

                          // Category Breakdown Section
                          const Text(
                            'PENGELUARAN TERBESAR',
                            style: TextStyle(
                              color: Colors.white60,
                              fontWeight: FontWeight.bold,
                              fontSize: 10,
                              letterSpacing: 0.8,
                            ),
                          ),
                          const SizedBox(height: 16),

                          if (topCategoryIds.isEmpty)
                            const Padding(
                              padding: EdgeInsets.symmetric(vertical: 20),
                              child: Center(
                                child: Text(
                                  'Tidak ada riwayat pengeluaran bulan ini.',
                                  style: TextStyle(color: Colors.white38, fontSize: 13),
                                ),
                              ),
                            )
                          else
                            ListView.separated(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              itemCount: topCategoryIds.length,
                              separatorBuilder: (context, index) => const SizedBox(height: 14),
                              itemBuilder: (context, index) {
                                final catId = topCategoryIds[index];
                                final amount = stats.expenseMap[catId]!;
                                final pct = (amount / stats.totalExpense) * 100;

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

                                final catIcon = IconHelper.getIconData(category.iconName);
                                final colorPalette = AppColors.getCategoryPalette(true);
                                final catColor = colorPalette[index % colorPalette.length];

                                return Row(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.all(8),
                                      decoration: BoxDecoration(
                                        color: catColor.withOpacity(0.12),
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                      child: Icon(
                                        catIcon,
                                        color: catColor,
                                        size: 16,
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                            children: [
                                              Text(
                                                category.name,
                                                style: const TextStyle(
                                                  color: Colors.white,
                                                  fontWeight: FontWeight.bold,
                                                  fontSize: 12,
                                                ),
                                              ),
                                              Text(
                                                Formatters.formatCurrency(amount),
                                                style: const TextStyle(
                                                  color: Colors.white,
                                                  fontWeight: FontWeight.w900,
                                                  fontSize: 12,
                                                ),
                                              ),
                                            ],
                                          ),
                                          const SizedBox(height: 6),
                                          Row(
                                            children: [
                                              Expanded(
                                                child: ClipRRect(
                                                  borderRadius: BorderRadius.circular(2),
                                                  child: LinearProgressIndicator(
                                                    value: pct / 100,
                                                    backgroundColor: Colors.white10,
                                                    valueColor: AlwaysStoppedAnimation<Color>(catColor),
                                                    minHeight: 4,
                                                  ),
                                                ),
                                              ),
                                              const SizedBox(width: 8),
                                              Text(
                                                '${pct.toStringAsFixed(0)}%',
                                                style: const TextStyle(
                                                  color: Colors.white38,
                                                  fontSize: 10,
                                                  fontWeight: FontWeight.bold,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                );
                              },
                            ),

                          const SizedBox(height: 32),
                          Container(
                            height: 1,
                            color: Colors.white10,
                          ),
                          const SizedBox(height: 16),

                          // Footer Watermark
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: const [
                              Text(
                                'Data keuangan 100% lokal & privat',
                                style: TextStyle(
                                  color: Colors.white38,
                                  fontSize: 9,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              Row(
                                children: [
                                  Icon(
                                    Icons.verified_user_rounded,
                                    size: 10,
                                    color: AppColors.accent,
                                  ),
                                  SizedBox(width: 4),
                                  Text(
                                    'Dibuat aman di PocketUs',
                                    style: TextStyle(
                                      color: Colors.white54,
                                      fontSize: 9,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 16),

              // Action buttons (not included in RepaintBoundary, so they aren't on the image!)
              Padding(
                padding: const EdgeInsets.all(24),
                child: Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: _isExporting ? null : () => Navigator.pop(context),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: isDark ? Colors.white : Colors.black,
                          side: BorderSide(
                            color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        child: const Text('Batal', style: TextStyle(fontWeight: FontWeight.bold)),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: _isExporting ? null : _shareReport,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: isDark ? AppColors.accent : Colors.black,
                          foregroundColor: isDark ? Colors.black : Colors.white,
                          elevation: 0,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        child: _isExporting
                            ? const SizedBox(
                                height: 18,
                                width: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  valueColor: AlwaysStoppedAnimation<Color>(Colors.black),
                                ),
                              )
                            : Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: const [
                                  Icon(Icons.share_rounded, size: 16),
                                  SizedBox(width: 8),
                                  Text('Bagikan', style: TextStyle(fontWeight: FontWeight.bold)),
                                ],
                              ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFlowSummaryItem({
    required String label,
    required double amount,
    required bool isIncome,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: Colors.white38,
            fontSize: 10,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 4),
        Row(
          children: [
            Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: isIncome ? AppColors.accent.withOpacity(0.12) : const Color(0xFFFF5252).withOpacity(0.12),
                shape: BoxShape.circle,
              ),
              child: Icon(
                isIncome ? Icons.arrow_upward_rounded : Icons.arrow_downward_rounded,
                size: 10,
                color: isIncome ? AppColors.accent : const Color(0xFFFF5252),
              ),
            ),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                Formatters.formatCurrency(amount),
                style: TextStyle(
                  color: isIncome ? AppColors.accent : Colors.white,
                  fontWeight: FontWeight.w900,
                  fontSize: 14,
                  letterSpacing: -0.5,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
