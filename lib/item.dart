import 'package:hive/hive.dart';

part 'item.g.dart';

@HiveType(typeId: 0)
class Item extends HiveObject {
  @HiveField(0) int id;
  @HiveField(1) String name;
  @HiveField(2) int quantity;
  @HiveField(3) int frequency;
  @HiveField(4) int weekday;
  @HiveField(5) String imagePath;
  @HiveField(6) bool bought;
  @HiveField(7) DateTime startDate;

  Item({
    required this.id,
    required this.name,
    required this.quantity,
    required this.frequency,
    required this.weekday,
    required this.imagePath,
    this.bought = false,
    required this.startDate,
  });
}
