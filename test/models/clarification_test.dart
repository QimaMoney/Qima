import 'package:flutter_test/flutter_test.dart';
import 'package:qima/models/book.dart';
import 'package:qima/models/book_account.dart';
import 'package:qima/models/book_entry.dart';
import 'package:qima/models/clarification.dart';
import 'package:qima/models/default_categories.dart';
import 'package:qima/models/entry_builder.dart';
import 'package:qima/models/import_plan.dart';
import 'package:qima/models/minor_units.dart';
import 'package:qima/models/money.dart';
import 'package:qima/models/statement_reader.dart';

final bank = BookAccount(id: 'bank', name: 'Bank', side: AccountSide.own, type: AccountType.debit, currency: 'SAR');
final rates = FXRates(base: 'SAR', rates: const {'SAR': 1}, updatedAt: DateTime.utc(2026, 11, 1));
int sar(num v) => MinorUnits.fromMajor(v, 'SAR');

void main() {
  var n = 0;
  final b = EntryBuilder(baseCurrency: 'SAR', rates: rates, newId: () => 'e${++n}');
  final accounts = [bank, ...DefaultCategories.all];
  BookAccount cat(String id) => Book(accounts, const []).accounts[id]!;
  final un = SystemAccount.uncategorized.account;

  test('doubtful entries come first, one question each, by what is most in doubt', () {
    final sign = b.spend(bank, cat('category.groceries'), sar(10), DateTime(2026, 11, 2), merchant: 'Panda').copyWith(doubts: {EntryDoubt.sign, EntryDoubt.date});
    final reading = b.spend(bank, un, sar(12), DateTime(2026, 11, 1), merchant: 'Blur').copyWith(doubts: {EntryDoubt.reading, EntryDoubt.sign});
    final gym1 = b.spend(bank, un, sar(40), DateTime(2026, 11, 3), merchant: 'PayeeName Gym Club');
    final gym2 = b.spend(bank, un, sar(40), DateTime(2026, 11, 9), merchant: 'PayeeName Gym Club');
    final bare = b.spend(bank, un, sar(250), DateTime(2026, 11, 5)).copyWith(rawMerchant: 'FT26AA03');
    final items = AskQueue.of(Book(accounts, [sign, reading, gym1, gym2, bare]));
    expect([for (final i in items) i.kind], [AskKind.direction, AskKind.reading, AskKind.merchant, AskKind.transfer]);
    final gym = items[2];
    expect(gym.entries.map((e) => e.id), [gym2.id, gym1.id]);
    expect(gym.id, 'merchant:out:gym club');
    expect(gym.merchantKey, 'gym club');
    // The blurry row is Uncategorized too, but it is asked about once.
    expect(items.where((i) => i.entries.any((e) => e.id == reading.id)).length, 1);
  });

  test('quick picks are the most used categories, then the usual ones, never Uncategorized', () {
    final entries = [
      for (var i = 0; i < 3; i++) b.spend(bank, cat('category.health'), sar(5), DateTime(2026, 10, i + 1)),
      b.spend(bank, cat('category.dining'), sar(5), DateTime(2026, 10, 9)),
      b.spend(bank, un, sar(5), DateTime(2026, 10, 9)),
    ];
    final picks = AskQueue.picks(Book(accounts, entries), AccountSide.spending);
    expect(picks.take(2), ['category.health', 'category.dining']);
    expect(picks.length, AskQueue.pickCount);
    expect(picks, isNot(contains(SystemAccount.uncategorized.id)));
    expect(AskQueue.picks(Book(accounts, entries), AccountSide.income).first, 'category.salary');
  });

  test('an import row with no name, a guessed sign or date, or a doubtful picture brings its doubts', () {
    final row = StatementRow(date: DateTime(2026, 11, 3), description: 'FT26AA03', amount: -250, signGuessed: true, dateGuessed: true, doubtful: true);
    expect(ImportPlanner.doubtsOf(row, betweenOwnAccounts: false, fromPicture: true), {EntryDoubt.payee, EntryDoubt.sign, EntryDoubt.date, EntryDoubt.reading});
    // A move the person sent to their own account names where it went.
    expect(ImportPlanner.doubtsOf(row, betweenOwnAccounts: true), {EntryDoubt.sign, EntryDoubt.date});
    final named = StatementRow(date: DateTime(2026, 11, 3), description: 'Panda Riyadh', amount: -25);
    expect(ImportPlanner.doubtsOf(named, betweenOwnAccounts: false), isEmpty);
  });
}
