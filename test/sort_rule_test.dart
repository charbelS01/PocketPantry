import 'package:flutter_test/flutter_test.dart';
import 'package:pocket_pantry/domain/pantry_item.dart';
import 'package:pocket_pantry/domain/pantry_sorter.dart';
import 'package:pocket_pantry/domain/storage_location.dart';

PantryItem item(String name, DateTime expiry, {int createdOrder = 0}) =>
    PantryItem(
      id: '$name-$createdOrder',
      name: name,
      expiryDate: expiry,
      location: StorageLocation.fridge,
      createdAt: DateTime(2026, 1, 1).add(Duration(minutes: createdOrder)),
    );

List<String> names(List<PantryItem> items) => [for (final i in items) i.name];

void main() {
  // Rule B for ID 202400563: second-to-last digit 6 (even) → by expiry date.
  group('sort rule: by expiry date, tie-break A–Z', () {
    test('fewest days left first', () {
      final sorted = sortPantryItems([
        item('Rice', DateTime(2027, 3, 1)),
        item('Milk', DateTime(2026, 12, 3)),
        item('Bread', DateTime(2026, 11, 30)),
        item('Eggs', DateTime(2026, 12, 10)),
      ]);
      expect(names(sorted), ['Bread', 'Milk', 'Eggs', 'Rice']);
    });

    test('same days left → A–Z by name (tie-break)', () {
      final sameDay = DateTime(2026, 12, 5);
      final sorted = sortPantryItems([
        item('Yogurt', sameDay),
        item('Cheese', sameDay),
        item('Apples', DateTime(2026, 12, 9)),
        item('Butter', sameDay),
      ]);
      expect(names(sorted), ['Butter', 'Cheese', 'Yogurt', 'Apples']);
    });

    test('the A–Z tie-break ignores upper/lower case', () {
      final sameDay = DateTime(2026, 12, 5);
      final sorted = sortPantryItems([
        item('banana', sameDay),
        item('Apple', sameDay),
        item('cherry', sameDay),
      ]);
      expect(names(sorted), ['Apple', 'banana', 'cherry']);
    });

    test('expired items come before today and future items', () {
      final sorted = sortPantryItems([
        item('Today', DateTime(2026, 12, 2)),
        item('Future', DateTime(2026, 12, 20)),
        item('Expired', DateTime(2026, 11, 25)),
      ]);
      expect(names(sorted), ['Expired', 'Today', 'Future']);
    });

    test('does not change the original list', () {
      final original = [
        item('B', DateTime(2026, 12, 9)),
        item('A', DateTime(2026, 12, 1)),
      ];
      sortPantryItems(original);
      expect(names(original), ['B', 'A']);
    });
  });
}
