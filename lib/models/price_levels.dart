import 'display_point.dart';
import 'inflation.dart';

/// Prices as levels over time for one frequency: what a basket cost in each
/// month, quarter or year, on a scale only comparable with itself. Anything
/// about prices between two moments (the change between them, what an amount
/// then is worth now) is one level divided by another, so it lives here.
///
/// Levels come from the series' index where it has a run of consecutive
/// periods, and for years from chaining the published yearly rates where it
/// has not (each year's level is the year before's times one plus its rate;
/// the first year of the chain is 1). Only the latest unbroken run counts:
/// across a gap two levels are not comparable and nothing is bridged.
class PriceLevels {
  final InflationFrequency frequency;

  /// Consecutive periods, oldest first, each with its level.
  final List<(InflationPeriod, double)> run;

  /// The levels were chained from yearly rates, not read from an index.
  final bool chained;

  PriceLevels._(this.frequency, this.run, {this.chained = false});

  /// The levels of [frequency], or null when [series] has fewer than two
  /// consecutive periods of it to compare.
  static PriceLevels? ofFrequency(InflationSeries series, InflationFrequency frequency) {
    final fromIndex = _latestRun(frequency, {
      for (final entry in series.index.entries)
        if (entry.key.frequency == frequency) entry.key: entry.value,
    });
    if (fromIndex != null) return fromIndex;
    if (frequency != InflationFrequency.annual) return null;
    return _chained(series.annualRates);
  }

  /// The finest frequency [series] has levels for: months before quarters
  /// before years. Null when it has none, so nothing can be deflated.
  static PriceLevels? finest(InflationSeries series) {
    for (final frequency in InflationFrequency.values) {
      final levels = ofFrequency(series, frequency);
      if (levels != null) return levels;
    }
    return null;
  }

  static PriceLevels? _latestRun(InflationFrequency frequency, Map<InflationPeriod, double> byPeriod) {
    if (byPeriod.isEmpty) return null;
    final periods = byPeriod.keys.toList()..sort();
    var from = periods.length - 1;
    while (from > 0 && periods[from - 1] == periods[from].previous) {
      from--;
    }
    if (periods.length - from < 2) return null;
    return PriceLevels._(frequency, [for (final p in periods.sublist(from)) (p, byPeriod[p]!)]);
  }

  static PriceLevels? _chained(Map<int, double> rates) {
    if (rates.isEmpty) return null;
    final years = rates.keys.toList()..sort();
    var from = years.length - 1;
    while (from > 0 && years[from - 1] == years[from] - 1) {
      from--;
    }
    if (years.length - from < 2) return null;
    final run = <(InflationPeriod, double)>[];
    var level = 1.0;
    for (final year in years.sublist(from)) {
      // The first year is the base; its own rate is against a year this run
      // does not hold.
      if (run.isNotEmpty) level *= 1 + rates[year]!;
      run.add((InflationPeriod.year(year), level));
    }
    return PriceLevels._(InflationFrequency.annual, run, chained: true);
  }

  InflationPeriod get first => run.first.$1;
  InflationPeriod get last => run.last.$1;

  /// Where the levels begin, as the first local day of the first period.
  DateTime get coveredFrom => startOf(first);

  /// The first local day of [period].
  static DateTime startOf(InflationPeriod period) => DateTime(period.year, (period.part - 1) * (12 ~/ period.frequency.perYear) + 1);

  /// The first local day after [period]; the moment the figure for it can
  /// first be a day old.
  static DateTime endOf(InflationPeriod period) => startOf(period.next);

  Iterable<InflationPeriod> get periods => run.map((e) => e.$1);

  bool contains(InflationPeriod period) => levelOf(period) != null;

  double? levelOf(InflationPeriod period) {
    if (period.frequency != frequency || period.compareTo(first) < 0 || period.compareTo(last) > 0) return null;
    return run[(period.year - first.year) * frequency.perYear + period.part - first.part].$2;
  }

  /// The level at [date] (the person's local calendar day): the level of
  /// the period it falls in. After the newest period it is the newest level,
  /// held flat: nothing newer is known. Null before the levels begin.
  double? at(DateTime date) {
    final period = InflationPeriod.containing(frequency, date);
    if (period.compareTo(last) > 0) return run.last.$2;
    return levelOf(period);
  }

  /// The change in prices from [from] to [to] as a fraction (0.25 is 25%),
  /// or null when either is outside the levels.
  double? change(InflationPeriod from, InflationPeriod to) {
    final before = levelOf(from), after = levelOf(to);
    if (before == null || after == null || before <= 0) return null;
    return after / before - 1;
  }
}

/// A chart line in today's purchasing power: each point's value scaled by
/// the prices then against the newest known prices.
class RealTerms {
  /// The points that could be deflated, oldest first, in the same terms as
  /// the line they came from.
  final List<DisplayPoint> points;

  /// The newest period the prices are known for. Every point from there on
  /// is held at today's level (a factor of 1), because nothing newer is
  /// published yet.
  final InflationPeriod through;

  /// The first local day the prices cover, when that is later than the
  /// start of the line and the points before it were left out; else null.
  final DateTime? coveredFrom;

  const RealTerms({required this.points, required this.through, this.coveredFrom});

  /// Whether the whole line was deflated.
  bool get complete => coveredFrom == null;

  /// Deflates [nominal] by [levels]. Points before [levels] begin are left
  /// out, never kept as they were: a line mixing money of two kinds would
  /// say nothing.
  static RealTerms deflate(List<DisplayPoint> nominal, PriceLevels levels) {
    final today = levels.run.last.$2;
    final out = <DisplayPoint>[];
    for (final point in nominal) {
      final level = levels.at(point.date);
      if (level == null || level <= 0) continue;
      out.add(DisplayPoint(date: point.date, value: point.value * today / level));
    }
    return RealTerms(
      points: out,
      through: levels.last,
      coveredFrom: out.length == nominal.length ? null : levels.coveredFrom,
    );
  }
}
