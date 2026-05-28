import 'package:hive/hive.dart';

part 'wallet.g.dart';

@HiveType(typeId: 0)
class Wallet extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  String name;

  @HiveField(2)
  double balance;

  @HiveField(3)
  String type; // 'cash' | 'bank' | 'ewallet'

  @HiveField(4)
  int colorValue; // Color ARGB integer

  @HiveField(5)
  String iconName; // Icon identifier for display

  Wallet({
    required this.id,
    required this.name,
    required this.balance,
    required this.type,
    required this.colorValue,
    required this.iconName,
  });
}
