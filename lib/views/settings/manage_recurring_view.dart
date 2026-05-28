import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/colors.dart';
import '../../core/utils/icon_helper.dart';
import '../../core/utils/formatters.dart';
import '../../models/recurring_transaction.dart';
import '../../models/category.dart';
import '../../models/wallet.dart';
import '../../providers/finance_provider.dart';
import '../widgets/fade_in_slide.dart';

class ManageRecurringView extends StatefulWidget {
  const ManageRecurringView({super.key});

  @override
  State<ManageRecurringView> createState() => _ManageRecurringViewState();
}

class _ManageRecurringViewState extends State<ManageRecurringView> {
  final _formKey = GlobalKey<FormState>();

  // Form Fields
  final TextEditingController _amountController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  String _selectedType = 'expense'; // 'expense' | 'income'
  String? _selectedWalletId;
  String? _selectedCategoryId;
  int _selectedDay = 1; // 1-31

  @override
  void dispose() {
    _amountController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  void _showAddRecurringSheet() {
    _amountController.clear();
    _descriptionController.clear();
    _selectedType = 'expense';
    _selectedDay = 1;

    final provider = Provider.of<FinanceProvider>(context, listen: false);
    if (provider.wallets.isNotEmpty) {
      _selectedWalletId = provider.wallets.first.id;
    }
    
    final expenseCategories = provider.categories.where((c) => c.type == 'expense').toList();
    if (expenseCategories.isNotEmpty) {
      _selectedCategoryId = expenseCategories.first.id;
    }

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        final isDark = Theme.of(context).brightness == Brightness.dark;
        return StatefulBuilder(
          builder: (context, setSheetState) {
            final provider = Provider.of<FinanceProvider>(context);
            final filteredCategories = provider.categories.where((c) => c.type == _selectedType).toList();
            
            // Adjust category selection if type changes
            if (_selectedCategoryId == null || !filteredCategories.any((c) => c.id == _selectedCategoryId)) {
              if (filteredCategories.isNotEmpty) {
                _selectedCategoryId = filteredCategories.first.id;
              }
            }

            final activeColor = _selectedType == 'expense' ? AppColors.danger : AppColors.success;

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
                      Center(
                        child: Container(
                          width: 40,
                          height: 4,
                          margin: const EdgeInsets.only(bottom: 16),
                          decoration: BoxDecoration(
                            color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                      ),
                      Text(
                        'Buat Transaksi Berulang',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: isDark ? Colors.white : Colors.black,
                        ),
                      ),
                      const SizedBox(height: 20),

                      // Segmented Type Selector
                      Container(
                        decoration: BoxDecoration(
                          color: isDark ? AppColors.darkSurface : AppColors.lightBorder.withAlpha(128),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: isDark ? AppColors.darkBorder : AppColors.lightBorder),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: GestureDetector(
                                onTap: () {
                                  setSheetState(() {
                                    _selectedType = 'expense';
                                    final catFiltered = provider.categories.where((c) => c.type == 'expense').toList();
                                    if (catFiltered.isNotEmpty) {
                                      _selectedCategoryId = catFiltered.first.id;
                                    }
                                  });
                                },
                                child: Container(
                                  padding: const EdgeInsets.symmetric(vertical: 10),
                                  decoration: BoxDecoration(
                                    color: _selectedType == 'expense' ? AppColors.danger : Colors.transparent,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  alignment: Alignment.center,
                                  child: Text(
                                    'Pengeluaran',
                                    style: TextStyle(
                                      color: _selectedType == 'expense' ? Colors.white : (isDark ? Colors.white60 : Colors.black54),
                                      fontWeight: FontWeight.bold,
                                      fontSize: 12,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            Expanded(
                              child: GestureDetector(
                                onTap: () {
                                  setSheetState(() {
                                    _selectedType = 'income';
                                    final catFiltered = provider.categories.where((c) => c.type == 'income').toList();
                                    if (catFiltered.isNotEmpty) {
                                      _selectedCategoryId = catFiltered.first.id;
                                    }
                                  });
                                },
                                child: Container(
                                  padding: const EdgeInsets.symmetric(vertical: 10),
                                  decoration: BoxDecoration(
                                    color: _selectedType == 'income' ? AppColors.success : Colors.transparent,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  alignment: Alignment.center,
                                  child: Text(
                                    'Pemasukan',
                                    style: TextStyle(
                                      color: _selectedType == 'income' ? Colors.black : (isDark ? Colors.white60 : Colors.black54),
                                      fontWeight: FontWeight.bold,
                                      fontSize: 12,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Nominal / Amount
                      TextFormField(
                        controller: _amountController,
                        keyboardType: TextInputType.number,
                        inputFormatters: [ThousandSeparatorInputFormatter()],
                        style: TextStyle(color: isDark ? Colors.white : Colors.black),
                        decoration: InputDecoration(
                          labelText: 'Nominal Rencana',
                          labelStyle: TextStyle(color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary),
                          prefixText: 'Rp ',
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        validator: (val) {
                          if (val == null || val.isEmpty) return 'Nominal wajib diisi';
                          final amt = double.tryParse(val.replaceAll('.', ''));
                          if (amt == null || amt <= 0) return 'Nominal harus lebih besar dari 0';
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),

                      // Description
                      TextFormField(
                        controller: _descriptionController,
                        style: TextStyle(color: isDark ? Colors.white : Colors.black),
                        decoration: InputDecoration(
                          labelText: 'Keterangan Jadwal',
                          labelStyle: TextStyle(color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary),
                          hintText: 'cth: Bayar Uang Kost / Netflix',
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        validator: (val) {
                          if (val == null || val.trim().isEmpty) return 'Keterangan tidak boleh kosong';
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),

                      // Day Selector
                      Row(
                        children: [
                          Text(
                            'Catat otomatis setiap tanggal:',
                            style: TextStyle(fontSize: 12, color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary),
                          ),
                          const SizedBox(width: 8),
                          DropdownButton<int>(
                            value: _selectedDay,
                            dropdownColor: isDark ? AppColors.darkSurface : Colors.white,
                            style: TextStyle(color: isDark ? Colors.white : Colors.black, fontWeight: FontWeight.bold),
                            items: List.generate(31, (i) => i + 1)
                                .map((day) => DropdownMenuItem(
                                      value: day,
                                      child: Text('$day'),
                                    ))
                                .toList(),
                            onChanged: (val) {
                              if (val != null) {
                                setSheetState(() => _selectedDay = val);
                              }
                            },
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),

                      // Wallet Selection
                      Text(
                        'Pilih Dompet Target',
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary),
                      ),
                      const SizedBox(height: 8),
                      SizedBox(
                        height: 48,
                        child: ListView.builder(
                          scrollDirection: Axis.horizontal,
                          itemCount: provider.wallets.length,
                          itemBuilder: (context, index) {
                            final wallet = provider.wallets[index];
                            final isSelected = _selectedWalletId == wallet.id;
                            final wColor = Color(wallet.colorValue);

                            return GestureDetector(
                              onTap: () => setSheetState(() => _selectedWalletId = wallet.id),
                              child: Container(
                                margin: const EdgeInsets.only(right: 8),
                                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                                decoration: BoxDecoration(
                                  color: isSelected ? wColor.withOpacity(0.15) : Colors.transparent,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: isSelected ? wColor : Colors.grey.withOpacity(0.3),
                                    width: 1.5,
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    Icon(IconHelper.getIconData(wallet.iconName), color: wColor, size: 16),
                                    const SizedBox(width: 8),
                                    Text(
                                      wallet.name,
                                      style: TextStyle(
                                        color: isSelected ? (isDark ? Colors.white : wColor) : (isDark ? Colors.white70 : Colors.black87),
                                        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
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
                      const SizedBox(height: 20),

                      // Category Selection
                      Text(
                        'Pilih Kategori',
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary),
                      ),
                      const SizedBox(height: 8),
                      SizedBox(
                        height: 48,
                        child: ListView.builder(
                          scrollDirection: Axis.horizontal,
                          itemCount: filteredCategories.length,
                          itemBuilder: (context, index) {
                            final category = filteredCategories[index];
                            final isSelected = _selectedCategoryId == category.id;
                            final cColor = Color(category.colorValue);

                            return GestureDetector(
                              onTap: () => setSheetState(() => _selectedCategoryId = category.id),
                              child: Container(
                                margin: const EdgeInsets.only(right: 8),
                                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                                decoration: BoxDecoration(
                                  color: isSelected ? cColor.withOpacity(0.15) : Colors.transparent,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: isSelected ? cColor : Colors.grey.withOpacity(0.3),
                                    width: 1.5,
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    Icon(IconHelper.getIconData(category.iconName), color: cColor, size: 16),
                                    const SizedBox(width: 8),
                                    Text(
                                      category.name,
                                      style: TextStyle(
                                        color: isSelected ? (isDark ? Colors.white : cColor) : (isDark ? Colors.white70 : Colors.black87),
                                        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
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
                      const SizedBox(height: 32),

                      // Submit Button
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: activeColor,
                          foregroundColor: _selectedType == 'income' ? Colors.black : Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                        ),
                        onPressed: () {
                          if (!_formKey.currentState!.validate() || _selectedWalletId == null || _selectedCategoryId == null) return;

                          final rt = RecurringTransaction(
                            id: DateTime.now().millisecondsSinceEpoch.toString(),
                            amount: double.parse(_amountController.text.replaceAll('.', '')),
                            description: _descriptionController.text.trim(),
                            type: _selectedType,
                            categoryId: _selectedCategoryId!,
                            walletId: _selectedWalletId!,
                            dayOfMonth: _selectedDay,
                            isActive: true,
                          );

                          provider.addRecurringTransaction(rt);
                          Navigator.pop(context);
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Jadwal transaksi rutin berhasil disimpan!')),
                          );
                        },
                        child: const Text('Simpan Rencana Rutin', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final provider = Provider.of<FinanceProvider>(context);
    final list = provider.recurringTransactions;

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBg : AppColors.lightBg,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_rounded, color: isDark ? Colors.white : Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Transaksi Berulang (Rutin)',
          style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold, fontSize: 18),
        ),
      ),
      body: SafeArea(
        child: list.isEmpty
            ? Center(
                child: FadeInSlide(
                  delay: Duration.zero,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(24),
                        decoration: BoxDecoration(
                          color: isDark ? Colors.white10 : Colors.black.withOpacity(0.04),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(Icons.loop_rounded, size: 64, color: isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Belum Ada Jadwal Rutin',
                        style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 8),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 40.0),
                        child: Text(
                          'Catat otomatis tagihan kos, langganan bulanan, atau gaji periodik dengan sistem scheduler lokal.',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted, fontSize: 13),
                        ),
                      ),
                      const SizedBox(height: 24),
                      ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.accent,
                          foregroundColor: const Color(0xFF09090B),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                        ),
                        onPressed: _showAddRecurringSheet,
                        icon: const Icon(Icons.add_rounded, size: 18),
                        label: const Text('Buat Jadwal Pertama', style: TextStyle(fontWeight: FontWeight.bold)),
                      ),
                    ],
                  ),
                ),
              )
            : CustomScrollView(
                slivers: [
                  SliverPadding(
                    padding: const EdgeInsets.all(20),
                    sliver: SliverList(
                      delegate: SliverChildBuilderDelegate(
                        (context, index) {
                          final rt = list[index];
                          final isIncome = rt.type == 'income';
                          final wallet = provider.wallets.firstWhere((w) => w.id == rt.walletId, orElse: () => Wallet(id: '', name: 'Dompet', balance: 0, type: '', colorValue: 0, iconName: ''));
                          final category = provider.categories.firstWhere((c) => c.id == rt.categoryId, orElse: () => Category(id: '', name: 'Lainnya', iconName: 'category', colorValue: 0, type: ''));
                          final cColor = Color(category.colorValue);

                          return FadeInSlide(
                            delay: Duration(milliseconds: index * 50),
                            child: Container(
                              margin: const EdgeInsets.only(bottom: 12),
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
                                borderRadius: BorderRadius.circular(16),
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
                                      color: cColor.withOpacity(0.12),
                                      shape: BoxShape.circle,
                                    ),
                                    child: Icon(
                                      IconHelper.getIconData(category.iconName),
                                      color: cColor,
                                      size: 20,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          rt.description,
                                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          'Tgl ${rt.dayOfMonth} • ${wallet.name}',
                                          style: TextStyle(
                                            color: isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted,
                                            fontSize: 11,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.end,
                                    children: [
                                      Text(
                                        '${isIncome ? "+" : "-"}Rp ${Formatters.formatCurrency(rt.amount)}',
                                        style: TextStyle(
                                          fontWeight: FontWeight.w900,
                                          fontSize: 14,
                                          color: isIncome ? AppColors.success : AppColors.danger,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Row(
                                        children: [
                                          Switch.adaptive(
                                            value: rt.isActive,
                                            activeColor: AppColors.accent,
                                            onChanged: (val) {
                                              provider.toggleRecurringTransaction(rt.id, val);
                                            },
                                          ),
                                          IconButton(
                                            padding: EdgeInsets.zero,
                                            constraints: const BoxConstraints(),
                                            icon: const Icon(Icons.delete_outline_rounded, color: AppColors.danger, size: 20),
                                            onPressed: () {
                                              showDialog(
                                                context: context,
                                                builder: (ctx) => AlertDialog(
                                                  backgroundColor: isDark ? AppColors.darkBg : AppColors.lightBg,
                                                  title: const Text('Hapus Jadwal?'),
                                                  content: const Text('Hapus jadwal pencatatan rutin ini? Transaksi otomatis tidak akan dibuat lagi.'),
                                                  actions: [
                                                    TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Batal', style: TextStyle(color: Colors.grey))),
                                                    ElevatedButton(
                                                      style: ElevatedButton.styleFrom(backgroundColor: AppColors.danger, foregroundColor: Colors.white),
                                                      onPressed: () {
                                                        provider.deleteRecurringTransaction(rt.id);
                                                        Navigator.pop(ctx);
                                                      },
                                                      child: const Text('Hapus'),
                                                    ),
                                                  ],
                                                ),
                                              );
                                            },
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                        childCount: list.length,
                      ),
                    ),
                  ),
                ],
              ),
      ),
      floatingActionButton: list.isEmpty
          ? null
          : FloatingActionButton(
              backgroundColor: AppColors.accent,
              foregroundColor: const Color(0xFF09090B),
              onPressed: _showAddRecurringSheet,
              child: const Icon(Icons.add_rounded),
            ),
    );
  }
}
