import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:qima/blocs/inflation_cubit.dart';
import 'package:qima/blocs/inflation_state.dart';
import 'package:qima/models/inflation.dart';

import '../helpers/inflation_fakes.dart';

void main() {
  final now = DateTime.utc(2026, 11, 29, 12);
  InflationSeries fresh(String country) => monthlySeries(country: country, fetchedAt: now.subtract(const Duration(hours: 2)));

  InflationCubit cubit(FakeInflationRepository repository, {String? country = 'EGY'}) =>
      InflationCubit(repository: repository, country: country, now: () => now);

  test('asks nothing until something wants the figures', () async {
    final repository = FakeInflationRepository({'EGY': fresh('EGY')});
    final c = cubit(repository);
    c.select('DEU');
    c.select('EGY');
    await pumpEventQueue();
    expect(repository.calls, isEmpty);
    expect(c.state.status, InflationStatus.idle);
  });

  test('loads the chosen country once wanted, and follows a change of country', () async {
    final repository = FakeInflationRepository({'EGY': fresh('EGY'), 'DEU': fresh('DEU')});
    final c = cubit(repository);
    await c.ensure();
    expect(c.state.status, InflationStatus.ready);
    expect(c.state.series?.country, 'EGY');
    expect(c.state.offline, isFalse);

    c.select('DEU');
    expect(c.state.series, isNull, reason: 'the old country\'s figures are never shown under the new one');
    await pumpEventQueue();
    expect(c.state.series?.country, 'DEU');
    expect(repository.calls.map((x) => x.$1), ['EGY', 'DEU']);
  });

  test('no country means nothing to ask', () async {
    final repository = FakeInflationRepository();
    final c = cubit(repository, country: null);
    await c.ensure();
    expect(repository.calls, isEmpty);
    expect(c.state.status, InflationStatus.idle);
  });

  test('an answer for a country no longer chosen is dropped', () async {
    final repository = FakeInflationRepository({'EGY': fresh('EGY'), 'DEU': fresh('DEU')})..gate = Completer<void>();
    final c = cubit(repository);
    final loading = c.ensure();
    await pumpEventQueue();
    c.select('DEU');
    final gate = repository.gate!;
    repository.gate = null;
    gate.complete();
    await loading;
    await pumpEventQueue();
    expect(c.state.country, 'DEU');
    expect(c.state.series?.country, 'DEU');
  });

  test('a saved copy older than a day, with no new answer, is shown as offline', () async {
    final saved = monthlySeries(fetchedAt: now.subtract(const Duration(days: 9)));
    final c = cubit(FakeInflationRepository({'EGY': saved}));
    await c.ensure();
    expect(c.state.status, InflationStatus.ready);
    expect(c.state.offline, isTrue);
    expect(c.state.series, saved);
  });

  test('nothing saved and no answer is a failure, not an empty country', () async {
    final never = InflationSeries(country: 'EGY', fetchedAt: DateTime.fromMillisecondsSinceEpoch(0, isUtc: true));
    final failed = cubit(FakeInflationRepository({'EGY': never}));
    await failed.ensure();
    expect(failed.state.status, InflationStatus.failed);

    final empty = cubit(FakeInflationRepository({'EGY': InflationSeries(country: 'EGY', fetchedAt: now)}));
    await empty.ensure();
    expect(empty.state.status, InflationStatus.ready);
    expect(empty.state.series!.isEmpty, isTrue);
  });

  test('a failure is tried again by the next ensure, a success is not', () async {
    final never = InflationSeries(country: 'EGY', fetchedAt: DateTime.fromMillisecondsSinceEpoch(0, isUtc: true));
    final repository = FakeInflationRepository({'EGY': never});
    final c = cubit(repository);
    await c.ensure();
    await c.ensure();
    expect(repository.calls.length, 2);

    final ok = FakeInflationRepository({'EGY': fresh('EGY')});
    final d = cubit(ok);
    await d.ensure();
    await d.ensure();
    expect(ok.calls.length, 1);
  });

  test('a refresh that brings nothing newer leaves the figures, marked offline', () async {
    // fetchedAt two hours old: fine for a plain call, but a refresh that
    // answers with it has not reached a source.
    final repository = FakeInflationRepository({'EGY': fresh('EGY')});
    final c = cubit(repository);
    await c.ensure();
    expect(c.state.offline, isFalse);
    await c.refresh();
    expect(repository.calls.last, ('EGY', true));
    expect(c.state.status, InflationStatus.ready);
    expect(c.state.offline, isTrue);
    expect(c.state.series?.country, 'EGY');
  });
}
