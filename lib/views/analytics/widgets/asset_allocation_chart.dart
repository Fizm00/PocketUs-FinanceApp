import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../models/wallet.dart';
import '../../../providers/finance_provider.dart';

class AssetAllocationChart extends StatelessWidget {
  const AssetAllocationChart({super.key});

  // Premium Wallet Colors Mapper
  Color _getPremiumWalletColor(Wallet wallet, bool isDark) {
    switch (wallet.id) {
      case 'wall_cash':
      case 'cash':
        return const Color(0xFFC4F232); // Neon Lime Green
      case 'wall_bank':
      case 'bank':
        return isDark ? const Color(0xFFE4E4E7) : const Color(0xFF18181B); // Silver in dark mode, Sleek Black in light mode
      case 'wall_ewallet':
      case 'ewallet':
        return const Color(0xFF818CF8); // Indigo / Lavender
      default:
        if (wallet.colorValue == 0xFF059669) return const Color(0xFFC4F232);
        if (wallet.colorValue == 0xFF2563EB) return isDark ? const Color(0xFFE4E4E7) : const Color(0xFF18181B);
        if (wallet.colorValue == 0xFF7C3AED) return const Color(0xFF818CF8);
        
        // If color matches the background sleek black of card, make it silver in dark mode
        if (wallet.colorValue == 0xFF18181B || wallet.colorValue == 0xFF09090B) {
          return isDark ? const Color(0xFFE4E4E7) : const Color(0xFF18181B);
        }
        
        return Color(wallet.colorValue);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final financeProvider = Provider.of<FinanceProvider>(context);

    final wallets = financeProvider.wallets;
    final totalAssets = financeProvider.netWorth;

    if (totalAssets <= 0) {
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
              'Belum ada aset terdaftar',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted,
              ),
            ),
          ),
        ),
      );
    }

    // Sort wallets by balance descending for clean visuals
    final sortedWallets = List<Wallet>.from(wallets)
      ..sort((a, b) => b.balance.compareTo(a.balance));

    // Map wallets to fl_chart slices
    final sections = <PieChartSectionData>[];
    for (var wallet in sortedWallets) {
      if (wallet.balance > 0) {
        sections.add(
          PieChartSectionData(
            color: _getPremiumWalletColor(wallet, isDark),
            value: wallet.balance,
            title: '', // Clean visual
            radius: 18,
            showTitle: false,
          ),
        );
      }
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
            'Alokasi Aset Portfolio',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),
          const SizedBox(height: 16),

          // Donut Chart Stack
          SizedBox(
            height: 180,
            child: Stack(
              children: [
                PieChart(
                  PieChartData(
                    sectionsSpace: 3,
                    centerSpaceRadius: 60,
                    startDegreeOffset: -90,
                    sections: sections,
                    pieTouchData: PieTouchData(
                      enabled: true,
                    ),
                  ),
                ),
                Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Total Aset',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted,
                          fontWeight: FontWeight.bold,
                          fontSize: 11,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16.0),
                        child: Text(
                          Formatters.formatCurrency(totalAssets),
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w900,
                            fontSize: 15,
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

          const SizedBox(height: 24),
          Text(
            'Breakdown Aset',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 12),

          // Assets breakdown list (Cards with horizontal progress bars)
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: sortedWallets.length,
            separatorBuilder: (context, index) => const SizedBox(height: 10),
            itemBuilder: (context, index) {
              final wallet = sortedWallets[index];
              final walletColor = _getPremiumWalletColor(wallet, isDark);
              final pct = totalAssets > 0 ? (wallet.balance / totalAssets) * 100 : 0.0;

              final wType = wallet.type.toLowerCase();
              final IconData walletTypeIcon;
              if (wType.contains('bank')) {
                walletTypeIcon = Icons.account_balance_rounded;
              } else if (wType.contains('ewallet') || wType.contains('digital')) {
                walletTypeIcon = Icons.smartphone_rounded;
              } else {
                walletTypeIcon = Icons.payments_rounded;
              }

              return Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: isDark ? const Color(0xFF18181B) : const Color(0xFFF8F8FA),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
                    width: 1,
                  ),
                ),
                child: Column(
                  children: [
                    Row(
                      children: [
                        // Colored Wallet Icon
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: walletColor.withOpacity(0.12),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Icon(
                            walletTypeIcon,
                            color: walletColor,
                            size: 18,
                          ),
                        ),
                        const SizedBox(width: 12),
                        // Wallet Name & Allocation Percent
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                wallet.name,
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 13,
                                  color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '${pct.toStringAsFixed(0)}% alokasi',
                                style: theme.textTheme.bodySmall?.copyWith(
                                  fontSize: 11,
                                  color: isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted,
                                ),
                              ),
                            ],
                          ),
                        ),
                        // Wallet Balance
                        Text(
                          Formatters.formatCurrency(wallet.balance),
                          style: theme.textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w900,
                            fontSize: 13,
                            color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    // Progress Bar
                    ClipRRect(
                      borderRadius: BorderRadius.circular(3),
                      child: LinearProgressIndicator(
                        value: pct / 100,
                        backgroundColor: isDark ? Colors.white10 : Colors.black.withOpacity(0.05),
                        valueColor: AlwaysStoppedAnimation<Color>(walletColor),
                        minHeight: 6,
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
