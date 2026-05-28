import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/colors.dart';
import '../../providers/settings_provider.dart';
import '../dashboard/dashboard_view.dart';
import '../onboarding/onboarding_view.dart';
import 'widgets/geometric_grid_background.dart';
import 'widgets/monogram_logo.dart';
import 'widgets/biometric_pulse.dart';

class SplashView extends StatefulWidget {
  const SplashView({super.key});

  @override
  State<SplashView> createState() => _SplashViewState();
}

class _SplashViewState extends State<SplashView> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _logoScale;
  late Animation<double> _logoFade;
  late Animation<double> _appNameFade;
  late Animation<double> _appNameSpacing;
  late Animation<double> _taglineFade;
  late Animation<double> _loadingProgress;
  
  bool _isLocked = false;
  bool _isAuthenticating = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    );

    _logoScale = Tween<double>(begin: 0.5, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: const Interval(0.0, 0.5, curve: Curves.easeOutBack)),
    );

    _logoFade = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: const Interval(0.0, 0.4, curve: Curves.easeIn)),
    );

    _appNameFade = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: const Interval(0.3, 0.7, curve: Curves.easeIn)),
    );

    _appNameSpacing = Tween<double>(begin: 8.0, end: -0.5).animate(
      CurvedAnimation(parent: _controller, curve: const Interval(0.3, 0.8, curve: Curves.easeOutCubic)),
    );

    _taglineFade = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: const Interval(0.5, 0.9, curve: Curves.easeIn)),
    );

    _loadingProgress = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: const Interval(0.0, 1.0, curve: Curves.easeInOut)),
    );

    _controller.forward().then((_) {
      _checkSecurity();
    });
  }

  Future<void> _checkSecurity() async {
    if (!mounted) return;
    final settingsProvider = Provider.of<SettingsProvider>(context, listen: false);

    if (settingsProvider.isBiometricEnabled) {
      setState(() {
        _isLocked = true;
      });
      await _authenticate();
    } else {
      _navigateToDashboard();
    }
  }

  Future<void> _authenticate() async {
    if (_isAuthenticating) return;
    setState(() {
      _isAuthenticating = true;
    });

    final settingsProvider = Provider.of<SettingsProvider>(context, listen: false);
    final success = await settingsProvider.authenticate();

    if (mounted) {
      setState(() {
        _isAuthenticating = false;
      });
      if (success) {
        _navigateToDashboard();
      }
    }
  }

  void _navigateToDashboard() {
    if (mounted) {
      final settingsProvider = Provider.of<SettingsProvider>(context, listen: false);
      if (settingsProvider.isOnboarded) {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (context) => const DashboardView()),
        );
      } else {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (context) => const OnboardingView()),
        );
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBg : AppColors.lightBg,
      body: Stack(
        children: [
          // Background engineering subtle grid lines
          GeometricGridBackground(isDark: isDark),
          Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 40.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Logo with fade & scale stagger
                  AnimatedBuilder(
                    animation: _controller,
                    builder: (context, child) {
                      return Opacity(
                        opacity: _logoFade.value,
                        child: Transform.scale(
                          scale: _logoScale.value,
                          child: child,
                        ),
                      );
                    },
                    child: MonogramLogo(isDark: isDark),
                  ),
                  const SizedBox(height: 32),
                  // App Name with wide-to-tight letter-spacing animation
                  AnimatedBuilder(
                    animation: _controller,
                    builder: (context, child) {
                      return Opacity(
                        opacity: _appNameFade.value,
                        child: Text(
                          'PocketUs',
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontSize: 40,
                            fontWeight: FontWeight.w900,
                            letterSpacing: _appNameSpacing.value,
                            color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
                          ),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 12),
                  // Tagline
                  AnimatedBuilder(
                    animation: _controller,
                    builder: (context, child) {
                      return Opacity(
                        opacity: _taglineFade.value,
                        child: Text(
                          _isLocked ? 'Aplikasi Terkunci Keamanan' : 'Simpan, Rencanakan, & Kelola Keuangan',
                          textAlign: TextAlign.center,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted,
                            letterSpacing: 0.5,
                          ),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 80),
                  
                  // Progress Loading or Unlock Actions
                  if (!_isLocked || _isAuthenticating) ...[
                    // Custom Sleek Linear Loading Bar
                    AnimatedBuilder(
                      animation: _controller,
                      builder: (context, child) {
                        return Column(
                          children: [
                            Container(
                              width: 180,
                              height: 4,
                              decoration: BoxDecoration(
                                color: isDark ? const Color(0xFF27272A) : const Color(0xFFE4E4E7),
                                borderRadius: BorderRadius.circular(2),
                              ),
                              child: Align(
                                alignment: Alignment.centerLeft,
                                child: Container(
                                  width: 180 * _loadingProgress.value,
                                  height: 4,
                                  decoration: BoxDecoration(
                                    color: AppColors.accent,
                                    borderRadius: BorderRadius.circular(2),
                                    boxShadow: [
                                      BoxShadow(
                                        color: AppColors.accent.withOpacity(0.5),
                                        blurRadius: 4,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  ] else ...[
                    // Professional Biometric Lock Button
                    Column(
                      children: [
                        BiometricPulse(isDark: isDark),
                        const SizedBox(height: 32),
                        OutlinedButton.icon(
                          onPressed: _authenticate,
                          icon: Icon(Icons.fingerprint_rounded, size: 20, color: isDark ? Colors.white : Colors.black),
                          label: const Text('Buka Kunci Akun'),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: isDark ? Colors.white : Colors.black,
                            side: BorderSide(color: isDark ? AppColors.darkBorder : AppColors.lightBorder, width: 1.5),
                            padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 14),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                            backgroundColor: isDark ? const Color(0xFF18181B) : Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
