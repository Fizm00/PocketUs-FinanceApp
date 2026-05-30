import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../core/database/database_helper.dart';
import '../models/wallet.dart';
import '../models/transaction.dart';
import '../models/category.dart';
import '../models/budget.dart';
import '../models/goal.dart';
import '../models/recurring_transaction.dart';

class FinanceProvider with ChangeNotifier {
  List<Wallet> _wallets = [];
  List<Transaction> _transactions = [];
  List<Category> _categories = [];
  List<Budget> _budgets = [];
  List<Goal> _goals = [];
  List<RecurringTransaction> _recurringTransactions = [];

  // Cached variables for UI calculations
  double _monthlyIncome = 0.0;
  double _monthlyExpense = 0.0;
  double _netWorth = 0.0;
  double _totalGoalSavings = 0.0;
  double _totalAssets = 0.0;
  List<Map<String, dynamic>> _insights = [];

  List<Wallet> get wallets => _wallets;
  List<Transaction> get transactions => _transactions;
  List<Category> get categories => _categories;
  List<Budget> get budgets => _budgets;
  List<Goal> get goals => _goals;
  List<RecurringTransaction> get recurringTransactions => _recurringTransactions;

  double get monthlyIncome => _monthlyIncome;
  double get monthlyExpense => _monthlyExpense;
  double get netWorth => _netWorth;
  double get totalGoalSavings => _totalGoalSavings;
  double get totalAssets => _totalAssets;

  // Initialize and load all data from Hive
  void init() {
    loadAllData();
  }

  void loadAllData() {
    _wallets = DatabaseHelper.getWalletBox().values.toList();
    
    // Sort transactions by date descending
    _transactions = DatabaseHelper.getTransactionBox().values.toList()
      ..sort((a, b) => b.date.compareTo(a.date));
      
    _categories = DatabaseHelper.getCategoryBox().values.toList();
    _budgets = DatabaseHelper.getBudgetBox().values.toList();
    _goals = DatabaseHelper.getGoalBox().values.toList();
    _recurringTransactions = DatabaseHelper.getRecurringBox().values.toList();
    
    // Process automatic recurring transactions schedules
    _processRecurringTransactions();
    
    // Recalculate cached metrics and insights
    _calculateMetricsAndInsights();
    
    notifyListeners();
  }

  Future<void> _processRecurringTransactions() async {
    final today = DateTime.now();
    final transactionBox = DatabaseHelper.getTransactionBox();
    final walletBox = DatabaseHelper.getWalletBox();
    final recurringBox = DatabaseHelper.getRecurringBox();
    
    bool updated = false;

    for (var rt in _recurringTransactions) {
      if (!rt.isActive) continue;

      // Check if it was already logged this month
      final lastLog = rt.lastLoggedDate;
      final alreadyLoggedThisMonth = lastLog != null &&
          lastLog.year == today.year &&
          lastLog.month == today.month;

      if (alreadyLoggedThisMonth) continue;

      // Determine if we should trigger today
      final daysInMonth = DateTime(today.year, today.month + 1, 0).day;
      final targetDay = rt.dayOfMonth > daysInMonth ? daysInMonth : rt.dayOfMonth;

      if (today.day >= targetDay) {
        // Trigger and log the transaction!
        final wallet = walletBox.get(rt.walletId);
        if (wallet == null) continue;

        // Apply wallet balance adjustment
        if (rt.type == 'expense') {
          wallet.balance -= rt.amount;
        } else if (rt.type == 'income') {
          wallet.balance += rt.amount;
        }
        await wallet.save();

        // Create transaction log
        final scheduledDate = DateTime(today.year, today.month, targetDay, 8, 0, 0);
        final newTx = Transaction(
          id: 'rt_${rt.id}_${today.year}_${today.month}',
          amount: rt.amount,
          description: rt.description,
          type: rt.type,
          date: scheduledDate,
          categoryId: rt.categoryId,
          walletId: rt.walletId,
        );
        await transactionBox.put(newTx.id, newTx);

        // Update recurring schedule's last logged date
        rt.lastLoggedDate = today;
        await rt.save();

        updated = true;
      }
    }

    if (updated) {
      // Reload lists since wallet balances or transactions changed
      _wallets = walletBox.values.toList();
      _transactions = transactionBox.values.toList()
        ..sort((a, b) => b.date.compareTo(a.date));
      _recurringTransactions = recurringBox.values.toList();
      
      // Recalculate metrics and insights, and notify listeners
      _calculateMetricsAndInsights();
      notifyListeners();
    }
  }



