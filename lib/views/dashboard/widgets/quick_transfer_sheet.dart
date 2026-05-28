import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/utils/icon_helper.dart';
import '../../../models/wallet.dart';
import '../../../models/transaction.dart';
import '../../../providers/finance_provider.dart';

class QuickTransferSheet extends StatefulWidget {
  final Wallet sourceWallet;
  final Wallet targetWallet;

  const QuickTransferSheet({
    super.key,
    required this.sourceWallet,
    required this.targetWallet,
  });

  @override
  State<QuickTransferSheet> createState() => _QuickTransferSheetState();
}

class _QuickTransferSheetState extends State<QuickTransferSheet> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _amountController = TextEditingController();

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  Color _getWalletColor(Wallet w) {
    switch (w.id) {
      case 'wall_cash':
      case 'cash':
        return const Color(0xFFC4F232); // Neon Lime
      case 'wall_bank':
      case 'bank':
        return const Color(0xFF18181B); // Slate
      case 'wall_ewallet':
      case 'ewallet':
        return const Color(0xFF818CF8); // Indigo
      default:
        return Color(w.colorValue);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final provider = Provider.of<FinanceProvider>(context, listen: false);

    final sourceColor = _getWalletColor(widget.sourceWallet);
    final targetColor = _getWalletColor(widget.targetWallet);

    return Container(
      padding: EdgeInsets.only(
        top: 20,
        left: 20,
        right: 20,
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkBg : AppColors.lightBg,
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(28),
          topRight: Radius.circular(28),
        ),
        border: Border.all(
          color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
          width: 1.5,
        ),
      ),
      child: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Top drag indicator line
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
                'Transfer Cepat',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w900,
                  letterSpacing: -0.5,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),

              // Wallet path transfer visualization (Source -> Arrow -> Target)
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Source Wallet preview card
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: sourceColor,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: isDark ? sourceColor.withOpacity(0.3) : Colors.transparent,
                          width: 1,
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(
                            IconHelper.getIconData(widget.sourceWallet.iconName),
                            color: ThemeData.estimateBrightnessForColor(sourceColor) == Brightness.dark
                                ? Colors.white
                                : Colors.black,
                            size: 20,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            widget.sourceWallet.name,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: ThemeData.estimateBrightnessForColor(sourceColor) == Brightness.dark
                                  ? Colors.white
                                  : Colors.black87,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          Text(
                            'Saldo: ${Formatters.formatCurrency(widget.sourceWallet.balance)}',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              color: ThemeData.estimateBrightnessForColor(sourceColor) == Brightness.dark
                                  ? Colors.white70
                                  : Colors.black54,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  // Animating Arrow
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
                          width: 1,
                        ),
                      ),
                      child: Icon(
                        Icons.arrow_forward_rounded,
                        color: isDark ? Colors.white70 : Colors.black87,
                        size: 20,
                      ),
                    ),
                  ),

                  // Target Wallet preview card
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: targetColor,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: isDark ? targetColor.withOpacity(0.3) : Colors.transparent,
                          width: 1,
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(
                            IconHelper.getIconData(widget.targetWallet.iconName),
                            color: ThemeData.estimateBrightnessForColor(targetColor) == Brightness.dark
                                ? Colors.white
                                : Colors.black,
                            size: 20,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            widget.targetWallet.name,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: ThemeData.estimateBrightnessForColor(targetColor) == Brightness.dark
                                  ? Colors.white
                                  : Colors.black87,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          Text(
                            'Saldo: ${Formatters.formatCurrency(widget.targetWallet.balance)}',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              color: ThemeData.estimateBrightnessForColor(targetColor) == Brightness.dark
                                  ? Colors.white70
                                  : Colors.black54,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // Form Input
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
                  labelText: 'Nominal Transfer',
                  labelStyle: TextStyle(
                    color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                  ),
                  prefixText: 'Rp ',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                validator: (val) {
                  if (val == null || val.isEmpty) {
                    return 'Silakan masukkan nominal';
                  }
                  final amt = double.tryParse(val.replaceAll('.', ''));
                  if (amt == null || amt <= 0) {
                    return 'Nominal harus lebih besar dari 0';
                  }
                  if (amt > widget.sourceWallet.balance) {
                    return 'Saldo dompet asal tidak mencukupi';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 24),

              // Action button
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF09090B),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                    side: const BorderSide(color: Colors.white10),
                  ),
                ),
                onPressed: () async {
                  if (!_formKey.currentState!.validate()) return;

                  final scaffoldMessenger = ScaffoldMessenger.of(context);
                  final navigator = Navigator.of(context);
                  final amt = double.parse(_amountController.text.replaceAll('.', ''));

                  // Generate custom transaction for the transfer
                  final tx = Transaction(
                    id: 'tr_${DateTime.now().millisecondsSinceEpoch}',
                    amount: amt,
                    description: 'Transfer ke ${widget.targetWallet.name}',
                    type: 'transfer',
                    date: DateTime.now(),
                    categoryId: 'cat_others', // Standard general category
                    walletId: widget.sourceWallet.id,
                    toWalletId: widget.targetWallet.id,
                  );

                  final success = await provider.addTransaction(tx);

                  if (navigator.mounted) {
                    navigator.pop();
                    if (success) {
                      HapticFeedback.successNotification();
                      scaffoldMessenger.showSnackBar(
                        SnackBar(
                          content: Text(
                            'Berhasil transfer Rp ${Formatters.formatCurrency(amt)} dari ${widget.sourceWallet.name} ke ${widget.targetWallet.name}!',
                          ),
                        ),
                      );
                    } else {
                      scaffoldMessenger.showSnackBar(
                        const SnackBar(content: Text('Terjadi kesalahan transfer.')),
                      );
                    }
                  }
                },
                child: const Text(
                  'Kirim Uang Sekarang',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
