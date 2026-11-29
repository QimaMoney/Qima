import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:qima/l10n/app_localizations.dart';
import 'package:qima/models/price_bar.dart';
import 'package:qima/services/backup/price_history_csv.dart';

PriceBar _bar(
  DateTime start, {
  double? open,
  double high = 12,
  double low = 9,
  double close = 11,
  bool hasExtremes = true,
  double? mean,
  double? median,
  BarPeriod period = BarPeriod.day,
}) =>
    PriceBar(
      period: period,
      start: start,
      end: start,
      open: open,
      high: high,
      low: low,
      close: close,
      hasExtremes: hasExtremes,
      mean: mean,
      median: median,
    );

void main() {
  late AppLocalizations en;
  late AppLocalizations ar;

  setUpAll(() async {
    en = await AppLocalizations.delegate.load(const Locale('en'));
    ar = await AppLocalizations.delegate.load(const Locale('ar'));
  });

  test('a header row, ISO dates, oldest first, plain numbers', () {
    final csv = PriceHistoryCsv.build([
      _bar(DateTime(2026, 11, 26), open: 10, high: 12345.5, low: 9.25, close: 11.1, mean: 10.5, median: 10.4),
      _bar(DateTime(2026, 11, 25), open: 9.5, close: 10),
    ], currency: 'USD', l10n: en);
    final lines = csv.trimRight().split('\r\n');
    expect(lines.first, 'Date,Open,Close,High,Low,Average,Median,Currency');
    expect(lines[1], '2026-11-25,9.5,10,12,9,,,USD');
    expect(lines[2], '2026-11-26,10,11.1,12345.5,9.25,10.5,10.4,USD');
    expect(csv, isNot(contains('12,345')));
  });

  test('a figure the table shows as a dash is an empty cell, never a dash', () {
    final csv = PriceHistoryCsv.build([
      _bar(DateTime(2026, 11, 26), open: null, hasExtremes: false, close: 11),
    ], currency: 'SAR', l10n: en);
    expect(csv.trimRight().split('\r\n').last, '2026-11-26,,11,,,,,SAR');
    expect(csv, isNot(contains('—')));
    expect(csv.split('\r\n').skip(1).join(), isNot(contains('-,')));
  });

  test('months and years are dated by the first day of the period, in any language', () {
    final csv = PriceHistoryCsv.build([
      _bar(DateTime(2026, 11), period: BarPeriod.month),
      _bar(DateTime(2025), period: BarPeriod.year),
    ], currency: 'USD', l10n: ar);
    final lines = csv.trimRight().split('\r\n');
    expect(lines[1], startsWith('2025-01-01,'));
    expect(lines[2], startsWith('2026-11-01,'));
    // Western digits and a point, whatever the language.
    expect(RegExp(r'[٠-٩]').hasMatch(csv), isFalse);
  });

  test('bytes start with the UTF-8 mark; an empty table is the header alone', () {
    final bytes = PriceHistoryCsv.bytes(const [], currency: 'USD', l10n: en);
    expect(bytes.take(3), [0xEF, 0xBB, 0xBF]);
    expect(PriceHistoryCsv.build(const [], currency: 'USD', l10n: en).trimRight().split('\r\n'), hasLength(1));
  });

  test('the file name has the symbol and the granularity', () {
    expect(PriceHistoryCsv.filename('AAPL', BarPeriod.month), 'qima-aapl-history-month.csv');
    expect(PriceHistoryCsv.filename('2222.SR', BarPeriod.year), 'qima-2222-sr-history-year.csv');
    expect(PriceHistoryCsv.filename('XAU', BarPeriod.day), 'qima-xau-history-day.csv');
    expect(PriceHistoryCsv.filename('../..', BarPeriod.day), 'qima-asset-history-day.csv');
  });
}
