import 'package:hive/hive.dart';

part 'budget.g.dart';

@HiveType(typeId: 2)
class Budget extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  String categoryId; // References Category.id

  @HiveField(2)
  double limitAmount;

  @HiveField(3)
  String month; // Identifier in the format "YYYY-MM" (e.g. "2026-05")

  Budget({
    required this.id,
    required this.categoryId,
    required this.limitAmount,
    required this.month,
  });
}
