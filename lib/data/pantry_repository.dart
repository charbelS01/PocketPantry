import '../domain/pantry_item.dart';

/// Where the pantry items are stored.
///
/// The UI only talks to this interface, so the storage technology can change
/// (shared_preferences today, a database later) without touching the screens.
abstract interface class PantryRepository {
  Future<List<PantryItem>> loadItems();

  Future<void> saveItems(List<PantryItem> items);
}
