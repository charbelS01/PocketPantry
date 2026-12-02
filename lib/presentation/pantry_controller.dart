import 'package:flutter/foundation.dart';

import '../data/pantry_repository.dart';
import '../domain/expiry_status.dart';
import '../domain/pantry_item.dart';
import '../domain/pantry_sorter.dart';

/// Holds the pantry list for the whole app and keeps it saved.
///
/// Screens read it with `context.watch<PantryController>()` and rebuild
/// automatically when [notifyListeners] is called.
class PantryController extends ChangeNotifier {
  PantryController({required this.repository, DateTime Function()? clock})
    : _clock = clock ?? DateTime.now;

  final PantryRepository repository;
  final DateTime Function() _clock;

  List<PantryItem> _items = const [];
  bool _isLoaded = false;

  bool get isLoaded => _isLoaded;

  /// "Today" for the status rule. Injected so tests can freeze the date.
  DateTime get today => _clock();

  /// All items in Rule B order (by expiry date, then A–Z).
  List<PantryItem> get items => sortPantryItems(_items);

  int get count => _items.length;

  PantryItem? findById(String id) {
    for (final item in _items) {
      if (item.id == id) return item;
    }
    return null;
  }

  ExpiryStatus statusOf(PantryItem item) => statusFor(item.expiryDate, today);

  int daysLeftOf(PantryItem item) => daysLeft(item.expiryDate, today);

  /// How many items have each status (for the summary at the top).
  Map<ExpiryStatus, int> get statusCounts {
    final counts = {for (final status in ExpiryStatus.values) status: 0};
    for (final item in _items) {
      final status = statusOf(item);
      counts[status] = counts[status]! + 1;
    }
    return counts;
  }

  Future<void> load() async {
    _items = await repository.loadItems();
    _isLoaded = true;
    notifyListeners();
  }

  Future<void> add(PantryItem item) => _save([..._items, item]);

  Future<void> update(PantryItem item) =>
      _save([for (final old in _items) old.id == item.id ? item : old]);

  Future<void> delete(String id) =>
      _save(_items.where((item) => item.id != id).toList());

  /// Called when the app comes back to the foreground: a new day may have
  /// started, so the statuses and "in X days" texts must be recomputed.
  void refreshDates() => notifyListeners();

  Future<void> _save(List<PantryItem> next) async {
    _items = next;
    notifyListeners(); // update the UI right away…
    await repository.saveItems(next); // …then write to storage.
  }
}
