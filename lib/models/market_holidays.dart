import 'hijri_date.dart';
import 'market_hours.dart';

/// Closures of the Saudi and Egyptian exchanges that follow the moon or a
/// decree, worked out from the calendar.
///
/// None of these days is certain. The Hijri months here are the Umm al-Qura
/// calendar's, which is computed ahead; the exchanges follow the sighting of
/// the moon and an announcement made days before, and they can differ by a
/// day (Egypt sights the moon on its own). A day listed here is therefore
/// one that may be shut, never one that is: [MarketHours] says "may be
/// closed" for it, and the market's own prices show it trading when it does.
///
/// Windows around each Eid are the widest closure seen at the exchange in
/// 2025 and 2026, counted in days from the Eid itself, so that a year's
/// shorter break is still covered. They include the weekend days inside,
/// which the weekly rule already closes.
class MarketHolidays {
  const MarketHolidays._();

  /// The days of [year] on which [market] may be closed for a holiday, with
  /// what the holiday is: each day as a UTC date, and one of `eidAlFitr`,
  /// `eidAlAdha`, `islamicNewYear`, `mawlid`, `foundingDay`, `nationalDay`,
  /// or `national` (an Egyptian public holiday). Empty for any other market.
  static Map<DateTime, String> possibleClosures(Market market, int year) {
    if (market != Market.tadawul && market != Market.egx) return const {};
    return _cache.putIfAbsent((market, year), () => _compute(market, year));
  }

  /// Whether [day] (a calendar date in the market's own time, as a UTC date)
  /// may be a closure of [market].
  static bool mayBeClosed(Market market, DateTime day) => possibleClosures(market, day.year).containsKey(DateTime.utc(day.year, day.month, day.day));

  static final _cache = <(Market, int), Map<DateTime, String>>{};

  static Map<DateTime, String> _compute(Market market, int year) {
    final days = <DateTime, String>{};
    void add(DateTime day, String what) => days.putIfAbsent(DateTime.utc(day.year, day.month, day.day), () => what);
    void window(DateTime? centre, int before, int after, String what) {
      if (centre == null) return;
      for (var d = -before; d <= after; d++) {
        add(DateTime.utc(centre.year, centre.month, centre.day + d), what);
      }
    }

    // The Hijri years that overlap [year], and the one on each side.
    final first = HijriDate.fromGregorian(DateTime(year, 1, 1))?.year;
    final hijriYears = first == null ? const <int>[] : [first - 1, first, first + 1, first + 2];
    DateTime? hijri(int y, int month, int day) => HijriDate(y, month, day).toGregorian();

    // Egypt moves a holiday that falls from Sunday to Wednesday to that
    // week's Thursday, as it did the Hijri new year and the Prophet's
    // birthday in 2026.
    void single(DateTime? day, String what, {bool movable = true}) {
      if (day == null) return;
      add(day, what);
      final midWeek = day.weekday == DateTime.sunday || day.weekday <= DateTime.wednesday;
      if (market == Market.egx && movable && midWeek) {
        // Egypt's week runs Sunday to Thursday.
        final toThursday = day.weekday == DateTime.sunday ? 4 : DateTime.thursday - day.weekday;
        add(DateTime.utc(day.year, day.month, day.day + toThursday), what);
      }
    }

    for (final y in hijriYears) {
      if (market == Market.tadawul) {
        window(hijri(y, 10, 1), 3, 3, 'eidAlFitr');
        window(hijri(y, 12, 10), 3, 4, 'eidAlAdha');
      } else {
        window(hijri(y, 10, 1), 2, 3, 'eidAlFitr');
        window(hijri(y, 12, 10), 1, 4, 'eidAlAdha');
        single(hijri(y, 1, 1), 'islamicNewYear');
        single(hijri(y, 3, 12), 'mawlid');
      }
    }

    if (market == Market.tadawul) {
      add(DateTime.utc(year, 2, 22), 'foundingDay');
      add(DateTime.utc(year, 9, 23), 'nationalDay');
    } else {
      // Coptic Christmas stays on its day.
      single(DateTime.utc(year, 1, 7), 'national', movable: false);
      for (final (month, day) in const [(1, 25), (4, 25), (5, 1), (6, 30), (7, 23), (10, 6)]) {
        single(DateTime.utc(year, month, day), 'national');
      }
    }
    return {for (final e in days.entries) if (e.key.year == year) e.key: e.value};
  }
}
