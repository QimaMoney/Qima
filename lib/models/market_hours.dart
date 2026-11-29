import 'package:equatable/equatable.dart';

import 'asset.dart';
import 'market_holidays.dart';

/// Where an instrument trades, for its opening hours.
enum Market {
  /// Crypto: never closes.
  always,

  /// NYSE and Nasdaq, 09:30 to 16:00 New York time, US holidays closed.
  us,
  london,
  xetra,
  tokyo,
  tadawul,
  egx,
  uae,
  qatar,
  kuwait,

  /// Metals futures: Sunday 18:00 to Friday 17:00 New York time, with an
  /// hour's break each day at 17:00.
  metals,

  /// Currencies: Sunday 17:00 to Friday 17:00 New York time.
  fx,
}

/// Whether a market is open at a moment, and when that changes.
class MarketStatus extends Equatable {
  final bool open;

  /// When it closes if [open], when it opens if not; null for a market
  /// that never closes.
  final DateTime? next;

  /// The hours say open, but today is a day the exchange may be shut for a
  /// holiday that follows the moon or a decree (see [MarketHolidays]). Never
  /// true together with [open]; [next] is then the next session on a day
  /// that is not itself such a day.
  final bool mayBeHoliday;

  const MarketStatus({required this.open, this.next, this.mayBeHoliday = false});

  @override
  List<Object?> get props => [open, next, mayBeHoliday];
}

/// Opening hours from each exchange's published regular session. Gulf and
/// Egyptian public holidays follow the moon and are announced late, so the
/// hours alone cannot know them. For the Saudi and Egyptian exchanges,
/// [MarketHolidays] works out the days that may be holidays from the Hijri
/// calendar, and [status] says "may be closed" on them rather than open or
/// closed, until the price's own trade time shows the market open. The
/// other Gulf exchanges still read open on their holidays.
class MarketHours {
  const MarketHours._();

  /// The market [instrument] trades on; null when its symbol doesn't say.
  static Market? marketOf(Instrument instrument) {
    switch (instrument.assetClass) {
      case AssetClass.crypto:
        return Market.always;
      case AssetClass.metal:
        return Market.metals;
      case AssetClass.fiat:
        return Market.fx;
      case AssetClass.stock:
      case AssetClass.indices:
        final source = instrument.sourceSymbol.toUpperCase();
        const indices = {
          '^GSPC': Market.us, '^DJI': Market.us, '^IXIC': Market.us, '^RUT': Market.us, '^NDX': Market.us, //
          '^FTSE': Market.london, '^GDAXI': Market.xetra, '^N225': Market.tokyo,
          '^TASI.SR': Market.tadawul, '^CASE30': Market.egx,
        };
        if (indices[source] case final m?) return m;
        final dot = source.lastIndexOf('.');
        if (dot < 0) return source.startsWith('^') ? null : Market.us;
        return switch (source.substring(dot + 1)) {
          'SR' => Market.tadawul,
          'CA' => Market.egx,
          'AE' || 'AD' || 'DU' => Market.uae,
          'QA' => Market.qatar,
          'KW' => Market.kuwait,
          'L' => Market.london,
          'DE' || 'F' => Market.xetra,
          'T' => Market.tokyo,
          _ => null,
        };
    }
  }

  /// Whether [instrument]'s market is open at [now]; null when its market is
  /// unknown.
  static MarketStatus? statusOf(Instrument instrument, DateTime now, {DateTime? lastTraded}) {
    final market = marketOf(instrument);
    return market == null ? null : status(market, now, lastTraded: lastTraded);
  }

  /// [market]'s status at [now]. On a day the Saudi or Egyptian exchange may
  /// be shut for a holiday computed from the calendar, within its hours, the
  /// answer is [MarketStatus.mayBeHoliday] rather than open, unless
  /// [lastTraded], the feed's own time of its last trade, shows it trading
  /// since the session began: what the market does wins over the calendar.
  /// Opening hours themselves, and so the weekend and every chart and
  /// history drawn from [openSpans], never change for these days.
  static MarketStatus status(Market market, DateTime now, {DateTime? lastTraded}) {
    if (market == Market.always) return const MarketStatus(open: true);
    final at = now.toUtc();
    final spans = _spans(market, at, at.add(const Duration(days: 14)));
    for (final (start, end) in spans) {
      if (at.isBefore(start)) return MarketStatus(open: false, next: start);
      if (at.isBefore(end)) {
        final day = (start.add(_offset(market, start)));
        final tradedToday = lastTraded != null && !lastTraded.toUtc().isBefore(start) && !lastTraded.toUtc().isAfter(at);
        if (!MarketHolidays.mayBeClosed(market, DateTime.utc(day.year, day.month, day.day)) || tradedToday) {
          return MarketStatus(open: true, next: end);
        }
        final after = spans.where((s) {
          final d = s.$1.add(_offset(market, s.$1));
          return s.$1.isAfter(at) && !MarketHolidays.mayBeClosed(market, DateTime.utc(d.year, d.month, d.day));
        });
        return MarketStatus(open: false, mayBeHoliday: true, next: after.firstOrNull?.$1);
      }
    }
    return const MarketStatus(open: false);
  }

