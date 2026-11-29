import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../l10n/app_localizations.dart';
import '../models/asset.dart';
import '../models/market_hours.dart';
import '../theme/qima_colors.dart';

/// "Market closed · opens Mon 16:30" or "Market open · closes 23:00" for
/// [instrument], in the device's time. Nothing for a market that never
/// closes or one the symbol doesn't name.
class MarketStatusLine extends StatelessWidget {
  final Instrument instrument;
  final DateTime now;

  /// The exchange's own word on today's (or the next) regular session,
  /// which knows its holidays; the built-in hours stand in without it.
  final (DateTime, DateTime)? session;

  /// When the exchange last traded the instrument. A day the calendar says
  /// may be a holiday reads as open once it has traded since the session
  /// began.
  final DateTime? lastTraded;

  const MarketStatusLine({super.key, required this.instrument, required this.now, this.session, this.lastTraded});

  @override
  Widget build(BuildContext context) {
    final status = statusFor(instrument, now, session, lastTraded: lastTraded);
    if (status == null || (status.open && status.next == null)) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;
    final next = status.next;
    final text = status.mayBeHoliday
        ? l10n.marketMayBeClosed
        : next == null
        ? l10n.marketClosedLong
        : status.open
            ? l10n.marketOpenCloses(_when(context, next.toLocal(), now))
            : l10n.marketClosedOpens(_when(context, next.toLocal(), now));
    return Row(
      key: ValueKey('market:${status.open ? 'open' : status.mayBeHoliday ? 'maybe' : 'closed'}'),
      children: [
        Icon(status.open ? Icons.schedule : Icons.bedtime_outlined, size: 14, color: colors.textTertiary),
        const SizedBox(width: 4),
        Expanded(child: Text(text, overflow: TextOverflow.ellipsis, style: TextStyle(color: colors.textTertiary, fontSize: 12))),
      ],
    );
  }

  /// The market's status at [now]: from [session] while it is current
  /// (before its end), otherwise from the built-in hours. A day the
  /// calendar says may be a holiday stays "may be closed" whatever the
  /// session says (a feed's schedule does not know the moon), unless
  /// [lastTraded] shows the market trading.
  static MarketStatus? statusFor(Instrument instrument, DateTime now, (DateTime, DateTime)? session, {DateTime? lastTraded}) {
    final fallback = MarketHours.statusOf(instrument, now, lastTraded: lastTraded);
    if (fallback == null || fallback.mayBeHoliday || session == null) return fallback;
    final (start, end) = session;
    if (!now.isBefore(end) || !start.isBefore(end)) return fallback;
    return now.isBefore(start) ? MarketStatus(open: false, next: start) : MarketStatus(open: true, next: end);
  }

  /// "16:30" today, "Mon 16:30" this week, "Nov 16, 16:30" beyond.
  static String _when(BuildContext context, DateTime time, DateTime now) {
    final locale = Localizations.localeOf(context).toString();
    final today = DateTime(now.year, now.month, now.day);
    final days = DateTime(time.year, time.month, time.day).difference(today).inDays;
    final format = days == 0 ? DateFormat.Hm(locale) : days < 7 ? DateFormat.E(locale).add_Hm() : DateFormat.MMMd(locale).add_Hm();
    return format.format(time);
  }
}

/// A small "Closed" mark for a price row while an instrument's market is
/// shut: spans to end the row's detail line with, so a narrow row cuts it
/// short rather than overflowing.
class MarketClosedMark {
  const MarketClosedMark._();

  static bool closed(Instrument instrument, DateTime now, {DateTime? lastTraded}) {
    final status = MarketHours.statusOf(instrument, now, lastTraded: lastTraded);
    return status != null && !status.open && !status.mayBeHoliday;
  }

  /// A day the calendar says may be a holiday, which is not yet known to be.
  static bool mayBeClosed(Instrument instrument, DateTime now, {DateTime? lastTraded}) =>
      MarketHours.statusOf(instrument, now, lastTraded: lastTraded)?.mayBeHoliday == true;

  /// " · (moon) Closed". With [label] false, the moon alone, for a line
  /// with no room for the word; screen readers still hear "Closed". With
  /// [mayBe] the words are "May be closed (holiday)".
  static List<InlineSpan> spans(BuildContext context, {bool label = true, bool mayBe = false}) {
    final colors = context.colors;
    final l10n = AppLocalizations.of(context)!;
    final closed = mayBe ? l10n.marketMayBeClosed : l10n.marketClosed;
    return [
      const TextSpan(text: ' · '),
      WidgetSpan(
        alignment: PlaceholderAlignment.middle,
        child: Icon(Icons.bedtime_outlined, key: const ValueKey('marketClosed'), size: 12, color: colors.textTertiary, semanticLabel: label ? null : closed),
      ),
      if (label) TextSpan(text: ' $closed'),
    ];
  }
}
