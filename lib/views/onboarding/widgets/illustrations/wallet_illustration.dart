import 'package:flutter/material.dart';
import '../../../../core/constants/colors.dart';
import 'mock_wallet_card.dart';
import 'subtle_circle_painter.dart';

class WalletIllustration extends StatelessWidget {
  final bool isDark;

  const WalletIllustration({super.key, required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: [
        // Grid background pattern
        Positioned.fill(
          child: CustomPaint(
            painter: SubtleCirclePainter(isDark: isDark),
          ),
        ),
        
        // E-Wallet Card (Back Left)
        Positioned(
          left: 10,
          top: 60,
          child: Transform.rotate(
            angle: -0.15,
            child: const MockWalletCard(
              gradient: LinearGradient(
                colors: [Color(0xFF818CF8), Color(0xFF4F46E5)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              title: 'Dompet Digital',
              icon: Icons.qr_code_scanner_rounded,
              balance: 'Rp 1.250.000',
            ),
          ),
        ),
        
        // Cash Card (Back Right)
        Positioned(
          right: 10,
          top: 60,
          child: Transform.rotate(
            angle: 0.15,
            child: const MockWalletCard(
              gradient: LinearGradient(
                colors: [Color(0xFF10B981), Color(0xFF047857)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              title: 'Kantong Tunai',
              icon: Icons.payments_rounded,
              balance: 'Rp 350.000',
            ),
          ),
        ),

        // Main Bank Card (Center Front)
        Positioned(
          top: 80,
          child: MockWalletCard(
            gradient: isDark
                ? const LinearGradient(
                    colors: [Color(0xFF1F1F23), Color(0xFF0D0D10)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  )
                : const LinearGradient(
                    colors: [Color(0xFFFFFFFF), Color(0xFFF1F1F5)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
            border: Border.all(color: isDark ? AppColors.accent : Colors.black, width: 2),
            title: 'Pocket Bank',
            icon: Icons.account_balance_rounded,
            balance: 'Rp 15.800.000',
            textColor: isDark ? Colors.white : Colors.black,
            accentColor: isDark ? AppColors.accent.withOpacity(0.2) : Colors.black.withOpacity(0.05),
          ),
        ),

        // Interacting Finger / Drag arrow overlay simulation
        Positioned(
          bottom: 20,
          right: 40,
          child: TweenAnimationBuilder<double>(
            tween: Tween(begin: 0.0, end: 1.0),
            duration: const Duration(seconds: 2),
            curve: Curves.easeInOut,
            builder: (context, value, child) {
              final offset = Offset(-25 * value, -30 * value);
              return Transform.translate(
                offset: offset,
                child: Opacity(
                  opacity: 1.0 - (0.3 * value),
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppColors.accent,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.accent.withOpacity(0.4),
                          blurRadius: 8,
                          spreadRadius: 2,
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.touch_app_rounded,
                      color: Colors.black,
                      size: 20,
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
