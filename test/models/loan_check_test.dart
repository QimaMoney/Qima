import 'package:flutter_test/flutter_test.dart';
import 'package:qima/models/book.dart';
import 'package:qima/models/book_account.dart';
import 'package:qima/models/default_categories.dart';
import 'package:qima/models/entry_builder.dart';
import 'package:qima/models/loan_check.dart';
import 'package:qima/models/minor_units.dart';
import 'package:qima/models/money.dart';
import 'package:qima/models/reconciliation.dart';

final bank = BookAccount(id: 'bank', name: 'Bank', side: AccountSide.own, type: AccountType.debit, currency: 'SAR');
BookAccount loan({int? financed}) => BookAccount(id: 'loan', name: 'Car loan', side: AccountSide.owe, type: AccountType.loan, currency: 'SAR', cost: financed);
final rates = FXRates(base: 'SAR', rates: const {'SAR': 1}, updatedAt: DateTime.utc(2026, 11, 1));
int sar(num v) => MinorUnits.fromMajor(v, 'SAR');

void main() {
  var n = 0;
  final b = EntryBuilder(baseCurrency: 'SAR', rates: rates, newId: () => 'e${++n}');

  Book bookFor(BookAccount l) => Book([bank, l, ...DefaultCategories.all, SystemAccount.interestAndFees.account], [
        b.opening(l, sar(106000), DateTime(2026, 1, 1)),
        b.loanPayment(bank, l, principal: sar(2000), profit: sar(300), date: DateTime(2026, 2, 1)),
        b.loanPayment(bank, l, principal: sar(2000), profit: sar(280), date: DateTime(2026, 3, 1)),
      ]);

  test('a loan started above the amount financed shows the difference as unexplained', () {
    final l = loan(financed: sar(100000));
    final c = LoanChecker.of(bookFor(l), l, const []);
    expect(c.financed, sar(100000));
    expect(c.financedGiven, isTrue);
    expect(c.borrowed, sar(106000));
    expect(c.principalPaid, sar(4000));
    expect(c.profitPaid, sar(580));
    expect(c.remaining, sar(102000));
    expect(c.expected, sar(96000));
    expect(c.excess, sar(6000));
    expect(c.inBook, sar(6000));
    expect(c.onlyLender, 0);
    expect(c.unexplained, isTrue);
  });

  test('with no amount financed only the lender’s balance can show an excess', () {
    final l = loan();
    final book = bookFor(l);
    expect(LoanChecker.of(book, l, const []).unexplained, isFalse);
    final lender = BalanceSnapshot(id: 's', accountId: 'loan', date: DateTime(2026, 3, 5), amount: sar(102750));
    final c = LoanChecker.of(book, l, [lender]);
    expect(c.lender, lender);
    expect(c.excess, sar(750));
    expect(c.onlyLender, sar(750));
    expect(LoanChecker.flagged(book, [l, bank], [lender]).single.account.id, 'loan');
  });

  test('an insurance charge the book already puts on the loan explains it', () {
    final l = loan(financed: sar(100000));
    final book = bookFor(l);
    final insurance = b.spend(l, book.accounts['category.bills']!, sar(6000), DateTime(2026, 1, 1));
    final opening = book.entries.first.copyWith(lines: b.opening(l, sar(100000), DateTime(2026, 1, 1)).lines);
    final fixed = Book(book.accounts.values, [opening, ...book.entries.skip(1), insurance]);
    final c = LoanChecker.of(fixed, l, const []);
    expect(c.charges, sar(6000));
    expect(c.excess, 0);
    expect(c.unexplained, isFalse);
  });

  test('rounding is not an excess, and other accounts are never checked', () {
    final l = loan(financed: sar(105999.5));
    final c = LoanChecker.of(bookFor(l), l, const []);
    expect(c.excess, sar(0.5));
    expect(c.unexplained, isFalse);
    expect(LoanChecker.applies(bank), isFalse);
  });
}
