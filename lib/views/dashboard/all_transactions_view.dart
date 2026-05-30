import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../core/constants/colors.dart';
import '../../core/utils/icon_helper.dart';
import '../../core/utils/formatters.dart';
import '../../models/category.dart';
import '../../models/wallet.dart';
import '../../providers/finance_provider.dart';
import '../widgets/fade_in_slide.dart';

class AllTransactionsView extends StatefulWidget {
  const AllTransactionsView({super.key});

  @override
  State<AllTransactionsView> createState() => _AllTransactionsViewState();
}

class _AllTransactionsViewState extends State<AllTransactionsView> {
  final TextEditingController _searchController = TextEditingController();
  final TextEditingController _minAmountController = TextEditingController();
  final TextEditingController _maxAmountController = TextEditingController();

  String _selectedFilter = 'all'; // all, expense, income, transfer
  String _searchQuery = '';

  // Advanced Filter state
  DateTimeRange? _selectedDateRange;
  final Set<String> _selectedCategoryIds = {};
  final Set<String> _selectedWalletIds = {};

  final NumberFormat _currencyFormat = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp',
    decimalDigits: 0,
  );

  @override
  void dispose() {
    _searchController.dispose();
    _minAmountController.dispose();
    _maxAmountController.dispose();
    super.dispose();
  }

  void _showFilterSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        final isDark = Theme.of(context).brightness == Brightness.dark;
        final financeProvider = Provider.of<FinanceProvider>(context, listen: false);

        return StatefulBuilder(
          builder: (context, setSheetState) {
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
                  color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
                  width: 1,
                ),
              ),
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
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Filter Canggih',
                          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                        ),
                        TextButton(
                          onPressed: () {
                            setSheetState(() {
                              _selectedDateRange = null;
                              _minAmountController.clear();
                              _maxAmountController.clear();
                              _selectedCategoryIds.clear();
                              _selectedWalletIds.clear();
                            });
                          },
                          child: const Text('Reset', style: TextStyle(color: AppColors.danger, fontWeight: FontWeight.bold)),
                        ),
                      ],
                    ),
                    const Divider(height: 20),

                    // Date Range Picker Row
                    const Text('Rentang Tanggal', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                    const SizedBox(height: 8),
                    InkWell(
                      onTap: () async {
                        final picked = await showDateRangePicker(
                          context: context,
                          firstDate: DateTime(2025),
                          lastDate: DateTime.now(),
                          initialDateRange: _selectedDateRange,
                          builder: (context, child) {
                            return Theme(
                              data: Theme.of(context).copyWith(
                                colorScheme: isDark
                                    ? const ColorScheme.dark(primary: AppColors.accent, onPrimary: Colors.black, surface: AppColors.darkSurface)
                                    : const ColorScheme.light(primary: Colors.black, onPrimary: Colors.white, surface: Colors.white),
                              ),
                              child: child!,
                            );
                          },
                        );
                        if (picked != null) {
                          setSheetState(() => _selectedDateRange = picked);
                        }
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                        decoration: BoxDecoration(
                          border: Border.all(color: isDark ? AppColors.darkBorder : AppColors.lightBorder),
                          borderRadius: BorderRadius.circular(12),
                          color: isDark ? AppColors.darkSurface : Colors.white,
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              _selectedDateRange == null
                                  ? 'Semua Waktu'
                                  : '${DateFormat('dd/MM/yy').format(_selectedDateRange!.start)} - ${DateFormat('dd/MM/yy').format(_selectedDateRange!.end)}',
                              style: const TextStyle(fontSize: 13),
                            ),
                            Icon(Icons.calendar_month_rounded, size: 18, color: isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Amount Range Inputs
                    const Text('Rentang Nominal', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            controller: _minAmountController,
                            keyboardType: TextInputType.number,
                            inputFormatters: [ThousandSeparatorInputFormatter()],
                            style: TextStyle(color: isDark ? Colors.white : Colors.black, fontSize: 13),
                            decoration: InputDecoration(
                              labelText: 'Min (Rp)',
                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: TextFormField(
                            controller: _maxAmountController,
                            keyboardType: TextInputType.number,
                            inputFormatters: [ThousandSeparatorInputFormatter()],
                            style: TextStyle(color: isDark ? Colors.white : Colors.black, fontSize: 13),
                            decoration: InputDecoration(
                              labelText: 'Max (Rp)',
                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),

                    // Wallet Chips Selector
                    const Text('Kantong Dompet', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                    const SizedBox(height: 8),
                    SizedBox(
                      height: 38,
                      child: ListView.builder(
                        scrollDirection: Axis.horizontal,
                        itemCount: financeProvider.wallets.length,
                        itemBuilder: (context, index) {
                          final wallet = financeProvider.wallets[index];
                          final isSel = _selectedWalletIds.contains(wallet.id);
                          final wColor = Color(wallet.colorValue);

                          return GestureDetector(
                            onTap: () {
                              setSheetState(() {
                                if (isSel) {
                                  _selectedWalletIds.remove(wallet.id);
                                } else {
                                  _selectedWalletIds.add(wallet.id);
                                }
                              });
                            },
                            child: Container(
                              margin: const EdgeInsets.only(right: 8),
                              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                              decoration: BoxDecoration(
                                color: isSel ? wColor.withOpacity(0.2) : Colors.transparent,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: isSel ? wColor : Colors.grey.withOpacity(0.3),
                                  width: 1.5,
                                ),
                              ),
                              child: Row(
                                children: [
                                  Icon(IconHelper.getIconData(wallet.iconName), color: wColor, size: 14),
                                  const SizedBox(width: 6),
                                  Text(
                                    wallet.name,
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: isSel ? FontWeight.bold : FontWeight.normal,
                                      color: isSel ? (isDark ? Colors.white : wColor) : (isDark ? Colors.white70 : Colors.black87),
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

                    // Category Chips Selector
                    const Text('Kategori', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                    const SizedBox(height: 8),
                    SizedBox(
                      height: 38,
                      child: ListView.builder(
                        scrollDirection: Axis.horizontal,
                        itemCount: financeProvider.categories.length,
                        itemBuilder: (context, index) {
                          final category = financeProvider.categories[index];
                          final isSel = _selectedCategoryIds.contains(category.id);
                          final cColor = Color(category.colorValue);

                          return GestureDetector(
                            onTap: () {
                              setSheetState(() {
                                if (isSel) {
                                  _selectedCategoryIds.remove(category.id);
                                } else {
                                  _selectedCategoryIds.add(category.id);
                                }
                              });
                            },
                            child: Container(
                              margin: const EdgeInsets.only(right: 8),
                              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                              decoration: BoxDecoration(
                                color: isSel ? cColor.withOpacity(0.2) : Colors.transparent,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: isSel ? cColor : Colors.grey.withOpacity(0.3),
                                  width: 1.5,
                                ),
                              ),
                              child: Row(
                                children: [
                                  Icon(IconHelper.getIconData(category.iconName), color: cColor, size: 14),
                                  const SizedBox(width: 6),
                                  Text(
                                    category.name,
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: isSel ? FontWeight.bold : FontWeight.normal,
                                      color: isSel ? (isDark ? Colors.white : cColor) : (isDark ? Colors.white70 : Colors.black87),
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

                    // Apply Button
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: isDark ? AppColors.accent : const Color(0xFF09090B),
                        foregroundColor: isDark ? Colors.black : Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                      ),
                      onPressed: () {
                        // Apply filters
                        setState(() {});
                        Navigator.pop(context);
                      },
                      child: const Text('Terapkan Filter', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                    ),
                  ],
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
    final financeProvider = Provider.of<FinanceProvider>(context);

    // Advanced search / filtering calculations
    final minAmt = double.tryParse(_minAmountController.text.replaceAll('.', ''));
    final maxAmt = double.tryParse(_maxAmountController.text.replaceAll('.', ''));
    final query = _searchQuery.trim().toLowerCase();

    // Cache categories and wallets names in lowercase for fast lookups
    final Map<String, String> categoryNameLower = {
      for (final c in financeProvider.categories) c.id: c.name.toLowerCase()
    };
    final Map<String, String> walletNameLower = {
      for (final w in financeProvider.wallets) w.id: w.name.toLowerCase()
    };

    final filteredTransactions = financeProvider.transactions.where((tx) {
      // 1. Filter by transaction type
      if (_selectedFilter != 'all' && tx.type != _selectedFilter) return false;

      // 2. Filter by category selection
      if (_selectedCategoryIds.isNotEmpty && !_selectedCategoryIds.contains(tx.categoryId)) {
        return false;
      }

      // 3. Filter by wallet selection
      if (_selectedWalletIds.isNotEmpty && !_selectedWalletIds.contains(tx.walletId)) {
        return false;
      }

      // 4. Filter by amount range
      if (minAmt != null && tx.amount < minAmt) return false;
      if (maxAmt != null && tx.amount > maxAmt) return false;

      // 5. Filter by date range
      if (_selectedDateRange != null) {
        final start = DateTime(_selectedDateRange!.start.year, _selectedDateRange!.start.month, _selectedDateRange!.start.day, 0, 0, 0);
        final end = DateTime(_selectedDateRange!.end.year, _selectedDateRange!.end.month, _selectedDateRange!.end.day, 23, 59, 59);
        if (tx.date.isBefore(start) || tx.date.isAfter(end)) return false;
      }

      // 6. Filter by search query (only run string operations if query is not empty)
      if (query.isNotEmpty) {
        final matchesDesc = tx.description.toLowerCase().contains(query);
        final matchesCat = categoryNameLower[tx.categoryId]?.contains(query) ?? false;
        final matchesWall = walletNameLower[tx.walletId]?.contains(query) ?? false;
        if (!matchesDesc && !matchesCat && !matchesWall) return false;
      }

      return true;
    }).toList();

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBg : AppColors.lightBg,
      appBar: AppBar(
        title: Text(
          'Semua Transaksi',
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w900,
            fontSize: 20,
          ),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back_ios_new_rounded,
            color: isDark ? Colors.white : Colors.black,
            size: 20,
          ),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Column(
        children: [
          // 1. Search Bar + Filter Trigger
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _searchController,
                    onChanged: (val) => setState(() => _searchQuery = val),
                    style: TextStyle(color: isDark ? Colors.white : Colors.black),
                    decoration: InputDecoration(
                      hintText: 'Cari catatan, dompet, kategori...',
                      prefixIcon: Icon(
                        Icons.search_rounded,
                        color: isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted,
                      ),
                      suffixIcon: _searchQuery.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.clear_rounded, size: 18),
                              onPressed: () {
                                _searchController.clear();
                                setState(() => _searchQuery = '');
                              },
                            )
                          : null,
                      contentPadding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                // Premium filter button
                InkWell(
                  onTap: _showFilterSheet,
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: (_selectedDateRange != null || minAmt != null || maxAmt != null || _selectedCategoryIds.isNotEmpty || _selectedWalletIds.isNotEmpty)
                            ? AppColors.accent
                            : (isDark ? AppColors.darkBorder : AppColors.lightBorder),
                        width: 1.5,
                      ),
                    ),
                    child: Icon(
                      Icons.filter_list_rounded,
                      color: (_selectedDateRange != null || minAmt != null || maxAmt != null || _selectedCategoryIds.isNotEmpty || _selectedWalletIds.isNotEmpty)
                          ? AppColors.accent
                          : (isDark ? Colors.white60 : Colors.black54),
                      size: 22,
                    ),
                  ),
                ),
              ],
            ),
          ),

          // 2. Filter Chips (type segments)
          Padding(
            padding: const EdgeInsets.only(bottom: 16, top: 8),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                children: [
                  _buildFilterChip('all', 'Semua', isDark),
                  _buildFilterChip('expense', 'Pengeluaran', isDark),
                  _buildFilterChip('income', 'Pemasukan', isDark),
                  _buildFilterChip('transfer', 'Transfer', isDark),
                ],
              ),
            ),
          ),

          // 3. Transactions List
          Expanded(
            child: filteredTransactions.isEmpty
                ? Center(
                    child: Text(
                      'Tidak ada transaksi ditemukan.',
                      style: TextStyle(
                        color: isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted,
                      ),
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    itemCount: filteredTransactions.length,
                    itemBuilder: (context, index) {
                      final tx = filteredTransactions[index];
                      final isIncome = tx.type == 'income';
                      final isDeposit = tx.type == 'goal_deposit';
                      final isWithdraw = tx.type == 'goal_withdraw';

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

                      // Find wallet name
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

                      // Display label logic
                      String subtitleText = '$catName • $walletName';
                      IconData displayIcon = catIcon;
                      Color iconColor = isDark ? const Color(0xFFF8FAFC) : const Color(0xFF3F3F46);

                      if (tx.type == 'transfer' && tx.toWalletId != null) {
                        final targetWallet = financeProvider.wallets.firstWhere(
                          (w) => w.id == tx.toWalletId,
                          orElse: () => Wallet(id: '', name: 'Tujuan', balance: 0, type: '', colorValue: 0, iconName: ''),
                        );
                        subtitleText = 'Transfer ke ${targetWallet.name} • $walletName';
                        displayIcon = Icons.swap_horiz_rounded;
                      } else if (isDeposit) {
                        subtitleText = 'Celengan • $walletName';
                        displayIcon = Icons.savings_rounded;
                        iconColor = AppColors.success;
                      } else if (isWithdraw) {
                        subtitleText = 'Tarik Celengan • $walletName';
                        displayIcon = Icons.outbox_rounded;
                        iconColor = AppColors.danger;
                      }

                      return Dismissible(
                        key: Key(tx.id),
                        direction: DismissDirection.endToStart,
                        background: Container(
                          alignment: Alignment.centerRight,
                          padding: const EdgeInsets.only(right: 20),
                          decoration: BoxDecoration(
                            color: AppColors.danger,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(Icons.delete_rounded, color: Colors.white),
                        ),
                        confirmDismiss: (dir) async {
                          return await showDialog<bool>(
                            context: context,
                            builder: (ctx) => AlertDialog(
                              backgroundColor: isDark ? AppColors.darkBg : AppColors.lightBg,
                              title: const Text('Hapus Transaksi?'),
                              content: const Text('Apakah Anda yakin ingin menghapus transaksi ini? Saldo dompet dan celengan terkait akan disesuaikan kembali.'),
                              actions: [
                                TextButton(
                                  onPressed: () => Navigator.pop(ctx, false),
                                  child: const Text('Batal', style: TextStyle(color: Colors.grey)),
                                ),
                                ElevatedButton(
                                  style: ElevatedButton.styleFrom(backgroundColor: AppColors.danger, foregroundColor: Colors.white),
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
                        child: FadeInSlide(
                          delay: Duration(milliseconds: index < 8 ? index * 50 : 0),
                          child: Container(
                            margin: const EdgeInsets.only(bottom: 12),
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: isDark ? AppColors.darkBorder : AppColors.lightBorder.withOpacity(0.5),
                                width: 1,
                              ),
                            ),
                            child: Row(
                              children: [
                                // Icon
                                Container(
                                  padding: const EdgeInsets.all(10),
                                  decoration: BoxDecoration(
                                    color: isDark ? const Color(0xFF27272A) : const Color(0xFFE4E4E7),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Icon(
                                    displayIcon,
                                    color: iconColor,
                                    size: 20,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                // Description & details
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        tx.description.isEmpty
                                            ? (tx.type == 'transfer' ? 'Transfer Saldo' : catName)
                                            : tx.description,
                                        style: theme.textTheme.bodyLarge?.copyWith(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 14,
                                          color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        subtitleText,
                                        style: theme.textTheme.bodyMedium?.copyWith(
                                          fontSize: 11,
                                          color: isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                // Amount & Date
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    Text(
                                      '${isIncome || isWithdraw ? '+' : (tx.type == 'transfer' ? '' : '-')}${_currencyFormat.format(tx.amount)}',
                                      style: theme.textTheme.bodyLarge?.copyWith(
                                        fontWeight: FontWeight.w900,
                                        color: isIncome || isWithdraw
                                            ? (isDark ? AppColors.success : const Color(0xFF15803D))
                                            : (tx.type == 'transfer' ? AppColors.info : AppColors.danger),
                                        fontSize: 15,
                                        letterSpacing: -0.5,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      DateFormat('dd MMM yyyy').format(tx.date),
                                      style: theme.textTheme.bodyMedium?.copyWith(
                                        fontSize: 10,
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
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip(String value, String label, bool isDark) {
    final isSelected = _selectedFilter == value;
    return GestureDetector(
      onTap: () => setState(() => _selectedFilter = value),
      child: Container(
        margin: const EdgeInsets.only(right: 8),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected
              ? (isDark ? AppColors.accent : const Color(0xFF09090B))
              : (isDark ? AppColors.darkSurface : AppColors.lightSurface),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected
                ? Colors.transparent
                : (isDark ? AppColors.darkBorder : AppColors.lightBorder),
            width: 1.5,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected
                ? (isDark ? const Color(0xFF09090B) : Colors.white)
                : (isDark ? Colors.white70 : Colors.black54),
            fontWeight: FontWeight.bold,
            fontSize: 12,
          ),
        ),
      ),
    );
  }
}
