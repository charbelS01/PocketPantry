import 'pantry_item.dart';

/// Rule B — sort by expiry date.
///
/// Fewest days left first. Items with the same days left are in A–Z name
/// order (case-insensitive, so "apple" and "Banana" sort naturally).
/// Comparing the expiry dates directly gives the same order as comparing
/// daysLeft, because every item is measured from the same "today".
int compareByExpiryThenName(PantryItem a, PantryItem b) {
  final byDate = a.expiryDate.compareTo(b.expiryDate);
  if (byDate != 0) return byDate;

  final byName = a.name.toLowerCase().compareTo(b.name.toLowerCase());
  if (byName != 0) return byName;

  // Same date and same name: keep the older entry first so the order is stable.
  return a.createdAt.compareTo(b.createdAt);
}

/// Returns a new list in Rule B order; the input list is not changed.
List<PantryItem> sortPantryItems(Iterable<PantryItem> items) =>
    [...items]..sort(compareByExpiryThenName);
