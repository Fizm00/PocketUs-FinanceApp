import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../providers/settings_provider.dart';

import '../../widgets/fade_in_slide.dart';

class WelcomeHeader extends StatelessWidget {
  final VoidCallback onAvatarTap;

  const WelcomeHeader({
    super.key,
    required this.onAvatarTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final settingsProvider = Provider.of<SettingsProvider>(context);
    final dateString = Formatters.formatIndonesianDate(DateTime.now());

    return SliverPadding(
      padding: const EdgeInsets.only(left: 20, right: 20, top: 20, bottom: 8),
      sliver: SliverToBoxAdapter(
        child: FadeInSlide(
          delay: Duration.zero,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Halo, ${settingsProvider.userName.split(' ').first}!',
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w900,
                    fontSize: 22,
                    letterSpacing: -0.5,
                    color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Icon(
                      Icons.calendar_today_rounded,
                      size: 11,
                      color: isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      dateString,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted,
                        fontWeight: FontWeight.bold,
                        fontSize: 11,
                        letterSpacing: 0.2,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            GestureDetector(
              onTap: onAvatarTap,
              child: Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Color(settingsProvider.avatarColor),
                  border: Border.all(
                    color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
                    width: 1.5,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Color(settingsProvider.avatarColor).withOpacity(0.2),
                      blurRadius: 8,
                    ),
                  ],
                  image: settingsProvider.profileImagePath != null &&
                          settingsProvider.profileImagePath!.isNotEmpty
                      ? DecorationImage(
                          image: FileImage(File(settingsProvider.profileImagePath!)),
                          fit: BoxFit.cover,
                        )
                      : null,
                ),
                child: settingsProvider.profileImagePath == null ||
                        settingsProvider.profileImagePath!.isEmpty
                    ? Center(
                        child: Text(
                          settingsProvider.profileEmoji,
                          style: const TextStyle(
                            fontSize: 22,
                          ),
                        ),
                      )
                    : null,
              ),
            ),
          ],
        ),
      ),
    ),
  );
  }
}
