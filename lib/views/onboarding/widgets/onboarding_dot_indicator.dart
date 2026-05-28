import 'package:flutter/material.dart';
import '../../../../core/constants/colors.dart';

class OnboardingDotIndicator extends StatelessWidget {
  final int currentIndex;
  final int itemCount;

  const OnboardingDotIndicator({
    super.key,
    required this.currentIndex,
    required this.itemCount,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Row(
      children: List.generate(
        itemCount,
        (index) {
          final isActive = currentIndex == index;
          return AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeOutBack,
            margin: const EdgeInsets.only(right: 8),
            height: 8,
            width: isActive ? 24 : 8,
            decoration: BoxDecoration(
              color: isActive
                  ? (isDark ? AppColors.accent : Colors.black)
                  : (isDark ? AppColors.darkBorder : AppColors.lightBorder),
              borderRadius: BorderRadius.circular(4),
            ),
          );
        },
      ),
    );
  }
}
