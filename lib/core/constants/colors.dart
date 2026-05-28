import 'package:flutter/material.dart';

class AppColors {
  // Common Colors
  static const Color primary = Color(0xFF09090B); // Sleek modern Pitch Black (Zinc 950)
  static const Color accent = Color(0xFFC4F232);  // Premium Neon Lime Green (wealth accent)
  static const Color danger = Color(0xFFFF3B30);  // Premium vibrant red (iOS-style Expense Red)
  static const Color success = Color(0xFFC4F232); // Premium Neon Lime Green (for Income)
  static const Color warning = Color(0xFFF59E0B); // Warm Amber (warning/alerts)
  static const Color info = Color(0xFF6366F1);    // Indigo (transfers/info)

  // Light Mode Colors
  static const Color lightBg = Color(0xFFF4F4F6);     // Premium light cool grey/silver
  static const Color lightSurface = Color(0xFFFFFFFF); // Pure white
  static const Color lightBorder = Color(0xFFE4E4E7);  // Subtle zinc border
  static const Color lightTextPrimary = Color(0xFF09090B); // Dark zinc
  static const Color lightTextSecondary = Color(0xFF3F3F46); // Medium grey
  static const Color lightTextMuted = Color(0xFF71717A); // Muted slate

  // Dark Mode Colors
  static const Color darkBg = Color(0xFF09090B);      // Pure near-black slate
  static const Color darkSurface = Color(0xFF18181B);  // Rich dark zinc
  static const Color darkBorder = Color(0xFF27272A);   // Zinc 800
  static const Color darkTextPrimary = Color(0xFFF8FAFC); // Off-white
  static const Color darkTextSecondary = Color(0xFFD4D4D8); // Light grey
  static const Color darkTextMuted = Color(0xFF71717A); // Muted slate

  // Wallet Specific Colors (Premium Palette)
  static const List<Color> walletColors = [
    Color(0xFF09090B), // Sleek Black
    Color(0xFF818CF8), // Indigo / Lavender
    Color(0xFF10B981), // Emerald
    Color(0xFFF59E0B), // Amber
    Color(0xFFEC4899), // Pink
    Color(0xFF06B6D4), // Cyan
  ];

  // Category Colors (Curated Professional Palette)
  static List<Color> getCategoryPalette(bool isDark) {
    return isDark ? [
      const Color(0xFFC4F232), // Neon Lime Green
      const Color(0xFF60A5FA), // Soft Blue
      const Color(0xFFFBBF24), // Warm Amber
      const Color(0xFF34D399), // Mint Green
      const Color(0xFFF43F5E), // Matte Rose Red
      const Color(0xFFA78BFA), // Pastel Violet
      const Color(0xFF22D3EE), // Ice Teal
    ] : [
      const Color(0xFF15803D), // Dark Green
      const Color(0xFF1D4ED8), // Royal Blue
      const Color(0xFFB45309), // Dark Amber
      const Color(0xFF047857), // Forest Green
      const Color(0xFFBE123C), // Crimson Rose
      const Color(0xFF6D28D9), // Deep Violet
      const Color(0xFF0E7490), // Deep Teal
    ];
  }
}
