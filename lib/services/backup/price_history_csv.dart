import 'dart:convert';

import '../../l10n/app_localizations.dart';
import '../../models/price_bar.dart';
import 'holdings_csv.dart';

/// The price history table as a CSV: one row per day, month or year, oldest
/// first, with the period's start date, open, close, high, low, average and
/// median in the currency (and unit) the table shows.
///
/// Numbers are plain: a point for the decimal, no thousands separators, no
/// currency sign, so a spreadsheet reads them as numbers in any language.
/// A figure the table shows as a dash is an empty cell, never a dash.
class PriceHistoryCsv {
  PriceHistoryCsv._();

  /// The CSV text, without the byte-order mark.
  static String build(List<PriceBar> bars, {required String currency, required AppLocalizations l10n}) {
    final buffer = StringBuffer();
    String number(double? v) => v == null || !v.isFinite ? '' : HoldingsCsv.formatNumber(v);
    final headers = [
      l10n.backupCsvHeaderDate,
      l10n.statOpen,
      l10n.statClose,
      l10n.statHigh,
      l10n.statLow,
      l10n.statAverage,
      l10n.statMedian,
      l10n.historyCsvCurrency,
    ];
    buffer.write(headers.map(HoldingsCsv.escapeCell).join(','));
    buffer.write('\r\n');
    String date(DateTime d) => '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
    final ordered = [...bars]..sort((a, b) => a.start.compareTo(b.start));
    for (final bar in ordered) {
      final row = [
        date(bar.start),
        number(bar.open),
        number(bar.close),
        // A period known from one price says nothing of its extremes.
        number(bar.hasExtremes ? bar.high : null),
        number(bar.hasExtremes ? bar.low : null),
        number(bar.mean),
        number(bar.median),
        currency,
      ];
      buffer.write(row.map(HoldingsCsv.escapeCell).join(','));
      buffer.write('\r\n');
    }
    return buffer.toString();
  }

  /// The file's bytes: a UTF-8 byte-order mark, so Excel reads it as UTF-8,
  /// then the text.
  static List<int> bytes(List<PriceBar> bars, {required String currency, required AppLocalizations l10n}) =>
      [...HoldingsCsv.utf8Bom, ...utf8.encode(build(bars, currency: currency, l10n: l10n))];

  /// "qima-aapl-history-month.csv": the symbol and the granularity, in
  /// characters every file system takes.
  static String filename(String symbol, BarPeriod period) {
    final safe = symbol.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]+'), '-').replaceAll(RegExp(r'^-+|-+$'), '');
    final granularity = switch (period) {
      BarPeriod.month => 'month',
      BarPeriod.year => 'year',
      _ => 'day',
    };
    return 'qima-${safe.isEmpty ? 'asset' : safe}-history-$granularity.csv';
  }
}