  // Recent transactions (limit to 5)
  List<Transaction> get recentTransactions {
    return _transactions.take(5).toList();
  }

  // Add Transaction & Update Wallet Balance
  Future<bool> addTransaction(Transaction transaction) async {
    try {
      final walletBox = DatabaseHelper.getWalletBox();
      final transactionBox = DatabaseHelper.getTransactionBox();

      // Retrieve source wallet
      final wallet = walletBox.get(transaction.walletId);
      if (wallet == null) return false;

      if (transaction.type == 'expense') {
        wallet.balance -= transaction.amount;
        await wallet.save();
      } else if (transaction.type == 'income') {
        wallet.balance += transaction.amount;
        await wallet.save();
      } else if (transaction.type == 'transfer') {
        // Source wallet deduction
        wallet.balance -= transaction.amount;
        await wallet.save();

        // Destination wallet addition
        if (transaction.toWalletId != null) {
          final toWallet = walletBox.get(transaction.toWalletId);
          if (toWallet != null) {
            toWallet.balance += transaction.amount;
            await toWallet.save();
          }
        }
      } else if (transaction.type == 'goal_deposit') {
        // Wallet deduction
        wallet.balance -= transaction.amount;
        await wallet.save();

        // Goal addition
        if (transaction.toGoalId != null) {
          final goalBox = DatabaseHelper.getGoalBox();
          final goal = goalBox.get(transaction.toGoalId);
          if (goal != null) {
            goal.savedAmount += transaction.amount;
            await goal.save();
          }
        }
      } else if (transaction.type == 'goal_withdraw') {
        // Wallet addition
        wallet.balance += transaction.amount;
        await wallet.save();

        // Goal deduction
        if (transaction.toGoalId != null) {
          final goalBox = DatabaseHelper.getGoalBox();
          final goal = goalBox.get(transaction.toGoalId);
          if (goal != null) {
            goal.savedAmount -= transaction.amount;
            await goal.save();
          }
        }
      }

      // Save Transaction to Hive
      await transactionBox.put(transaction.id, transaction);
      
      // Reload and notify UI
      loadAllData();
      return true;
    } catch (e) {
      debugPrint("Error adding transaction: $e");
      return false;
    }
  }

  // Delete Transaction & Revert Balance Changes
  Future<bool> deleteTransaction(String transactionId) async {
    try {
      final walletBox = DatabaseHelper.getWalletBox();
      final transactionBox = DatabaseHelper.getTransactionBox();

      final transaction = transactionBox.get(transactionId);
      if (transaction == null) return false;

      final wallet = walletBox.get(transaction.walletId);
      if (wallet != null) {
        if (transaction.type == 'expense') {
          wallet.balance += transaction.amount;
          await wallet.save();
        } else if (transaction.type == 'income') {
          wallet.balance -= transaction.amount;
          await wallet.save();
        } else if (transaction.type == 'transfer') {
          // Revert source wallet
          wallet.balance += transaction.amount;
          await wallet.save();

          // Revert destination wallet
          if (transaction.toWalletId != null) {
            final toWallet = walletBox.get(transaction.toWalletId);
            if (toWallet != null) {
              toWallet.balance -= transaction.amount;
              await toWallet.save();
            }
          }
        } else if (transaction.type == 'goal_deposit') {
          // Revert source wallet addition
          wallet.balance += transaction.amount;
          await wallet.save();

          // Revert goal deduction
          if (transaction.toGoalId != null) {
            final goalBox = DatabaseHelper.getGoalBox();
            final goal = goalBox.get(transaction.toGoalId);
            if (goal != null) {
              goal.savedAmount -= transaction.amount;
              await goal.save();
            }
          }
        } else if (transaction.type == 'goal_withdraw') {
          // Revert source wallet deduction
          wallet.balance -= transaction.amount;
          await wallet.save();

          // Revert goal addition
          if (transaction.toGoalId != null) {
            final goalBox = DatabaseHelper.getGoalBox();
            final goal = goalBox.get(transaction.toGoalId);
            if (goal != null) {
              goal.savedAmount += transaction.amount;
              await goal.save();
            }
          }
        }
      }

      // Delete Transaction
      await transactionBox.delete(transactionId);
      
      // Reload and notify UI
      loadAllData();
      return true;
    } catch (e) {
      debugPrint("Error deleting transaction: $e");
      return false;
    }
  }

