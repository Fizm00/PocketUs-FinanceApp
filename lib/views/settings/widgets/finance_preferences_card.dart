import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/colors.dart';
import '../../../models/wallet.dart';
import '../../../providers/finance_provider.dart';
import '../../../providers/settings_provider.dart';
import 'default_wallet_selector.dart';

class FinancePreferencesCard extends StatelessWidget {
  const FinancePreferencesCard({super.key});

  void _showDefaultWalletSelector(BuildContext context, List<Wallet> wallets) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => DefaultWalletSelector(wallets: wallets),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    
    final settingsProvider = Provider.of<SettingsProvider>(context);
    final financeProvider = Provider.of<FinanceProvider>(context);
    
    final wallets = financeProvider.wallets;
    final defaultWalletId = settingsProvider.defaultWalletId;
    
    // Find name of default wallet
    String defaultWalletName = 'Belum Dipilih';
    if (defaultWalletId.isNotEmpty) {
      final match = wallets.firstWhere(
        (w) => w.id == defaultWalletId,
        orElse: () => Wallet(id: '', name: '', balance: 0, type: 'cash', colorValue: 0, iconName: ''),
      );
      if (match.name.isNotEmpty) {
        defaultWalletName = match.name;
      }
    }

    return Container(
      padding: const EdgeInsets.all(16),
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
            children: [
              Icon(
                Icons.tune_rounded,
                color: isDark ? AppColors.accent : const Color(0xFF09090B),
                size: 20,
              ),
              const SizedBox(width: 12),
              Text(
                'Preferensi Keuangan',
                style: theme.textTheme.bodyLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          // Default Pocket Row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Kantong Utama (Default)',
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Dipilih otomatis saat tambah transaksi baru',
                      style: TextStyle(
                        fontSize: 11,
                        color: isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              InkWell(
                onTap: wallets.isEmpty
                    ? () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Anda belum memiliki kantong. Buat kantong terlebih dahulu!')),
                        );
                      }
                    : () => _showDefaultWalletSelector(context, wallets),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: isDark ? Colors.white.withOpacity(0.05) : Colors.black.withOpacity(0.03),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
                      width: 1,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        defaultWalletName,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: isDark ? Colors.white : Colors.black,
                        ),
                      ),
                      const SizedBox(width: 4),
                      Icon(
                        Icons.keyboard_arrow_down_rounded,
                        size: 16,
                        color: isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
