/// The three personal rules of this app, worked out once from the student ID.
///
/// Every part of the app (status labels, list order, form, tests) reads
/// these values from here, so they never get out of sync.
abstract final class StudentRules {
  static const String studentId = '202400563';

  /// Rule A — Soon threshold.
  /// Last digit of the ID is 3 → the table says "3 or 8" → 5 days.
  static const int soonThresholdDays = 5;

  /// Rule B — Sort order of the list.
  /// Second-to-last digit is 6 → even → sort by expiry date
  /// (fewest days left first, same days left in A–Z name order).
  static const String sortOrderLabel = 'By expiry date';

  /// Rule C — Extra field.
  /// 2+0+2+4+0+0+5+6+3 = 22, and 22 mod 3 = 1 → Storage location.
  static const String extraFieldLabel = 'Storage location';
}
