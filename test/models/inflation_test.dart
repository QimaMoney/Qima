import 'package:flutter_test/flutter_test.dart';
import 'package:qima/models/inflation.dart';

void main() {
  group('InflationPeriod', () {
    test('reads the feed\'s period names and writes them back', () {
      for (final key in ['2024', '2024-Q1', '2024-Q4', '2024-M01', '2024-M12']) {
        expect(InflationPeriod.tryParse(key)?.key, key);
      }
      expect(InflationPeriod.tryParse('2024-M01'), const InflationPeriod.month(2024, 1));
      expect(InflationPeriod.tryParse('2024-Q3'), const InflationPeriod.quarter(2024, 3));
      expect(InflationPeriod.tryParse('2024'), const InflationPeriod.year(2024));
    });

    test('refuses names that are not a real month, quarter or year', () {
      for (final key in ['', '24', '2024-M13', '2024-M00', '2024-Q5', '2024-W10', '2024-01', '2024-S1']) {
        expect(InflationPeriod.tryParse(key), isNull, reason: key);
      }
    });

    test('steps back across a year boundary', () {
      expect(const InflationPeriod.month(2024, 1).previous, const InflationPeriod.month(2023, 12));
      expect(const InflationPeriod.quarter(2024, 1).previous, const InflationPeriod.quarter(2023, 4));
      expect(const InflationPeriod.year(2024).previous, const InflationPeriod.year(2023));
      expect(const InflationPeriod.month(2024, 2).yearBefore, const InflationPeriod.month(2023, 2));
      expect(const InflationPeriod.quarter(2024, 3).yearBefore, const InflationPeriod.quarter(2023, 3));
      expect(const InflationPeriod.year(2024).yearBefore, const InflationPeriod.year(2023));
    });

    test('finds the period a date falls in', () {
      final date = DateTime(2024, 8, 17);
      expect(InflationPeriod.containing(InflationFrequency.monthly, date), const InflationPeriod.month(2024, 8));
      expect(InflationPeriod.containing(InflationFrequency.quarterly, date), const InflationPeriod.quarter(2024, 3));
      expect(InflationPeriod.containing(InflationFrequency.annual, date), const InflationPeriod.year(2024));
    });

    test('starts on the first day of its first month', () {
      expect(const InflationPeriod.month(2024, 8).start, DateTime.utc(2024, 8));
      expect(const InflationPeriod.quarter(2024, 3).start, DateTime.utc(2024, 7));
      expect(const InflationPeriod.year(2024).start, DateTime.utc(2024));
    });

    test('sorts oldest first', () {
      final periods = [
        const InflationPeriod.month(2024, 2),
        const InflationPeriod.month(2023, 12),
        const InflationPeriod.month(2024, 1),
      ]..sort();
      expect(periods.map((p) => p.key), ['2023-M12', '2024-M01', '2024-M02']);
    });
  });

  group('InflationSeries', () {
    final fetchedAt = DateTime.utc(2026, 11, 25);
    final series = InflationSeries(
      country: 'EGY',
      index: {
        InflationPeriod.month(2023, 9): 100,
        InflationPeriod.month(2023, 10): 102,
        InflationPeriod.month(2024, 9): 125,
        InflationPeriod.month(2024, 10): 127.5,
        InflationPeriod.quarter(2023, 3): 100,
        InflationPeriod.quarter(2024, 2): 118,
        InflationPeriod.quarter(2024, 3): 120,
        InflationPeriod.year(2023): 100,
        InflationPeriod.year(2024): 128,
      },
      annualRates: const {2022: 0.139, 2023: 0.339, 2024: 0.283},
      fetchedAt: fetchedAt,
    );

    test('gives the yearly rate for a month, a quarter and a year from the index', () {
      expect(series.rate(const InflationPeriod.month(2024, 10)), closeTo(0.25, 1e-9));
      expect(series.rate(const InflationPeriod.quarter(2024, 3)), closeTo(0.20, 1e-9));
      expect(series.rate(const InflationPeriod.year(2024)), closeTo(0.28, 1e-9));
    });

    test('gives the change from the period before', () {
      expect(series.changeFromPrevious(const InflationPeriod.month(2024, 10)), closeTo(0.02, 1e-9));
      expect(series.changeFromPrevious(const InflationPeriod.quarter(2024, 3)), closeTo(120 / 118 - 1, 1e-9));
    });

    test('gives the change between any two periods of one frequency', () {
      expect(series.change(const InflationPeriod.month(2023, 9), const InflationPeriod.month(2024, 10)), closeTo(0.275, 1e-9));
      expect(series.change(const InflationPeriod.month(2023, 9), const InflationPeriod.quarter(2024, 3)), isNull);
    });

    test('has no rate where a level is missing', () {
      expect(series.rate(const InflationPeriod.month(2024, 8)), isNull);
      expect(series.rate(const InflationPeriod.month(2023, 9)), isNull);
      expect(series.changeFromPrevious(const InflationPeriod.month(2024, 9)), isNull);
    });

    test('uses the yearly rates for the years the index does not reach', () {
      expect(series.rate(const InflationPeriod.year(2023)), 0.339);
      expect(series.rate(const InflationPeriod.year(2022)), 0.139);
      expect(series.rate(const InflationPeriod.year(2021)), isNull);
    });

    test('lists history oldest first, with only the periods that have a rate', () {
      expect(series.history(InflationFrequency.monthly).map((p) => p.period.key), ['2024-M09', '2024-M10']);
      expect(series.history(InflationFrequency.quarterly).map((p) => p.period.key), ['2024-Q3']);
      final years = series.history(InflationFrequency.annual);
      expect(years.map((p) => p.period.key), ['2022', '2023', '2024']);
      expect(years.last.rate, closeTo(0.28, 1e-9));
      expect(series.latest(InflationFrequency.monthly)?.period, const InflationPeriod.month(2024, 10));
    });

    test('names the shortest period a country publishes', () {
      expect(series.finestFrequency, InflationFrequency.monthly);
      final quarterly = InflationSeries(
        country: 'NZL',
        index: {InflationPeriod.quarter(2023, 3): 100, InflationPeriod.quarter(2024, 3): 102},
        fetchedAt: fetchedAt,
      );
      expect(quarterly.finestFrequency, InflationFrequency.quarterly);
      final yearly = InflationSeries(country: 'TWN', annualRates: const {2024: 0.02}, fetchedAt: fetchedAt);
      expect(yearly.finestFrequency, InflationFrequency.annual);
      expect(InflationSeries(country: 'XXX', fetchedAt: fetchedAt).finestFrequency, isNull);
    });

    test('never divides by a level of zero', () {
      final broken = InflationSeries(
        country: 'EGY',
        index: {InflationPeriod.month(2023, 1): 0, InflationPeriod.month(2024, 1): 110},
        fetchedAt: fetchedAt,
      );
      expect(broken.rate(const InflationPeriod.month(2024, 1)), isNull);
    });

    test('survives a round trip through JSON', () {
      expect(InflationSeries.fromJson('EGY', series.toJson()), series);
    });

    test('leaves out saved entries it cannot read and keeps the rest', () {
      final read = InflationSeries.fromJson('EGY', {
        'index': {'2024-M01': 110.5, '2024-M13': 1, 'soon': 2, '2024-M02': 'high'},
        'annualRates': {'2024': 0.28, 'last year': 0.3, '2023': null},
        'fetchedAt': '2026-11-25T00:00:00.000Z',
      });
      expect(read.index, {InflationPeriod.month(2024, 1): 110.5});
      expect(read.annualRates, const {2024: 0.28});
    });
  });

  group('the year under way', () {
    InflationSeries months(Map<(int, int), double> levels, {Map<int, double> annualRates = const {}}) => InflationSeries(
          country: 'EGY',
          index: {for (final e in levels.entries) InflationPeriod.month(e.key.$1, e.key.$2): e.value},
          annualRates: annualRates,
          fetchedAt: DateTime.utc(2026, 11, 1),
        );

    test('is the newest month against the December before, not scaled up to a year', () {
      final ytd = months({(2025, 12): 200, (2026, 1): 202, (2026, 9): 210}).yearToDate!;
      expect(ytd.year, 2026);
      expect(ytd.from, const InflationPeriod.month(2026, 1));
      expect(ytd.through, const InflationPeriod.month(2026, 9));
      expect(ytd.change, closeTo(0.05, 1e-12));
    });

    test('is not made up when the December before is missing', () {
      expect(months({(2026, 1): 202, (2026, 9): 210}).yearToDate, isNull);
    });

    test('ends once the year has a yearly figure of its own', () {
      expect(months({(2025, 12): 200, (2026, 12): 220}, annualRates: const {2026: 0.1}).yearToDate, isNull);
    });

    test('falls back to quarters when there are no months', () {
      final series = InflationSeries(
        country: 'EGY',
        index: {const InflationPeriod.quarter(2025, 4): 100, const InflationPeriod.quarter(2026, 2): 103},
        fetchedAt: DateTime.utc(2026, 11, 1),
      );
      final ytd = series.yearToDate!;
      expect(ytd.from, const InflationPeriod.quarter(2026, 1));
      expect(ytd.through, const InflationPeriod.quarter(2026, 2));
      expect(ytd.change, closeTo(0.03, 1e-12));
    });

    test('a country with yearly figures only has none', () {
      expect(InflationSeries(country: 'EGY', annualRates: const {2025: 0.1}, fetchedAt: DateTime.utc(2026)).yearToDate, isNull);
    });
  });

  group('a year with a month that was never published', () {
    // 2024 whole, 2025 without October, each month 3% above the year before;
    // yearly levels for 2023 and 2024 only, as a source that could not
    // average 2025 gives them.
    InflationSeries series({Set<int> without2025 = const {10}, int through2026 = 10, bool yearly2025 = false}) => InflationSeries(
          country: 'USA',
          index: {
            const InflationPeriod.year(2023): 100,
            const InflationPeriod.year(2024): 104,
            for (var m = 1; m <= 12; m++) InflationPeriod.month(2024, m): 100.0 + m,
            for (var m = 1; m <= 12; m++)
              if (!without2025.contains(m)) InflationPeriod.month(2025, m): (100.0 + m) * 1.03,
            for (var m = 1; m <= through2026; m++) InflationPeriod.month(2026, m): (100.0 + m) * 1.03 * 1.05,
          },
          annualRates: {if (yearly2025) 2025: 0.031},
          fetchedAt: DateTime.utc(2026, 11, 1),
        );

    test('is worked out from the months it has, against the same months of the year before', () {
      final point = series().estimate(2025)!;
      expect(point.period, const InflationPeriod.year(2025));
      expect(point.rate, closeTo(0.03, 1e-12));
      expect(point.estimated, isTrue);
      expect(point.missing, [const InflationPeriod.month(2025, 10)]);
      expect(point.monthsUsed, 11);
    });

    test('is among the years only when asked for, and never the latest published', () {
      final s = series();
      expect([for (final p in s.history(InflationFrequency.annual)) p.period.year], [2024]);
      final withEstimates = s.history(InflationFrequency.annual, estimates: true);
      expect([for (final p in withEstimates) p.period.year], [2024, 2025]);
      expect([for (final p in withEstimates) p.estimated], [false, true]);
      expect(s.latest(InflationFrequency.annual)!.period.year, 2024);
      // The year under way keeps its own "so far" figure.
      expect(s.yearToDate!.year, 2026);
    });

    test('a year a source has a figure for is not worked out again', () {
      expect(series(yearly2025: true).estimate(2025), isNull);
      expect(series().estimate(2024), isNull);
    });

    test('the year under way is not estimated', () {
      expect(series().estimate(2026), isNull);
    });

    test('too few months give no figure', () {
      expect(series(without2025: {3, 5, 7, 10}).estimate(2025), isNull);
      expect(series(without2025: {3, 5, 10}).estimate(2025)!.monthsUsed, 9);
    });

    test('the year after names the same month, the one its comparison lacks', () {
      final point = series(through2026: 12).estimate(2026)!;
      expect(point.missing, [const InflationPeriod.month(2025, 10)]);
      expect(point.rate, closeTo(0.05, 1e-12));
    });
  });
}
