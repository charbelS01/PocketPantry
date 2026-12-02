/// Rule C (extra field): where the food is kept.
///
/// The user picks one value from this fixed list; the app shows it as a word.
enum StorageLocation {
  fridge('Fridge'),
  freezer('Freezer'),
  pantry('Pantry');

  const StorageLocation(this.label);

  /// The word shown in the UI, e.g. "Fridge".
  final String label;

  /// Reads the value saved by [name] (e.g. "fridge"); null if unknown.
  static StorageLocation? fromName(String? name) {
    for (final location in values) {
      if (location.name == name) return location;
    }
    return null;
  }
}