  /// The UTC spans [market] is open between [from] and [to], in order and
  /// clipped to them. A market that never closes is one span.
  static List<(DateTime, DateTime)> openSpans(Market market, DateTime from, DateTime to) {
    final a = from.toUtc(), b = to.toUtc();
    if (!a.isBefore(b)) return const [];
    if (market == Market.always) return [(a, b)];
    return [
      for (final (start, end) in _spans(market, a, b))
        if (end.isAfter(a) && start.isBefore(b)) (start.isBefore(a) ? a : start, end.isAfter(b) ? b : end),
    ];
  }

  /// Sessions from the local day before [from] to the one after [to], joined
  /// where one runs into the next (metals and currencies run across
  /// midnight).
  static List<(DateTime, DateTime)> _spans(Market market, DateTime from, DateTime to) {
    final local = from.add(_offset(market, from));
    final days = to.difference(from).inDays + 2;
    final spans = <(DateTime, DateTime)>[];
    for (var d = -1; d <= days; d++) {
      final day = DateTime.utc(local.year, local.month, local.day + d);
      if (_holiday(market, day)) continue;
      for (final (open, close) in _sessions(market, day.weekday)) {
        final start = _toUtc(market, day, open), end = _toUtc(market, day, close);
        if (spans.isNotEmpty && !start.isAfter(spans.last.$2)) {
          spans.last = (spans.last.$1, end);
        } else {
          spans.add((start, end));
        }
      }
    }
    return spans;
  }

  // Minutes after local midnight.
  static const _sun = DateTime.sunday, _mon = DateTime.monday, _thu = DateTime.thursday, _fri = DateTime.friday;

  static List<(int, int)> _sessions(Market market, int weekday) {
    bool between(int a, int b) => a <= b ? weekday >= a && weekday <= b : weekday >= a || weekday <= b;
    final monFri = between(_mon, _fri), sunThu = between(_sun, _thu);
    return switch (market) {
      Market.always => const [(0, 1440)],
      Market.us => monFri ? const [(570, 960)] : const [],
      Market.london => monFri ? const [(480, 990)] : const [],
      Market.xetra => monFri ? const [(540, 1050)] : const [],
      Market.tokyo => monFri ? const [(540, 690), (750, 930)] : const [],
      Market.tadawul => sunThu ? const [(600, 900)] : const [],
      Market.egx => sunThu ? const [(600, 870)] : const [],
      Market.uae => monFri ? const [(600, 900)] : const [],
      Market.qatar => sunThu ? const [(570, 795)] : const [],
      Market.kuwait => sunThu ? const [(540, 760)] : const [],
      Market.metals => switch (weekday) {
          _sun => const [(1080, 1440)],
          _fri => const [(0, 1020)],
          DateTime.saturday => const [],
          _ => const [(0, 1020), (1080, 1440)],
        },
      Market.fx => switch (weekday) {
          _sun => const [(1020, 1440)],
          _fri => const [(0, 1020)],
          DateTime.saturday => const [],
          _ => const [(0, 1440)],
        },
    };
  }

  /// [day] (a local date) at [minutes] past its midnight, in UTC.
  static DateTime _toUtc(Market market, DateTime day, int minutes) {
    final wall = DateTime.utc(day.year, day.month, day.day).add(Duration(minutes: minutes));
    final guess = wall.subtract(_standard(market));
    return wall.subtract(_offset(market, guess));
  }

  static Duration _standard(Market market) => Duration(
        hours: switch (market) {
          Market.us || Market.metals || Market.fx => -5,
          Market.london => 0,
          Market.xetra => 1,
          Market.egx => 2,
          Market.tadawul || Market.qatar || Market.kuwait => 3,
          Market.uae => 4,
          Market.tokyo => 9,
          Market.always => 0,
        },
      );

