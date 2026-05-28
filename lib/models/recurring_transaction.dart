import 'package:hive/hive.dart';

part 'recurring_transaction.g.dart';

@HiveType(typeId: 5)
class RecurringTransaction extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  double amount;

  @HiveField(2)
  String description;

  @HiveField(3)
  String type; // 'income' | 'expense'

  @HiveField(4)
  String categoryId; // References Category.id

  @HiveField(5)
  String walletId; // References Wallet.id

  @HiveField(6)
  int dayOfMonth; // Day of month when transaction should be automatically added (1-31)

  @HiveField(7)
  DateTime? lastLoggedDate; // The last time a transaction was created from this schedule

  @HiveField(8)
  bool isActive;

  RecurringTransaction({
    required this.id,
    required this.amount,
    required this.description,
    required this.type,
    required this.categoryId,
    required this.walletId,
    required this.dayOfMonth,
    this.lastLoggedDate,
    this.isActive = true,
  });
}
