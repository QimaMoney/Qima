import 'package:equatable/equatable.dart';

import 'book.dart';
import 'book_account.dart';
import 'book_entry.dart';
import 'minor_units.dart';
import 'syncable.dart';

/// Where a balance the person checked came from.
enum SnapshotSource {
  /// Typed in from the bank's app or a receipt.
  manual,

  /// Read from a screenshot of the bank's app.
  screenshot,

  /// A statement's closing balance, kept when it was imported.
  statement;

  static SnapshotSource fromName(String? name) => values.firstWhere((s) => s.name == name, orElse: () => manual);
}

/// What the person did about a gap.
enum SnapshotResolution {
  /// Nothing yet: the status follows the figures.
  none,

  /// The person said the suggested explanation is right.
  confirmed,

  /// The difference was booked, so the book now agrees.
  booked;

  static SnapshotResolution fromName(String? name) => values.firstWhere((s) => s.name == name, orElse: () => none);
}

/// A balance the bank showed for one account on one day, as people read it
/// (a card's debt positive). Every figure in it came from the person or the
/// statement; Qima only compares.
class BalanceSnapshot extends Equatable implements Syncable {
  @override
  final String id;
  final String accountId;
  final DateTime date;

  /// Minor units of the account's currency, as shown.
  final int amount;
  final SnapshotSource source;
  final SnapshotResolution resolution;

  /// The entry that booked the difference, when [resolution] is booked.
  final String? bookedEntryId;

  const BalanceSnapshot({
    required this.id,
    required this.accountId,
    required this.date,
    required this.amount,
    this.source = SnapshotSource.manual,
    this.resolution = SnapshotResolution.none,
    this.bookedEntryId,
  });

  /// The end of the snapshot's day: everything dated that day is in it.
  DateTime get endOfDay => DateTime(date.year, date.month, date.day, 23, 59, 59, 999);

  BalanceSnapshot copyWith({int? amount, DateTime? date, SnapshotSource? source, SnapshotResolution? resolution, String? bookedEntryId, bool clearBooked = false}) =>
      BalanceSnapshot(
        id: id,
        accountId: accountId,
        date: date ?? this.date,
        amount: amount ?? this.amount,
        source: source ?? this.source,
        resolution: resolution ?? this.resolution,
        bookedEntryId: clearBooked ? null : bookedEntryId ?? this.bookedEntryId,
      );

  @override
  Map<String, dynamic> toJson() => {
        'id': id,
        'account': accountId,
        'date': date.toIso8601String(),
        'amount': amount,
        if (source != SnapshotSource.manual) 'source': source.name,
        if (resolution != SnapshotResolution.none) 'resolution': resolution.name,
        if (bookedEntryId != null) 'booked': bookedEntryId,
      };

  factory BalanceSnapshot.fromJson(Map<String, dynamic> json) => BalanceSnapshot(
        id: json['id'] as String,
        accountId: json['account'] as String,
        date: DateTime.parse(json['date'] as String),
        amount: (json['amount'] as num).toInt(),
        source: SnapshotSource.fromName(json['source'] as String?),
        resolution: SnapshotResolution.fromName(json['resolution'] as String?),
        bookedEntryId: json['booked'] as String?,
      );

  @override
  List<Object?> get props => [id, accountId, date, amount, source, resolution, bookedEntryId];
}

/// Where a gap stands.
enum GapStatus {
  /// No gap, or the person confirmed or booked it.
  resolved,

  /// Qima found entries that would explain it; the person hasn't said.
  explained,

  /// Nothing in the book explains it.
  open,
}

/// Why an entry might account for some of a gap.
enum GapReason {
  /// A hold the bank may not count yet.
  pending,

  /// In the book, but the bank posts it after the snapshot's day.
  notYetPosted,

  /// Dated just after the snapshot in Qima; the bank may already show it.
  postedEarly,

  /// A fee the bank may not have charged yet.
  fee,

  /// The fee on a foreign-currency charge, billed apart.
  fxFee,

