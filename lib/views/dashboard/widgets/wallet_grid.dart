import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../models/wallet.dart';
import '../../../providers/finance_provider.dart';
import '../manage_wallets_view.dart';
import '../../widgets/fade_in_slide.dart';
import 'quick_transfer_sheet.dart';
import '../../../core/utils/transitions.dart';

class WalletGridSection extends StatelessWidget {
  const WalletGridSection({super.key});

  // Premium Wallet Colors Mapper
  Color _getPremiumWalletColor(Wallet wallet) {
    switch (wallet.id) {
      case 'wall_cash':
      case 'cash':
        return const Color(0xFFC4F232); // Neon Lime Green
      case 'wall_bank':
      case 'bank':
        return const Color(0xFF18181B); // Sleek Black/Charcoal
      case 'wall_ewallet':
      case 'ewallet':
        return const Color(0xFF818CF8); // Indigo / Lavender
      default:
        if (wallet.colorValue == 0xFF059669) return const Color(0xFFC4F232);
        if (wallet.colorValue == 0xFF2563EB) return const Color(0xFF18181B);
        if (wallet.colorValue == 0xFF7C3AED) return const Color(0xFF818CF8);
        return Color(wallet.colorValue);
    }
  }

  void _showQuickTransfer(BuildContext context, Wallet source, Wallet target) {
    HapticFeedback.mediumImpact();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => QuickTransferSheet(
        sourceWallet: source,
        targetWallet: target,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final financeProvider = Provider.of<FinanceProvider>(context);
    final wallets = financeProvider.wallets;

    return SliverMainAxisGroup(
      slivers: [
        // List Header
        SliverPadding(
          padding: const EdgeInsets.only(left: 20, right: 20, top: 12, bottom: 8),
          sliver: SliverToBoxAdapter(
            child: FadeInSlide(
              delay: const Duration(milliseconds: 200),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Kantong Dompet',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  TextButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        SlidePageRoute(
                          child: const ManageWalletsView(),
                        ),
                      );
                    },
                    child: const Text(
                      'Kelola',
                      style: TextStyle(
                        color: AppColors.info,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),

        // Grid List
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          sliver: wallets.isEmpty
              ? SliverToBoxAdapter(
                  child: Center(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 24),
                      child: Text(
                        'Belum ada kantong dompet',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted,
                        ),
                      ),
                    ),
                  ),
                )
              : SliverGrid(
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    childAspectRatio: 1.0,
                  ),
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      final wallet = wallets[index];
                      final walletColor = _getPremiumWalletColor(wallet);
                      final isWalletColorDark = ThemeData.estimateBrightnessForColor(walletColor) == Brightness.dark;
                      final walletTextColor = isWalletColorDark ? Colors.white : const Color(0xFF09090B);
                      final walletSecondaryColor = isWalletColorDark ? Colors.white.withOpacity(0.7) : const Color(0xFF3F3F46);

                      final wType = wallet.type.toLowerCase();
                      final String walletTypeLabel;
                      final IconData walletTypeIcon;
                      if (wType.contains('bank')) {
                        walletTypeLabel = 'Rekening Bank';
                        walletTypeIcon = Icons.credit_card_rounded;
                      } else if (wType.contains('ewallet') || wType.contains('digital') || wType.contains('electronic')) {
                        walletTypeLabel = 'Dompet Digital';
                        walletTypeIcon = Icons.smartphone_rounded;
                      } else {
                        walletTypeLabel = 'Uang Tunai';
                        walletTypeIcon = Icons.payments_rounded;
                      }

                      final decoColor = isWalletColorDark ? Colors.white : Colors.black;

                      return DragTarget<Wallet>(
                        onWillAcceptWithDetails: (details) {
                          final canAccept = details.data.id != wallet.id;
                          if (canAccept) {
                            HapticFeedback.selectionClick();
                          }
                          return canAccept;
                        },
                        onAcceptWithDetails: (details) {
                          _showQuickTransfer(context, details.data, wallet);
                        },
                        builder: (context, candidateData, rejectedData) {
                          final isHovered = candidateData.isNotEmpty;

                          return LongPressDraggable<Wallet>(
                            data: wallet,
                            feedback: _buildDragFeedback(
                              context,
                              wallet,
                              walletColor,
                              isWalletColorDark,
                              walletTextColor,
                              walletSecondaryColor,
                              walletTypeIcon,
                              walletTypeLabel,
                              decoColor,
                            ),
                            childWhenDragging: Opacity(
                              opacity: 0.3,
                              child: _buildWalletCard(
                                context,
                                wallet,
                                walletColor,
                                isWalletColorDark,
                                walletTextColor,
                                walletSecondaryColor,
                                walletTypeIcon,
                                walletTypeLabel,
                                decoColor,
                                isHovered: false,
                              ),
                            ),
                            child: FadeInSlide(
                              delay: Duration(milliseconds: 250 + index * 50),
                              child: _buildWalletCard(
                                context,
                                wallet,
                                walletColor,
                                isWalletColorDark,
                                walletTextColor,
                                walletSecondaryColor,
                                walletTypeIcon,
                                walletTypeLabel,
                                decoColor,
                                isHovered: isHovered,
                              ),
                            ),
                          );
                        },
                      );
                    },
                    childCount: wallets.length,
                  ),
                ),
        ),
      ],
    );
  }

  Widget _buildDragFeedback(
    BuildContext context,
    Wallet wallet,
    Color walletColor,
    bool isWalletColorDark,
    Color walletTextColor,
    Color walletSecondaryColor,
    IconData walletTypeIcon,
    String walletTypeLabel,
    Color decoColor,
  ) {
    return SizedBox(
      width: 160,
      height: 160,
      child: Material(
        color: Colors.transparent,
        child: Transform.rotate(
          angle: 0.05,
          child: Transform.scale(
            scale: 0.95,
            child: Container(
              decoration: BoxDecoration(
                color: walletColor.withOpacity(0.9),
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.3),
                    blurRadius: 16,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Stack(
                children: [
                  Positioned(
                    bottom: -12,
                    right: -12,
                    child: Icon(
                      walletTypeIcon,
                      size: 80,
                      color: decoColor.withOpacity(0.04),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: decoColor.withOpacity(0.12),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Icon(
                                walletTypeIcon,
                                color: walletTextColor,
                                size: 18,
                              ),
                            ),
                          ],
                        ),
                        Text(
                          walletTypeLabel,
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 10,
                            color: walletSecondaryColor.withOpacity(0.9),
                          ),
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              wallet.name,
                              style: TextStyle(
                                fontWeight: FontWeight.w800,
                                fontSize: 13,
                                color: walletSecondaryColor,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 2),
                            Text(
                              Formatters.formatCurrency(wallet.balance),
                              style: TextStyle(
                                fontWeight: FontWeight.w900,
                                fontSize: 18,
                                color: walletTextColor,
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
        ),
      ),
    );
  }

  Widget _buildWalletCard(
    BuildContext context,
    Wallet wallet,
    Color walletColor,
    bool isWalletColorDark,
    Color walletTextColor,
    Color walletSecondaryColor,
    IconData walletTypeIcon,
    String walletTypeLabel,
    Color decoColor, {
    required bool isHovered,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      curve: Curves.easeOut,
      transform: Matrix4.identity()..scale(isHovered ? 1.04 : 1.0),
      decoration: BoxDecoration(
        color: walletColor,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: isHovered
              ? const Color(0xFFC4F232)
              : (isDark
                  ? walletColor.withOpacity(0.2)
                  : (isWalletColorDark ? Colors.transparent : AppColors.lightBorder)),
          width: isHovered ? 3.0 : 1.5,
        ),
        boxShadow: isHovered
            ? [
                BoxShadow(
                  color: walletColor.withOpacity(0.4),
                  blurRadius: 16,
                  spreadRadius: 2,
                ),
              ]
            : [
                BoxShadow(
                  color: walletColor.withOpacity(0.08),
                  blurRadius: 8,
                  offset: const Offset(0, 4),
                ),
              ],
      ),
      child: Stack(
        children: [
          Positioned(
            bottom: -12,
            right: -12,
            child: Icon(
              walletTypeIcon,
              size: 80,
              color: decoColor.withOpacity(0.04),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: decoColor.withOpacity(0.12),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(
                        walletTypeIcon,
                        color: walletTextColor,
                        size: 18,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.all(5),
                      decoration: BoxDecoration(
                        color: isWalletColorDark ? Colors.white : const Color(0xFF09090B),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.north_east_rounded,
                        color: isWalletColorDark ? const Color(0xFF09090B) : Colors.white,
                        size: 12,
                      ),
                    ),
                  ],
                ),
                Text(
                  walletTypeLabel,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                    color: walletSecondaryColor.withOpacity(0.9),
                    letterSpacing: 0.2,
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      wallet.name,
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 14,
                        color: walletSecondaryColor,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      Formatters.formatCurrency(wallet.balance),
                      style: TextStyle(
                        fontWeight: FontWeight.w900,
                        fontSize: 20,
                        color: walletTextColor,
                        letterSpacing: -0.5,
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
    );
  }
}
