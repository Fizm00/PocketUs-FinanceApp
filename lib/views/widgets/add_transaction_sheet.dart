import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../core/constants/colors.dart';
import '../../core/utils/icon_helper.dart';
import '../../core/utils/formatters.dart';
import '../../models/transaction.dart';
import '../../models/budget.dart';
import '../../models/wallet.dart';
import '../../models/category.dart';
import '../../providers/finance_provider.dart';
import '../../providers/settings_provider.dart';


class AddTransactionSheet extends StatefulWidget {
  const AddTransactionSheet({super.key});

  @override
  State<AddTransactionSheet> createState() => _AddTransactionSheetState();
}

class _AddTransactionSheetState extends State<AddTransactionSheet> {
  final _formKey = GlobalKey<FormState>();

  // Input fields state
  String _selectedType = 'expense'; // 'expense' | 'income' | 'transfer'
  final TextEditingController _amountController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  final FocusNode _descriptionFocusNode = FocusNode();

  String? _selectedWalletId;
  String? _selectedToWalletId; // For transfers
  String? _selectedCategoryId;
  DateTime _selectedDate = DateTime.now();

  @override
  void initState() {
    super.initState();
    // Default selection
    final provider = Provider.of<FinanceProvider>(context, listen: false);
    final settingsProvider = Provider.of<SettingsProvider>(context, listen: false);
    final defaultWalletId = settingsProvider.defaultWalletId;

    if (provider.wallets.isNotEmpty) {
      if (defaultWalletId.isNotEmpty && provider.wallets.any((w) => w.id == defaultWalletId)) {
        _selectedWalletId = defaultWalletId;
      } else {
        _selectedWalletId = provider.wallets.first.id;
      }
      
      // Select destination wallet for transfers (different from source wallet)
      final remainingWallets = provider.wallets.where((w) => w.id != _selectedWalletId).toList();
      if (remainingWallets.isNotEmpty) {
        _selectedToWalletId = remainingWallets.first.id;
      } else if (provider.wallets.length > 1) {
        _selectedToWalletId = provider.wallets.firstWhere((w) => w.id != _selectedWalletId).id;
      }
    }

    // Select first expense category as default
    final expenseCategories = provider.categories
        .where((c) => c.type == 'expense')
        .toList();
    if (expenseCategories.isNotEmpty) {
      _selectedCategoryId = expenseCategories.first.id;
    }
  }

  @override
  void dispose() {
    _amountController.dispose();
    _descriptionController.dispose();
    _descriptionFocusNode.dispose();
    super.dispose();
  }

  Color _getActiveColor() {
    switch (_selectedType) {
      case 'expense':
        return AppColors.danger;
      case 'income':
        return AppColors.success;
      case 'transfer':
        return AppColors.info;
      default:
        return AppColors.accent;
    }
  }

  Color _getActiveTextColor(bool isDark) {
    if (_selectedType == 'income') {
      return const Color(0xFF09090B); // Contrast for neon green background
    }
    return Colors.white;
  }

  Future<void> _submitData() async {
    if (!_formKey.currentState!.validate()) return;

    final amount =
        double.tryParse(_amountController.text.replaceAll('.', '')) ?? 0.0;
    if (amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Nominal harus lebih besar dari 0!')),
      );
      return;
    }

    if (_selectedWalletId == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Silakan pilih dompet!')));
      return;
    }

