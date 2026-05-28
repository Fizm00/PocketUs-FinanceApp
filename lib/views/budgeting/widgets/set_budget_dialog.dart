import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../../core/constants/colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/utils/icon_helper.dart';
import '../../../models/budget.dart';
import '../../../models/category.dart';
import '../../../providers/finance_provider.dart';

class SetBudgetDialog extends StatefulWidget {
  final Category category;
  final Budget? existingBudget;
  final String currentMonthStr;

  const SetBudgetDialog({
    super.key,
    required this.category,
    this.existingBudget,
    required this.currentMonthStr,
  });

  @override
  State<SetBudgetDialog> createState() => _SetBudgetDialogState();
}

class _SetBudgetDialogState extends State<SetBudgetDialog> {
  late TextEditingController _limitController;

  @override
  void initState() {
    super.initState();
    final formatter = NumberFormat.decimalPattern('id');
    _limitController = TextEditingController(
      text: widget.existingBudget != null && widget.existingBudget!.limitAmount > 0
          ? formatter.format(widget.existingBudget!.limitAmount.toInt())
          : '',
    );
  }

  @override
  void dispose() {
    _limitController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<FinanceProvider>(context, listen: false);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final Color categoryColor = Color(widget.category.colorValue);

    return AlertDialog(
      backgroundColor: isDark ? AppColors.darkSurface : Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      contentPadding: const EdgeInsets.fromLTRB(24, 24, 24, 8),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Styled Category Icon Header
          Center(
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: categoryColor.withOpacity(0.12),
                shape: BoxShape.circle,
              ),
              child: Icon(
                IconHelper.getIconData(widget.category.iconName),
                color: categoryColor,
                size: 36,
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Set Budget ${widget.category.name}',
            textAlign: TextAlign.center,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
          ),
          const SizedBox(height: 8),
          Text(
            'Tentukan batas maksimal pengeluaran bulanan untuk kategori ini.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12,
              height: 1.4,
              color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
            ),
          ),
          const SizedBox(height: 24),
          TextField(
            controller: _limitController,
            keyboardType: TextInputType.number,
            inputFormatters: [ThousandSeparatorInputFormatter()],
            autofocus: true,
            decoration: InputDecoration(
              labelText: 'Batas Budget (Limit)',
              prefixText: 'Rp ',
              hintText: 'cth: 1.500.000',
              labelStyle: TextStyle(
                color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                fontSize: 13,
              ),
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: categoryColor, width: 2),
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
        Row(
          children: [
            Expanded(
              child: TextButton(
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                onPressed: () => Navigator.pop(context),
                child: const Text('Batal', style: TextStyle(color: Colors.grey, fontWeight: FontWeight.w600)),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: categoryColor,
                  foregroundColor: Colors.white,
                  shadowColor: categoryColor.withOpacity(0.3),
                  elevation: 4,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                onPressed: () async {
                  final input = _limitController.text.trim().replaceAll('.', '');
                  final limit = double.tryParse(input) ?? 0.0;
                  
                  final budgetId = widget.existingBudget?.id.isNotEmpty == true 
                      ? widget.existingBudget!.id 
                      : '${widget.category.id}_${widget.currentMonthStr}';

                  final newBudget = Budget(
                    id: budgetId,
                    categoryId: widget.category.id,
                    limitAmount: limit,
                    month: widget.currentMonthStr,
                  );

                  await provider.saveBudget(newBudget);
                  if (context.mounted) {
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Budget untuk ${widget.category.name} berhasil diperbarui!'),
                      ),
                    );
                  }
                },
                child: const Text('Simpan', style: TextStyle(fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
