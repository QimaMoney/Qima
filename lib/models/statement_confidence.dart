import 'statement_reader.dart';

/// How sure Qima is of each row it read, from what backs the reading.
///
/// A row the rules read with its own date and direction starts at
/// [StatementRow.plain]. A bank template, or a shape the person taught for
/// the sender, adds [byTemplate]; a statement whose opening balance and
/// rows come to its closing balance adds [byBalances]. What the reader had
/// to guess takes away. Only a row at [sure] or above is added without
/// review.
abstract final class StatementConfidence {
  static const sure = 0.9;
  static const byTemplate = 0.3;
  static const byBalances = 0.3;

  static double of(StatementRow r, {bool template = false, bool reconciled = false}) {
    var c = StatementRow.plain;
    if (template) c += byTemplate;
    if (reconciled) c += byBalances;
    if (r.signGuessed) c -= 0.25;
    if (r.dateGuessed) c -= 0.2;
    if (r.doubtful) c -= 0.3;
    // In hundredths, so 0.6 + 0.3 is 0.9 and reaches [sure].
    return ((c * 100).round() / 100).clamp(0.0, 1.0);
  }

  /// [rows], each with its [of].
  static List<StatementRow> score(List<StatementRow> rows, {bool template = false, bool reconciled = false}) =>
      [for (final r in rows) r.copyWith(confidence: of(r, template: template, reconciled: reconciled))];
}
