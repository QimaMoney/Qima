import 'package:flutter_test/flutter_test.dart';
import 'package:qima/models/display_point.dart';
import 'package:qima/models/inflation.dart';
import 'package:qima/models/price_levels.dart';

InflationSeries _series({Map<InflationPeriod, double> index = const {}, Map<int, double> rates = const {}}) =>
    InflationSeries(country: 'EGY', index: index, annualRates: rates, fetchedAt: DateTime.utc(2026, 11, 1));

/// Months from [from] on, the level doubling every 12 months in a smooth
/// step so any month's level is easy to say: 100 at month 0, then times
/// 1.01 each month.
Map<InflationPeriod, double> _months(InflationPeriod from, int count, {double start = 100, double step = 1.01}) {
  final out = <InflationPeriod, double>{};
  var period = from;
  var level = start;
  for (var i = 0; i < count; i++) {
    out[period] = level;
    period = period.next;
    level *= step;
  }
  return out;
}

void main() {
  group('PriceLevels', () {
    test('uses the finest frequency that has two consecutive periods', () {
      final series = _series(index: {
        ..._months(const InflationPeriod.month(2025, 1), 12),
        const InflationPeriod.quarter(2025, 1): 100,
        const InflationPeriod.quarter(2025, 2): 103,
      });
      expect(PriceLevels.finest(series)?.frequency, InflationFrequency.monthly);

      final quarters = _series(index: {const InflationPeriod.quarter(2025, 1): 100, const InflationPeriod.quarter(2025, 2): 103});
      expect(PriceLevels.finest(quarters)?.frequency, InflationFrequency.quarterly);
    });

    test('a lone period is nothing to compare, so it gives no levels', () {
      expect(PriceLevels.finest(_series(index: {const InflationPeriod.month(2025, 1): 100})), isNull);
      expect(PriceLevels.finest(_series()), isNull);
    });

    test('only the latest unbroken run counts: nothing is bridged across a gap', () {
      final index = {
        ..._months(const InflationPeriod.month(2024, 1), 3), // Jan to Mar 2024
        ..._months(const InflationPeriod.month(2024, 6), 4, start: 120), // Jun to Sep 2024
      };
      final levels = PriceLevels.finest(_series(index: index))!;
      expect(levels.first, const InflationPeriod.month(2024, 6));
      expect(levels.last, const InflationPeriod.month(2024, 9));
      expect(levels.levelOf(const InflationPeriod.month(2024, 2)), isNull);
      expect(levels.change(const InflationPeriod.month(2024, 1), const InflationPeriod.month(2024, 9)), isNull);
    });

    test('years with no index chain their published rates, from a base of 1', () {
      final levels = PriceLevels.ofFrequency(_series(rates: {2021: 0.10, 2022: 0.20, 2023: 0.50}), InflationFrequency.annual)!;
      expect(levels.first, const InflationPeriod.year(2021));
      expect(levels.levelOf(const InflationPeriod.year(2021)), 1);
      expect(levels.levelOf(const InflationPeriod.year(2022)), closeTo(1.2, 1e-12));
      expect(levels.levelOf(const InflationPeriod.year(2023)), closeTo(1.8, 1e-12));
      // 2021 to 2023: 1.2 * 1.5 - 1.
      expect(levels.change(const InflationPeriod.year(2021), const InflationPeriod.year(2023)), closeTo(0.8, 1e-12));
    });

    test('a missing year breaks the chain', () {
      final levels = PriceLevels.ofFrequency(_series(rates: {2018: 0.1, 2019: 0.1, 2021: 0.2, 2022: 0.3}), InflationFrequency.annual)!;
      expect(levels.first, const InflationPeriod.year(2021));
      expect(PriceLevels.ofFrequency(_series(rates: {2019: 0.1, 2021: 0.2}), InflationFrequency.annual), isNull);
    });

    test('the index wins over the rates for the same years', () {
      final series = _series(
        index: {const InflationPeriod.year(2022): 100, const InflationPeriod.year(2023): 110},
        rates: {2022: 0.5, 2023: 0.5},
      );
      expect(PriceLevels.ofFrequency(series, InflationFrequency.annual)!.change(const InflationPeriod.year(2022), const InflationPeriod.year(2023)), closeTo(0.1, 1e-12));
    });

    test('the level at a date is its period\'s, held flat after the newest period, and unknown before the first', () {
      final levels = PriceLevels.finest(_series(index: _months(const InflationPeriod.month(2025, 1), 10)))!; // Jan to Oct 2025
      final march = levels.levelOf(const InflationPeriod.month(2025, 3))!;
      expect(levels.at(DateTime(2025, 3, 1)), march);
      expect(levels.at(DateTime(2025, 3, 31, 23, 59)), march);
      expect(levels.at(DateTime(2025, 10, 31)), levels.levelOf(const InflationPeriod.month(2025, 10)));
      expect(levels.at(DateTime(2026, 11, 29)), levels.levelOf(const InflationPeriod.month(2025, 10)));
      expect(levels.at(DateTime(2024, 12, 31)), isNull);
    });

    test('knows where it begins and when its newest figure ends', () {
      final levels = PriceLevels.finest(_series(index: _months(const InflationPeriod.month(2025, 1), 10)))!;
      expect(levels.coveredFrom, DateTime(2025, 1, 1));
      expect(PriceLevels.endOf(levels.last), DateTime(2025, 11, 1));
      expect(PriceLevels.endOf(const InflationPeriod.quarter(2025, 4)), DateTime(2026, 1, 1));
      expect(PriceLevels.endOf(const InflationPeriod.year(2025)), DateTime(2026, 1, 1));
    });
  });

  group('RealTerms', () {
    // A level of 100 from January, 110 from February, 121 from March
    // (10% a month); the newest period is March.
    final levels = PriceLevels.finest(_series(index: {
      const InflationPeriod.month(2025, 1): 100,
      const InflationPeriod.month(2025, 2): 110,
      const InflationPeriod.month(2025, 3): 121,
    }))!;

    test('scales each point by the newest prices over the prices then', () {
      final real = RealTerms.deflate([
        DisplayPoint(date: DateTime(2025, 1, 15), value: 1000),
        DisplayPoint(date: DateTime(2025, 2, 15), value: 1000),
        DisplayPoint(date: DateTime(2025, 3, 15), value: 1000),
      ], levels);
      expect([for (final p in real.points) p.value], [closeTo(1210, 1e-9), closeTo(1100, 1e-9), closeTo(1000, 1e-9)]);
      expect(real.complete, isTrue);
      expect(real.through, const InflationPeriod.month(2025, 3));
    });

    test('dates after the newest period are held at today\'s level, never extrapolated', () {
      final real = RealTerms.deflate([
        DisplayPoint(date: DateTime(2025, 3, 31), value: 500),
        DisplayPoint(date: DateTime(2025, 6, 1), value: 600),
        DisplayPoint(date: DateTime(2026, 11, 29), value: 700),
      ], levels);
      expect([for (final p in real.points) p.value], [500, 600, 700]);
    });

    test('points before the prices begin are left out, and the line says where it starts', () {
      final real = RealTerms.deflate([
        DisplayPoint(date: DateTime(2024, 12, 31), value: 900),
        DisplayPoint(date: DateTime(2025, 1, 1), value: 1000),
        DisplayPoint(date: DateTime(2025, 3, 1), value: 1000),
      ], levels);
      expect(real.points.length, 2);
      expect(real.points.first.date, DateTime(2025, 1, 1));
      expect(real.complete, isFalse);
      expect(real.coveredFrom, DateTime(2025, 1, 1));
    });

    test('a line wholly before the prices has no points, not a nominal one', () {
      final real = RealTerms.deflate([DisplayPoint(date: DateTime(2020, 1, 1), value: 1)], levels);
      expect(real.points, isEmpty);
      expect(real.complete, isFalse);
    });

    test('a line wholly after the newest prices is unchanged', () {
      final line = [DisplayPoint(date: DateTime(2026, 5, 1), value: 42), DisplayPoint(date: DateTime(2026, 11, 1), value: 43)];
      final real = RealTerms.deflate(line, levels);
      expect([for (final p in real.points) p.value], [42, 43]);
    });

    test('quarterly levels deflate by the quarter a date falls in', () {
      final quarters = PriceLevels.finest(_series(index: {
        const InflationPeriod.quarter(2025, 1): 100,
        const InflationPeriod.quarter(2025, 2): 200,
      }))!;
      final real = RealTerms.deflate([DisplayPoint(date: DateTime(2025, 2, 20), value: 10), DisplayPoint(date: DateTime(2025, 6, 30), value: 10)], quarters);
      expect([for (final p in real.points) p.value], [20, 10]);
    });
  });
}
