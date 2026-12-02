import 'package:flutter_test/flutter_test.dart';
import 'package:pocket_pantry/domain/item_validators.dart';
import 'package:pocket_pantry/domain/storage_location.dart';

void main() {
  final today = DateTime(2026, 12, 2);

  group('name', () {
    test('is required', () {
      expect(ItemValidators.name(''), 'Name is required');
      expect(ItemValidators.name('   '), 'Name is required');
      expect(ItemValidators.name(null), 'Name is required');
    });

    test('accepts 40 characters, rejects 41', () {
      expect(ItemValidators.name('a' * 40), isNull);
      expect(ItemValidators.name('a' * 41), contains('at most 40'));
    });
  });

  group('expiry date', () {
    test('is required', () {
      expect(
        ItemValidators.expiryDate(null, today: today, isAdding: true),
        'Choose an expiry date',
      );
    });

    test('cannot be in the past when adding', () {
      expect(
        ItemValidators.expiryDate(
          DateTime(2026, 12, 1),
          today: today,
          isAdding: true,
        ),
        'Expiry date cannot be in the past',
      );
      expect(
        ItemValidators.expiryDate(today, today: today, isAdding: true),
        isNull,
      );
    });

    test('a past date is kept when editing an existing item', () {
      expect(
        ItemValidators.expiryDate(
          DateTime(2026, 11, 20),
          today: today,
          isAdding: false,
        ),
        isNull,
      );
    });
  });

  group('storage location (Rule C)', () {
    test('must be chosen from the list', () {
      expect(ItemValidators.location(null), isNotNull);
      for (final location in StorageLocation.values) {
        expect(ItemValidators.location(location), isNull);
      }
    });

    test('is shown as the word', () {
      expect(StorageLocation.values.map((l) => l.label), [
        'Fridge',
        'Freezer',
        'Pantry',
      ]);
    });
  });

  group('barcode', () {
    test('is optional', () {
      expect(ItemValidators.barcode(''), isNull);
      expect(ItemValidators.barcode(null), isNull);
    });

    test('must be digits only', () {
      expect(ItemValidators.barcode('3017624010701'), isNull);
      expect(ItemValidators.barcode('30176abc'), isNotNull);
      expect(ItemValidators.barcode('1' * 15), isNotNull);
    });
  });
}
