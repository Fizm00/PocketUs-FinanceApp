import 'package:hive/hive.dart';

part 'category.g.dart';

@HiveType(typeId: 3)
class Category extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  String name;

  @HiveField(2)
  String iconName; // Icon identifier for display

  @HiveField(3)
  int colorValue; // Color ARGB integer

  @HiveField(4)
  String type; // 'income' | 'expense'

  Category({
    required this.id,
    required this.name,
    required this.iconName,
    required this.colorValue,
    required this.type,
  });
}
