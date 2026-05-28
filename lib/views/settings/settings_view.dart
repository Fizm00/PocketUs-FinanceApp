import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:csv/csv.dart';
import '../../core/constants/colors.dart';
import '../../models/category.dart';
import '../../models/wallet.dart';
import '../../providers/finance_provider.dart';
import '../../providers/settings_provider.dart';
import '../dashboard/all_transactions_view.dart';
import '../dashboard/manage_wallets_view.dart';
import '../widgets/fade_in_slide.dart';
import '../goals/manage_goals_view.dart';
import 'manage_recurring_view.dart';
import 'widgets/profile_card.dart';
import 'widgets/stat_card.dart';
import 'widgets/saving_target_card.dart';
import '../../core/utils/transitions.dart';
import 'widgets/finance_preferences_card.dart';
import 'widgets/setting_row_tile.dart';
import 'widgets/theme_selector.dart';
import 'widgets/reset_data_button.dart';

class SettingsView extends StatefulWidget {
  final Function(int)? onTabChanged;
  const SettingsView({super.key, this.onTabChanged});

  @override
  State<SettingsView> createState() => _SettingsViewState();
}

class _SettingsViewState extends State<SettingsView> {
  bool _isExporting = false;

  Future<void> _exportToCSV() async {
    setState(() => _isExporting = true);

    try {
      final financeProvider = Provider.of<FinanceProvider>(context, listen: false);
      final transactions = financeProvider.transactions;
      final wallets = financeProvider.wallets;
      final categories = financeProvider.categories;

      if (transactions.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Belum ada riwayat transaksi untuk diekspor!')),
        );
        setState(() => _isExporting = false);
        return;
      }

      // 1. Prepare CSV Headers and Rows
      List<List<dynamic>> rows = [];
      rows.add([
        'ID Transaksi',
        'Tanggal',
        'Keterangan',
        'Tipe',
        'Kategori',
        'Dari Kantong (Dompet)',
        'Ke Kantong (Tujuan Transfer)',
        'Nominal (Rupiah)'
      ]);

      for (var tx in transactions) {
        // Resolve Category
        final category = categories.firstWhere(
          (c) => c.id == tx.categoryId,
          orElse: () => Category(
            id: 'cat_others',
            name: 'Lain-lain',
            iconName: 'category',
            colorValue: 0xFF6B7280,
            type: 'expense',
          ),
        );

        // Resolve Source Wallet
        final sourceWallet = wallets.firstWhere(
          (w) => w.id == tx.walletId,
          orElse: () => Wallet(
            id: 'unknown',
            name: 'Unknown',
            balance: 0.0,
            type: 'cash',
            colorValue: 0xFF6B7280,
            iconName: 'money',
          ),
        );

        // Resolve Target Wallet (for transfers)
        String destWalletName = '-';
        if (tx.type == 'transfer' && tx.toWalletId != null) {
          final destWallet = wallets.firstWhere(
            (w) => w.id == tx.toWalletId,
            orElse: () => Wallet(
              id: 'unknown',
              name: 'Unknown',
              balance: 0.0,
              type: 'cash',
              colorValue: 0xFF6B7280,
              iconName: 'money',
            ),
          );
          destWalletName = destWallet.name;
        }

        rows.add([
          tx.id,
          DateFormat('yyyy-MM-dd HH:mm:ss').format(tx.date),
          tx.description,
          tx.type == 'expense' ? 'Pengeluaran' : (tx.type == 'income' ? 'Pemasukan' : 'Transfer'),
          category.name,
          sourceWallet.name,
          destWalletName,
          tx.amount.toInt(),
        ]);
      }

      // 2. Convert to CSV string
      String csvData = const ListToCsvConverter(fieldDelimiter: ';').convert(rows);

      // 3. Write to temporary file
      final directory = await getTemporaryDirectory();
      final String filePath = '${directory.path}/pocketus_ekspor_${DateFormat('yyyyMMdd').format(DateTime.now())}.csv';
      final File file = File(filePath);
      await file.writeAsString(csvData);

      // 4. Share CSV File using Share Plus
      final result = await Share.shareXFiles(
        [XFile(filePath)],
        text: 'Ekspor Data Transaksi Keuangan PocketUs',
        subject: 'PocketUs Backup CSV',
      );

      if (result.status == ShareResultStatus.success) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Data berhasil diekspor dan dibagikan!')),
          );
        }
      }
    } catch (e) {
      debugPrint("Error exporting CSV: $e");
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal mengekspor data: $e')),
        );
      }
    } finally {
      setState(() => _isExporting = false);
    }
  }

  Future<void> _handleBiometricToggle(bool value) async {
    final settingsProvider = Provider.of<SettingsProvider>(context, listen: false);
    
    if (value) {
      final isSupported = await settingsProvider.isBiometricSupported;
      if (!isSupported) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Perangkat tidak mendukung biometrik atau sensor tidak aktif!'),
              backgroundColor: AppColors.danger,
            ),
          );
        }
        return;
      }

      final authenticated = await settingsProvider.authenticate();
      if (authenticated) {
        await settingsProvider.setBiometricEnabled(true);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Kunci Keamanan Biometrik berhasil diaktifkan!')),
          );
        }
      }
    } else {
      await settingsProvider.setBiometricEnabled(false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Kunci Keamanan Biometrik dinonaktifkan!')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final settingsProvider = Provider.of<SettingsProvider>(context);
    final financeProvider = Provider.of<FinanceProvider>(context);

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBg : AppColors.lightBg,
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            // Settings Header
            SliverPadding(
              padding: const EdgeInsets.only(left: 20, right: 20, top: 24, bottom: 8),
              sliver: SliverToBoxAdapter(
                child: FadeInSlide(
                  delay: Duration.zero,
                  child: Row(
                    children: [
                      Text(
                        'Settings',
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontSize: 26,
                          fontWeight: FontWeight.w900,
                          letterSpacing: -0.5,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // Profile Card Section
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              sliver: SliverToBoxAdapter(
                child: FadeInSlide(
                  delay: const Duration(milliseconds: 100),
                  child: const ProfileCard(),
                ),
              ),
            ),
            
            // Financial stats card grid
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              sliver: SliverGrid(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  childAspectRatio: 1.25,
                ),
                delegate: SliverChildListDelegate([
                  FadeInSlide(
                    delay: const Duration(milliseconds: 200),
                    child: StatCard(
                      title: 'Total Transaksi',
                      value: '${financeProvider.transactions.length} Log',
                      subtext: 'Bulan ini',
                      icon: Icons.receipt_long_rounded,
                      isHighlighted: true,
                      onTap: () {
                        Navigator.push(
                          context,
                          SlidePageRoute(child: const AllTransactionsView()),
                        );
                      },
                    ),
                  ),
                  FadeInSlide(
                    delay: const Duration(milliseconds: 250),
                    child: StatCard(
                      title: 'Kantong Aktif',
                      value: '${financeProvider.wallets.length} Dompet',
                      subtext: 'Terhubung',
                      icon: Icons.account_balance_wallet_rounded,
                      onTap: () {
                        Navigator.push(
                          context,
                          SlidePageRoute(child: const ManageWalletsView()),
                        );
                      },
                    ),
                  ),
                  FadeInSlide(
                    delay: const Duration(milliseconds: 300),
                    child: StatCard(
                      title: 'Anggaran Bulanan',
                      value: '${financeProvider.budgets.length} Batas',
                      subtext: 'Pos pengeluaran',
                      icon: Icons.analytics_rounded,
                      onTap: () {
                        widget.onTabChanged?.call(2); // Go to budgeting tab
                      },
                    ),
                  ),
                  FadeInSlide(
                    delay: const Duration(milliseconds: 350),
                    child: StatCard(
                      title: 'Total Aset',
                      value: NumberFormat.compactCurrency(
                        locale: 'id_ID',
                        symbol: 'Rp',
                        decimalDigits: 0,
                      ).format(financeProvider.wallets.fold(0.0, (sum, w) => sum + w.balance)),
                      subtext: 'Seluruh kantong',
                      icon: Icons.monetization_on_rounded,
                      onTap: () {
                        widget.onTabChanged?.call(0); // Go to dashboard tab
                      },
                    ),
                  ),
                ]),
              ),
            ),

            // General Settings List Section
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  // Target Tabungan Bulanan Card
                  FadeInSlide(
                    delay: const Duration(milliseconds: 400),
                    child: const SavingTargetCard(),
                  ),
                  const SizedBox(height: 12),

                  // Preferensi Keuangan
                  FadeInSlide(
                    delay: const Duration(milliseconds: 450),
                    child: const FinancePreferencesCard(),
                  ),
                  const SizedBox(height: 12),

                  // Celengan Impian Card
                  FadeInSlide(
                    delay: const Duration(milliseconds: 460),
                    child: SettingRowTile(
                      icon: Icons.savings_rounded,
                      label: 'Celengan Impian',
                      onTap: () {
                        Navigator.push(
                          context,
                          SlidePageRoute(child: const ManageGoalsView()),
                        );
                      },
                      trailing: Icon(
                        Icons.arrow_forward_ios_rounded,
                        color: isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted,
                        size: 14,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Transaksi Berulang Card
                  FadeInSlide(
                    delay: const Duration(milliseconds: 480),
                    child: SettingRowTile(
                      icon: Icons.loop_rounded,
                      label: 'Transaksi Berulang (Rutin)',
                      onTap: () {
                        Navigator.push(
                          context,
                          SlidePageRoute(child: const ManageRecurringView()),
                        );
                      },
                      trailing: Icon(
                        Icons.arrow_forward_ios_rounded,
                        color: isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted,
                        size: 14,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Toggle Biometric
                  FadeInSlide(
                    delay: const Duration(milliseconds: 500),
                    child: SettingRowTile(
                      icon: Icons.fingerprint_rounded,
                      label: 'Keamanan Biometrik',
                      trailing: Switch(
                        value: settingsProvider.isBiometricEnabled,
                        activeColor: AppColors.accent,
                        onChanged: _handleBiometricToggle,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Theme settings inline card
                  FadeInSlide(
                    delay: const Duration(milliseconds: 550),
                    child: const ThemeSelector(),
                  ),
                  const SizedBox(height: 12),

                  // Backup CSV setting
                  FadeInSlide(
                    delay: const Duration(milliseconds: 600),
                    child: SettingRowTile(
                      icon: Icons.share_rounded,
                      label: 'Ekspor Riwayat CSV (Excel)',
                      onTap: _isExporting ? null : _exportToCSV,
                      trailing: _isExporting
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(strokeWidth: 2, valueColor: AlwaysStoppedAnimation<Color>(Colors.white)),
                            )
                          : Icon(Icons.arrow_forward_ios_rounded, color: isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted, size: 14),
                    ),
                  ),
                  const SizedBox(height: 12),

                  // FAQ
                  FadeInSlide(
                    delay: const Duration(milliseconds: 650),
                    child: SettingRowTile(
                      icon: Icons.help_outline_rounded,
                      label: 'FAQ / Pertanyaan Umum',
                      onTap: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('PocketUs menyimpan data 100% lokal pada memori handphone Anda.')),
                        );
                      },
                      trailing: Icon(Icons.arrow_forward_ios_rounded, color: isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted, size: 14),
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Terms of Service
                  FadeInSlide(
                    delay: const Duration(milliseconds: 700),
                    child: SettingRowTile(
                      icon: Icons.description_rounded,
                      label: 'Syarat & Ketentuan Layanan',
                      onTap: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Aplikasi PocketUs bersifat offline dan gratis untuk kebutuhan pencatatan keuangan pribadi.')),
                        );
                      },
                      trailing: Icon(Icons.arrow_forward_ios_rounded, color: isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted, size: 14),
                    ),
                  ),
                  const SizedBox(height: 32),

                  // Reset Data Button
                  FadeInSlide(
                    delay: const Duration(milliseconds: 750),
                    child: const ResetDataButton(),
                  ),
                  const SizedBox(height: 24),

                  // INFO VERSION CARD
                  FadeInSlide(
                    delay: const Duration(milliseconds: 800),
                    child: Center(
                      child: Column(
                        children: [
                          const Text(
                            'PocketUs v1.0.0',
                            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Colors.grey),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '100% Offline & Private Finance Tracker',
                            style: TextStyle(fontSize: 10, color: isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 100), // Spacing bottom
                ]),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