  // Check Category Budget Spent
  double getSpentForCategory(String categoryId, String month) {
    final parts = month.split('-');
    if (parts.length != 2) return 0.0;
    final targetYear = int.tryParse(parts[0]);
    final targetMonth = int.tryParse(parts[1]);
    if (targetYear == null || targetMonth == null) return 0.0;

    return _transactions
        .where((tx) => 
            tx.categoryId == categoryId && 
            tx.type == 'expense' && 
            tx.date.year == targetYear && 
            tx.date.month == targetMonth)
        .fold(0.0, (sum, tx) => sum + tx.amount);
  }

  // Add / Update Budget
  Future<void> saveBudget(Budget budget) async {
    final budgetBox = DatabaseHelper.getBudgetBox();
    await budgetBox.put(budget.id, budget);
    loadAllData();
  }

  // Add / Update Wallet
  Future<void> saveWallet(Wallet wallet) async {
    final walletBox = DatabaseHelper.getWalletBox();
    await walletBox.put(wallet.id, wallet);
    loadAllData();
  }

  // Delete Wallet
  Future<void> deleteWallet(String walletId) async {
    final walletBox = DatabaseHelper.getWalletBox();
    await walletBox.delete(walletId);
    loadAllData();
  }

  // Pre-seed some default transactions/balances if database is empty for testing
  Future<void> seedInitialDemoData() async {
    final walletBox = DatabaseHelper.getWalletBox();
    final transactionBox = DatabaseHelper.getTransactionBox();

    if (transactionBox.isEmpty) {
      // Set wallet starting balances
      final cashWallet = walletBox.get('wall_cash');
      if (cashWallet != null) {
        cashWallet.balance = 500000;
        await cashWallet.save();
      }

      final bankWallet = walletBox.get('wall_bank');
      if (bankWallet != null) {
        bankWallet.balance = 11000000;
        await bankWallet.save();
      }

      final eWallet = walletBox.get('wall_ewallet');
      if (eWallet != null) {
        eWallet.balance = 1000000;
        await eWallet.save();
      }

      // Seed standard transactions
      final txs = [
        Transaction(
          id: 'demo_tx1',
          amount: 25000,
          description: 'Kopi Susu',
          type: 'expense',
          date: DateTime.now(),
          categoryId: 'cat_food',
          walletId: 'wall_ewallet',
        ),
        Transaction(
          id: 'demo_tx2',
          amount: 8000000,
          description: 'Transfer Gaji',
          type: 'income',
          date: DateTime.now().subtract(const Duration(hours: 2)),
          categoryId: 'cat_salary',
          walletId: 'wall_bank',
        ),
        Transaction(
          id: 'demo_tx3',
          amount: 50000,
          description: 'Isi Pertalite',
          type: 'expense',
          date: DateTime.now().subtract(const Duration(days: 1)),
          categoryId: 'cat_transport',
          walletId: 'wall_cash',
        ),
      ];

      for (var tx in txs) {
        await transactionBox.put(tx.id, tx);
      }

      loadAllData();
    }
  }

  // --- GOAL TRACKER METHODS ---

  Future<bool> addGoal(Goal goal) async {
    try {
      final goalBox = DatabaseHelper.getGoalBox();
      await goalBox.put(goal.id, goal);
      loadAllData();
      return true;
    } catch (e) {
      debugPrint("Error adding goal: $e");
      return false;
    }
  }

  Future<bool> deleteGoal(String goalId) async {
    try {
      final goalBox = DatabaseHelper.getGoalBox();
      await goalBox.delete(goalId);
      loadAllData();
      return true;
    } catch (e) {
      debugPrint("Error deleting goal: $e");
      return false;
    }
  }

