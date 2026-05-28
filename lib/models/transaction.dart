import 'package:hive/hive.dart';

part 'transaction.g.dart';

@HiveType(typeId: 1)
class Transaction extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  double amount;

  @HiveField(2)
  String description;

  @HiveField(3)
  String type; // 'income' | 'expense' | 'transfer'

  @HiveField(4)
  DateTime date;

  @HiveField(5)
  String categoryId; // References Category.id

  @HiveField(6)
  String walletId; // References Wallet.id (source wallet)

  @HiveField(7)
  String? toWalletId; // References Wallet.id (destination wallet, only if type is 'transfer')

  @HiveField(8)
  String? toGoalId; // References Goal.id (destination goal, only if type is 'goal_deposit' or 'goal_withdraw')

  Transaction({
    required this.id,
    required this.amount,
    required this.description,
    required this.type,
    required this.date,
    required this.categoryId,
    required this.walletId,
    this.toWalletId,
    this.toGoalId,
  });
}
