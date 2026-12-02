import '../core/config/student_rules.dart';
import '../core/utils/date_utils.dart';

/// Required feature 1 — the status rule.
enum ExpiryStatus {
  expired('Expired'),
  soon('Soon'),
  ok('OK');

  const ExpiryStatus(this.label);

  /// The word shown on the status label.
  final String label;
}

/// daysLeft = expiry date minus today, in calendar days.
int daysLeft(DateTime expiryDate, DateTime today) =>
    CalendarDays.between(today, expiryDate);

/// daysLeft < 0 → Expired; 0..threshold (both included) → Soon; above → OK.
ExpiryStatus statusForDaysLeft(
  int daysLeft, {
  int threshold = StudentRules.soonThresholdDays,
}) {
  if (daysLeft < 0) return ExpiryStatus.expired;
  if (daysLeft <= threshold) return ExpiryStatus.soon;
  return ExpiryStatus.ok;
}

/// Status of an expiry date as seen on [today].
ExpiryStatus statusFor(DateTime expiryDate, DateTime today) =>
    statusForDaysLeft(daysLeft(expiryDate, today));

/// Human text for the list rows: "in 3 days", "today", "2 days ago".
String daysLeftText(int daysLeft) {
  if (daysLeft == 0) return 'today';
  final count = daysLeft.abs();
  final unit = count == 1 ? 'day' : 'days';
  return daysLeft > 0 ? 'in $count $unit' : '$count $unit ago';
}