  Future<bool> depositToGoal(String goalId, double amount, String walletId) async {
    try {
      final walletBox = DatabaseHelper.getWalletBox();
      final goalBox = DatabaseHelper.getGoalBox();
      final transactionBox = DatabaseHelper.getTransactionBox();

      final wallet = walletBox.get(walletId);
      final goal = goalBox.get(goalId);
      if (wallet == null || goal == null) return false;

      if (wallet.balance < amount) {
        return false; // Insufficient funds
      }

      // Deduct from wallet
      wallet.balance -= amount;
      await wallet.save();

      // Add to goal
      goal.savedAmount += amount;
      await goal.save();

      // Log transaction
      final tx = Transaction(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        amount: amount,
        description: 'Simpan Celengan: ${goal.name}',
        type: 'goal_deposit',
        date: DateTime.now(),
        categoryId: 'cat_others',
        walletId: walletId,
        toGoalId: goalId,
      );
      await transactionBox.put(tx.id, tx);

      loadAllData();
      return true;
    } catch (e) {
      debugPrint("Error depositing to goal: $e");
      return false;
    }
  }

  Future<bool> withdrawFromGoal(String goalId, double amount, String walletId) async {
    try {
      final walletBox = DatabaseHelper.getWalletBox();
      final goalBox = DatabaseHelper.getGoalBox();
      final transactionBox = DatabaseHelper.getTransactionBox();

      final wallet = walletBox.get(walletId);
      final goal = goalBox.get(goalId);
      if (wallet == null || goal == null) return false;

      if (goal.savedAmount < amount) {
        return false; // Insufficient funds in goal
      }

      // Add to wallet
      wallet.balance += amount;
      await wallet.save();

      // Deduct from goal
      goal.savedAmount -= amount;
      await goal.save();

      // Log transaction
      final tx = Transaction(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        amount: amount,
        description: 'Tarik Celengan: ${goal.name}',
        type: 'goal_withdraw',
        date: DateTime.now(),
        categoryId: 'cat_others',
        walletId: walletId,
        toGoalId: goalId,
      );
      await transactionBox.put(tx.id, tx);

      loadAllData();
      return true;
    } catch (e) {
      debugPrint("Error withdrawing from goal: $e");
      return false;
    }
  }

  // --- RECURRING TRANSACTIONS METHODS ---

  Future<bool> addRecurringTransaction(RecurringTransaction rt) async {
    try {
      final box = DatabaseHelper.getRecurringBox();
      await box.put(rt.id, rt);
      loadAllData();
      return true;
    } catch (e) {
      debugPrint("Error adding recurring transaction: $e");
      return false;
    }
  }

  Future<bool> deleteRecurringTransaction(String id) async {
    try {
      final box = DatabaseHelper.getRecurringBox();
      await box.delete(id);
      loadAllData();
      return true;
    } catch (e) {
      debugPrint("Error deleting recurring transaction: $e");
      return false;
    }
  }

  Future<bool> toggleRecurringTransaction(String id, bool isActive) async {
    try {
      final box = DatabaseHelper.getRecurringBox();
      final rt = box.get(id);
      if (rt != null) {
        rt.isActive = isActive;
        await rt.save();
        loadAllData();
        return true;
      }
      return false;
    } catch (e) {
      debugPrint("Error toggling recurring transaction: $e");
      return false;
    }
  }

  // --- LOCAL FINANCIAL INSIGHTS LOGIC ---
  // Return cached insights
  List<Map<String, dynamic>> getLocalInsights() {
    return _insights;
  }

