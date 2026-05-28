import 'package:hive_flutter/hive_flutter.dart';
import '../../models/wallet.dart';
import '../../models/transaction.dart';
import '../../models/budget.dart';
import '../../models/category.dart';
import '../../models/goal.dart';
import '../../models/recurring_transaction.dart';

class DatabaseHelper {
  static const String walletBoxName = 'wallets';
  static const String transactionBoxName = 'transactions';
  static const String budgetBoxName = 'budgets';
  static const String categoryBoxName = 'categories';
  static const String settingsBoxName = 'settings';

  static Future<void> init() async {
    // Initialize Hive for Flutter
    await Hive.initFlutter();

    // Register TypeAdapters
    Hive.registerAdapter(WalletAdapter());
    Hive.registerAdapter(TransactionAdapter());
    Hive.registerAdapter(BudgetAdapter());
    Hive.registerAdapter(CategoryAdapter());
    Hive.registerAdapter(GoalAdapter());
    Hive.registerAdapter(RecurringTransactionAdapter());

    // Open Boxes
    await Hive.openBox<Wallet>(walletBoxName);
    await Hive.openBox<Transaction>(transactionBoxName);
    await Hive.openBox<Budget>(budgetBoxName);
    await Hive.openBox<Category>(categoryBoxName);
    await Hive.openBox<Goal>('goals');
    await Hive.openBox<RecurringTransaction>('recurring_transactions');
    await Hive.openBox(settingsBoxName);

    // Pre-seed categories if empty
    await _seedDefaultCategories();
    // Ensure cat_income_others exists for existing databases
    final categoryBox = getCategoryBox();
    if (!categoryBox.containsKey('cat_income_others')) {
      await categoryBox.put('cat_income_others', Category(
        id: 'cat_income_others',
        name: 'Lain-lain',
        iconName: 'category',
        colorValue: 0xFF6B7280,
        type: 'income',
      ));
    }
    // Pre-seed initial wallets if empty
    await _seedDefaultWallets();
  }

  static Box<Wallet> getWalletBox() => Hive.box<Wallet>(walletBoxName);
  static Box<Transaction> getTransactionBox() => Hive.box<Transaction>(transactionBoxName);
  static Box<Budget> getBudgetBox() => Hive.box<Budget>(budgetBoxName);
  static Box<Category> getCategoryBox() => Hive.box<Category>(categoryBoxName);
  static Box<Goal> getGoalBox() => Hive.box<Goal>('goals');
  static Box<RecurringTransaction> getRecurringBox() => Hive.box<RecurringTransaction>('recurring_transactions');
  static Box getSettingsBox() => Hive.box(settingsBoxName);

  static Future<void> _seedDefaultCategories() async {
    final categoryBox = getCategoryBox();
    if (categoryBox.isEmpty) {
      final defaultCategories = [
        Category(id: 'cat_food', name: 'Makanan & Minuman', iconName: 'restaurant', colorValue: 0xFFF59E0B, type: 'expense'),
        Category(id: 'cat_transport', name: 'Transportasi', iconName: 'directions_car', colorValue: 0xFF3B82F6, type: 'expense'),
        Category(id: 'cat_shopping', name: 'Belanja', iconName: 'shopping_bag', colorValue: 0xFFEC4899, type: 'expense'),
        Category(id: 'cat_bills', name: 'Tagihan & Listrik', iconName: 'receipt', colorValue: 0xFFEF4444, type: 'expense'),
        Category(id: 'cat_entertainment', name: 'Hiburan & Liburan', iconName: 'sports_esports', colorValue: 0xFF8B5CF6, type: 'expense'),
        Category(id: 'cat_salary', name: 'Gaji & Pendapatan', iconName: 'payments', colorValue: 0xFF10B981, type: 'income'),
        Category(id: 'cat_investment', name: 'Investasi/Tabungan', iconName: 'trending_up', colorValue: 0xFF6366F1, type: 'income'),
        Category(id: 'cat_income_others', name: 'Lain-lain', iconName: 'category', colorValue: 0xFF6B7280, type: 'income'),
        Category(id: 'cat_others', name: 'Lain-lain', iconName: 'category', colorValue: 0xFF6B7280, type: 'expense'),
      ];

      for (var cat in defaultCategories) {
        await categoryBox.put(cat.id, cat);
      }
    }
  }

  static Future<void> _seedDefaultWallets() async {
    final walletBox = getWalletBox();
    if (walletBox.isEmpty) {
      final defaultWallets = [
        Wallet(id: 'wall_cash', name: 'Dompet Fisik (Cash)', balance: 0.0, type: 'cash', colorValue: 0xFF059669, iconName: 'money'),
        Wallet(id: 'wall_bank', name: 'Rekening Utama (Bank)', balance: 0.0, type: 'bank', colorValue: 0xFF2563EB, iconName: 'credit_card'),
        Wallet(id: 'wall_ewallet', name: 'E-Wallet (Gopay/OVO)', balance: 0.0, type: 'ewallet', colorValue: 0xFF7C3AED, iconName: 'phone_android'),
      ];

      for (var wallet in defaultWallets) {
        await walletBox.put(wallet.id, wallet);
      }
    }
  }

  static Future<void> clearAllData() async {
    await getWalletBox().clear();
    await getTransactionBox().clear();
    await getBudgetBox().clear();
    await getCategoryBox().clear();
    await getGoalBox().clear();
    await getRecurringBox().clear();
    await _seedDefaultCategories();
    await _seedDefaultWallets();
  }
}
