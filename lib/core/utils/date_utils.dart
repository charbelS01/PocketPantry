/// Date helpers that work in whole calendar days.
abstract final class CalendarDays {
  /// Drops the time part: 2026-12-02 18:45 → 2026-12-02 00:00.
  static DateTime dateOnly(DateTime value) =>
      DateTime(value.year, value.month, value.day);

  /// Number of calendar days from [from] to [to] (negative if [to] is earlier).
  ///
  /// Both dates are converted to UTC midnight first. Local midnights can be
  /// 23 or 25 hours apart on daylight-saving days, which would make
  /// `Duration.inDays` round the wrong way.
  static int between(DateTime from, DateTime to) {
    final start = DateTime.utc(from.year, from.month, from.day);
    final end = DateTime.utc(to.year, to.month, to.day);
    return end.difference(start).inDays;
  }
}
