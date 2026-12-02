import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../domain/pantry_item.dart';
import 'pantry_repository.dart';

/// Required feature 6 — persistence.
///
/// Saves the whole list as one JSON string in shared_preferences, which
/// works on Android, iOS, macOS, Windows and the web. The data survives
/// closing and reopening the app.
class LocalPantryRepository implements PantryRepository {
  LocalPantryRepository(this._prefs);

  static const String storageKey = 'pocket_pantry.items.v1';

  final SharedPreferences _prefs;

  @override
  Future<List<PantryItem>> loadItems() async {
    final raw = _prefs.getString(storageKey);
    if (raw == null || raw.isEmpty) return [];

    try {
      final decoded = jsonDecode(raw) as List<dynamic>;
      return decoded
          .map((entry) => PantryItem.fromJson(entry as Map<String, dynamic>))
          .toList();
    } on Object catch (error) {
      // Corrupted data should never crash the app: start with an empty list.
      debugPrint('PocketPantry: could not read saved items ($error)');
      return [];
    }
  }

  @override
  Future<void> saveItems(List<PantryItem> items) async {
    final raw = jsonEncode(items.map((item) => item.toJson()).toList());
    await _prefs.setString(storageKey, raw);
  }
}
