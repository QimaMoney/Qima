import 'book.dart';
import 'book_account.dart';
import 'book_entry.dart';
import 'minor_units.dart';
import 'reconciliation.dart';

/// A loan or installment plan held up against what it financed:
/// what was financed, what has gone to the principal, and what the lender
/// says is left. Whatever the remaining balance holds beyond the financed
/// amount, the charges in the book and the principal paid (insurance or a
/// fee bundled into the loan, say) is the [excess], for the person to
/// confirm. Every figure is the person's, the book's or the lender's.
class LoanCheck {
  final BookAccount account;

  /// The amount financed: what the person said ([BookAccount.cost]), else
  /// what the book started the loan at and borrowed since.
  final int financed;

  /// Whether the person gave [financed]; otherwise only the lender's
  /// balance can show an excess.
  final bool financedGiven;

  /// What the book started the loan at, plus anything borrowed on it later.
  final int borrowed;

  /// Charges the book already puts on the loan (fees, insurance booked to
  /// a category), and the profit paid alongside the principal.
  final int charges, profitPaid;

  /// Paid toward the principal.
  final int principalPaid;

  /// What is left: the lender's figure when a balance was checked, else
  /// the book's.
  final int remaining;

  /// The lender's balance this check uses, if any.
  final BalanceSnapshot? lender;

  /// The book's balance on the same day.
  final int bookRemaining;

  final int tolerance;

  const LoanCheck({
    required this.account,
    required this.financed,
    required this.financedGiven,
    required this.borrowed,
    required this.charges,
    required this.profitPaid,
    required this.principalPaid,
    required this.remaining,
    required this.lender,
    required this.bookRemaining,
    required this.tolerance,
  });

  /// What should be left: financed, plus the charges the book knows, less
  /// the principal paid.
  int get expected => financed + charges - principalPaid;

  /// What the remaining balance holds beyond [expected].
  int get excess => remaining - expected;

  /// The part of [excess] the book already carries: it started the loan
  /// above the amount financed.
  int get inBook => bookRemaining - expected;

  /// The part only the lender's balance shows.
  int get onlyLender => remaining - bookRemaining;

  /// True when [excess] is more than rounding.
  bool get unexplained => excess > tolerance;
}

class LoanChecker {
  LoanChecker._();

  static bool applies(BookAccount a) => a.type == AccountType.loan && !a.archived;

  /// Checks [account] as of the lender's latest balance in [snapshots], or
  /// today when there is none.
  static LoanCheck of(Book book, BookAccount account, Iterable<BalanceSnapshot> snapshots) {
    final currency = account.currency ?? 'SAR';
    final sign = account.side.shownSign;
    BalanceSnapshot? lender;
    for (final s in snapshots) {
      if (s.accountId != account.id) continue;
      if (lender == null || s.date.isAfter(lender.date)) lender = s;
    }
    final asOf = lender?.endOfDay;

    var borrowed = 0, charges = 0, principal = 0, profit = 0;
    for (final e in book.entries) {
      if (!e.counts || (asOf != null && e.date.isAfter(asOf))) continue;
      final mine = e.lines.where((l) => l.accountId == account.id && l.currency == currency).fold(0, (n, l) => n + l.amount) * sign;
      if (mine == 0) continue;
      if (mine < 0) {
        principal -= mine;
        profit += e.lines.where((l) => l.accountId == SystemAccount.interestAndFees.id).fold(0, (n, l) => n + l.amount);
        continue;
      }
      // A rise on the loan: borrowed money (it came into an account the
      // person keeps, or started the loan), or a charge (a category).
      final fromCategory = e.template != EntryTemplate.opening &&
          e.lines.any((l) => l.accountId != account.id && (book.accounts[l.accountId]?.type == AccountType.category));
      if (fromCategory) {
        charges += mine;
      } else {
        borrowed += mine;
      }
    }
    final bookRemaining = borrowed + charges - principal;
    final given = account.cost != null && account.cost! > 0;
    return LoanCheck(
      account: account,
      financed: given ? account.cost! : borrowed,
      financedGiven: given,
      borrowed: borrowed,
      charges: charges,
      profitPaid: profit,
      principalPaid: principal,
      remaining: lender?.amount ?? bookRemaining,
      lender: lender,
      bookRemaining: bookRemaining,
      tolerance: MinorUnits.fromMajor(1, currency),
    );
  }

  /// Every open loan whose balance holds more than it should.
  static List<LoanCheck> flagged(Book book, Iterable<BookAccount> accounts, Iterable<BalanceSnapshot> snapshots) => [
        for (final a in accounts)
          if (applies(a))
            if (of(book, a, snapshots) case final c when c.unexplained) c,
      ];
}
