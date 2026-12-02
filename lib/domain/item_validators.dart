import '../core/utils/date_utils.dart';
import 'storage_location.dart';

/// Validation rules of the add / edit form (required feature 3).
///
/// Each function returns null when the value is valid, or the message that
/// is shown next to the field.
abstract final class ItemValidators {
  static const int maxNameLength = 40;

  static String? name(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return 'Name is required';
    if (text.length > maxNameLength) {
      return 'Name must be at most $maxNameLength characters '
          '(${text.length} now)';
    }
    return null;
  }

  /// The date is required. When adding, it cannot be before today.
  static String? expiryDate(
    DateTime? value, {
    required DateTime today,
    required bool isAdding,
  }) {
    if (value == null) return 'Choose an expiry date';
    if (isAdding && CalendarDays.between(today, value) < 0) {
      return 'Expiry date cannot be in the past';
    }
    return null;
  }

  /// Rule C: one of Fridge, Freezer or Pantry must be chosen.
  static String? location(StorageLocation? value) {
    if (value == null) return 'Choose where it is stored';
    return null;
  }

  static const int maxBarcodeLength = 14;

  /// The barcode is optional, but if typed it must be digits only.
  static String? barcode(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return null;
    if (!RegExp(r'^\d+$').hasMatch(text)) {
      return 'A barcode contains digits only';
    }
    if (text.length > maxBarcodeLength) {
      return 'A barcode has at most $maxBarcodeLength digits';
    }
    return null;
  }
}
