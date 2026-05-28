import 'dart:math';
import '../../../models/transaction.dart';

class CandleData {
  final double open;
  final double close;
  final double high;
  final double low;
  final String label;

  CandleData({
    required this.open,
    required this.close,
    required this.high,
    required this.low,
    required this.label,
  });
}

class CategorySpendingStats {
  final Map<String, double> expenseMap;
  final Map<String, int> transactionCountMap;
  final double totalExpense;

  CategorySpendingStats({
    required this.expenseMap,
    required this.transactionCountMap,
    required this.totalExpense,
  });
}

class DailyBalancesResult {
  final Map<int, double> balances;
  final double startMonthBalance;

  DailyBalancesResult({
    required this.balances,
    required this.startMonthBalance,
  });
}

class AnalyticsCalculator {
  /// Reconstructs daily balance trend for a selected month using transaction history.
  static DailyBalancesResult calculateDailyBalances({
    required List<Transaction> transactions,
    required DateTime selectedDate,
    required double currentNetWorth,
    required int totalDays,
  }) {
    double runningNetWorth = currentNetWorth;
    final sortedTx = List<Transaction>.from(transactions)
      ..sort((a, b) => b.date.compareTo(a.date));

    final lastDayDateTime = DateTime(selectedDate.year, selectedDate.month + 1, 0);

    // 1. Roll back transactions occurring after the selected month
    for (var tx in sortedTx) {
      if (tx.date.isAfter(lastDayDateTime)) {
        if (tx.type == 'income') {
          runningNetWorth -= tx.amount;
        } else if (tx.type == 'expense') {
          runningNetWorth += tx.amount;
        }
      }
    }

    // 2. Record ending daily balance from Nth day down to 1
    final Map<int, double> dailyBalances = {};
    final Map<int, List<Transaction>> txByDay = {};
    for (var tx in sortedTx) {
      if (tx.date.year == selectedDate.year && tx.date.month == selectedDate.month) {
        txByDay.putIfAbsent(tx.date.day, () => []).add(tx);
      }
    }

    for (int day = totalDays; day >= 1; day--) {
      dailyBalances[day] = runningNetWorth;
      final dayTxs = txByDay[day] ?? [];
      for (var tx in dayTxs) {
        if (tx.type == 'income') {
          runningNetWorth -= tx.amount;
        } else if (tx.type == 'expense') {
          runningNetWorth += tx.amount;
        }
      }
    }

    return DailyBalancesResult(
      balances: dailyBalances,
      startMonthBalance: runningNetWorth,
    );
  }

  /// Groups daily balances into 5 weekly CandleData segments (OHLC).
  static List<CandleData> calculateWeeklyCandles({
    required Map<int, double> dailyBalances,
    required int totalDays,
    required double startMonthBalance,
  }) {
    final List<CandleData> candles = [];

    for (int w = 0; w < 5; w++) {
      final startDay = w * 7 + 1;
      final endDay = min((w + 1) * 7, totalDays);
      if (startDay > totalDays) break;

      final close = dailyBalances[endDay] ?? startMonthBalance;
      final open = w == 0
          ? (dailyBalances[1] ?? startMonthBalance)
          : (dailyBalances[startDay - 1] ?? startMonthBalance);

      double high = max(open, close);
      double low = min(open, close);

      for (int d = startDay; d <= endDay; d++) {
        final val = dailyBalances[d] ?? startMonthBalance;
        high = max(high, val);
        low = min(low, val);
      }

      candles.add(CandleData(
        open: open,
        close: close,
        high: high,
        low: low,
        label: 'Mgg ${w + 1}',
      ));
    }

    return candles;
  }

  /// Calculates spending amounts and transaction counts grouped by category for a selected month.
  static CategorySpendingStats calculateCategorySpendingStats({
    required List<Transaction> transactions,
    required DateTime selectedDate,
  }) {
    final expenseMap = <String, double>{};
    final transactionCountMap = <String, int>{};
    double totalExpense = 0.0;

    for (var tx in transactions) {
      if (tx.type == 'expense' &&
          tx.date.year == selectedDate.year &&
          tx.date.month == selectedDate.month) {
        expenseMap[tx.categoryId] = (expenseMap[tx.categoryId] ?? 0.0) + tx.amount;
        transactionCountMap[tx.categoryId] = (transactionCountMap[tx.categoryId] ?? 0) + 1;
        totalExpense += tx.amount;
      }
    }

    return CategorySpendingStats(
      expenseMap: expenseMap,
      transactionCountMap: transactionCountMap,
      totalExpense: totalExpense,
    );
  }
}
