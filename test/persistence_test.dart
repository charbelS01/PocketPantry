import 'package:flutter_test/flutter_test.dart';
import 'package:pocket_pantry/data/local_pantry_repository.dart';
import 'package:pocket_pantry/domain/pantry_item.dart';
import 'package:pocket_pantry/domain/storage_location.dart';
import 'package:pocket_pantry/presentation/pantry_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';

PantryItem milk() => PantryItem(
  id: 'milk-1',
  name: 'Milk',
  expiryDate: DateTime(2026, 12, 4),
  location: StorageLocation.fridge,
  barcode: '3017624010701',
  createdAt: DateTime(2026, 12, 2, 10),
);

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('items survive a "restart" (new repository, same storage)', () async {
    final prefs = await SharedPreferences.getInstance();
    await LocalPantryRepository(prefs).saveItems([milk()]);

    // A brand-new repository simulates reopening the app.
    final reloaded = await LocalPantryRepository(prefs).loadItems();

    expect(reloaded, [milk()]);
    expect(reloaded.single.location, StorageLocation.fridge);
  });

  test('empty storage → empty list', () async {
    final prefs = await SharedPreferences.getInstance();
    expect(await LocalPantryRepository(prefs).loadItems(), isEmpty);
  });

  test('corrupted storage does not crash the app', () async {
    SharedPreferences.setMockInitialValues({
      LocalPantryRepository.storageKey: 'not json',
    });
    final prefs = await SharedPreferences.getInstance();
    expect(await LocalPantryRepository(prefs).loadItems(), isEmpty);
  });

  test('controller add, update and delete are saved', () async {
    final prefs = await SharedPreferences.getInstance();
    final repository = LocalPantryRepository(prefs);
    final controller = PantryController(
      repository: repository,
      clock: () => DateTime(2026, 12, 2),
    );
    await controller.load();

    await controller.add(milk());
    expect((await repository.loadItems()).single.name, 'Milk');

    await controller.update(
      PantryItem(
        id: 'milk-1',
        name: 'Oat milk',
        expiryDate: DateTime(2026, 12, 9),
        location: StorageLocation.pantry,
        createdAt: milk().createdAt,
      ),
    );
    final updated = (await repository.loadItems()).single;
    expect(updated.name, 'Oat milk');
    expect(updated.location, StorageLocation.pantry);
    expect(updated.barcode, isNull);

    await controller.delete('milk-1');
    expect(await repository.loadItems(), isEmpty);
    expect(controller.count, 0);
  });
}