  // Recalculate metrics and generate insights list
  void _calculateMetricsAndInsights() {
    final now = DateTime.now();
    final monthStr = DateFormat('yyyy-MM').format(now);

    // 1. Calculate Wallet Net Worth
    _netWorth = _wallets.fold(0.0, (sum, wallet) => sum + wallet.balance);

    // 2. Calculate Goal Savings
    _totalGoalSavings = _goals.fold(0.0, (sum, goal) => sum + goal.savedAmount);

    // 3. Total Assets
    _totalAssets = _netWorth + _totalGoalSavings;

    // 4. Calculate Monthly Income, Expense, and Category Spent in a single loop
    double tempMonthlyIncome = 0.0;
    double tempMonthlyExpense = 0.0;
    final Map<String, double> categorySpentThisMonth = {};

    for (final tx in _transactions) {
      if (tx.date.year == now.year && tx.date.month == now.month) {
        if (tx.type == 'income') {
          tempMonthlyIncome += tx.amount;
        } else if (tx.type == 'expense') {
          tempMonthlyExpense += tx.amount;
          categorySpentThisMonth[tx.categoryId] = (categorySpentThisMonth[tx.categoryId] ?? 0.0) + tx.amount;
        }
      }
    }
    _monthlyIncome = tempMonthlyIncome;
    _monthlyExpense = tempMonthlyExpense;

    // 5. Generate Insights list
    final List<Map<String, dynamic>> insights = [];

    // Cash Buffer / Health Insight
    if (_netWorth > 0) {
      final currentDay = now.day;
      final avgDailySpend = tempMonthlyExpense / (currentDay > 0 ? currentDay : 1);
      if (avgDailySpend > 0) {
        final daysLeft = _netWorth / avgDailySpend;
        if (daysLeft < 7) {
          insights.add({
            'title': 'Peringatan Saldo Menipis',
            'message': 'Berdasarkan rata-rata harian, saldo aktif Anda hanya cukup untuk ${daysLeft.toStringAsFixed(0)} hari ke depan. Kurangi pengeluaran non-primer.',
            'icon': Icons.warning_amber_rounded,
            'color': Colors.redAccent,
          });
        } else if (daysLeft >= 30) {
          insights.add({
            'title': 'Kondisi Keuangan Sehat',
            'message': 'Luar biasa! Saldo aktif seluruh kantong Anda saat ini cukup menyokong pengeluaran hingga ${daysLeft.toStringAsFixed(0)} hari ke depan.',
            'icon': Icons.verified_user_rounded,
            'color': const Color(0xFF10B981),
          });
        }
      }
    }

    // Saving Target Progress Insight
    final settingsBox = DatabaseHelper.getSettingsBox();
    final monthlySavingTarget = settingsBox.get('monthly_saving_target', defaultValue: 0.0) as double;
    if (monthlySavingTarget > 0) {
      final savings = tempMonthlyIncome - tempMonthlyExpense;
      if (savings > 0) {
        final progress = (savings / monthlySavingTarget) * 100;
        if (progress >= 100) {
          insights.add({
            'title': 'Target Tabungan Tercapai!',
            'message': 'Selamat! Tabungan bulanan Anda telah mencapai ${progress.toStringAsFixed(0)}% dari target. Pertahankan pengelolaan arus kas ini!',
            'icon': Icons.stars_rounded,
            'color': const Color(0xFFC4F232),
          });
        } else if (progress >= 50) {
          insights.add({
            'title': 'Progres Celengan Bagus',
            'message': 'Tabungan Anda bulan ini sudah terkumpul ${progress.toStringAsFixed(0)}% dari target Rp ${NumberFormat.decimalPattern('id').format(monthlySavingTarget)}.',
            'icon': Icons.trending_up_rounded,
            'color': const Color(0xFF3B82F6),
          });
        }
      }
    }

    // Category Budget Status Insight
    for (final budget in _budgets) {
      if (budget.month == monthStr && budget.limitAmount > 0) {
        final spent = categorySpentThisMonth[budget.categoryId] ?? 0.0;
        final progress = (spent / budget.limitAmount) * 100;

        final category = _categories.firstWhere(
          (c) => c.id == budget.categoryId,
          orElse: () => Category(id: '', name: 'Lainnya', iconName: '', colorValue: 0, type: ''),
        );

        if (category.name.isNotEmpty) {
          if (progress > 100) {
            insights.add({
              'title': 'Over budget: ${category.name}',
              'message': 'Anggaran untuk ${category.name} telah melebihi batas sebesar Rp ${NumberFormat.decimalPattern('id').format(spent - budget.limitAmount)}.',
              'icon': Icons.error_outline_rounded,
              'color': Colors.redAccent,
            });
          } else if (progress >= 85) {
            insights.add({
              'title': 'Limit Budget Menipis',
              'message': 'Pengeluaran ${category.name} sudah mencapai ${progress.toStringAsFixed(0)}% dari batas limit bulanan Anda.',
              'icon': Icons.hourglass_bottom_rounded,
              'color': Colors.orangeAccent,
            });
          }
        }
      }
    }

    if (insights.isEmpty) {
      insights.add({
        'title': 'Tips Keuangan Hari Ini',
        'message': 'Mulailah dengan mencatat pengeluaran harian sekecil apa pun untuk memahami peta aliran uang Anda secara menyeluruh.',
        'icon': Icons.lightbulb_rounded,
        'color': Colors.amberAccent,
      });
    }

    _insights = insights;
  }
}
