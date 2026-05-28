import 'package:flutter/material.dart';

class MockWalletCard extends StatelessWidget {
  final Gradient gradient;
  final String title;
  final IconData icon;
  final String balance;
  final BoxBorder? border;
  final Color textColor;
  final Color accentColor;

  const MockWalletCard({
    super.key,
    required this.gradient,
    required this.title,
    required this.icon,
    required this.balance,
    this.border,
    this.textColor = Colors.white,
    this.accentColor = const Color(0x3DFFFFFF), // Colors.white24 equivalent
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 170,
      height: 110,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        gradient: gradient,
        borderRadius: BorderRadius.circular(16),
        border: border,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.15),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                title,
                style: TextStyle(
                  color: textColor.withOpacity(0.7),
                  fontWeight: FontWeight.w700,
                  fontSize: 10,
                ),
              ),
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: accentColor,
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, size: 12, color: textColor),
              ),
            ],
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Saldo Utama',
                style: TextStyle(
                  color: textColor.withOpacity(0.5),
                  fontSize: 8,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                balance,
                style: TextStyle(
                  color: textColor,
                  fontSize: 14,
                  fontWeight: FontWeight.w900,
                  letterSpacing: -0.5,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
