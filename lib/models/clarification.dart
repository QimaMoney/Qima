import 'book.dart';
import 'book_account.dart';
import 'book_entry.dart';
import 'categorizer.dart';
import 'default_categories.dart';

/// What Ask me asks about an item.
enum AskKind {
  /// The row may not be a transaction at all (read from a picture with
  /// doubt): keep it or delete it?
  reading,

  /// Nothing said whether the money came in or went out.
  direction,

  /// A transfer with no name: what was it for, or was it to one of the
  /// person's own accounts?
  transfer,

  /// No date was found; the day it was shared stands in.
  date,

  /// A merchant Qima doesn't know: which category?
  merchant,
}

/// One question in Ask me: about one entry, or every uncategorized entry
/// from one merchant (one answer sorts them all).
class AskItem {
  /// Stable while the answer is pending: `entry:<id>` or `merchant:<rule key>`.
  final String id;
  final AskKind kind;

  /// Newest first.
  final List<BookEntry> entries;
  final bool isIn;

  /// The merchant key the entries share, empty for a single entry.
  final String merchantKey;

  /// Categories to offer as one-tap answers, most used first.
  final List<String> picks;

  const AskItem({required this.id, required this.kind, required this.entries, required this.isIn, required this.picks, this.merchantKey = ''});

  BookEntry get first => entries.first;

  /// The name the question is about: the entry's name, else the bank's text.
  String get name {
    final e = first;
    if (e.merchant.trim().isNotEmpty) return e.merchant.trim();
    return e.rawMerchant.trim();
  }
}

/// Builds Ask me from the book: entries the importer flagged ([EntryDoubt])
/// first, one question each, then uncategorized entries grouped by
/// merchant, so the questions that need the person most come first.
class AskQueue {
  AskQueue._();

  static const int pickCount = 6;

  static List<AskItem> of(Book book) {
    final sorted = [...book.entries]..sort((a, b) => b.date.compareTo(a.date));
    final out = <AskItem>[];
    final asked = <String>{};
    final spendPicks = picks(book, AccountSide.spending), incomePicks = picks(book, AccountSide.income);
    bool isInOf(BookEntry e) {
      final c = Categorizer.categoryOf(e, book);
      if (c != null) return c.side == AccountSide.income;
      for (final l in e.lines) {
        if (book.accounts[l.accountId]?.side.onBalanceSheet ?? false) return l.amount > 0;
      }
      return false;
    }

    for (final e in sorted) {
      if (!e.counts || e.doubts.isEmpty) continue;
      final kind = e.doubts.contains(EntryDoubt.reading)
          ? AskKind.reading
          : e.doubts.contains(EntryDoubt.sign)
              ? AskKind.direction
              : e.doubts.contains(EntryDoubt.payee)
                  ? AskKind.transfer
                  : AskKind.date;
      final isIn = isInOf(e);
      out.add(AskItem(id: 'entry:${e.id}', kind: kind, entries: [e], isIn: isIn, picks: isIn ? incomePicks : spendPicks));
      asked.add(e.id);
    }
    for (final g in Categorizer.uncategorized(book)) {
      final entries = [for (final e in g.entries) if (!asked.contains(e.id)) e];
      if (entries.isEmpty) continue;
      out.add(AskItem(
        id: g.key.isEmpty ? 'entry:${entries.first.id}' : 'merchant:${g.ruleKey}',
        kind: g.key.isEmpty ? AskKind.transfer : AskKind.merchant,
        entries: entries,
        isIn: g.isIn,
        merchantKey: g.key,
        picks: g.isIn ? incomePicks : spendPicks,
      ));
    }
    return out;
  }

  /// How many questions wait.
  static int count(Book book) => of(book).length;

  /// The categories on [side] the person uses most, then the usual ones,
  /// [pickCount] in all; never Uncategorized.
  static List<String> picks(Book book, AccountSide side) {
    final counts = <String, int>{};
    for (final e in book.entries) {
      if (!e.counts) continue;
      final c = Categorizer.categoryOf(e, book);
      if (c == null || c.side != side || c.archived || Categorizer.isUncategorized(c.id)) continue;
      counts[c.id] = (counts[c.id] ?? 0) + 1;
    }
    final used = counts.keys.toList()..sort((a, b) => counts[b]! - counts[a]!);
    final usual = side == AccountSide.income
        ? const ['category.salary', DefaultCategories.otherIncome]
        : const ['category.groceries', 'category.dining', 'category.transport', 'category.bills', 'category.shopping', DefaultCategories.other];
    final out = <String>[];
    for (final id in [...used, ...usual]) {
      final a = book.accounts[id];
      if (a == null || a.archived || a.type != AccountType.category || a.side != side || out.contains(id)) continue;
      out.add(id);
      if (out.length == pickCount) break;
    }
    return out;
  }
}
