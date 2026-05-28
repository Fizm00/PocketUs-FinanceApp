import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/colors.dart';
import '../../models/goal.dart';
import '../../providers/finance_provider.dart';
import 'widgets/add_goal_sheet.dart';
import 'widgets/deposit_withdraw_sheet.dart';
import 'widgets/empty_goals_state.dart';
import 'widgets/goal_details_sheet.dart';
import 'widgets/goal_grid_item.dart';
import 'widgets/goals_summary_card.dart';

class ManageGoalsView extends StatefulWidget {
  const ManageGoalsView({super.key});

  @override
  State<ManageGoalsView> createState() => _ManageGoalsViewState();
}

class _ManageGoalsViewState extends State<ManageGoalsView> {
  void _showAddGoalSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => const AddGoalSheet(),
    );
  }

  void _showDepositWithdrawDialog(Goal goal, bool isDeposit) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => DepositWithdrawSheet(
        goal: goal,
        isDeposit: isDeposit,
      ),
    );
  }

  void _showGoalDetailsSheet(Goal goal) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return DraggableScrollableSheet(
          initialChildSize: 0.85,
          maxChildSize: 0.95,
          minChildSize: 0.5,
          builder: (context, scrollController) {
            return GoalDetailsSheet(
              goal: goal,
              scrollController: scrollController,
              onDeposit: () {
                Navigator.pop(context);
                _showDepositWithdrawDialog(goal, true);
              },
              onWithdraw: () {
                Navigator.pop(context);
                _showDepositWithdrawDialog(goal, false);
              },
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final financeProvider = Provider.of<FinanceProvider>(context);
    final goals = financeProvider.goals;

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBg : AppColors.lightBg,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back_ios_rounded,
            color: isDark ? Colors.white : Colors.black,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Celengan Impian',
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
      ),
      body: SafeArea(
        child: goals.isEmpty
            ? EmptyGoalsState(onAddGoal: _showAddGoalSheet)
            : CustomScrollView(
                slivers: [
                  // Summary Card
                  SliverPadding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 12,
                    ),
                    sliver: SliverToBoxAdapter(
                      child: GoalsSummaryCard(
                        totalGoalSavings: financeProvider.totalGoalSavings,
                        goalCount: goals.length,
                      ),
                    ),
                  ),

                  // Goal Cards Grid
                  SliverPadding(
                    padding: const EdgeInsets.only(
                      left: 20,
                      right: 20,
                      top: 12,
                      bottom: 80,
                    ),
                    sliver: SliverGrid(
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        mainAxisSpacing: 12,
                        crossAxisSpacing: 12,
                        childAspectRatio: 0.92,
                      ),
                      delegate: SliverChildBuilderDelegate(
                        (context, index) {
                          final goal = goals[index];
                          return GoalGridItem(
                            goal: goal,
                            index: index,
                            onTap: () => _showGoalDetailsSheet(goal),
                          );
                        },
                        childCount: goals.length,
                      ),
                    ),
                  ),
                ],
              ),
      ),
      floatingActionButton: goals.isEmpty
          ? null
          : FloatingActionButton.extended(
              backgroundColor: AppColors.accent,
              foregroundColor: const Color(0xFF09090B),
              onPressed: _showAddGoalSheet,
              icon: const Icon(Icons.add_rounded, size: 20),
              label: const Text(
                'Buat Celengan',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
    );
  }
}
