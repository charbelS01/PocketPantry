import 'package:flutter_test/flutter_test.dart';
import 'package:pocket_pantry/core/config/student_rules.dart';
import 'package:pocket_pantry/domain/expiry_status.dart';

void main() {
  // Rule A for ID 202400563: last digit 3 → Soon threshold = 5 days.
  const threshold = StudentRules.soonThresholdDays;
  final today = DateTime(2026, 12, 2);

  test('the Soon threshold from the student ID is 5 days', () {
    expect(threshold, 5);
  });

  group('status rule (daysLeft → status)', () {
    test('-1 day → Expired', () {
      expect(statusForDaysLeft(-1), ExpiryStatus.expired);
    });

    test('0 days (expires today) → Soon', () {
      expect(statusForDaysLeft(0), ExpiryStatus.soon);
    });

    test('threshold ($threshold days) → Soon', () {
      expect(statusForDaysLeft(threshold), ExpiryStatus.soon);
    });

    test('threshold + 1 (${threshold + 1} days) → OK', () {
      expect(statusForDaysLeft(threshold + 1), ExpiryStatus.ok);
    });

    test('far past and far future', () {
      expect(statusForDaysLeft(-30), ExpiryStatus.expired);
      expect(statusForDaysLeft(365), ExpiryStatus.ok);
    });
  });

  group('daysLeft counts calendar days, not hours', () {
    test('expiry dates around today', () {
      expect(daysLeft(DateTime(2026, 12, 1), today), -1);
      expect(daysLeft(DateTime(2026, 12, 2), today), 0);
      expect(daysLeft(DateTime(2026, 12, 7), today), 5);
      expect(daysLeft(DateTime(2026, 12, 8), today), 6);
    });

    test('the time of day does not matter', () {
      final lateToday = DateTime(2026, 12, 2, 23, 59);
      expect(daysLeft(DateTime(2026, 12, 3), lateToday), 1);
    });

    test('works across month and year boundaries', () {
      expect(daysLeft(DateTime(2027, 1, 1), DateTime(2026, 12, 31)), 1);
    });

    test('statusFor combines both steps', () {
      expect(statusFor(DateTime(2026, 12, 1), today), ExpiryStatus.expired);
      expect(statusFor(DateTime(2026, 12, 2), today), ExpiryStatus.soon);
      expect(statusFor(DateTime(2026, 12, 7), today), ExpiryStatus.soon);
      expect(statusFor(DateTime(2026, 12, 8), today), ExpiryStatus.ok);
    });
  });

  group('days text', () {
    test('future, today and past', () {
      expect(daysLeftText(3), 'in 3 days');
      expect(daysLeftText(1), 'in 1 day');
      expect(daysLeftText(0), 'today');
      expect(daysLeftText(-1), '1 day ago');
      expect(daysLeftText(-2), '2 days ago');
    });
  });
}
