import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:qima/blocs/money_cubit.dart';
import 'package:qima/models/book_account.dart';
import 'package:qima/models/book_entry.dart';
import 'package:qima/models/categorizer.dart';
import 'package:qima/models/merchant_rule.dart';
import 'package:qima/models/minor_units.dart';
import 'package:qima/models/money.dart';
import 'package:qima/models/entry_builder.dart';
import 'package:qima/models/reconciliation.dart';
import 'package:qima/services/book_store.dart';
import 'package:qima/services/local_file_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

final rates = FXRates(base: 'SAR', rates: const {'SAR': 1, 'USD': 0.2667}, updatedAt: DateTime.utc(2026, 11, 7));
int sar(num major) => MinorUnits.fromMajor(major, 'SAR');

BookAccount account(String id, AccountType type, {AccountSide side = AccountSide.own, String ccy = 'SAR'}) =>
    BookAccount(id: id, name: id, side: side, type: type, currency: ccy);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory dir;
  late BookStore store;
  var ids = 0;

  MoneyCubit cubit({DateTime? now}) => MoneyCubit(
        store: store,
        baseCurrency: () => 'SAR',
        rates: () => rates,
        newId: () => 'id${++ids}',
        now: () => now ?? DateTime(2026, 11, 20),
      );

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('qima_ledger_tools');
    LocalFileStore.overrideDirectoryForTesting(dir);
    SharedPreferences.setMockInitialValues({});
    store = BookStore();
    ids = 0;
  });

  tearDown(() async {
    if (await dir.exists()) await dir.delete(recursive: true);
  });

  group('rules', () {
    test('a saved rule is newest first, replaces one with its id, and survives a reload', () async {
      final m = cubit();
      await m.load();
      const a = MerchantRule(id: 'a', field: RuleField.merchant, pattern: 'onsa bour', displayName: 'Byzade restaurant');
      const b = MerchantRule(id: 'b', field: RuleField.accountSuffix, pattern: '7731', categoryId: 'category.home');
      await m.saveRule(a);
      await m.saveRule(b);
      expect([for (final r in m.state.settings.merchantRules) r.id], ['b', 'a']);
      await m.saveRule(a.copyWith(displayName: 'Byzade'));
      expect(m.state.settings.merchantRules.first.displayName, 'Byzade');
      expect(m.state.settings.merchantRules.length, 2);

      final again = cubit();
      await again.load();
      expect(again.state.settings.merchantRules, m.state.settings.merchantRules);

      await again.deleteRule('a');
      expect([for (final r in again.state.settings.merchantRules) r.id], ['b']);
    });

    test('an empty or unusable rule is not kept', () async {
      final m = cubit();
      await m.load();
      await m.saveRule(const MerchantRule(id: 'x', field: RuleField.merchant, pattern: 'acme'));
      await m.saveRule(const MerchantRule(id: 'y', field: RuleField.accountSuffix, pattern: '12', displayName: 'Mum'));
      expect(m.state.settings.merchantRules, isEmpty);
    });

    test('applying a rule changes only the ticked entries, keeps the figures and the bank’s text', () async {
      final m = cubit();
      await m.load();
      final bank = account('bank', AccountType.debit);
      await m.addAccount(bank, opening: sar(5000), openedOn: DateTime(2026, 10, 1));
      final other = m.state.book.accounts['category.other']!;
      final a = m.builder.spend(bank, other, sar(84.5), DateTime(2026, 11, 3), merchant: 'ONSA BOUR LIMITED COMPANY');
      final b = m.builder.spend(bank, other, sar(40), DateTime(2026, 11, 9), merchant: 'Onsa Bour Ltd');
      await m.saveEntry(a);
      await m.saveEntry(b);
      final before = m.state.book.balanceOf('bank');

      const rule = MerchantRule(id: 'r', field: RuleField.merchant, pattern: 'onsa bour', displayName: 'Byzade restaurant', categoryId: 'category.dining', business: true);
      expect(m.previewRules([rule]).length, 2);
      final n = await m.applyRules([rule], only: {a.id});
      expect(n, 1);
      final changed = m.state.entries.firstWhere((e) => e.id == a.id);
      expect(changed.merchant, 'Byzade restaurant');
      expect(changed.rawMerchant, 'ONSA BOUR LIMITED COMPANY');
      expect(changed.business, isTrue);
      expect(Categorizer.categoryOf(changed, m.state.book)!.id, 'category.dining');
      expect(m.state.entries.firstWhere((e) => e.id == b.id).merchant, 'Onsa Bour Ltd');
      expect(m.state.book.balanceOf('bank'), before);
    });

    test('rename keeps the first name as the original; business can be set on many', () async {
      final m = cubit();
      await m.load();
      final bank = account('bank', AccountType.debit);
      await m.addAccount(bank);
      final e = m.builder.spend(bank, m.state.book.accounts['category.other']!, sar(10), DateTime(2026, 11, 3), merchant: 'ONSA BOUR');
      await m.saveEntry(e);
      await m.renameEntry(e.id, 'Byzade restaurant');
      final renamed = m.state.entries.single.copyWith();
      expect(renamed.merchant, 'Byzade restaurant');
      expect(renamed.rawMerchant, 'ONSA BOUR');
      await m.setBusiness([e.id], true);
      expect(m.state.entries.single.business, isTrue);
    });
  });

  group('ask me', () {
    test('an answer books the category, clears the doubts and can keep a rule', () async {
      final m = cubit();
      await m.load();
      final bank = account('bank', AccountType.debit);
      await m.addAccount(bank, opening: sar(1000), openedOn: DateTime(2026, 10, 1));
      final un = m.state.book.accounts[SystemAccount.uncategorized.id]!;
      final e = m.builder
          .spend(bank, un, sar(250), DateTime(2026, 11, 4))
          .copyWith(rawMerchant: 'Transfer · to SA00 0000 0000 7731', source: EntrySource.import, doubts: {EntryDoubt.payee, EntryDoubt.sign});
      await m.saveEntry(e);

      const rule = MerchantRule(id: 'mum', field: RuleField.accountSuffix, pattern: '7731', isIn: false, displayName: 'Mum', categoryId: 'category.home');
      await m.answer([e.id], categoryId: 'category.home', rule: rule);
      final answered = m.state.entries.firstWhere((x) => x.id == e.id);
      expect(answered.doubts, isEmpty);
      expect(Categorizer.categoryOf(answered, m.state.book)!.id, 'category.home');
      expect(m.state.settings.merchantRules, [rule]);
    });

    test('a guessed direction can be turned around; the figures stay and the category moves side', () async {
      final m = cubit();
      await m.load();
      final bank = account('bank', AccountType.debit);
      await m.addAccount(bank, opening: sar(1000), openedOn: DateTime(2026, 10, 1));
      final un = m.state.book.accounts[SystemAccount.uncategorized.id]!;
      final e = m.builder.spend(bank, un, sar(300), DateTime(2026, 11, 4), merchant: 'ACME').copyWith(doubts: {EntryDoubt.sign});
      await m.saveEntry(e);
      expect(m.state.book.balanceOf('bank'), sar(700));
      await m.setDirection(e.id, isIn: true);
      final flipped = m.state.entries.firstWhere((x) => x.id == e.id);
      expect(flipped.template, EntryTemplate.income);
      expect(flipped.doubts, isEmpty);
      expect(Categorizer.categoryOf(flipped, m.state.book)!.id, SystemAccount.uncategorizedIncome.id);
      expect(m.state.book.balanceOf('bank'), sar(1300));
      // Saying it was right as read only clears the doubt.
      await m.saveEntry(flipped.copyWith(doubts: {EntryDoubt.sign}));
      await m.setDirection(e.id, isIn: true);
      expect(m.state.book.balanceOf('bank'), sar(1300));
      expect(m.state.entries.firstWhere((x) => x.id == e.id).doubts, isEmpty);
    });

    test('a bare transfer can be a move to the person’s own account; nothing counts as spending', () async {
      final m = cubit();
      await m.load();
      final bank = account('bank', AccountType.debit);
      final card = account('card', AccountType.credit, side: AccountSide.owe);
      await m.addAccount(bank, opening: sar(1000), openedOn: DateTime(2026, 10, 1));
      await m.addAccount(card, opening: sar(400), openedOn: DateTime(2026, 10, 1));
      final un = m.state.book.accounts[SystemAccount.uncategorized.id]!;
      final e = m.builder.spend(bank, un, sar(250), DateTime(2026, 11, 4)).copyWith(doubts: {EntryDoubt.payee});
      await m.saveEntry(e);
      await m.answerTransfer([e.id], 'card');
      final moved = m.state.entries.firstWhere((x) => x.id == e.id);
      expect(moved.template, EntryTemplate.cardPayment);
      expect(moved.doubts, isEmpty);
      expect(m.state.book.balanceOf('card'), sar(150));
      expect(m.state.book.balanceOf('bank'), sar(750));
      expect(m.state.book.spending(), isEmpty);
    });

    test('a guessed date is confirmed or moved', () async {
      final m = cubit();
      await m.load();
      final bank = account('bank', AccountType.debit);
      await m.addAccount(bank);
      final e = m.builder.spend(bank, m.state.book.accounts['category.other']!, sar(5), DateTime(2026, 11, 4, 9, 30)).copyWith(doubts: {EntryDoubt.date});
      await m.saveEntry(e);
      await m.confirmDate(e.id, date: DateTime(2026, 11, 1));
      final moved = m.state.entries.single;
      expect(moved.date, DateTime(2026, 11, 1, 9, 30));
      expect(moved.doubts, isEmpty);
    });
  });

  group('balance checks', () {
    test('a booked difference makes the check resolved and the book agree; it survives a reload', () async {
      final m = cubit();
      await m.load();
      final card = account('card', AccountType.credit, side: AccountSide.owe);
      await m.addAccount(card, opening: sar(400), openedOn: DateTime(2026, 10, 1));
      await m.saveEntry(m.builder.spend(card, m.state.book.accounts['category.dining']!, sar(100), DateTime(2026, 11, 3)));
      const id = 'snap';
      await m.saveSnapshot(BalanceSnapshot(id: id, accountId: 'card', date: DateTime(2026, 11, 10), amount: sar(523)));
      final check = m.state.reconciliations('card').single;
      expect(check.expected, sar(500));
      expect(check.gap, sar(23));
      expect(check.status, GapStatus.open);

      final e = await m.bookDifference(id, BalanceWay.transaction);
      expect(e, isNotNull);
      final after = m.state.reconciliations('card').single;
      expect(after.gap, 0);
      expect(after.snapshot.resolution, SnapshotResolution.booked);
      expect(after.snapshot.bookedEntryId, e!.id);
      expect(m.state.book.balanceOf('card', asOf: DateTime(2026, 11, 10, 23, 59)), sar(523));

      final again = cubit();
      await again.load();
      expect(again.state.snapshots, m.state.snapshots);
    });

    test('confirming an explanation resolves it, and it can be opened again', () async {
      final m = cubit();
      await m.load();
      final bank = account('bank', AccountType.debit);
      await m.addAccount(bank, opening: sar(1000), openedOn: DateTime(2026, 10, 1));
      await m.saveEntry(m.builder.spend(bank, m.state.book.accounts['category.dining']!, sar(60), DateTime(2026, 11, 4), status: EntryStatus.pending));
      await m.saveSnapshot(BalanceSnapshot(id: 's', accountId: 'bank', date: DateTime(2026, 11, 5), amount: sar(1000)));
      expect(m.state.reconciliations('bank').single.status, GapStatus.explained);
      await m.confirmSnapshot('s');
      expect(m.state.reconciliations('bank').single.status, GapStatus.resolved);
      await m.confirmSnapshot('s', resolved: false);
      expect(m.state.reconciliations('bank').single.status, GapStatus.explained);
      await m.deleteSnapshot('s');
      expect(m.state.snapshots, isEmpty);
    });

    test('a second statement for the same day replaces the first; typed balances are all kept', () async {
      final m = cubit();
      await m.load();
      await m.saveSnapshot(BalanceSnapshot(id: 'a', accountId: 'bank', date: DateTime(2026, 10, 31), amount: 1, source: SnapshotSource.statement));
      await m.saveSnapshot(BalanceSnapshot(id: 'b', accountId: 'bank', date: DateTime(2026, 10, 31, 12), amount: 2, source: SnapshotSource.statement));
      await m.saveSnapshot(BalanceSnapshot(id: 'c', accountId: 'bank', date: DateTime(2026, 10, 31), amount: 3));
      await m.saveSnapshot(BalanceSnapshot(id: 'd', accountId: 'bank', date: DateTime(2026, 10, 31), amount: 4));
      expect({for (final s in m.state.snapshots) s.id}, {'b', 'c', 'd'});
    });
  });

  test('budget alerts are on by default; the summary time and the switch survive a reload', () async {
    final m = cubit();
    await m.load();
    expect(m.state.settings.budgetAlerts, isTrue);
    expect(m.state.settings.budgetDigestAt, isNull);
    await m.setBudgetAlerts(false);
    await m.setBudgetDigest(20 * 60 + 30);
    final again = cubit();
    await again.load();
    expect(again.state.settings.budgetAlerts, isFalse);
    expect(again.state.settings.budgetDigestAt, 20 * 60 + 30);
    await again.setBudgetDigest(null);
    expect(again.state.settings.budgetDigestAt, isNull);
  });

  group('loan check', () {
    Future<MoneyCubit> withLoan({int? financed}) async {
      final m = cubit();
      await m.load();
      await m.addAccount(account('bank', AccountType.debit), opening: sar(50000), openedOn: DateTime(2026, 1, 1));
      final loan = BookAccount(id: 'loan', name: 'Car loan', side: AccountSide.owe, type: AccountType.loan, currency: 'SAR', cost: financed);
      await m.addAccount(loan, opening: sar(106000), openedOn: DateTime(2026, 1, 1));
      await m.saveEntry(m.builder.loanPayment(m.state.book.accounts['bank']!, loan, principal: sar(2000), profit: sar(300), date: DateTime(2026, 2, 1)));
      return m;
    }

    test('counting the excess as a cost keeps the loan’s balance and books it as spending', () async {
      final m = await withLoan(financed: sar(100000));
      expect(m.state.loansToReview.single.excess, sar(6000));
      final before = m.state.book.balanceOf('loan');
      await m.countLoanExcess('loan', 'category.bills');
      expect(m.state.book.balanceOf('loan'), before);
      expect(m.state.loansToReview, isEmpty);
      expect(m.state.loanCheck('loan')!.charges, sar(6000));
      expect(m.state.book.flow(AccountSide.spending, accountIds: {'category.bills'})['SAR'], sar(6000));
    });

    test('an excess only the lender shows is added to the loan as a cost, or as more borrowed', () async {
      final m = await withLoan();
      await m.saveSnapshot(BalanceSnapshot(id: 's', accountId: 'loan', date: DateTime(2026, 3, 1), amount: sar(104750)));
      expect(m.state.loanCheck('loan')!.onlyLender, sar(750));
      await m.excessWasBorrowed('loan');
      expect(m.state.book.balanceOf('loan', asOf: DateTime(2026, 3, 1, 23, 59)), sar(104750));
      expect(m.state.loansToReview, isEmpty);
    });

    test('part of the loan raises the amount financed', () async {
      final m = await withLoan(financed: sar(100000));
      await m.excessWasBorrowed('loan');
      expect(m.state.book.accounts['loan']!.cost, sar(106000));
      expect(m.state.loansToReview, isEmpty);
    });
  });
}
