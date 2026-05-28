import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/utils/icon_helper.dart';
import '../../../models/goal.dart';
import '../../../providers/finance_provider.dart';
import '../../widgets/confetti_overlay.dart';

class DepositWithdrawSheet extends StatefulWidget {
  final Goal goal;
  final bool isDeposit;

  const DepositWithdrawSheet({
    super.key,
    required this.goal,
    required this.isDeposit,
  });

  @override
  State<DepositWithdrawSheet> createState() => _DepositWithdrawSheetState();
}

class _DepositWithdrawSheetState extends State<DepositWithdrawSheet> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  String? _selectedWalletId;

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final provider = Provider.of<FinanceProvider>(context);
    final wallets = provider.wallets;

    if (wallets.isNotEmpty && _selectedWalletId == null) {
      _selectedWalletId = wallets.first.id;
    }

    final activeColor = Color(widget.goal.colorValue);

    return Container(
      padding: EdgeInsets.only(
        top: 20,
        left: 20,
        right: 20,
        bottom: MediaQuery.of(context).viewInsets.bottom + 20,
      ),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkBg : AppColors.lightBg,
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(24),
          topRight: Radius.circular(24),
        ),
        border: Border.all(
          color: activeColor.withOpacity(0.3),
          width: 2,
        ),
      ),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  color: isDark
                      ? AppColors.darkBorder
                      : AppColors.lightBorder,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            Text(
              widget.isDeposit
                  ? 'Menabung ke Celengan'
                  : 'Tarik Uang dari Celengan',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: isDark ? Colors.white : Colors.black,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              widget.goal.name,
              style: TextStyle(
                fontSize: 14,
                color: activeColor,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 20),

            // Amount Input
            TextFormField(
              controller: _amountController,
              keyboardType: TextInputType.number,
              autofocus: true,
              inputFormatters: [ThousandSeparatorInputFormatter()],
              style: TextStyle(
                color: isDark ? Colors.white : Colors.black,
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
              decoration: InputDecoration(
                labelText: 'Nominal',
                labelStyle: TextStyle(
                  color: isDark
                      ? AppColors.darkTextSecondary
                      : AppColors.lightTextSecondary,
                ),
                prefixText: 'Rp ',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              validator: (val) {
                if (val == null || val.isEmpty) {
                  return 'Silakan isi nominal';
                }
                final amt = double.tryParse(val.replaceAll('.', ''));
                if (amt == null || amt <= 0) {
                  return 'Nominal harus lebih besar dari 0';
                }
                if (!widget.isDeposit && amt > widget.goal.savedAmount) {
                  return 'Dana celengan tidak mencukupi (Tersedia: Rp ${Formatters.formatCurrency(widget.goal.savedAmount)})';
                }
                if (widget.isDeposit && _selectedWalletId != null) {
                  final wallet = wallets.firstWhere(
                    (w) => w.id == _selectedWalletId,
                  );
                  if (amt > wallet.balance) {
                    return 'Saldo dompet tidak cukup (Tersedia: Rp ${Formatters.formatCurrency(wallet.balance)})';
                  }
                }
                return null;
              },
            ),
            const SizedBox(height: 16),

            // Wallet Selection List
            Text(
              widget.isDeposit ? 'Ambil dari Dompet' : 'Kirim ke Dompet',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 13,
                color: isDark
                    ? AppColors.darkTextSecondary
                    : AppColors.lightTextSecondary,
              ),
            ),
            const SizedBox(height: 8),
            SizedBox(
              height: 48,
              child: wallets.isEmpty
                  ? const Center(
                      child: Text('Belum ada dompet terhubung!'),
                    )
                  : ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: wallets.length,
                      itemBuilder: (context, index) {
                        final wallet = wallets[index];
                        final isSelected = _selectedWalletId == wallet.id;
                        final wColor = Color(wallet.colorValue);

                        return GestureDetector(
                          onTap: () => setState(
                            () => _selectedWalletId = wallet.id,
                          ),
                          child: Container(
                            margin: const EdgeInsets.only(right: 8),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? wColor.withOpacity(0.15)
                                  : Colors.transparent,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: isSelected
                                    ? wColor
                                    : Colors.grey.withOpacity(0.3),
                                width: 1.5,
                              ),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  IconHelper.getIconData(wallet.iconName),
                                  color: wColor,
                                  size: 16,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  wallet.name,
                                  style: TextStyle(
                                    color: isSelected
                                        ? (isDark ? Colors.white : wColor)
                                        : (isDark ? Colors.white70 : Colors.black87),
                                    fontWeight: isSelected
                                        ? FontWeight.bold
                                        : FontWeight.normal,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),
            const SizedBox(height: 24),

            // Submit Button
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: activeColor,
                foregroundColor: widget.goal.colorValue == 0xFFC4F232
                    ? Colors.black
                    : Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              onPressed: () async {
                if (!_formKey.currentState!.validate() || _selectedWalletId == null) {
                  return;
                }

                final scaffoldMessenger = ScaffoldMessenger.of(context);
                final navigator = Navigator.of(context);
                final localContext = context;
                final amount = double.parse(
                  _amountController.text.replaceAll('.', ''),
                );

                final success = widget.isDeposit
                    ? await provider.depositToGoal(
                        widget.goal.id,
                        amount,
                        _selectedWalletId!,
                      )
                    : await provider.withdrawFromGoal(
                        widget.goal.id,
                        amount,
                        _selectedWalletId!,
                      );

                if (localContext.mounted) {
                  navigator.pop();
                  if (success) {
                    scaffoldMessenger.showSnackBar(
                      SnackBar(
                        content: Text(
                          widget.isDeposit
                              ? 'Berhasil menabung Rp ${Formatters.formatCurrency(amount)}!'
                              : 'Berhasil menarik Rp ${Formatters.formatCurrency(amount)}!',
                        ),
                      ),
                    );

                    if (widget.isDeposit) {
                      final updatedGoal = provider.goals.firstWhere((g) => g.id == widget.goal.id);
                      final wasAlreadyAchieved = widget.goal.savedAmount >= widget.goal.targetAmount;
                      final isNowAchieved = updatedGoal.savedAmount >= updatedGoal.targetAmount;
                      if (isNowAchieved && !wasAlreadyAchieved && localContext.mounted) {
                        ConfettiOverlay.show(localContext);
                      }
                    }
                  } else {
                    scaffoldMessenger.showSnackBar(
                      const SnackBar(content: Text('Terjadi kesalahan saat memproses transaksi!')),
                    );
                  }
                }
              },
              child: Text(
                widget.isDeposit ? 'Simpan Tabungan' : 'Tarik Uang',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
