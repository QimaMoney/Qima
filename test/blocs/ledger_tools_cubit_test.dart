import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:qima/blocs/money_cubit.dart';
import 'package:qima/models/book_account.dart';
import 'package:qima/models/book_entry.dart';
import 'package:qima/models/categorizer.dart';
import 'package:qima/models/merchant_rule.dart';
import 'package:qima/models/minor_units.dart';
import 'package:qima/models/money.dart';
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
  });
}
