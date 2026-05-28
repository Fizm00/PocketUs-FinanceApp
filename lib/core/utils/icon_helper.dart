import 'package:flutter/material.dart';

class IconHelper {
  /// Maps a string icon name to Flutter's Material Icons
  static IconData getIconData(String iconName) {
    final cleanName = iconName.replaceAll(',', '').trim();
    switch (cleanName) {
      case 'restaurant':
        return Icons.restaurant_rounded;
      case 'directions_car':
        return Icons.directions_car_rounded;
      case 'shopping_bag':
        return Icons.shopping_bag_rounded;
      case 'receipt':
        return Icons.receipt_rounded;
      case 'sports_esports':
        return Icons.sports_esports_rounded;
      case 'payments':
        return Icons.payments_rounded;
      case 'trending_up':
        return Icons.trending_up_rounded;
      case 'money':
        return Icons.attach_money_rounded;
      case 'credit_card':
        return Icons.credit_card_rounded;
      case 'phone_android':
        return Icons.phone_android_rounded;
      case 'flight':
        return Icons.flight_takeoff_rounded;
      case 'laptop':
        return Icons.laptop_chromebook_rounded;
      case 'home':
        return Icons.home_rounded;
      case 'favorite':
        return Icons.favorite_rounded;
      case 'school':
        return Icons.school_rounded;
      default:
        return Icons.category_rounded;
    }
  }
}
