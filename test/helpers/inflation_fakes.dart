import 'dart:async';

import 'package:qima/models/inflation.dart';
import 'package:qima/services/inflation_repository.dart';

/// An [InflationRepository] that answers from a script and never goes to
/// the network or the disk.
class FakeInflationRepository extends InflationRepository {
  /// What each country answers with; a missing country is empty.
  final Map<String, InflationSeries> answers;

  /// While set, every call waits on it.
  Completer<void>? gate;
  final List<(String, bool)> calls = [];

  FakeInflationRepository([this.answers = const {}]);

  @override
  Future<InflationSeries> series(String country, {bool refresh = false}) async {
    calls.add((country, refresh));
    await gate?.future;
    return answers[country] ?? InflationSeries(country: country, fetchedAt: DateTime.now());
  }
}

/// A monthly series that grows [monthly] each month, from January of
/// [fromYear] to [through] inclusive, fetched at [fetchedAt]. With 2% a
/// month, the yearly rate is (1.02 ^ 12) - 1, 26.8%.
InflationSeries monthlySeries({
  String country = 'EGY',
  int fromYear = 2023,
  InflationPeriod through = const InflationPeriod.month(2026, 9),
  double monthly = 0.02,
  DateTime? fetchedAt,
  Map<int, double> annualRates = const {},
}) {
  final index = <InflationPeriod, double>{};
  var period = InflationPeriod.month(fromYear, 1);
  var level = 100.0;
  while (period.compareTo(through) <= 0) {
    index[period] = level;
    period = period.next;
    level *= 1 + monthly;
  }
  return InflationSeries(country: country, index: index, annualRates: annualRates, fetchedAt: fetchedAt ?? DateTime.now());
}
