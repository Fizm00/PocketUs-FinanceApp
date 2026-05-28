import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/colors.dart';
import '../../../core/database/database_helper.dart';
import '../../../providers/finance_provider.dart';
import '../../../providers/settings_provider.dart';

class ResetDataButton extends StatelessWidget {
  const ResetDataButton({super.key});

  void _confirmResetData(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Reset Data Aplikasi?'),
        content: const Text(
          'Tindakan ini akan menghapus seluruh data transaksi, kantong dompet, dan anggaran Anda. Aplikasi akan dikembalikan ke pengaturan awal pabrik.'
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal', style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.danger),
            onPressed: () async {
              final financeProvider = Provider.of<FinanceProvider>(context, listen: false);
              final settingsProvider = Provider.of<SettingsProvider>(context, listen: false);
              
              // Clear Database boxes
              await DatabaseHelper.clearAllData();
              
              // Reset Profile defaults
              await settingsProvider.updateProfile(
                name: 'Budiarti Ramlan',
                username: '@budiarti12',
                colorValue: 0xFFC4F232,
                emoji: '👨‍💻',
              );
              await settingsProvider.setProfileImagePath(null);
              await settingsProvider.setDefaultWalletId('');
              await settingsProvider.setMonthlySavingTarget(0.0);
              await settingsProvider.setBiometricEnabled(false);
              await settingsProvider.setThemeMode('system');
              
              financeProvider.loadAllData();
              
              if (context.mounted) {
                Navigator.pop(ctx);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Aplikasi berhasil di-reset ke data default!'),
                    backgroundColor: AppColors.danger,
                  ),
                );
              }
            },
            child: const Text('Reset Semua'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return InkWell(
      onTap: () => _confirmResetData(context),
      borderRadius: BorderRadius.circular(16),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: isDark ? Colors.white : Colors.black,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Center(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.power_settings_new_rounded,
                color: isDark ? Colors.black : Colors.white,
                size: 20,
              ),
              const SizedBox(width: 8),
              Text(
                'Reset Data Aplikasi',
                style: TextStyle(
                  color: isDark ? Colors.black : Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
