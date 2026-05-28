import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/utils/icon_helper.dart';
import '../../../models/category.dart';
import '../../../models/wallet.dart';
import '../../../providers/finance_provider.dart';
import '../all_transactions_view.dart';
import '../../widgets/fade_in_slide.dart';

class RecentTransactionsSection extends StatelessWidget {
  const RecentTransactionsSection({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final financeProvider = Provider.of<FinanceProvider>(context);
    final recentTransactions = financeProvider.recentTransactions;

    return SliverMainAxisGroup(
      slivers: [
        // Section Header
        SliverPadding(
          padding: const EdgeInsets.only(left: 20, right: 20, bottom: 8),
          sliver: SliverToBoxAdapter(
            child: FadeInSlide(
              delay: const Duration(milliseconds: 400),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                Text(
                  'Riwayat Transaksi Terakhir',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontSize: 18,
                  ),
                ),
                TextButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const AllTransactionsView(),
                      ),
                    );
                  },
                  child: Text(
                    'Lihat Semua',
                    style: TextStyle(
                      color: isDark ? AppColors.accent : const Color(0xFF09090B),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),

        // Transactions List
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          sliver: recentTransactions.isEmpty
              ? SliverToBoxAdapter(
                  child: Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
                        width: 1.5,
                      ),
                    ),
                    child: Center(
                      child: Text(
                        'Belum ada riwayat transaksi.',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted,
                        ),
                      ),
                    ),
                  ),
                )
              : SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      final tx = recentTransactions[index];
                      final isIncome = tx.type == 'income';

                      // Find category properties dynamically
                      final category = financeProvider.categories.firstWhere(
                        (c) => c.id == tx.categoryId,
                        orElse: () => Category(
                          id: 'cat_others',
                          name: 'Lain-lain',
                          iconName: 'category',
                          colorValue: 0xFF6B7280,
                          type: 'expense',
                        ),
                      );

                      final catName = category.name;
                      final catIcon = IconHelper.getIconData(category.iconName);

                      // Find wallet name dynamically
                      final wallet = financeProvider.wallets.firstWhere(
                        (w) => w.id == tx.walletId,
                        orElse: () => Wallet(
                          id: 'unknown',
                          name: 'Kantong',
                          balance: 0.0,
                          type: 'cash',
                          colorValue: 0xFF6B7280,
                          iconName: 'money',
                        ),
                      );
                      final walletName = wallet.name;

                      // Resolve Subtitle Text for Transfers
                      String subtitleText = catName;
                      if (tx.type == 'transfer' && tx.toWalletId != null) {
                        final targetWallet = financeProvider.wallets.firstWhere(
                          (w) => w.id == tx.toWalletId,
                          orElse: () => Wallet(
                            id: 'unknown',
                            name: 'Tujuan',
                            balance: 0.0,
                            type: 'cash',
                            colorValue: 0xFF6B7280,
                            iconName: 'money',
                          ),
                        );
                        subtitleText = 'Transfer ke ${targetWallet.name}';
                      }

                      return FadeInSlide(
                        delay: Duration(milliseconds: 450 + index * 50),
                        child: Dismissible(
                          key: Key(tx.id),
                          direction: DismissDirection.endToStart,
                        background: Container(
                          alignment: Alignment.centerRight,
                          padding: const EdgeInsets.only(right: 20),
                          decoration: BoxDecoration(
                            color: AppColors.danger,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: const Icon(Icons.delete_rounded, color: Colors.white),
                        ),
                        confirmDismiss: (dir) async {
                          return await showDialog<bool>(
                            context: context,
                            builder: (ctx) => AlertDialog(
                              title: const Text('Hapus Transaksi?'),
                              content: const Text('Apakah Anda yakin ingin menghapus transaksi ini? Saldo dompet akan disesuaikan kembali.'),
                              actions: [
                                TextButton(
                                  onPressed: () => Navigator.pop(ctx, false),
                                  child: const Text('Batal', style: TextStyle(color: Colors.grey)),
                                ),
                                ElevatedButton(
                                  style: ElevatedButton.styleFrom(backgroundColor: AppColors.danger),
                                  onPressed: () => Navigator.pop(ctx, true),
                                  child: const Text('Hapus'),
                                ),
                              ],
                            ),
                          );
                        },
                        onDismissed: (dir) {
                          financeProvider.deleteTransaction(tx.id);
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Transaksi berhasil dihapus!')),
                          );
                        },
                        child: Container(
                          margin: const EdgeInsets.only(bottom: 10),
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
                              width: 1.5,
                            ),
                          ),
                          child: Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: isDark ? const Color(0xFF1E1E24) : const Color(0xFFF1F1F3),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Icon(
                                  tx.type == 'transfer' ? Icons.swap_horiz_rounded : catIcon,
                                  color: isDark ? const Color(0xFFF8FAFC) : const Color(0xFF3F3F46),
                                  size: 20,
                                ),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      tx.description,
                                      style: theme.textTheme.bodyLarge?.copyWith(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 15,
                                        color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    const SizedBox(height: 2),
                                    Row(
                                      children: [
                                        Text(
                                          subtitleText,
                                          style: theme.textTheme.bodyMedium?.copyWith(
                                            fontSize: 12,
                                            color: isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted,
                                          ),
                                        ),
                                        const SizedBox(width: 6),
                                        Container(
                                          width: 4,
                                          height: 4,
                                          decoration: BoxDecoration(
                                            color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
                                            shape: BoxShape.circle,
                                          ),
                                        ),
                                        const SizedBox(width: 6),
                                        Text(
                                          walletName,
                                          style: theme.textTheme.bodyMedium?.copyWith(
                                            fontSize: 12,
                                            color: isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Text(
                                    '${isIncome ? '+' : '-'}${Formatters.formatCurrency(tx.amount)}',
                                    style: theme.textTheme.bodyLarge?.copyWith(
                                      fontWeight: FontWeight.w900,
                                      color: isIncome
                                          ? (isDark ? AppColors.success : const Color(0xFF15803D))
                                          : AppColors.danger,
                                      fontSize: 15,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    Formatters.formatDayMonth(tx.date),
                                    style: theme.textTheme.bodyMedium?.copyWith(
                                      fontSize: 11,
                                      color: isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                    childCount: recentTransactions.length,
                  ),
                ),
        ),
      ],
    );
  }
}
