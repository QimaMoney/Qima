import 'display_point.dart';

/// Another price over the stretch of time a chart shows, measured from where
/// it stood when that stretch began: what the chart draws as a comparison
/// line, and the change its legend gives. One reading of the series for
/// both, so the legend never says anything the line doesn't.
class ComparedSeries {
  /// The price the stretch starts from: the last one known at its start, or
  /// the first one after it when the series begins later.
  final double start;

  /// The prices after the start of the stretch, up to its end.
  final List<DisplayPoint> inside;

  const ComparedSeries._(this.start, this.inside);

  /// [points] (oldest first) between [from] and [to], or null when none of
  /// them falls in that stretch or there is no price to measure from.
  static ComparedSeries? over(List<DisplayPoint> points, DateTime from, DateTime to) {
    DisplayPoint? anchor;
    final inside = <DisplayPoint>[];
    for (final p in points) {
      if (p.date.isAfter(to)) break;
      if (p.date.isAfter(from)) {
        inside.add(p);
      } else {
        anchor = p;
      }
    }
    if (inside.isEmpty) return null;
    final start = (anchor ?? inside.first).value;
    if (start == 0) return null;
    return ComparedSeries._(start, inside);
  }

  /// The change since the start of the stretch as of [date], as a fraction.
  double changeAt(DateTime date) {
    var value = start;
    for (final p in inside) {
      if (p.date.isAfter(date)) break;
      value = p.value;
    }
    return value / start - 1;
  }

  /// The change over the whole stretch, as a fraction.
  double get change => inside.last.value / start - 1;

  /// The series as a line that leaves [origin] and moves by its own change
  /// from there, so it can share a scale with the price [origin] is from.
  List<DisplayPoint> rebasedFrom(DisplayPoint origin) => [
        DisplayPoint(date: origin.date, value: origin.value),
        for (final p in inside) DisplayPoint(date: p.date, value: origin.value * p.value / start),
      ];
}