  /// The market's offset from UTC at the instant [utc], summer time included.
  static Duration _offset(Market market, DateTime utc) {
    final standard = _standard(market);
    final y = utc.year;
    final summer = switch (market) {
      // Second Sunday of March 02:00 to first Sunday of November 02:00.
      Market.us || Market.metals || Market.fx =>
        !utc.isBefore(_nthSunday(y, 3, 2).add(const Duration(hours: 7))) && utc.isBefore(_nthSunday(y, 11, 1).add(const Duration(hours: 6))),
      // Last Sunday of March to last Sunday of October, 01:00 UTC.
      Market.london || Market.xetra =>
        !utc.isBefore(_last(y, 3, DateTime.sunday).add(const Duration(hours: 1))) && utc.isBefore(_last(y, 10, DateTime.sunday).add(const Duration(hours: 1))),
      // Egypt: the last Friday of April to the end of the last Thursday of October.
      Market.egx => y >= 2023 &&
          !utc.isBefore(_last(y, 4, DateTime.friday).subtract(const Duration(hours: 2))) &&
          utc.isBefore(_last(y, 10, DateTime.thursday).add(const Duration(hours: 21))),
      _ => false,
    };
    return summer ? standard + const Duration(hours: 1) : standard;
  }

  static DateTime _nthSunday(int year, int month, int n) {
    final first = DateTime.utc(year, month, 1);
    return first.add(Duration(days: (DateTime.sunday - first.weekday) % 7 + 7 * (n - 1)));
  }

  static DateTime _last(int year, int month, int weekday) {
    final last = DateTime.utc(year, month + 1, 0);
    return last.subtract(Duration(days: (last.weekday - weekday) % 7));
  }

  static bool _holiday(Market market, DateTime day) => switch (market) {
        Market.us => _usHoliday(day),
        Market.london || Market.xetra => (day.month == 12 && (day.day == 25 || day.day == 26)) || (day.month == 1 && day.day == 1) || _isEasterBreak(day),
        Market.metals || Market.fx => (day.month == 12 && day.day == 25) || (day.month == 1 && day.day == 1),
        Market.tokyo => (day.month == 1 && day.day <= 3) || (day.month == 12 && day.day == 31),
        _ => false,
      };

  /// NYSE full-day holidays, a weekend date moved to the nearest weekday.
  static bool _usHoliday(DateTime day) {
    final y = day.year;
    DateTime observed(DateTime d) => switch (d.weekday) {
          DateTime.saturday => d.subtract(const Duration(days: 1)),
          DateTime.sunday => d.add(const Duration(days: 1)),
          _ => d,
        };
    DateTime nth(int month, int weekday, int n) {
      final first = DateTime.utc(y, month, 1);
      return first.add(Duration(days: (weekday - first.weekday) % 7 + 7 * (n - 1)));
    }

    final holidays = [
      // New Year's Day moves to Monday, never back into December.
      if (DateTime.utc(y, 1, 1).weekday != DateTime.saturday) observed(DateTime.utc(y, 1, 1)),
      nth(1, DateTime.monday, 3),
      nth(2, DateTime.monday, 3),
      _easter(y).subtract(const Duration(days: 2)),
      _last(y, 5, DateTime.monday),
      if (y >= 2022) observed(DateTime.utc(y, 6, 19)),
      observed(DateTime.utc(y, 7, 4)),
      nth(9, DateTime.monday, 1),
      nth(11, DateTime.thursday, 4),
      observed(DateTime.utc(y, 12, 25)),
    ];
    return holidays.any((h) => h.month == day.month && h.day == day.day);
  }

  /// Good Friday or Easter Monday.
  static bool _isEasterBreak(DateTime day) {
    final easter = _easter(day.year);
    return [easter.subtract(const Duration(days: 2)), easter.add(const Duration(days: 1))].any((d) => d.month == day.month && d.day == day.day);
  }

  /// Western Easter Sunday (anonymous Gregorian algorithm).
  static DateTime _easter(int y) {
    final a = y % 19, b = y ~/ 100, c = y % 100, d = b ~/ 4, e = b % 4;
    final f = (b + 8) ~/ 25, g = (b - f + 1) ~/ 3, h = (19 * a + b - d - g + 15) % 30;
    final i = c ~/ 4, k = c % 4, l = (32 + 2 * e + 2 * i - h - k) % 7;
    final m = (a + 11 * h + 22 * l) ~/ 451;
    final month = (h + l - 7 * m + 114) ~/ 31, dayOf = (h + l - 7 * m + 114) % 31 + 1;
    return DateTime.utc(y, month, dayOf);
  }
}
