import 'package:flutter/material.dart';

import '../theme/qima_colors.dart';

/// One bar of [PeriodBars]: a period and its figure.
class PeriodBar {
  /// The period's name, read out and shown when the bar is picked.
  final String label;

  /// The lines under the bar when there is room ("Q3" over "2026").
  final List<String> axis;

  final double value;

  /// A period still under way: drawn lighter, so it is not read as a whole one.
  final bool partial;

  /// A figure worked out from part of the period, not a published one:
  /// drawn lighter with a dashed edge, its figure led by "≈".
  final bool estimated;

  const PeriodBar({required this.label, required this.axis, required this.value, this.partial = false, this.estimated = false});

  /// The figure as it is written on and above the bar.
  String figure(String Function(double value) format) => estimated ? '≈ ${format(value)}' : format(value);
}

/// Periods side by side as bars from a zero line, so one quarter or year can
/// be weighed against another. A tap or a drag picks a bar and names it above
/// the chart; with few bars each carries its own figure.
///
/// Time runs left to right in every language, like the line charts.
class PeriodBars extends StatefulWidget {
  final List<PeriodBar> bars;
  final String Function(double value) formatValue;
  final Color color;
  final String? semanticsLabel;

  const PeriodBars({super.key, required this.bars, required this.formatValue, required this.color, this.semanticsLabel});

  /// Up to this many bars, every bar shows its figure and its name.
  static const int labelledUpTo = 8;

  @override
  State<PeriodBars> createState() => _PeriodBarsState();
}

class _PeriodBarsState extends State<PeriodBars> {
  int? _picked;

  @override
  void didUpdateWidget(PeriodBars old) {
    super.didUpdateWidget(old);
    if (old.bars.length != widget.bars.length) _picked = null;
  }

