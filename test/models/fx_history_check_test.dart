import 'package:flutter_test/flutter_test.dart';
import 'package:qima/models/asset.dart';
import 'package:qima/models/fx_history.dart';
import 'package:qima/models/money.dart';
import 'package:qima/models/quote.dart';
import 'package:qima/services/price_converter.dart';

List<FXHistoryPoint> days(List<double> values) => [
      for (var i = 0; i < values.length; i++) FXHistoryPoint(date: DateTime.utc(2026, 6, 1 + i), perUSD: values[i]),
    ];

List<double> perUSD(FXHistory h, String code) => [for (final p in h.points(code)) p.perUSD];

void main() {
  final live = FXRates(base: 'USD', rates: const {'USD': 1, 'SAR': 3.75, 'EGP': 53.9, 'KWD': 0.306}, updatedAt: DateTime.utc(2026, 11, 8));

  test('a one-day jump away from neighbours that agree is dropped', () {
    final h = FXHistory(series: {'KWD': days([0.306, 0.306, 0.297, 0.306, 0.306])}).checkedAgainst(live);
    expect(perUSD(h, 'KWD'), [0.306, 0.306, 0.306, 0.306]);
  });

  test('a devaluation step and a steady slide are kept', () {
    final step = [30.9, 30.9, 30.9, 49.0, 49.5, 50.1, 53.9];
    final slide = [55.98, 55.32, 55.28, 54.70, 53.87];
    final live2 = FXRates(base: 'USD', rates: const {'USD': 1, 'EGP': 53.9}, updatedAt: DateTime.utc(2026, 11, 8));
    expect(perUSD(FXHistory(series: {'EGP': days(step)}).checkedAgainst(live2), 'EGP'), step);
    expect(perUSD(FXHistory(series: {'EGP': days(slide)}).checkedAgainst(live2), 'EGP'), slide);
  });

  test('a feed that has drifted from the live rate is not used at all', () {
    final h = FXHistory(series: {'KWD': days([0.306, 0.306, 0.297, 0.297, 0.297, 0.306, 0.297, 0.297])}).checkedAgainst(live);
    expect(h.points('KWD'), isEmpty);
    expect(h.rate('KWD', DateTime.utc(2026, 6, 3)), isNull);
  });

  test('one bad last close is trimmed, and the rest of a good feed stays', () {
    final h = FXHistory(series: {'KWD': days([0.306, 0.3061, 0.306, 0.3059, 0.306, 0.297])}).checkedAgainst(live);
    expect(perUSD(h, 'KWD'), [0.306, 0.3061, 0.306, 0.3059, 0.306]);
  });

  test('a currency with no live rate keeps its history, spikes aside', () {
    final h = FXHistory(series: {'XYZ': days([2.0, 2.0, 2.0])}).checkedAgainst(live);
    expect(perUSD(h, 'XYZ'), [2.0, 2.0, 2.0]);
  });

  // Yahoo's SAR=X closes to 2 December 2026, back at the peg on the last day.
  final drifted = days([3.75219988822937, 3.6445, 3.6324, 3.6324, 3.6437, 3.6438, 3.7529]);

  test('a dollar peg holds on every day, whatever the feed says', () {
    final h = FXHistory(series: {'SAR': drifted}).checkedAgainst(live);
    expect(perUSD(h, 'SAR'), List.filled(drifted.length, 3.75));
    expect([for (final p in h.points('SAR')) p.date], [for (final p in drifted) p.date]);
  });

  test('a dollar peg holds with no live rate', () {
    final h = FXHistory(series: {'SAR': drifted}).checkedAgainst(FXRates.usdIdentity);
    expect(perUSD(h, 'SAR'), List.filled(drifted.length, 3.75));
  });

  test('a peg the live rate has left falls back to the feed', () {
    final broken = FXRates(base: 'USD', rates: const {'USD': 1, 'SAR': 4.5}, updatedAt: DateTime.utc(2026, 12, 2));
    final feed = [3.75, 3.75, 3.75, 4.4, 4.45, 4.5];
    expect(perUSD(FXHistory(series: {'SAR': days(feed)}).checkedAgainst(broken), 'SAR'), feed);
  });

  test('gold in riyals moves exactly as gold in dollars does', () {
    final h = FXHistory(series: {'SAR': drifted}).checkedAgainst(live);
    final series = QuoteSeries(instrumentID: 'gold', quotes: [
      for (var i = 0; i < drifted.length; i++)
        Quote(instrumentID: 'gold', timestamp: drifted[i].date.add(const Duration(hours: 12)), canonicalUSD: 3650.0 - i),
    ]);
    List<double> values(String currency) => [
          for (final p in PriceConverter(rates: live, currencyCode: currency, unit: PriceUnit.gram, history: h).points(series)) p.value,
        ];
    final usd = values('USD'), sar = values('SAR');
    for (var i = 0; i < usd.length; i++) {
      expect(sar[i] / usd[i], closeTo(3.75, 1e-9));
    }
  });
}
