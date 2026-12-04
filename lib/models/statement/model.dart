part of '../statement_reader.dart';

/// Joins the on-device model's reading to the rules': the model points at
/// words, and every figure is still read by this code.
mixin _Model on _ReaderCore, _Dates, _Amounts, _Layout, _Reconcile, _Rows, _Facts {
  // ---------------------------------------------------------- the model

  /// The document's lines as the reader sees them, for the on-device model;
  /// [StatementRow.line] indexes into them.
  List<String> lineTexts(List<DocPage> pages) => [
        for (final p in pages)
          for (final l in _Layout._lines(p.tokens)) _Text.normalize(l.text),
      ];

  /// What the on-device model adds to a reading: rows on lines it reads as
  /// the bank's own text are marked doubtful (kept, unticked), names it
  /// copied from a line replace the reader's, and balances or an account
  /// the reader missed are read, by this code, from the lines it points at.
  (List<StatementRow>, StatementFacts) withLabels(List<StatementRow> rows, StatementFacts facts, List<String> lines, List<LineLabel> labels) {
    final byLine = {for (final l in labels) if (l.line >= 0 && l.line < lines.length) l.line: l};
    StatementRow labelled(StatementRow r) {
      final label = r.line == null ? null : byLine[r.line];
      if (label == null) return r;
      // A balance line or the account number read as a row is kept, flagged.
      return label.kind == LineKind.transaction ? _named(r, label.name, lines[label.line]) : r.copyWith(doubtful: true);
    }

    final out = rows.map(labelled).toList();
    var f = facts;
    for (final l in byLine.values) {
      final text = lines[l.line];
      double? figure() {
        final found = _amounts(text, _dates(text).$2);
        return found.isEmpty ? null : found.last.value.major * (found.last.value.sign < 0 ? -1 : 1);
      }

      switch (l.kind) {
        case LineKind.opening when f.opening == null || f.openingWorkedOut:
          final v = figure();
          if (v != null) f = f.copyWith(opening: v, openingWorkedOut: false);
        case LineKind.closing when f.closing == null || f.closingWorkedOut:
          final v = figure();
          if (v != null) f = f.copyWith(closing: v, closingWorkedOut: false, closingAvailable: _Facts._available.hasMatch(text));
        case LineKind.account when f.refs.isEmpty:
          final digits = RegExp(r'\d[\d\s-]{3,}\d').allMatches(text).map((m) => m[0]!.replaceAll(RegExp(r'\D'), '')).where((d) => d.length >= 4).toList()
            ..sort((a, b) => b.length - a.length);
          final refs = _refs(text);
          if (refs.isNotEmpty) {
            f = f.copyWith(refs: refs);
          } else if (digits.isNotEmpty) {
            f = f.copyWith(refs: [
              StatementRef(_Facts._cardLabel.hasMatch(text) ? StatementRefKind.card : StatementRefKind.account, digits.first.substring(digits.first.length - 4), digits.first.length)
            ]);
          }
        default:
          break;
      }
    }
    return (out, f);
  }

  /// A row named by the model, when its words are on the line and aren't
  /// a figure.
  StatementRow _named(StatementRow r, String name, String line) {
    final clean = _Text._clean(name);
    if (clean.length < 2 || !line.toLowerCase().contains(name.toLowerCase())) return r;
    if (_amounts(clean, const []).isNotEmpty || RegExp(r'^[\d\s.,/-]+$').hasMatch(clean)) return r;
    return r.copyWith(description: clean);
  }
}