    if (_selectedType == 'transfer' &&
        _selectedWalletId == _selectedToWalletId) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Dompet asal dan tujuan tidak boleh sama!'),
        ),
      );
      return;
    }

    final provider = Provider.of<FinanceProvider>(context, listen: false);

    // Default description if empty
    String description = _descriptionController.text.trim();
    if (description.isEmpty) {
      if (_selectedType == 'transfer') {
        final wFrom = provider.wallets
            .firstWhere((w) => w.id == _selectedWalletId)
            .name;
        final wTo = provider.wallets
            .firstWhere((w) => w.id == _selectedToWalletId)
            .name;
        description = 'Transfer dari $wFrom ke $wTo';
      } else {
        final category = provider.categories.firstWhere(
          (c) => c.id == _selectedCategoryId,
        );
        description = category.name;
      }
    }

    final newTx = Transaction(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      amount: amount,
      description: description,
      type: _selectedType,
      date: _selectedDate,
      categoryId: _selectedType == 'transfer'
          ? 'cat_others'
          : (_selectedCategoryId ?? (_selectedType == 'income' ? 'cat_income_others' : 'cat_others')),
      walletId: _selectedWalletId!,
      toWalletId: _selectedType == 'transfer' ? _selectedToWalletId : null,
    );

    // BUDGET LIMIT CHECK & WARNINGS (FOR EXPENSES ONLY)
    if (_selectedType == 'expense' && _selectedCategoryId != null) {
      final monthStr = DateFormat('yyyy-MM').format(_selectedDate);

      // Find budget for this category
      final activeBudget = provider.budgets.firstWhere(
        (b) => b.categoryId == _selectedCategoryId && b.month == monthStr,
        orElse: () =>
            Budget(id: '', categoryId: '', limitAmount: 0.0, month: ''),
      );

      if (activeBudget.limitAmount > 0.0) {
        final spent = provider.getSpentForCategory(
          _selectedCategoryId!,
          monthStr,
        );
        if (spent + amount > activeBudget.limitAmount) {
          final categoryName = provider.categories
              .firstWhere((c) => c.id == _selectedCategoryId)
              .name;

          // Show Alert Dialog warning styled premium
          final proceed = await showDialog<bool>(
            context: context,
            builder: (ctx) {
              final isDarkDialog = Theme.of(ctx).brightness == Brightness.dark;
              return AlertDialog(
                backgroundColor: isDarkDialog ? AppColors.darkBg : AppColors.lightBg,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                title: const Row(
                  children: [
                    Icon(Icons.warning_amber_rounded, color: AppColors.warning),
                    SizedBox(width: 8),
                    Text('Limit Budget Terlampaui', style: TextStyle(fontWeight: FontWeight.bold)),
                  ],
                ),
                content: Text(
                  'Transaksi pengeluaran ini akan melampaui sisa budget untuk kategori "$categoryName" bulan ini.\n\n'
                  'Limit: ${Formatters.formatCurrency(activeBudget.limitAmount)}\n'
                  'Terpakai: ${Formatters.formatCurrency(spent)}\n'
                  'Sisa: ${Formatters.formatCurrency(activeBudget.limitAmount - spent)}\n\n'
                  'Tetap simpan transaksi ini?',
                  style: TextStyle(
                    color: isDarkDialog ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                  ),
                ),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(ctx, false),
                    child: const Text(
                      'Batal',
                      style: TextStyle(color: Colors.grey, fontWeight: FontWeight.bold),
                    ),
                  ),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                    onPressed: () => Navigator.pop(ctx, true),
                    child: const Text('Simpan', style: TextStyle(fontWeight: FontWeight.bold)),
                  ),
                ],
              );
            },
          );

          if (proceed != true) return; // Cancel saving
        }
      }
    }

    // Save and notify
    final success = await provider.addTransaction(newTx);
    if (success) {
      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Transaksi berhasil disimpan!')),
        );
      }
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Gagal menyimpan transaksi!')),
        );
      }
    }
  }

  void _presentDatePicker() {
    showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2025),
      lastDate: DateTime.now(),
      builder: (context, child) {
        final isDark = Theme.of(context).brightness == Brightness.dark;
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: isDark
                ? ColorScheme.dark(
                    primary: _getActiveColor(),
                    onPrimary: _getActiveTextColor(isDark),
                    surface: AppColors.darkSurface,
                    onSurface: Colors.white,
                  )
                : ColorScheme.light(
                    primary: _getActiveColor(),
                    onPrimary: _getActiveTextColor(isDark),
                    surface: Colors.white,
                    onSurface: Colors.black,
                  ),
            dialogBackgroundColor: isDark ? AppColors.darkSurface : Colors.white,
          ),
          child: child!,
        );
      },
    ).then((pickedDate) {
      if (pickedDate == null) return;
      setState(() {
        _selectedDate = pickedDate;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final provider = Provider.of<FinanceProvider>(context);

    // Filter categories based on transaction type
    final filteredCategories = provider.categories
        .where((c) => c.type == _selectedType)
        .toList();

    final activeColor = _getActiveColor();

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
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Pull Handle Indicator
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

              // Transaction Type Segment Selector
              Container(
                decoration: BoxDecoration(
                  color: isDark
                      ? AppColors.darkSurface
                      : AppColors.lightBorder.withAlpha(128),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: isDark
                        ? AppColors.darkBorder
                        : AppColors.lightBorder,
                    width: 1.5,
                  ),
                ),
                child: Row(
                  children: [
                    _buildTypeButton('expense', 'Pengeluaran', isDark),
                    _buildTypeButton('income', 'Pemasukan', isDark),
                    _buildTypeButton('transfer', 'Transfer', isDark),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // Glowing Giant Amount Input Container
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: isDark ? const Color(0xFF18181B) : Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: activeColor.withOpacity(0.6),
                    width: 1.5,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: activeColor.withOpacity(0.12),
                      blurRadius: 16,
                      spreadRadius: 2,
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    TextFormField(
                      controller: _amountController,
                      keyboardType: TextInputType.number,
                      autofocus: true,
                      inputFormatters: [ThousandSeparatorInputFormatter()],
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontSize: 32,
                        fontWeight: FontWeight.w900,
                        color: activeColor,
                        letterSpacing: -0.5,
                      ),
                      textAlign: TextAlign.center,
                      decoration: InputDecoration(
                        hintText: '0',
                        hintStyle: TextStyle(
                          color: isDark
                              ? AppColors.darkTextMuted
                              : AppColors.lightTextMuted,
                        ),
                        prefixIcon: Padding(
                          padding: const EdgeInsets.only(left: 12, right: 8),
                          child: Text(
                            'Rp',
                            style: theme.textTheme.titleLarge?.copyWith(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: isDark
                                  ? AppColors.darkTextMuted
                                  : AppColors.lightTextMuted,
                            ),
                          ),
                        ),
                        prefixIconConstraints: const BoxConstraints(
                          minWidth: 0,
                          minHeight: 0,
                        ),
                        contentPadding: const EdgeInsets.symmetric(vertical: 12),
                        border: InputBorder.none,
                        enabledBorder: InputBorder.none,
                        focusedBorder: InputBorder.none,
                      ),
                      validator: (val) {
                        if (val == null || val.isEmpty) {
                          return 'Silakan masukkan nominal';
                        }
                        return null;
                      },
                    ),
                    const Divider(height: 1, color: Colors.white10),
                    const SizedBox(height: 10),
                    // Quick Action Shortcuts row
                    _buildQuickAmountRow(activeColor, isDark),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // Conditional Form layouts
              if (_selectedType != 'transfer') ...[
                // Pilih Kantong
                Text(
                  'Pilih Kantong',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                  ),
                ),
                const SizedBox(height: 8),
                _buildWalletSelector(
                  wallets: provider.wallets,
                  selectedId: _selectedWalletId,
                  onSelected: (id) => setState(() => _selectedWalletId = id),
                  isDark: isDark,
                  theme: theme,
                ),
                const SizedBox(height: 20),

                // Pilih Kategori
                Text(
                  'Pilih Kategori',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                  ),
                ),
                const SizedBox(height: 8),
                _buildCategorySelector(
                  categories: filteredCategories,
                  selectedId: _selectedCategoryId,
                  activeColor: activeColor,
                  isDark: isDark,
                  theme: theme,
                ),
                const SizedBox(height: 20),
              ] else ...[
                // Dari Kantong
                Text(
                  'Dari Kantong',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                  ),
                ),
                const SizedBox(height: 8),
                _buildWalletSelector(
                  wallets: provider.wallets,
                  selectedId: _selectedWalletId,
                  onSelected: (id) => setState(() => _selectedWalletId = id),
                  isDark: isDark,
                  theme: theme,
                ),
                const SizedBox(height: 10),
                
                // Destination Direction Arrow
                Center(
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: activeColor.withOpacity(0.12),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.arrow_downward_rounded,
                      color: activeColor,
                      size: 20,
                    ),
                  ),
                ),
                const SizedBox(height: 10),

                // Ke Kantong
                Text(
                  'Ke Kantong',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                  ),
                ),
                const SizedBox(height: 8),
                _buildWalletSelector(
                  wallets: provider.wallets,
                  selectedId: _selectedToWalletId,
                  onSelected: (id) => setState(() => _selectedToWalletId = id),
                  isDark: isDark,
                  theme: theme,
                ),
                const SizedBox(height: 20),
              ],

              // Description and Date row
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Description
                  Expanded(
                    child: TextFormField(
                      controller: _descriptionController,
                      focusNode: _descriptionFocusNode,
                      style: theme.textTheme.bodyLarge?.copyWith(fontSize: 14),
                      decoration: InputDecoration(
                        labelText: 'Keterangan / Catatan',
                        labelStyle: TextStyle(
                          color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                        hintText: 'cth: Kopi sore hari',
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: BorderSide(
                            color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
                          ),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: BorderSide(
                            color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
                          ),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: BorderSide(
                            color: activeColor,
                            width: 1.5,
                          ),
                        ),
                      ),
                      validator: (val) {
                        if ((_selectedCategoryId == 'cat_income_others' || _selectedCategoryId == 'cat_others') &&
                            _selectedType != 'transfer' &&
                            (val == null || val.trim().isEmpty)) {
                          return 'Harap isi keterangan';
                        }
                        return null;
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  // Date Picker Card
                  InkWell(
                    onTap: _presentDatePicker,
                    borderRadius: BorderRadius.circular(14),
                    child: Container(
                      height: 54,
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      decoration: BoxDecoration(
                        color: isDark
                            ? AppColors.darkSurface
                            : AppColors.lightSurface,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: isDark
                              ? AppColors.darkBorder
                              : AppColors.lightBorder,
                          width: 1.5,
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.calendar_month_rounded,
                            color: activeColor,
                            size: 20,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            DateFormat('dd MMM').format(_selectedDate),
                            style: theme.textTheme.bodyLarge?.copyWith(
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // Submit Button
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: activeColor,
                  foregroundColor: _getActiveTextColor(isDark),
                  shadowColor: activeColor.withOpacity(0.4),
                  elevation: 6,
                  minimumSize: const Size.fromHeight(50),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                onPressed: _submitData,
                child: Text(
                  'Simpan ${_selectedType == 'expense' ? 'Pengeluaran' : (_selectedType == 'income' ? 'Pemasukan' : 'Transfer')}',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Type Selector Segment Button Helper
  Widget _buildTypeButton(String type, String label, bool isDark) {
    final isSelected = _selectedType == type;
    Color activeColor = AppColors.primary;
    if (type == 'expense') activeColor = AppColors.danger;
    if (type == 'income') activeColor = AppColors.accent;
    if (type == 'transfer') activeColor = AppColors.info;

    final activeTextColor = (type == 'income')
        ? const Color(0xFF09090B)
        : Colors.white;

    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() {
            _selectedType = type;

            // Set default category for the type
            final provider = Provider.of<FinanceProvider>(
              context,
              listen: false,
            );
            final filtered = provider.categories
                .where((c) => c.type == type)
                .toList();
            if (filtered.isNotEmpty) {
              _selectedCategoryId = filtered.first.id;
            } else {
              _selectedCategoryId = null;
            }
          });
        },
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: isSelected ? activeColor : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            style: TextStyle(
              color: isSelected
                  ? activeTextColor
                  : (isDark
                        ? AppColors.darkTextSecondary
                        : AppColors.lightTextSecondary),
              fontWeight: FontWeight.bold,
              fontSize: 13,
            ),
          ),
        ),
      ),
    );
  }

  // Quick Amount Selector Row Helper
  Widget _buildQuickAmountRow(Color activeColor, bool isDark) {
    final shortcuts = [
      {'label': '+50rb', 'val': 50000},
      {'label': '+100rb', 'val': 100000},
      {'label': '+200rb', 'val': 200000},
      {'label': '+500rb', 'val': 500000},
    ];

    return Row(
      children: [
        ...shortcuts.map((shortcut) {
          return Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: InkWell(
                onTap: () {
                  String text = _amountController.text.replaceAll('.', '');
                  double currentAmount = double.tryParse(text) ?? 0.0;
                  double addVal = (shortcut['val'] as int).toDouble();
                  double newAmount = currentAmount + addVal;

                  final formatter = NumberFormat.decimalPattern('id');
                  setState(() {
                    _amountController.text = formatter.format(newAmount);
                  });
                },
                borderRadius: BorderRadius.circular(10),
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  decoration: BoxDecoration(
                    color: isDark ? const Color(0xFF27272A) : const Color(0xFFF4F4F6),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: isDark ? Colors.white10 : Colors.black.withOpacity(0.05),
                      width: 1,
                    ),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    shortcut['label'] as String,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: isDark ? Colors.white70 : Colors.black54,
                    ),
                  ),
                ),
              ),
            ),
          );
        }),
        // Reset Button
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: InkWell(
            onTap: () {
              setState(() {
                _amountController.clear();
              });
            },
            borderRadius: BorderRadius.circular(10),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: activeColor.withOpacity(0.12),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: activeColor.withOpacity(0.2),
                  width: 1,
                ),
              ),
              alignment: Alignment.center,
              child: Icon(
                Icons.refresh_rounded,
                size: 14,
                color: activeColor,
              ),
            ),
          ),
        ),
      ],
    );
  }

  // Wallet selector horizontal builder
  Widget _buildWalletSelector({
    required List<Wallet> wallets,
    required String? selectedId,
    required ValueChanged<String> onSelected,
    required bool isDark,
    required ThemeData theme,
  }) {
    return SizedBox(
      height: 48,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: wallets.length,
        itemBuilder: (context, index) {
          final wallet = wallets[index];
          final isSelected = selectedId == wallet.id;
          final wColor = Color(wallet.colorValue);

          return GestureDetector(
            onTap: () => onSelected(wallet.id),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              margin: const EdgeInsets.only(right: 8),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: isSelected
                    ? wColor.withOpacity(isDark ? 0.25 : 0.15)
                    : (isDark ? const Color(0xFF18181B) : Colors.white),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: isSelected
                      ? wColor
                      : (isDark ? AppColors.darkBorder : AppColors.lightBorder),
                  width: 1.8,
                ),
                boxShadow: isSelected ? [
                  BoxShadow(
                    color: wColor.withOpacity(0.15),
                    blurRadius: 8,
                    spreadRadius: 0.5,
                  )
                ] : null,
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
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: isSelected
                          ? (isDark ? Colors.white : wColor)
                          : (isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary),
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                    ),
                  ),
                  if (isSelected) ...[
                    const SizedBox(width: 6),
                    Icon(
                      Icons.check_circle_rounded,
                      color: wColor,
                      size: 14,
                    ),
                  ],
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  // Category Selector Grid builder
  Widget _buildCategorySelector({
    required List<Category> categories,
    required String? selectedId,
    required Color activeColor,
    required bool isDark,
    required ThemeData theme,
  }) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 4,
        mainAxisSpacing: 10,
        crossAxisSpacing: 10,
        childAspectRatio: 1.05,
      ),
      itemCount: categories.length,
      itemBuilder: (context, index) {
        final cat = categories[index];
        final isSelected = selectedId == cat.id;

        return GestureDetector(
          onTap: () {
            setState(() {
              _selectedCategoryId = cat.id;
              if (cat.id == 'cat_income_others' || cat.id == 'cat_others') {
                FocusScope.of(context).requestFocus(_descriptionFocusNode);
              }
            });
          },
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            padding: const EdgeInsets.symmetric(vertical: 8),
            decoration: BoxDecoration(
              color: isSelected
                  ? activeColor.withOpacity(isDark ? 0.2 : 0.1)
                  : (isDark ? const Color(0xFF18181B) : Colors.white),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: isSelected
                    ? activeColor
                    : (isDark ? AppColors.darkBorder : AppColors.lightBorder),
                width: 1.5,
              ),
              boxShadow: isSelected ? [
                BoxShadow(
                  color: activeColor.withOpacity(0.15),
                  blurRadius: 8,
                  spreadRadius: 0.5,
                )
              ] : null,
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: isSelected ? activeColor.withOpacity(0.15) : Colors.transparent,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    IconHelper.getIconData(cat.iconName),
                    color: isSelected ? activeColor : (isDark ? Colors.white60 : Colors.black54),
                    size: 20,
                  ),
                ),
                const SizedBox(height: 4),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4.0),
                  child: Text(
                    cat.name.split(' ').first,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontSize: 11,
                      fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                      color: isSelected
                          ? (isDark ? Colors.white : activeColor)
                          : (isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary),
                    ),
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
