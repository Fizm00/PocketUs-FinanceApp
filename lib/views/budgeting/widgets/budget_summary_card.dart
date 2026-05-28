import 'package:flutter/material.dart';
import '../../../core/constants/colors.dart';
import '../../../core/utils/formatters.dart';
import '../../widgets/confetti_overlay.dart';

class BudgetSummaryCard extends StatelessWidget {
  final double totalLimit;
  final double totalSpent;

  const BudgetSummaryCard({
    super.key,
    required this.totalLimit,
    required this.totalSpent,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final double remaining = totalLimit - totalSpent;
    final double progress = totalLimit > 0 ? (totalSpent / totalLimit) : 0.0;
    final int percent = (progress * 100).clamp(0, 100).toInt();

    // Progress bar color based on usage percentage
    Color progressColor = isDark ? AppColors.accent : const Color(0xFF15803D);
    if (progress >= 1.0) {
      progressColor = AppColors.danger;
    } else if (progress >= 0.8) {
      progressColor = AppColors.warning;
    }

    // Determine status badge label
    String statusLabel = 'Aman';
    Color statusColor = isDark ? AppColors.accent : const Color(0xFF15803D);
    Color statusBg = statusColor.withOpacity(0.12);

    if (totalLimit == 0) {
      statusLabel = 'Belum Diatur';
      statusColor = isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted;
      statusBg = statusColor.withOpacity(0.12);
    } else if (progress >= 1.0) {
      statusLabel = 'Over Limit';
      statusColor = AppColors.danger;
      statusBg = AppColors.danger.withOpacity(0.12);
    } else if (progress >= 0.8) {
      statusLabel = 'Limit Menipis';
      statusColor = AppColors.warning;
      statusBg = AppColors.warning.withOpacity(0.12);
    }

    return GestureDetector(
      onTap: () {
        if (totalLimit > 0 && progress < 1.0) {
          ConfettiOverlay.show(context);
        }
      },
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
            width: 1.5,
          ),
          boxShadow: isDark
              ? []
              : [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.02),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
        ),
        child: Row(
          children: [
            // Circular Progress on the left
            Stack(
              alignment: Alignment.center,
              children: [
                SizedBox(
                  width: 72,
                  height: 72,
                  child: CircularProgressIndicator(
                    value: totalLimit > 0 ? (progress > 1.0 ? 1.0 : progress) : 0.0,
                    strokeWidth: 7,
                    backgroundColor: isDark ? AppColors.darkBorder : AppColors.lightBorder,
                    valueColor: AlwaysStoppedAnimation<Color>(progressColor),
                  ),
                ),
                Text(
                  '$percent%',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
            const SizedBox(width: 20),
            // Details on the right
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Sisa Anggaran',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted,
                          fontWeight: FontWeight.w600,
                          fontSize: 13,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: statusBg,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          statusLabel,
                          style: TextStyle(
                            color: statusColor,
                            fontSize: 9,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    Formatters.formatCurrency(remaining > 0 ? remaining : 0.0),
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontSize: 22,
                      fontWeight: FontWeight.w900,
                      letterSpacing: -0.5,
                    ),
                  ),
                  if (remaining < 0) ...[
                    const SizedBox(height: 2),
                    Text(
                      'Defisit: ${Formatters.formatCurrency(remaining.abs())}',
                      style: const TextStyle(
                        color: AppColors.danger,
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                  const SizedBox(height: 6),
                  Text(
                    totalLimit > 0
                        ? 'Terpakai: ${Formatters.formatCurrency(totalSpent)} dari ${Formatters.formatCurrency(totalLimit)}'
                        : 'Batas budget bulanan belum diatur',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