  /// Money back the bank may not have credited yet.
  refund,
}

/// One entry that, left out of (or added to) the expected balance, moves it
/// by [effect] (as shown, minor units).
class GapItem extends Equatable {
  final BookEntry entry;
  final GapReason reason;
  final int effect;

  const GapItem(this.entry, this.reason, this.effect);

  @override
  List<Object?> get props => [entry.id, reason, effect];
}

/// One snapshot checked against the book.
class BalanceCheck {
  final BalanceSnapshot snapshot;

  /// The statement the count starts from, or null to start from the
  /// account's opening balance.
  final BalanceSnapshot? anchor;

  /// The statement's closing, or the opening balance.
  final int start;

  /// Posted entries since [start] that raised the shown balance (a card's
  /// charges, money into a bank) and that lowered it (payments, refunds,
  /// money out).
  final int raised, lowered;

  /// Pending holds since [start], net.
  final int pending;

  /// The likeliest explanation of [gap]: entries whose effects add up to it
  /// within [tolerance]. Empty when nothing does, or when the gap is
  /// within tolerance on its own.
  final List<GapItem> explanation;
  final int tolerance;

  const BalanceCheck({
    required this.snapshot,
    required this.anchor,
    required this.start,
    required this.raised,
    required this.lowered,
    required this.pending,
    required this.explanation,
    required this.tolerance,
  });

  /// What the book says the bank should show.
  int get expected => start + raised - lowered + pending;

  /// What the bank shows, less what the book expects.
  int get gap => snapshot.amount - expected;

  /// What is left once the explanation is taken off.
  int get unexplained => gap - explanation.fold(0, (n, i) => n + i.effect);

  GapStatus get status {
    if (gap == 0 || snapshot.resolution != SnapshotResolution.none) return GapStatus.resolved;
    if (explanation.isNotEmpty || gap.abs() <= tolerance) return GapStatus.explained;
    return GapStatus.open;
  }
}

/// Compares balances the bank showed with the book.
///
/// Expected = last statement closing + posted since (a card's charges less
/// its payments and refunds; a bank's money in less money out) + pending
/// holds. The gap is explained, when it can be, by the smallest set of
/// pending or not-yet-posted entries, fees, foreign-currency fees and
/// refunds whose effects add up to it within a tolerance. Every figure is
/// the person's or the book's; nothing is estimated.
class Reconciler {
  Reconciler._();

  /// Candidates searched at most: the most recent ones.
  static const int maxCandidates = 16;

  /// Days after a snapshot whose entries the bank may already show.
  static const int earlyDays = 3;

  /// One major unit of [currency]: a difference this small reads as
  /// rounding.
  static int defaultTolerance(String currency) => MinorUnits.fromMajor(1, currency);

