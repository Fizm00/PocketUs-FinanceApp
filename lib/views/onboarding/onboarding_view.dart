import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../core/constants/colors.dart';
import '../../core/utils/transitions.dart';
import '../../models/onboarding_item.dart';
import '../../providers/settings_provider.dart';
import '../dashboard/dashboard_view.dart';
import 'widgets/illustrations/budget_illustration.dart';
import 'widgets/illustrations/goals_illustration.dart';
import 'widgets/illustrations/wallet_illustration.dart';
import 'widgets/onboarding_dot_indicator.dart';
import 'widgets/onboarding_page.dart';

class OnboardingView extends StatefulWidget {
  const OnboardingView({super.key});

  @override
  State<OnboardingView> createState() => _OnboardingViewState();
}

class _OnboardingViewState extends State<OnboardingView> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  static const List<OnboardingItem> _items = [
    OnboardingItem(
      title: 'Kelola Banyak Kantong',
      description: 'Pisahkan keuangan Anda ke dalam berbagai Kantong (Cash, Bank, E-Wallet) dan transfer instan dengan gestur seret & lepas.',
      type: 'wallet',
    ),
    OnboardingItem(
      title: 'Limit Anggaran Cerdas',
      description: 'Tetapkan batas pengeluaran bulanan per kategori. Dapatkan selebrasi saat berhasil hemat, dan peringatan visual saat mendekati limit.',
      type: 'budget',
    ),
    OnboardingItem(
      title: 'Celengan & Rutinitas',
      description: 'Wujudkan target mimpi Anda secara bertahap dengan Goal Tracker, dan biarkan transaksi berulang tercatat otomatis tanpa repot.',
      type: 'goals',
    ),
  ];

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _onPageChanged(int index) {
    HapticFeedback.selectionClick();
    setState(() {
      _currentPage = index;
    });
  }

  void _finishOnboarding() async {
    HapticFeedback.mediumImpact();
    final settingsProvider = Provider.of<SettingsProvider>(context, listen: false);
    await settingsProvider.setOnboarded(true);
    if (mounted) {
      Navigator.of(context).pushReplacement(
        SlidePageRoute(child: const DashboardView()),
      );
    }
  }

  void _nextPage() {
    if (_currentPage < _items.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 450),
        curve: Curves.easeInOutCubic,
      );
    } else {
      _finishOnboarding();
    }
  }

  Widget _getIllustration(String type, bool isDark) {
    switch (type) {
      case 'wallet':
        return WalletIllustration(isDark: isDark);
      case 'budget':
        return BudgetIllustration(isDark: isDark);
      case 'goals':
        return GoalsIllustration(isDark: isDark);
      default:
        return const SizedBox.shrink();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBg : AppColors.lightBg,
      body: SafeArea(
        child: Column(
          children: [
            // Top Header: Logo & Skip button
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: AppColors.accent,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(
                          Icons.wallet_rounded,
                          size: 16,
                          color: Colors.black,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'PocketUs',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                          fontSize: 16,
                          letterSpacing: -0.5,
                        ),
                      ),
                    ],
                  ),
                  TextButton(
                    onPressed: _finishOnboarding,
                    style: TextButton.styleFrom(
                      foregroundColor: isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted,
                      textStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
                    ),
                    child: const Text('Lewati'),
                  ),
                ],
              ),
            ),

            // Middle PageView Content
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                onPageChanged: _onPageChanged,
                itemCount: _items.length,
                itemBuilder: (context, index) {
                  final item = _items[index];
                  return OnboardingPage(
                    title: item.title,
                    description: item.description,
                    illustration: _getIllustration(item.type, isDark),
                  );
                },
              ),
            ),

            // Bottom Action Bar: Indicator dots & Next/Start Button
            Padding(
              padding: const EdgeInsets.all(24),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Indicators
                  OnboardingDotIndicator(
                    currentIndex: _currentPage,
                    itemCount: _items.length,
                  ),

                  // Next / Start Button
                  ElevatedButton(
                    onPressed: _nextPage,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: isDark ? AppColors.accent : Colors.black,
                      foregroundColor: isDark ? Colors.black : Colors.white,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    child: AnimatedCrossFade(
                      firstChild: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: const [
                          Text('Lanjut', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                          SizedBox(width: 8),
                          Icon(Icons.arrow_forward_rounded, size: 16),
                        ],
                      ),
                      secondChild: const Text(
                        'Mulai Sekarang',
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                      ),
                      crossFadeState: _currentPage == _items.length - 1
                          ? CrossFadeState.showSecond
                          : CrossFadeState.showFirst,
                      duration: const Duration(milliseconds: 250),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
