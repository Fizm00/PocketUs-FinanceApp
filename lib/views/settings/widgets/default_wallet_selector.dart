import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/colors.dart';
import '../../../models/wallet.dart';
import '../../../providers/settings_provider.dart';

class DefaultWalletSelector extends StatelessWidget {
  final List<Wallet> wallets;

  const DefaultWalletSelector({
    super.key,
    required this.wallets,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final settingsProvider = Provider.of<SettingsProvider>(context);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkBg : AppColors.lightBg,
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(24),
          topRight: Radius.circular(24),
        ),
        border: Border.all(
          color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
          width: 1.5,
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              margin: const EdgeInsets.only(bottom: 20),
              decoration: BoxDecoration(
                color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const Text(
            'Pilih Kantong Default',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
          const SizedBox(height: 12),
          Flexible(
            child: ListView.builder(
              shrinkWrap: true,
              itemCount: wallets.length + 1,
              itemBuilder: (context, index) {
                if (index == 0) {
                  final isSelected = settingsProvider.defaultWalletId.isEmpty;
                  return ListTile(
                    leading: const Icon(Icons.clear_rounded),
                    title: const Text('Tidak Ada Default', style: TextStyle(fontWeight: FontWeight.w600)),
                    trailing: isSelected ? const Icon(Icons.check_circle_rounded, color: AppColors.accent) : null,
                    onTap: () {
                      settingsProvider.setDefaultWalletId('');
                      Navigator.pop(context);
                    },
                  );
                }
                final wallet = wallets[index - 1];
                final isSelected = settingsProvider.defaultWalletId == wallet.id;
                return ListTile(
                  leading: CircleAvatar(
                    backgroundColor: Color(wallet.colorValue),
                    radius: 12,
                  ),
                  title: Text(wallet.name, style: const TextStyle(fontWeight: FontWeight.w600)),
                  trailing: isSelected ? const Icon(Icons.check_circle_rounded, color: AppColors.accent) : null,
                  onTap: () {
                    settingsProvider.setDefaultWalletId(wallet.id);
                    Navigator.pop(context);
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
