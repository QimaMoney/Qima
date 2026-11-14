import 'package:flutter_test/flutter_test.dart';
import 'package:qima/models/book.dart';
import 'package:qima/models/book_account.dart';
import 'package:qima/models/book_entry.dart';
import 'package:qima/models/default_categories.dart';
import 'package:qima/models/entry_builder.dart';
import 'package:qima/models/minor_units.dart';
import 'package:qima/models/money.dart';
import 'package:qima/models/reconciliation.dart';

final bank = BookAccount(id: 'bank', name: 'Bank', side: AccountSide.own, type: AccountType.debit, currency: 'SAR');
final card = BookAccount(id: 'card', name: 'Card', side: AccountSide.owe, type: AccountType.credit, currency: 'SAR');
final rates = FXRates(base: 'SAR', rates: const {'SAR': 1, 'USD': 0.2667}, updatedAt: DateTime.utc(2026, 11, 1));
int sar(num v) => MinorUnits.fromMajor(v, 'SAR');

void main() {
  var n = 0;
  final b = EntryBuilder(baseCurrency: 'SAR', rates: rates, newId: () => 'e${++n}');
  final accounts = [bank, card, ...DefaultCategories.all, SystemAccount.interestAndFees.account];
  final cats = Book(accounts, const []).accounts;
  final dining = cats['category.dining']!, shopping = cats['category.shopping']!, fees = cats[SystemAccount.interestAndFees.id]!;

  BalanceSnapshot shot(String id, DateTime date, num amount, {String account = 'card', SnapshotSource source = SnapshotSource.manual}) =>
      BalanceSnapshot(id: id, accountId: account, date: date, amount: sar(amount), source: source);

  final statement = shot('st', DateTime(2026, 10, 31), 1000, source: SnapshotSource.statement);
  late List<BookEntry> month;
  late BookEntry hold;
  setUp(() {
    hold = b.spend(card, dining, sar(50), DateTime(2026, 11, 18), merchant: 'Hold', status: EntryStatus.pending);
    month = [
      b.opening(card, sar(700), DateTime(2026, 9, 1)),
      // Before the statement: already in its closing.
      b.spend(card, dining, sar(999), DateTime(2026, 10, 20)),
      b.spend(card, shopping, sar(200), DateTime(2026, 11, 3), merchant: 'Store'),
      b.cardPayment(bank, card, sar(300), DateTime(2026, 11, 10)),
      b.refund(card, shopping, sar(20), DateTime(2026, 11, 12), merchant: 'Store'),
      hold,
    ];
  });

  test('expected is the last statement closing, plus charges, less payments and refunds, plus pending holds', () {
    final book = Book(accounts, month);
    final c = Reconciler.of(book, shot('s', DateTime(2026, 11, 20), 930), [statement]);
    expect(c.anchor, statement);
    expect(c.start, sar(1000));
    expect(c.raised, sar(200));
    expect(c.lowered, sar(320));
    expect(c.pending, sar(50));
    expect(c.expected, sar(930));
    expect(c.gap, 0);
    expect(c.status, GapStatus.resolved);
  });

  test('a bank that does not count a pending hold is explained by it, not confirmed', () {
    final c = Reconciler.of(Book(accounts, month), shot('s', DateTime(2026, 11, 20), 880), [statement]);
    expect(c.gap, -sar(50));
    expect(c.explanation.single.entry.id, hold.id);
    expect(c.explanation.single.reason, GapReason.pending);
    expect(c.unexplained, 0);
    expect(c.status, GapStatus.explained);
    final confirmed = Reconciler.of(Book(accounts, month), shot('s', DateTime(2026, 11, 20), 880).copyWith(resolution: SnapshotResolution.confirmed), [statement]);
    expect(confirmed.status, GapStatus.resolved);
  });

  test('a gap nothing adds up to stays open', () {
    final c = Reconciler.of(Book(accounts, month), shot('s', DateTime(2026, 11, 20), 500), [statement]);
    expect(c.explanation, isEmpty);
    expect(c.status, GapStatus.open);
  });

  test('fees, refunds and entries dated just after are candidates; the fewest that fit win', () {
    final fee = b.spend(card, fees, sar(15), DateTime(2026, 11, 15), merchant: 'Annual fee');
    final early = b.spend(card, dining, sar(40), DateTime(2026, 11, 22), merchant: 'Cafe');
    final book = Book(accounts, [...month, fee, early]);
    // Expected 945. The bank already shows the cafe but not the fee.
    final c = Reconciler.of(book, shot('s', DateTime(2026, 11, 20), 970), [statement]);
    expect(c.expected, sar(945));
    expect({for (final i in c.explanation) i.entry.id: i.reason}, {fee.id: GapReason.fee, early.id: GapReason.postedEarly});
    // The refund not yet credited: the bank still shows it owed.
    final r = Reconciler.of(book, shot('s2', DateTime(2026, 11, 20), 965), [statement]);
    expect(r.explanation.single.reason, GapReason.refund);
  });

  test('a foreign charge suggests only its fee, billed apart', () {
    final usd = b.spend(card, shopping, sar(375), DateTime(2026, 11, 14), merchant: 'Shop US');
    final withFee = usd.copyWith(
      foreign: const ForeignAmount(amount: 10000, currency: 'USD', billed: 37500),
      lines: [...usd.lines.map((l) => l.accountId == card.id ? EntryLine(accountId: card.id, amount: -sar(384), currency: 'SAR', baseAmount: -sar(384)) : l),
        EntryLine(accountId: fees.id, amount: sar(9), currency: 'SAR', baseAmount: sar(9))],
    );
    final c = Reconciler.of(Book(accounts, [...month, withFee]), shot('s', DateTime(2026, 11, 20), 1305), [statement]);
    expect(c.expected, sar(1314));
    expect(c.explanation.single.reason, GapReason.fxFee);
    expect(c.explanation.single.effect, -sar(9));
  });

  test('with no statement the count starts from the opening balance; a bank account reads money in and out', () {
    final book = Book(accounts, [b.opening(bank, sar(1000), DateTime(2026, 10, 1)), b.spend(bank, dining, sar(100), DateTime(2026, 11, 2)), b.income(bank, cats['category.salary']!, sar(50), DateTime(2026, 11, 3))]);
    final c = Reconciler.of(book, shot('s', DateTime(2026, 11, 5), 950, account: 'bank'), const []);
    expect(c.anchor, isNull);
    expect(c.start, sar(1000));
    expect(c.raised, sar(50));
    expect(c.lowered, sar(100));
    expect(c.gap, 0);
  });

  test('a small gap within tolerance reads as rounding; the latest earlier statement anchors', () {
    final older = shot('old', DateTime(2026, 9, 30), 10, source: SnapshotSource.statement);
    final c = Reconciler.of(Book(accounts, month), shot('s', DateTime(2026, 11, 20), 930.5), [older, statement]);
    expect(c.anchor, statement);
    expect(c.explanation, isEmpty);
    expect(c.status, GapStatus.explained);
  });

  test('the smallest set wins over a larger one that also fits', () {
    final items = [
      GapItem(hold, GapReason.pending, -sar(30)),
      GapItem(hold, GapReason.pending, -sar(20)),
      GapItem(hold, GapReason.pending, -sar(50)),
    ];
    expect(Reconciler.explain(-sar(50), items, 0).single.effect, -sar(50));
    expect(Reconciler.explain(-sar(70), items, 0).length, 2);
    expect(Reconciler.explain(-sar(1), items, 0), isEmpty);
  });

  test('a snapshot round-trips through JSON', () {
    final s = shot('s', DateTime(2026, 11, 20), 880, source: SnapshotSource.screenshot).copyWith(resolution: SnapshotResolution.booked, bookedEntryId: 'e9');
    expect(BalanceSnapshot.fromJson(s.toJson()), s);
    expect(BalanceSnapshot.fromJson(shot('m', DateTime(2026, 11, 1), 1).toJson()).source, SnapshotSource.manual);
  });

  test('history is newest first, one account only', () {
    final all = [statement, shot('a', DateTime(2026, 11, 20), 930), shot('x', DateTime(2026, 11, 21), 1, account: 'bank')];
    final h = Reconciler.history(Book(accounts, month), all, 'card');
    expect([for (final c in h) c.snapshot.id], ['a', 'st']);
  });
}
