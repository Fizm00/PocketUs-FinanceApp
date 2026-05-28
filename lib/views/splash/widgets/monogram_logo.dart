import 'package:flutter/material.dart';
import '../../../core/constants/colors.dart';

class MonogramLogo extends StatelessWidget {
  final bool isDark;

  const MonogramLogo({super.key, required this.isDark});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 120,
      height: 120,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Background Glow effect
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: AppColors.accent.withOpacity(0.12),
                  blurRadius: 40,
                  spreadRadius: 10,
                ),
              ],
            ),
          ),
          // Underlay rotated square
          Transform.rotate(
            angle: 0.3,
            child: Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                color: AppColors.accent,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.accent.withOpacity(0.3),
                    blurRadius: 12,
                    offset: const Offset(2, 4),
                  ),
                ],
              ),
            ),
          ),
          // Overlay rotated square with border
          Transform.rotate(
            angle: -0.3,
            child: Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF18181B) : Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: isDark ? Colors.white : const Color(0xFF09090B),
                  width: 3.5,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.25),
                    blurRadius: 16,
                    offset: const Offset(-2, 4),
                  ),
                ],
              ),
              child: Center(
                child: Icon(
                  Icons.wallet_rounded,
                  color: isDark ? Colors.white : const Color(0xFF09090B),
                  size: 32,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
