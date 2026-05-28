import 'package:flutter/material.dart';
import '../../../core/constants/colors.dart';

class StatCard extends StatelessWidget {
  final String title;
  final String value;
  final String subtext;
  final IconData icon;
  final bool isHighlighted;
  final VoidCallback? onTap;

  const StatCard({
    super.key,
    required this.title,
    required this.value,
    required this.subtext,
    required this.icon,
    this.isHighlighted = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    // Setup clean premium colors based on highlighting and dark theme
    final cardBgColor = isHighlighted
        ? (isDark ? AppColors.accent : const Color(0xFF09090B))
        : (isDark ? AppColors.darkSurface : AppColors.lightSurface);
    
    final cardTextColor = isHighlighted
        ? (isDark ? const Color(0xFF09090B) : Colors.white)
        : (isDark ? Colors.white : const Color(0xFF09090B));
        
    final cardSecondaryColor = isHighlighted
        ? (isDark ? const Color(0xFF09090B).withOpacity(0.7) : Colors.white.withOpacity(0.7))
        : (isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted);

    final arrowBgColor = isHighlighted
        ? (isDark ? const Color(0xFF09090B).withOpacity(0.12) : Colors.white.withOpacity(0.15))
        : (isDark ? Colors.white.withOpacity(0.12) : Colors.black.withOpacity(0.08));

    final arrowIconColor = isHighlighted
        ? (isDark ? const Color(0xFF09090B) : Colors.white)
        : (isDark ? Colors.white : const Color(0xFF09090B));

    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: cardBgColor,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
            width: 1.5,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: Stack(
            children: [
              // Subtle background watermark icon to fill the card space!
              Positioned(
                right: -12,
                bottom: -16,
                child: Icon(
                  icon,
                  size: 72,
                  color: isHighlighted
                      ? (isDark
                          ? Colors.black.withOpacity(0.15)
                          : Colors.white.withOpacity(0.15))
                      : cardTextColor.withOpacity(0.05),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(14.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Top Row (Icon & Circle Arrow)
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: isHighlighted 
                                ? Colors.black.withOpacity(0.08)
                                : Colors.white.withOpacity(0.12),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            icon,
                            color: cardTextColor,
                            size: 18,
                          ),
                        ),
                        // Diagonal Arrow Button from Mockup
                        Container(
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            color: arrowBgColor,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.north_east_rounded,
                            color: arrowIconColor,
                            size: 12,
                          ),
                        ),
                      ],
                    ),
                    // Text Content with subtext details
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 10,
                            color: cardSecondaryColor,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          value,
                          style: TextStyle(
                            fontWeight: FontWeight.w900,
                            fontSize: 16,
                            color: cardTextColor,
                            letterSpacing: -0.5,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          subtext,
                          style: TextStyle(
                            fontWeight: FontWeight.w500,
                            fontSize: 9,
                            color: cardSecondaryColor.withOpacity(0.8),
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