  void _pick(double x, double width) {
    if (widget.bars.isEmpty || width <= 0) return;
    final index = (x / width * widget.bars.length).floor().clamp(0, widget.bars.length - 1);
    if (index != _picked) setState(() => _picked = index);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final bars = widget.bars;
    final picked = _picked != null && _picked! < bars.length ? bars[_picked!] : null;
    return Semantics(
      label: widget.semanticsLabel,
      container: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            height: 20,
            child: picked == null
                ? null
                : Directionality(
                    textDirection: TextDirection.ltr,
                    child: Text(
                      '${picked.label}  ${picked.figure(widget.formatValue)}',
                      key: const ValueKey('periodBarsPicked'),
                      textAlign: TextAlign.center,
                      style: TextStyle(color: colors.textPrimary, fontSize: 13, fontWeight: FontWeight.w700),
                    ),
                  ),
          ),
          Expanded(
            child: LayoutBuilder(
              builder: (context, box) => GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTapDown: (d) => _pick(d.localPosition.dx, box.maxWidth),
                onHorizontalDragStart: (d) => _pick(d.localPosition.dx, box.maxWidth),
                onHorizontalDragUpdate: (d) => _pick(d.localPosition.dx, box.maxWidth),
                child: ExcludeSemantics(
                  child: CustomPaint(
                    size: Size(box.maxWidth, box.maxHeight),
                    painter: _BarsPainter(
                      bars: bars,
                      picked: _picked,
                      formatValue: widget.formatValue,
                      color: widget.color,
                      text: colors.textTertiary,
                      strong: colors.textPrimary,
                      line: colors.textTertiary.withValues(alpha: 0.35),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _BarsPainter extends CustomPainter {
  final List<PeriodBar> bars;
  final int? picked;
  final String Function(double) formatValue;
  final Color color;
  final Color text;
  final Color strong;
  final Color line;

  _BarsPainter({required this.bars, required this.picked, required this.formatValue, required this.color, required this.text, required this.strong, required this.line});

  TextPainter _text(String s, Color c, {FontWeight weight = FontWeight.w500}) => TextPainter(
        text: TextSpan(text: s, style: TextStyle(color: c, fontSize: 10, fontWeight: weight, height: 1.15)),
        textDirection: TextDirection.ltr,
        textAlign: TextAlign.center,
      )..layout();

  /// [path] as short strokes with gaps between.
  static void _dashed(Canvas canvas, Path path, Paint paint, {double dash = 4, double gap = 3}) {
    for (final metric in path.computeMetrics()) {
      for (var at = 0.0; at < metric.length; at += dash + gap) {
        canvas.drawPath(metric.extractPath(at, (at + dash).clamp(0.0, metric.length)), paint);
      }
    }
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (bars.isEmpty) return;
    final labelled = bars.length <= PeriodBars.labelledUpTo;
    final axisLines = bars.map((b) => b.axis.length).fold(1, (a, b) => a > b ? a : b);
    final axisHeight = 12.0 * axisLines + 4;
    final valueHeight = labelled ? 14.0 : 0.0;
    final top = valueHeight, bottom = size.height - axisHeight;
    final plot = bottom - top;
    if (plot <= 0) return;

    var high = 0.0, low = 0.0;
    for (final b in bars) {
      if (b.value > high) high = b.value;
      if (b.value < low) low = b.value;
    }
    // Room under the zero line for the figures of bars that point down.
    final span = (high - low) == 0 ? 1.0 : high - low;
    final belowRoom = low < 0 && labelled ? 14.0 : 0.0;
    final usable = plot - belowRoom;
    double y(double v) => top + (high - v) / span * usable;
    final zero = y(0);

    final slot = size.width / bars.length;
    final gap = slot > 14 ? slot * 0.22 : (slot > 4 ? 1.0 : 0.0);
    final barWidth = (slot - gap).clamp(1.0, 56.0);
    final radius = Radius.circular(barWidth > 8 ? 4 : 1);

    for (var i = 0; i < bars.length; i++) {
      final b = bars[i];
      final centre = slot * i + slot / 2;
      final edge = y(b.value);
      final rect = Rect.fromLTRB(centre - barWidth / 2, edge < zero ? edge : zero, centre + barWidth / 2, edge < zero ? zero : edge);
      final dimmed = picked != null && picked != i;
      final alpha = (b.partial || b.estimated ? 0.45 : 1.0) * (dimmed ? 0.45 : 1.0);
      final paint = Paint()..color = color.withValues(alpha: alpha);
      // A flat figure still gets a sliver, so the period is seen to exist.
      final drawn = rect.height < 1.5 ? Rect.fromLTWH(rect.left, zero - 1.5, rect.width, 1.5) : rect;
      canvas.drawRRect(
        b.value >= 0
            ? RRect.fromRectAndCorners(drawn, topLeft: radius, topRight: radius)
            : RRect.fromRectAndCorners(drawn, bottomLeft: radius, bottomRight: radius),
        paint,
      );
      if (b.partial) {
        canvas.drawRRect(
          RRect.fromRectAndRadius(drawn.deflate(0.5), radius),
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1
            ..color = color.withValues(alpha: dimmed ? 0.5 : 1),
        );
      }
      if (b.estimated) {
        _dashed(
          canvas,
          Path()..addRRect(RRect.fromRectAndRadius(drawn.deflate(0.5), radius)),
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.2
            ..color = color.withValues(alpha: dimmed ? 0.5 : 1),
        );
      }
      if (labelled) {
        final value = _text(b.figure(formatValue), picked == i ? strong : text, weight: FontWeight.w700);
        value.paint(canvas, Offset(centre - value.width / 2, b.value >= 0 ? drawn.top - value.height - 1 : drawn.bottom + 1));
      }
    }

    canvas.drawLine(Offset(0, zero), Offset(size.width, zero), Paint()..color = line..strokeWidth = 1);

    // Names: every bar when few; else the first, the last and a few between,
    // none overlapping the one before.
    final every = labelled ? 1 : (bars.length / 4).ceil();
    var free = -double.infinity;
    final named = <int>[for (var i = 0; i < bars.length - 1; i += every) i, bars.length - 1];
    final lastPainter = _text(bars.last.axis.join('\n'), text);
    final lastLeft = (slot * (bars.length - 1) + slot / 2 - lastPainter.width / 2).clamp(0.0, size.width - lastPainter.width);
    for (final i in named) {
      final painter = i == bars.length - 1 ? lastPainter : _text(bars[i].axis.join('\n'), text);
      final left = (slot * i + slot / 2 - painter.width / 2).clamp(0.0, size.width - painter.width);
      if (left < free + 4) continue;
      if (i != bars.length - 1 && left + painter.width + 4 > lastLeft) continue;
      painter.paint(canvas, Offset(left, bottom + 4));
      free = left + painter.width;
    }
  }

  @override
  bool shouldRepaint(_BarsPainter old) => old.bars != bars || old.picked != picked || old.color != color || old.text != text;
}
