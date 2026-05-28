import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../core/constants/colors.dart';
import '../../core/utils/formatters.dart';
import '../../models/wallet.dart';
import '../../providers/finance_provider.dart';

class ManageWalletsView extends StatefulWidget {
  const ManageWalletsView({super.key});

  @override
  State<ManageWalletsView> createState() => _ManageWalletsViewState();
}

class _ManageWalletsViewState extends State<ManageWalletsView> {
  final NumberFormat _currencyFormat = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp',
    decimalDigits: 0,
  );

  // Helper to map icon names to IconData
  IconData _getIconData(String iconName) {
    switch (iconName) {
      case 'money':
        return Icons.attach_money_rounded;
      case 'credit_card':
        return Icons.credit_card_rounded;
      case 'phone_android':
        return Icons.phone_android_rounded;
      default:
        return Icons.account_balance_wallet_rounded;
    }
  }

  // Trigger form sheet to Add/Edit Wallet
  void _showWalletFormSheet(BuildContext context, [Wallet? wallet]) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _WalletFormSheet(wallet: wallet),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final provider = Provider.of<FinanceProvider>(context);
    final wallets = provider.wallets;

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBg : AppColors.lightBg,
      appBar: AppBar(
        title: Text(
          'Kelola Kantong',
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
      body: SafeArea(
        child: wallets.isEmpty
            ? Center(
                child: Text(
                  'Belum ada kantong dompet.',
                  style: TextStyle(
                    color: isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted,
                  ),
                ),
              )
            : ListView.builder(
                padding: const EdgeInsets.all(20),
                itemCount: wallets.length,
                itemBuilder: (context, index) {
                  final wallet = wallets[index];
                  final wColor = Color(wallet.colorValue);
                  final isCardDark = wColor.computeLuminance() < 0.35;

                  return Container(
                    margin: const EdgeInsets.only(bottom: 16),
                    decoration: BoxDecoration(
                      color: wColor,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: isDark ? AppColors.darkBorder : Colors.transparent,
                        width: 1,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: wColor.withOpacity(0.2),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Material(
                      color: Colors.transparent,
                      child: InkWell(
                        onTap: () => _showWalletFormSheet(context, wallet),
                        borderRadius: BorderRadius.circular(20),
                        child: Padding(
                          padding: const EdgeInsets.all(20),
                          child: Row(
                            children: [
                              // Icon
                              Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: isCardDark 
                                      ? Colors.white.withOpacity(0.15) 
                                      : Colors.black.withOpacity(0.1),
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(
                                  _getIconData(wallet.iconName),
                                  color: isCardDark ? Colors.white : Colors.black87,
                                  size: 24,
                                ),
                              ),
                              const SizedBox(width: 16),
                              // Info
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      wallet.name,
                                      style: TextStyle(
                                        color: isCardDark ? Colors.white : Colors.black,
                                        fontWeight: FontWeight.w800,
                                        fontSize: 16,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      wallet.type.toUpperCase(),
                                      style: TextStyle(
                                        color: isCardDark 
                                            ? Colors.white.withOpacity(0.6) 
                                            : Colors.black.withOpacity(0.5),
                                        fontWeight: FontWeight.w600,
                                        fontSize: 10,
                                        letterSpacing: 1.0,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              // Balance & Actions
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Text(
                                    _currencyFormat.format(wallet.balance),
                                    style: TextStyle(
                                      color: isCardDark ? Colors.white : Colors.black,
                                      fontWeight: FontWeight.w900,
                                      fontSize: 16,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Row(
                                    children: [
                                      Icon(
                                        Icons.edit_rounded,
                                        color: isCardDark 
                                            ? Colors.white.withOpacity(0.7) 
                                            : Colors.black.withOpacity(0.6),
                                        size: 14,
                                      ),
                                      const SizedBox(width: 4),
                                      Text(
                                        'Ubah',
                                        style: TextStyle(
                                          color: isCardDark 
                                              ? Colors.white.withOpacity(0.7) 
                                              : Colors.black.withOpacity(0.6),
                                          fontSize: 11,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
      ),
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.all(20.0),
        child: ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: isDark ? AppColors.accent : const Color(0xFF09090B),
            foregroundColor: isDark ? const Color(0xFF09090B) : Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            elevation: 0,
          ),
          onPressed: () => _showWalletFormSheet(context),
          child: const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.add_rounded, size: 20),
              SizedBox(width: 8),
              Text(
                'Tambah Kantong Baru',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _WalletFormSheet extends StatefulWidget {
  final Wallet? wallet;
  const _WalletFormSheet({this.wallet});

  @override
  State<_WalletFormSheet> createState() => _WalletFormSheetState();
}

class _WalletFormSheetState extends State<_WalletFormSheet> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _balanceController;
  late String _selectedType;
  late Color _selectedColor;

  final List<Map<String, dynamic>> _types = [
    {'id': 'cash', 'label': 'Tunai (Cash)', 'icon': 'money'},
    {'id': 'bank', 'label': 'Rekening Bank', 'icon': 'credit_card'},
    {'id': 'ewallet', 'label': 'E-Wallet', 'icon': 'phone_android'},
  ];

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.wallet?.name ?? '');
    
    final formatter = NumberFormat.decimalPattern('id');
    _balanceController = TextEditingController(
      text: widget.wallet != null 
          ? formatter.format(widget.wallet!.balance.toInt()) 
          : '',
    );
    _selectedType = widget.wallet?.type ?? 'bank';
    _selectedColor = widget.wallet != null 
        ? Color(widget.wallet!.colorValue) 
        : AppColors.walletColors[0];
  }

  @override
  void dispose() {
    _nameController.dispose();
    _balanceController.dispose();
    super.dispose();
  }

  void _save(BuildContext context) {
    if (!_formKey.currentState!.validate()) return;

    final provider = Provider.of<FinanceProvider>(context, listen: false);
    final isNew = widget.wallet == null;

    final double balance = double.tryParse(_balanceController.text.replaceAll('.', '')) ?? 0.0;

    final newWallet = Wallet(
      id: widget.wallet?.id ?? 'wall_${DateTime.now().millisecondsSinceEpoch}',
      name: _nameController.text.trim(),
      balance: isNew ? balance : widget.wallet!.balance, // editing balance is handled through transactions or adjusted here
      type: _selectedType,
      colorValue: _selectedColor.value,
      iconName: _types.firstWhere((t) => t['id'] == _selectedType)['icon'],
    );

    // If editing, keep existing balance unless user specifically adjusted starting balance
    if (!isNew) {
      // In a simple offline app, we can also let them override balance directly
      newWallet.balance = balance;
    }

    provider.saveWallet(newWallet);
    Navigator.pop(context);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(isNew ? 'Kantong berhasil ditambahkan!' : 'Kantong berhasil diperbarui!'),
        backgroundColor: AppColors.accent,
      ),
    );
  }

  void _delete(BuildContext context) {
    final provider = Provider.of<FinanceProvider>(context, listen: false);
    
    if (provider.wallets.length <= 1) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Gagal: Minimal harus ada 1 kantong tersisa.'),
          backgroundColor: AppColors.danger,
        ),
      );
      return;
    }

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus Kantong?'),
        content: Text(
          'Apakah Anda yakin ingin menghapus kantong "${widget.wallet!.name}"? Semua data transaksi untuk kantong ini tidak akan otomatis terhapus.'
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal', style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.danger),
            onPressed: () {
              provider.deleteWallet(widget.wallet!.id);
              Navigator.pop(ctx); // Close Dialog
              Navigator.pop(context); // Close BottomSheet
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Kantong berhasil dihapus.'),
                  backgroundColor: AppColors.danger,
                ),
              );
            },
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final isNew = widget.wallet == null;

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
              // Pull Handle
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
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    isNew ? 'Tambah Kantong' : 'Ubah Kantong',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                    ),
                  ),
                  if (!isNew)
                    IconButton(
                      onPressed: () => _delete(context),
                      icon: const Icon(Icons.delete_outline_rounded, color: AppColors.danger),
                    ),
                ],
              ),
              const SizedBox(height: 20),

              // Name Field
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'Nama Kantong',
                  hintText: 'Contoh: Dompet Utama, Gopay, dll.',
                ),
                validator: (val) {
                  if (val == null || val.trim().isEmpty) {
                    return 'Silakan isi nama kantong';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 20),

              // Balance Field
              TextFormField(
                controller: _balanceController,
                keyboardType: TextInputType.number,
                inputFormatters: [ThousandSeparatorInputFormatter()],
                decoration: InputDecoration(
                  labelText: isNew ? 'Saldo Awal' : 'Sesuaikan Saldo',
                  prefixText: 'Rp ',
                ),
                validator: (val) {
                  if (val == null || val.trim().isEmpty) {
                    return 'Silakan isi saldo';
                  }
                  final cleanVal = val.replaceAll('.', '');
                  if (double.tryParse(cleanVal) == null) {
                    return 'Format nominal tidak valid';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 20),

              // Type Selector
              Text(
                'Tipe Kantong',
                style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Row(
                children: _types.map((type) {
                  final isSelected = _selectedType == type['id'];
                  return Expanded(
                    child: GestureDetector(
                      onTap: () => setState(() => _selectedType = type['id']),
                      child: Container(
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? (isDark ? AppColors.accent : const Color(0xFF09090B))
                              : (isDark ? AppColors.darkSurface : AppColors.lightSurface),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: isSelected
                                ? Colors.transparent
                                : (isDark ? AppColors.darkBorder : AppColors.lightBorder),
                            width: 1.5,
                          ),
                        ),
                        child: Column(
                          children: [
                            Icon(
                              type['id'] == 'cash'
                                  ? Icons.attach_money_rounded
                                  : type['id'] == 'bank'
                                      ? Icons.credit_card_rounded
                                      : Icons.phone_android_rounded,
                              color: isSelected
                                  ? (isDark ? const Color(0xFF09090B) : Colors.white)
                                  : (isDark ? Colors.white70 : Colors.black54),
                              size: 20,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              type['label'].split(' ')[0], // get short label
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                color: isSelected
                                    ? (isDark ? const Color(0xFF09090B) : Colors.white)
                                    : (isDark ? Colors.white70 : Colors.black54),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 20),

              // Color Selector
              Text(
                'Warna Kantong',
                style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),
              SizedBox(
                height: 48,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: AppColors.walletColors.length,
                  itemBuilder: (context, index) {
                    final color = AppColors.walletColors[index];
                    final isSelected = _selectedColor.value == color.value;
                    return GestureDetector(
                      onTap: () => setState(() => _selectedColor = color),
                      child: Container(
                        width: 40,
                        height: 40,
                        margin: const EdgeInsets.only(right: 12),
                        decoration: BoxDecoration(
                          color: color,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: isSelected
                                ? (isDark ? Colors.white : Colors.black)
                                : Colors.transparent,
                            width: 2.5,
                          ),
                        ),
                        child: isSelected
                            ? Icon(
                                Icons.check,
                                color: color.computeLuminance() < 0.4 ? Colors.white : Colors.black,
                                size: 18,
                              )
                            : null,
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 32),

              // Action Button
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: isDark ? AppColors.accent : const Color(0xFF09090B),
                  foregroundColor: isDark ? const Color(0xFF09090B) : Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                onPressed: () => _save(context),
                child: Text(
                  isNew ? 'Tambah Kantong' : 'Simpan Perubahan',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
