import 'package:flutter_test/flutter_test.dart';
import 'package:qima/models/compared_series.dart';
import 'package:qima/models/display_point.dart';

void main() {
  final day = DateTime(2026, 3, 1);
  DisplayPoint at(int days, double value) => DisplayPoint(date: day.add(Duration(days: days)), value: value);

  test('measures from the last price known when the stretch starts', () {
    final series = ComparedSeries.over([at(0, 40), at(4, 50), at(6, 55), at(8, 60), at(12, 90)], at(5, 0).date, at(10, 0).date)!;
    expect(series.start, 50);
    expect(series.inside, [at(6, 55), at(8, 60)]);
    expect(series.change, closeTo(0.2, 1e-9));
  });

  test('a price on the first moment of the stretch is where it starts', () {
    final series = ComparedSeries.over([at(5, 50), at(6, 55)], at(5, 0).date, at(10, 0).date)!;
    expect(series.start, 50);
    expect(series.inside, [at(6, 55)]);
  });

  test('a series that begins inside the stretch is measured from its first price', () {
    final series = ComparedSeries.over([at(7, 80), at(9, 100)], at(5, 0).date, at(10, 0).date)!;
    expect(series.start, 80);
    expect(series.change, closeTo(0.25, 1e-9));
  });

  test('nothing to draw without a price in the stretch or a price to measure from', () {
    expect(ComparedSeries.over(const [], at(5, 0).date, at(10, 0).date), isNull);
    expect(ComparedSeries.over([at(1, 50), at(11, 60)], at(5, 0).date, at(10, 0).date), isNull);
    expect(ComparedSeries.over([at(4, 0), at(6, 55)], at(5, 0).date, at(10, 0).date), isNull);
  });

  test('the change on a date is that of the last price by then', () {
    final series = ComparedSeries.over([at(4, 50), at(6, 55), at(8, 60)], at(5, 0).date, at(10, 0).date)!;
    expect(series.changeAt(at(5, 0).date), 0);
    expect(series.changeAt(at(7, 0).date), closeTo(0.1, 1e-9));
    expect(series.changeAt(at(10, 0).date), closeTo(0.2, 1e-9));
  });

  test('the drawn line leaves the price it is compared with and moves by its own change', () {
    final series = ComparedSeries.over([at(4, 50), at(6, 55), at(8, 60)], at(5, 0).date, at(10, 0).date)!;
    expect(series.rebasedFrom(at(5, 1000)), [at(5, 1000), at(6, 1100), at(8, 1200)]);
  });
}
