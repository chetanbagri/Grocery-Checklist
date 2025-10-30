import 'package:hive/hive.dart';
import 'item.dart';

class ItemRepository {
  final Box<Item> _box = Hive.box<Item>('itemsBox');
  late final Stream<void> changes = _box.watch().map<void>((_) {});

  Iterable<Item> getAll() => _box.values;

  List<Item> itemsForDate(DateTime date) {
    final today = DateTime(date.year, date.month, date.day);

    return _box.values.where((i) {
      final start = _strip(i.startDate);

      if (today.isBefore(start)) return false;

      final daysSince = today.difference(start).inDays;

      if (i.frequency == 0) return daysSince == 0;

      return daysSince % i.frequency == 0;
    }).toList();
  }

  void add(Item i) => _box.add(i);
  void update(Item i) => i.save();
  void delete(Item i) => i.delete();
  void toggleBought(Item i) => update(i..bought = !i.bought);

  DateTime _strip(DateTime d) => DateTime(d.year, d.month, d.day);
}
