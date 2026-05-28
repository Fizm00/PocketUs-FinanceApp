import 'package:flutter/material.dart';
import '../../../core/constants/colors.dart';

class BiometricPulse extends StatelessWidget {
  final bool isDark;

  const BiometricPulse({super.key, required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 72,
      height: 72,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: isDark ? const Color(0xFF18181B) : Colors.white,
        border: Border.all(
          color: AppColors.danger.withOpacity(0.3),
          width: 1.5,
        ),
      ),
      child: const Center(
        child: Icon(
          Icons.lock_person_rounded,
          color: AppColors.danger,
          size: 28,
        ),
      ),
    );
  }
}
