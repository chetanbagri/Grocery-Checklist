import 'dart:async';
import 'package:flutter/foundation.dart';
import 'item_repository.dart';
import 'item.dart';

class TodayNotifier extends ValueNotifier<List<Item>> {
  final ItemRepository repo;
  late final StreamSubscription _sub;
  late Timer _midnight;

  TodayNotifier({required this.repo}) : super([]) {
    _refresh();
    _sub = repo.changes.listen((_) => _refresh());
    _scheduleMidnight();
  }

  void _refresh() => value = repo.itemsForDate(DateTime.now());
  void toggleBought(Item i) => repo.toggleBought(i);

  void _scheduleMidnight() {
    final now = DateTime.now();
    final until = DateTime(now.year, now.month, now.day + 1).difference(now);
    _midnight = Timer(until, () {
      _refresh();
      _scheduleMidnight();
    });
  }

  @override
  void dispose() {
    _sub.cancel();
    _midnight.cancel();
    super.dispose();
  }
}
