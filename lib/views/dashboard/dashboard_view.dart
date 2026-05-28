import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/colors.dart';
import '../../providers/finance_provider.dart';
import '../budgeting/budgeting_view.dart';
import '../widgets/add_transaction_sheet.dart';
import '../settings/settings_view.dart';
import '../analytics/analytics_view.dart';
import 'widgets/welcome_header.dart';
import 'widgets/net_worth_card.dart';
import 'widgets/insights_card.dart';
import 'widgets/wallet_grid.dart';
import 'widgets/cashflow_summary.dart';
import 'widgets/recent_transactions.dart';

class DashboardView extends StatefulWidget {
  const DashboardView({super.key});

  @override
  State<DashboardView> createState() => _DashboardViewState();
}

class _DashboardViewState extends State<DashboardView> {
  int _currentIndex = 0;

  // Home Dashboard Body composed of clean, modular sub-widgets
  Widget _buildHomeBody(FinanceProvider financeProvider) {
    return RefreshIndicator(
      onRefresh: () async {
        financeProvider.loadAllData();
        await Future.delayed(const Duration(milliseconds: 500));
      },
      child: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          // 1. Welcome Header (Welcome Message, Date & Profile avatar button)
          WelcomeHeader(
            onAvatarTap: () => setState(() => _currentIndex = 3),
          ),
          
          // 2. Net Worth Card (Gradient header panel)
          const NetWorthCard(),

          // Smart Financial Insights card
          const SliverToBoxAdapter(
            child: InsightsCard(),
          ),

          // 3. Wallet List (Grid 2x2 with rounded rect category colors & icons)
          const WalletGridSection(),

          // 4. Cashflow Summary (Row of Income/Expense cards)
          const CashflowSummary(),

          // 5. Recent Transactions (Dismissible history list)
          const RecentTransactionsSection(),

          // Bottom spacing for navigation bar overlay
          const SliverToBoxAdapter(
            child: SizedBox(height: 80),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final financeProvider = Provider.of<FinanceProvider>(context);

    Widget activeBody;
    switch (_currentIndex) {
      case 0:
        activeBody = _buildHomeBody(financeProvider);
        break;
      case 1:
        activeBody = const AnalyticsView();
        break;
      case 2:
        activeBody = const BudgetingView();
        break;
      case 3:
        activeBody = SettingsView(
          onTabChanged: (index) {
            setState(() {
              _currentIndex = index;
            });
          },
        );
        break;
      default:
        activeBody = _buildHomeBody(financeProvider);
    }

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBg : AppColors.lightBg,
      extendBody: true, // Let scroll body layout behind the bottom bar
      body: SafeArea(
        bottom: false,
        child: activeBody,
      ),
      bottomNavigationBar: _buildBottomNavBar(theme, isDark),
    );
  }

  Widget _buildBottomNavBar(ThemeData theme, bool isDark) {
    return Container(
      margin: const EdgeInsets.fromLTRB(24, 0, 24, 20),
      height: 80,
      decoration: BoxDecoration(
        color: const Color(0xFF09090B), // High-end dark nav bar
        borderRadius: BorderRadius.circular(36),
        border: Border.all(
          color: Colors.white.withOpacity(0.08),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.25),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildNavItem(0, Icons.home_rounded, 'Home'),
          _buildNavItem(1, Icons.bar_chart_rounded, 'Analisis'),
          
          // Prominent floating action button in the center
          GestureDetector(
            onTap: () {
              showModalBottomSheet(
                context: context,
                isScrollControlled: true,
                backgroundColor: Colors.transparent,
                builder: (context) => const AddTransactionSheet(),
              );
            },
            child: Container(
              width: 52,
              height: 52,
              decoration: const BoxDecoration(
                color: AppColors.accent, // Neon Lime Green
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.add_rounded,
                color: Color(0xFF09090B),
                size: 28,
              ),
            ),
          ),
          
          _buildNavItem(2, Icons.account_balance_wallet_rounded, 'Budgets'),
          _buildNavItem(3, Icons.settings_rounded, 'Profil'),
        ],
      ),
    );
  }

  Widget _buildNavItem(int index, IconData icon, String label) {
    final isSelected = _currentIndex == index;
    return GestureDetector(
      onTap: () => setState(() => _currentIndex = index),
      behavior: HitTestBehavior.opaque,
      child: SizedBox(
        width: 52,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              color: isSelected 
                  ? AppColors.accent 
                  : Colors.white.withOpacity(0.4),
              size: 24,
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                color: isSelected 
                    ? AppColors.accent 
                    : Colors.white.withOpacity(0.4),
                fontSize: 10,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}
