import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../../core/constants/colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../providers/finance_provider.dart';
import '../../../providers/settings_provider.dart';

class SavingTargetDialog extends StatefulWidget {
  final SettingsProvider provider;

  const SavingTargetDialog({
    super.key,
    required this.provider,
  });

  @override
  State<SavingTargetDialog> createState() => _SavingTargetDialogState();
}

class _SavingTargetDialogState extends State<SavingTargetDialog> {
  late TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    final formatter = NumberFormat.decimalPattern('id');
    _controller = TextEditingController(
      text: widget.provider.monthlySavingTarget > 0
          ? formatter.format(widget.provider.monthlySavingTarget.toInt())
          : '',
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return AlertDialog(
      backgroundColor: isDark ? AppColors.darkSurface : Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      title: const Text(
        'Target Tabungan Bulanan',
        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Masukkan target saldo akumulasi seluruh kantong keuangan Anda untuk bulan ini.',
            style: TextStyle(
              fontSize: 12,
              height: 1.4,
              color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
            ),
          ),
          const SizedBox(height: 20),
          TextField(
            controller: _controller,
            keyboardType: TextInputType.number,
            inputFormatters: [ThousandSeparatorInputFormatter()],
            autofocus: true,
            decoration: InputDecoration(
              prefixText: 'Rp ',
              labelText: 'Target Nominal',
              hintText: 'cth: 5.000.000',
              labelStyle: TextStyle(
                color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: isDark ? AppColors.accent : AppColors.primary, width: 2),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(
                  color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
                  width: 1.5,
                ),
              ),
            ),
          ),
        ],
      ),
      actionsPadding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Batal', style: TextStyle(color: Colors.grey, fontWeight: FontWeight.bold)),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: isDark ? AppColors.accent : const Color(0xFF09090B),
            foregroundColor: isDark ? const Color(0xFF09090B) : Colors.white,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          ),
          onPressed: () {
            final input = _controller.text.trim().replaceAll('.', '');
            final val = double.tryParse(input) ?? 0.0;
            widget.provider.setMonthlySavingTarget(val);
            
            // Also notify FinanceProvider to recalculate insights
            try {
              Provider.of<FinanceProvider>(context, listen: false).loadAllData();
            } catch (e) {
              debugPrint("Error updating FinanceProvider: $e");
            }
            
            Navigator.pop(context);
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Target tabungan bulanan berhasil diperbarui!')),
            );
          },
          child: const Text('Simpan', style: TextStyle(fontWeight: FontWeight.bold)),
        ),
      ],
    );
  }
}
