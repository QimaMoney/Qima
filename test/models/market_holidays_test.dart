import 'package:flutter_test/flutter_test.dart';
import 'package:qima/models/market_holidays.dart';
import 'package:qima/models/market_hours.dart';

DateTime d(int y, int m, int day) => DateTime.utc(y, m, day);

Set<DateTime> daysOf(Market market, int year, String what) =>
    {for (final e in MarketHolidays.possibleClosures(market, year).entries) if (e.value == what) e.key};

Set<DateTime> range(DateTime from, DateTime to) => {for (var x = from; !x.isAfter(to); x = DateTime.utc(x.year, x.month, x.day + 1)) x};

void main() {
  group('Saudi exchange', () {
    // Eid al-Fitr 1447 was Friday 20 March 2026 and Eid al-Adha Wednesday
    // 27 May 2026, as announced; Tadawul was shut 17 to 23 March and 24 to
    // 28 May (back on 31 May). The windows cover those breaks.
    test('2026: both Eids, Founding Day and National Day', () {
      expect(daysOf(Market.tadawul, 2026, 'eidAlFitr'), range(d(2026, 3, 17), d(2026, 3, 23)));
      expect(daysOf(Market.tadawul, 2026, 'eidAlAdha'), range(d(2026, 5, 24), d(2026, 5, 31)));
      expect(daysOf(Market.tadawul, 2026, 'foundingDay'), {d(2026, 2, 22)});
      expect(daysOf(Market.tadawul, 2026, 'nationalDay'), {d(2026, 9, 23)});
      expect(MarketHolidays.possibleClosures(Market.tadawul, 2026), hasLength(7 + 8 + 2));
    });

    // Umm al-Qura: Eid al-Fitr Tuesday 9 March 2027, Eid al-Adha Sunday 16
    // May 2027. Published calendars agree; the sighting can move either a day.
    test('2027: both Eids and the fixed days', () {
      expect(daysOf(Market.tadawul, 2027, 'eidAlFitr'), range(d(2027, 3, 6), d(2027, 3, 12)));
      expect(daysOf(Market.tadawul, 2027, 'eidAlAdha'), range(d(2027, 5, 13), d(2027, 5, 20)));
      expect(daysOf(Market.tadawul, 2027, 'foundingDay'), {d(2027, 2, 22)});
      expect(daysOf(Market.tadawul, 2027, 'nationalDay'), {d(2027, 9, 23)});
    });

    test('an ordinary day is not a holiday, and Egyptian days are not Saudi ones', () {
      expect(MarketHolidays.mayBeClosed(Market.tadawul, d(2026, 3, 24)), isFalse, reason: 'trading resumed');
      expect(MarketHolidays.mayBeClosed(Market.tadawul, d(2026, 10, 6)), isFalse);
      expect(MarketHolidays.mayBeClosed(Market.tadawul, d(2026, 7, 23)), isFalse);
      expect(MarketHolidays.mayBeClosed(Market.tadawul, d(2026, 6, 16)), isFalse, reason: 'no new-year closure');
    });
  });

  group('Egyptian exchange', () {
    test('2026: the Eids, Hijri new year, the Prophet\'s birthday, and the fixed days', () {
      // Eid al-Adha 2026: EGX was shut 26 to 31 May.
      expect(daysOf(Market.egx, 2026, 'eidAlAdha'), range(d(2026, 5, 26), d(2026, 5, 31)));
      expect(daysOf(Market.egx, 2026, 'eidAlFitr'), range(d(2026, 3, 18), d(2026, 3, 23)));
      // 16 June (Tuesday) and 25 August (Tuesday), and the Thursdays the
      // decrees moved them to: 18 June and 27 August.
      expect(daysOf(Market.egx, 2026, 'islamicNewYear'), {d(2026, 6, 16), d(2026, 6, 18)});
      expect(daysOf(Market.egx, 2026, 'mawlid'), {d(2026, 8, 25), d(2026, 8, 27)});
      expect(daysOf(Market.egx, 2026, 'national'), {
        d(2026, 1, 7), // Coptic Christmas stays put
        d(2026, 1, 25), d(2026, 1, 29), // Sunday, and that week's Thursday
        d(2026, 4, 25), // Saturday: weekend already
        d(2026, 5, 1), // Friday
        d(2026, 6, 30), d(2026, 7, 2),
        d(2026, 7, 23), // a Thursday already
        d(2026, 10, 6), d(2026, 10, 8),
      });
    });

    test('2027', () {
      expect(daysOf(Market.egx, 2027, 'eidAlFitr'), range(d(2027, 3, 7), d(2027, 3, 12)));
      expect(daysOf(Market.egx, 2027, 'eidAlAdha'), range(d(2027, 5, 15), d(2027, 5, 20)));
      // 6 June 2027 is a Sunday, so its Thursday is 10 June; 14 August is a Saturday.
      expect(daysOf(Market.egx, 2027, 'islamicNewYear'), {d(2027, 6, 6), d(2027, 6, 10)});
      expect(daysOf(Market.egx, 2027, 'mawlid'), {d(2027, 8, 14)});
      expect(daysOf(Market.egx, 2027, 'national'), {
        d(2027, 1, 7),
        d(2027, 1, 25), d(2027, 1, 28),
        d(2027, 4, 25), d(2027, 4, 29),
        d(2027, 5, 1),
        d(2027, 6, 30), d(2027, 7, 1),
        d(2027, 7, 23),
        d(2027, 10, 6), d(2027, 10, 7),
      });
    });

    test('an ordinary day is not a holiday', () {
      expect(MarketHolidays.mayBeClosed(Market.egx, d(2026, 3, 24)), isFalse);
      expect(MarketHolidays.mayBeClosed(Market.egx, d(2026, 9, 23)), isFalse, reason: 'Saudi National Day');
      expect(MarketHolidays.mayBeClosed(Market.egx, d(2026, 6, 17)), isFalse);
    });
  });

  test('no other market has any', () {
    for (final m in Market.values.where((m) => m != Market.tadawul && m != Market.egx)) {
      expect(MarketHolidays.possibleClosures(m, 2026), isEmpty, reason: '$m');
      expect(MarketHolidays.possibleClosures(m, 2027), isEmpty, reason: '$m');
    }
  });

  group('the status on such a day', () {
    // Wed 18 March 2026, 12:00 in Riyadh (UTC+3) = 09:00 UTC, inside 10:00-15:00.
    final riyadhEid = DateTime.utc(2026, 3, 18, 9);

    test('within the hours it may be closed, not firmly closed, and names the next ordinary session', () {
      final s = MarketHours.status(Market.tadawul, riyadhEid);
      expect(s.open, isFalse);
      expect(s.mayBeHoliday, isTrue);
      // Tue 24 March 10:00 Riyadh = 07:00 UTC.
      expect(s.next, DateTime.utc(2026, 3, 24, 7));
    });

    test('live data wins: a trade since the session began means open', () {
      final traded = MarketHours.status(Market.tadawul, riyadhEid, lastTraded: DateTime.utc(2026, 3, 18, 8, 30));
      expect(traded.open, isTrue);
      expect(traded.mayBeHoliday, isFalse);
      expect(traded.next, DateTime.utc(2026, 3, 18, 12));
      // A trade from the day before says nothing about today.
      expect(MarketHours.status(Market.tadawul, riyadhEid, lastTraded: DateTime.utc(2026, 3, 16, 11)).mayBeHoliday, isTrue);
      // Nor does one before the session opened.
      expect(MarketHours.status(Market.tadawul, riyadhEid, lastTraded: DateTime.utc(2026, 3, 18, 6)).mayBeHoliday, isTrue);
    });

    test('the same hours the day after the break are an ordinary open', () {
      final s = MarketHours.status(Market.tadawul, DateTime.utc(2026, 3, 24, 9));
      expect(s.open, isTrue);
      expect(s.mayBeHoliday, isFalse);
    });

    test('the weekend is still closed for certain, and outside the hours nothing changes', () {
      // Sat 21 March 2026, noon.
      final saturday = MarketHours.status(Market.tadawul, DateTime.utc(2026, 3, 21, 9));
      expect(saturday.open, isFalse);
      expect(saturday.mayBeHoliday, isFalse);
      // Wed 18 March 17:00 Riyadh, after the close: closed by the hours.
      final after = MarketHours.status(Market.tadawul, DateTime.utc(2026, 3, 18, 14));
      expect(after.open, isFalse);
      expect(after.mayBeHoliday, isFalse);
    });

    test('Cairo on Eid al-Adha 2026 and on National Day Saudi', () {
      // Tue 26 May 2026, 11:00 Cairo (EEST, UTC+3 from the last Friday of April) = 08:00 UTC.
      expect(MarketHours.status(Market.egx, DateTime.utc(2026, 5, 26, 8)).mayBeHoliday, isTrue);
      // Wed 23 Sep 2026, 11:00 Riyadh.
      expect(MarketHours.status(Market.tadawul, DateTime.utc(2026, 9, 23, 8)).mayBeHoliday, isTrue);
      // 2027: Tue 9 March, Eid al-Fitr, 11:00 Riyadh.
      expect(MarketHours.status(Market.tadawul, DateTime.utc(2027, 3, 9, 8)).mayBeHoliday, isTrue);
    });

    test('the opening spans that charts and history use are untouched', () {
      final spans = MarketHours.openSpans(Market.tadawul, DateTime.utc(2026, 3, 16), DateTime.utc(2026, 3, 25));
      // Mon 16, Tue 17, Wed 18, Thu 19, Sun 22, Mon 23, Tue 24.
      expect(spans, hasLength(7));
    });

    test('US behaviour is unchanged on the same days', () {
      expect(MarketHours.status(Market.us, DateTime.utc(2026, 3, 18, 17)).open, isTrue);
      expect(MarketHours.status(Market.us, DateTime.utc(2026, 5, 26, 17)).mayBeHoliday, isFalse);
    });
  });
}