  static BalanceCheck of(Book book, BalanceSnapshot snapshot, Iterable<BalanceSnapshot> all, {int? tolerance}) {
    final account = book.accounts[snapshot.accountId];
    final currency = account?.currency ?? 'SAR';
    final sign = account?.side.shownSign ?? 1;
    final tol = tolerance ?? defaultTolerance(currency);
    final end = snapshot.endOfDay;

    BalanceSnapshot? anchor;
    for (final s in all) {
      if (s.accountId != snapshot.accountId || s.id == snapshot.id || s.source != SnapshotSource.statement) continue;
      if (!s.endOfDay.isBefore(end)) continue;
      if (anchor == null || s.date.isAfter(anchor.date)) anchor = s;
    }
    final from = anchor?.endOfDay;

    int delta(BookEntry e) => e.lines.where((l) => l.accountId == snapshot.accountId && l.currency == currency).fold(0, (n, l) => n + l.amount) * sign;

    var start = anchor?.amount ?? 0, raised = 0, lowered = 0, pending = 0;
    final inWindow = <BookEntry>[];
    final after = <BookEntry>[];
    final early = end.add(const Duration(days: earlyDays));
    for (final e in book.entries) {
      if (!e.counts) continue;
      final d = delta(e);
      if (d == 0) continue;
      if (e.date.isAfter(end)) {
        if (!e.date.isAfter(early)) after.add(e);
        continue;
      }
      if (from != null && !e.date.isAfter(from)) continue;
      if (anchor == null && e.template == EntryTemplate.opening) {
        start += d;
        continue;
      }
      inWindow.add(e);
      if (e.status == EntryStatus.pending) {
        pending += d;
      } else if (d > 0) {
        raised += d;
      } else {
        lowered -= d;
      }
    }

    final candidates = <GapItem>[
      for (final e in inWindow) ?_candidate(e, delta(e), end, book),
      for (final e in after) GapItem(e, GapReason.postedEarly, delta(e)),
    ]..sort((a, b) => b.entry.date.compareTo(a.entry.date));

    final r = BalanceCheck(snapshot: snapshot, anchor: anchor, start: start, raised: raised, lowered: lowered, pending: pending, explanation: const [], tolerance: tol);
    if (r.gap == 0 || r.gap.abs() <= tol) return r;
    return BalanceCheck(
      snapshot: snapshot,
      anchor: anchor,
      start: start,
      raised: raised,
      lowered: lowered,
      pending: pending,
      explanation: explain(r.gap, candidates.take(maxCandidates).toList(), tol),
      tolerance: tol,
    );
  }

  /// Every snapshot of [accountId], newest first, checked.
  static List<BalanceCheck> history(Book book, Iterable<BalanceSnapshot> all, String accountId) {
    final mine = [for (final s in all) if (s.accountId == accountId) s]..sort((a, b) => b.date.compareTo(a.date));
    return [for (final s in mine) of(book, s, all)];
  }

  /// Why [e] (moving the shown balance by [d]) might be part of a gap, and
  /// by how much; null when it is an ordinary posted entry.
  static GapItem? _candidate(BookEntry e, int d, DateTime end, Book book) {
    if (e.status == EntryStatus.pending) return GapItem(e, GapReason.pending, -d);
    if (e.postedDate != null && e.postedDate!.isAfter(end)) return GapItem(e, GapReason.notYetPosted, -d);
    final feeLine = e.lines.where((l) => l.accountId == SystemAccount.interestAndFees.id).fold(0, (n, l) => n + l.amount);
    if (e.foreign != null && feeLine != 0) {
      // Only the fee: the charge itself is what the bank billed.
      final fee = d > 0 ? feeLine.abs() : -feeLine.abs();
      return GapItem(e, GapReason.fxFee, -fee);
    }
    if (feeLine != 0 && e.lines.length == 2) return GapItem(e, GapReason.fee, -d);
    if (e.template == EntryTemplate.refund) return GapItem(e, GapReason.refund, -d);
    return null;
  }

  /// The smallest set of [items] whose effects come closest to [gap],
  /// within [tolerance]; among equal sizes the closest, then the most
  /// recent. Empty when no set comes within tolerance.
  static List<GapItem> explain(int gap, List<GapItem> items, int tolerance) {
    final n = items.length;
    if (n == 0) return const [];
    var best = -1, bestSize = n + 1, bestMiss = tolerance + 1;
    final total = 1 << n;
    // Each set's sum and size from the set without its lowest item.
    final sums = List<int>.filled(total, 0), sizes = List<int>.filled(total, 0);
    for (var mask = 1; mask < total; mask++) {
      final rest = mask & (mask - 1);
      final low = (mask ^ rest).bitLength - 1;
      sums[mask] = sums[rest] + items[low].effect;
      final size = sizes[mask] = sizes[rest] + 1;
      if (size > bestSize) continue;
      final miss = (gap - sums[mask]).abs();
      if (miss > tolerance) continue;
      // Lower masks hold the more recent items, so ties keep them.
      if (size < bestSize || miss < bestMiss) {
        best = mask;
        bestSize = size;
        bestMiss = miss;
      }
    }
    if (best < 0) return const [];
    return [for (var i = 0; i < n; i++) if (best & (1 << i) != 0) items[i]];
  }
}
