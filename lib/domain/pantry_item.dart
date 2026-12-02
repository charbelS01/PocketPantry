import '../core/utils/date_utils.dart';
import 'storage_location.dart';

/// One food item the user has at home.
///
/// Immutable: editing an item saves a new [PantryItem] with the same [id].
class PantryItem {
  PantryItem({
    required this.id,
    required this.name,
    required DateTime expiryDate,
    required this.location,
    this.barcode,
    required this.createdAt,
  }) : expiryDate = CalendarDays.dateOnly(expiryDate);

  final String id;
  final String name;

  /// Only the calendar day matters, so the time part is always 00:00.
  final DateTime expiryDate;

  /// Rule C extra field.
  final StorageLocation location;

  /// Optional barcode used for the Open Food Facts lookup.
  final String? barcode;

  final DateTime createdAt;

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'expiryDate': expiryDate.toIso8601String(),
    'location': location.name,
    'barcode': barcode,
    'createdAt': createdAt.toIso8601String(),
  };

  factory PantryItem.fromJson(Map<String, dynamic> json) {
    return PantryItem(
      id: json['id'] as String,
      name: json['name'] as String,
      expiryDate: DateTime.parse(json['expiryDate'] as String),
      location:
          StorageLocation.fromName(json['location'] as String?) ??
          StorageLocation.pantry,
      barcode: json['barcode'] as String?,
      createdAt: DateTime.parse(json['createdAt'] as String),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is PantryItem &&
      other.id == id &&
      other.name == name &&
      other.expiryDate == expiryDate &&
      other.location == location &&
      other.barcode == barcode &&
      other.createdAt == createdAt;

  @override
  int get hashCode =>
      Object.hash(id, name, expiryDate, location, barcode, createdAt);
}
