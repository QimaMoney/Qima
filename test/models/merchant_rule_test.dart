import 'package:flutter_test/flutter_test.dart';
import 'package:qima/models/book.dart';
import 'package:qima/models/book_account.dart';
import 'package:qima/models/book_entry.dart';
import 'package:qima/models/categorizer.dart';
import 'package:qima/models/entry_builder.dart';
import 'package:qima/models/import_plan.dart';
import 'package:qima/models/merchant_rule.dart';
import 'package:qima/models/minor_units.dart';
import 'package:qima/models/money.dart';
import 'package:qima/models/money_settings.dart';
import 'package:qima/models/statement_reader.dart';

final bank = BookAccount(id: 'bank', name: 'Bank', side: AccountSide.own, type: AccountType.debit, currency: 'SAR');
final dining = BookAccount(id: 'dining', name: 'Dining', side: AccountSide.spending, type: AccountType.category);
final rent = BookAccount(id: 'rent', name: 'Rent', side: AccountSide.spending, type: AccountType.category);
final family = BookAccount(id: 'family', name: 'Family', side: AccountSide.spending, type: AccountType.category);
final salary = BookAccount(id: 'salary', name: 'Salary', side: AccountSide.income, type: AccountType.category);
final rates = FXRates(base: 'SAR', rates: const {'SAR': 1}, updatedAt: DateTime.utc(2026, 11, 1));
int sar(num v) => MinorUnits.fromMajor(v, 'SAR');

EntryBuilder builder() {
  var n = 0;
  return EntryBuilder(baseCurrency: 'SAR', rates: rates, newId: () => 'e${++n}');
}

MerchantRule rule(RuleField field, String pattern, {bool? isIn, String? name, String? category, bool? business}) =>
    MerchantRule(id: 'r-$pattern', field: field, pattern: pattern, isIn: isIn, displayName: name, categoryId: category, business: business);

RuleSubject out(String merchant, {String? descriptor, String note = ''}) =>
    RuleSubject(merchant: merchant, descriptor: descriptor ?? merchant, note: note, isIn: false);

void main() {
  group('matching', () {
    test('a merchant name matches whatever the case and punctuation', () {
      final r = rule(RuleField.merchant, 'Onsa Bour');
      expect(r.matches(out('ONSA BOUR LIMITED COMPANY')), isTrue);
      expect(r.matches(out('onsa-bour ltd.')), isTrue);
      expect(r.matches(out('Onsabour')), isFalse, reason: 'whole words only');
      expect(r.matches(out('Bour Onsa')), isFalse);
    });

    test('Arabic matches across hamza, teh marbuta, vowel marks and tatweel', () {
      final r = rule(RuleField.merchant, 'مؤسسة أنس');
      expect(r.matches(out('مؤسسه انس للتجارة')), isTrue);
      expect(r.matches(out('مُؤسَّسة أَنـــس')), isTrue);
      expect(r.matches(out('شركة انس')), isFalse);
    });

    test('Arabic written in presentation forms, as some PDFs store it, folds to letters', () {
      // "مطعم" in Arabic Presentation Forms-B.
      expect(rule(RuleField.descriptor, 'مطعم').matches(out('x', descriptor: '\uFEE3\uFEC4\uFECC\uFEE2 Riyadh')), isTrue);
    });

    test('the bank’s text matches anywhere in it, the merchant only in the name', () {
      final s = RuleSubject(merchant: 'POS PURCHASE', descriptor: 'POS PURCHASE · ONSA BOUR LTD 0091', isIn: false);
      expect(rule(RuleField.descriptor, 'onsa bour').matches(s), isTrue);
      expect(rule(RuleField.merchant, 'onsa bour').matches(s), isFalse);
    });

    test('a transfer’s beneficiary is read after its label, in either language', () {
      final en = RuleSubject(merchant: 'FT26312Q', descriptor: 'FT26312Q · PayeeName Sara Ali', isIn: false);
      final ar = RuleSubject(merchant: 'حوالة', descriptor: 'حوالة صادرة · إلى سارة علي', isIn: false);
      expect(en.beneficiary, 'Sara Ali');
      expect(rule(RuleField.beneficiary, 'sara ali').matches(en), isTrue);
      expect(rule(RuleField.beneficiary, 'ساره علي').matches(ar), isTrue);
      // A label inside a word is not a label.
      expect(const RuleSubject(merchant: 'Toyota', descriptor: 'Toyota service', isIn: false).beneficiary, 'Toyota');
    });

    test('an account suffix matches the end of any number, masked or in Arabic digits', () {
      final r = rule(RuleField.accountSuffix, '7731');
      expect(r.matches(out('Transfer', descriptor: 'Transfer to SA00 **** **** 7731')), isTrue);
      expect(r.matches(out('تحويل', descriptor: 'تحويل إلى حساب ٠٠٩٩٧٧٣١')), isTrue);
      expect(r.matches(out('Transfer', descriptor: 'Transfer to 77310')), isFalse);
      expect(rule(RuleField.accountSuffix, '31').isValid, isFalse, reason: 'two digits match too much');
    });

    test('a note matches the note', () {
      expect(rule(RuleField.note, 'office').matches(out('Jarir', note: 'Printer for the office')), isTrue);
    });

    test('a rule for money out never touches money in', () {
      final r = rule(RuleField.merchant, 'acme', isIn: false);
      expect(r.matches(const RuleSubject(merchant: 'ACME', descriptor: 'ACME', isIn: true)), isFalse);
      expect(r.matches(out('ACME')), isTrue);
    });

    test('the newest rule wins each part; older ones fill the rest', () {
      final o = RuleEngine.outcome([
        rule(RuleField.merchant, 'onsa', name: 'Byzade restaurant'),
        rule(RuleField.merchant, 'onsa bour', name: 'Old name', category: 'dining', business: true),
      ], out('Onsa Bour Limited Company'));
      expect(o, const RuleOutcome(displayName: 'Byzade restaurant', categoryId: 'dining', business: true));
    });

    test('a category that can’t be used that way is skipped', () {
      final o = RuleEngine.outcome([rule(RuleField.merchant, 'acme', category: 'salary')], out('ACME'), usable: (id) => id != 'salary');
      expect(o.categoryId, isNull);
    });
  });

  group('the book', () {
    BookEntry spend(BookAccount category, String merchant, num amount, {String raw = ''}) =>
        builder().spend(bank, category, sar(amount), DateTime(2026, 11, 3), merchant: merchant).copyWith(rawMerchant: raw);

    test('applying an alias keeps the bank’s text, recategorizes and marks business', () {
      final e = spend(rent, 'ONSA BOUR LIMITED COMPANY', 84.5, raw: 'ONSA BOUR LIMITED COMPANY · POS 0091');
      final book = Book([bank, dining, rent, family], [e]);
      final after = RuleEngine.apply(e, book, [rule(RuleField.merchant, 'onsa bour', name: 'Byzade restaurant', category: 'dining', business: true)]);
      expect(after.merchant, 'Byzade restaurant');
      expect(after.rawMerchant, 'ONSA BOUR LIMITED COMPANY · POS 0091');
      expect(Categorizer.categoryOf(after, book)!.id, 'dining');
      expect(after.business, isTrue);
      expect(after.isBalanced, isTrue);
      expect(after.lines.map((l) => l.amount), e.lines.map((l) => l.amount), reason: 'no figure changes');
    });

    test('a typed entry keeps its first name as the original', () {
      final e = spend(rent, 'onsa bour', 10);
      final after = RuleEngine.apply(e, Book([bank, rent], [e]), [rule(RuleField.merchant, 'onsa bour', name: 'Byzade')]);
      expect(after.rawMerchant, 'onsa bour');
      // Applied again it matches on the original and changes nothing.
      expect(RuleEngine.apply(after, Book([bank, rent], [after]), [rule(RuleField.merchant, 'onsa bour', name: 'Byzade')]), after);
    });

    test('a spending rule never moves income', () {
      final pay = builder().income(bank, salary, sar(100), DateTime(2026, 11, 1), merchant: 'ACME');
      final book = Book([bank, dining, salary], [pay]);
      expect(RuleEngine.apply(pay, book, [rule(RuleField.merchant, 'acme', category: 'dining')]), pay);
    });

    test('the preview lists only what would change, newest first', () {
      final a = spend(rent, 'Onsa Bour', 10).copyWith(date: DateTime(2026, 10, 1));
      final b = BookEntry(id: 'b', date: DateTime(2026, 11, 2), template: a.template, baseCurrency: 'SAR', lines: a.lines, merchant: 'Onsa Bour');
      final c = BookEntry(id: 'c', date: DateTime(2026, 11, 5), template: a.template, baseCurrency: 'SAR', lines: a.lines, merchant: 'Panda');
      final book = Book([bank, rent, dining], [a, b, c]);
      final changes = RuleEngine.preview(book, [rule(RuleField.merchant, 'onsa bour', category: 'dining')]);
      expect([for (final x in changes) x.before.id], ['b', a.id]);
      expect(RuleEngine.matching(book, rule(RuleField.merchant, 'onsa bour')).length, 2);
    });

    test('a suggestion uses the merchant’s name words, or a transfer’s payee', () {
      final book = Book([bank, rent], const []);
      final named = spend(rent, 'ONSA BOUR LIMITED COMPANY 0091', 1);
      expect(RuleEngine.suggest(named, book, id: 'x'), const MerchantRule(id: 'x', field: RuleField.merchant, pattern: 'onsa bour', isIn: false));
      final transfer = spend(rent, 'FT26312Q', 1, raw: 'FT26312Q · PayeeName Sara Ali');
      expect(RuleEngine.suggest(transfer, book, id: 'y').field, RuleField.beneficiary);
    });

    test('rules round-trip through the settings', () {
      final s = MoneySettings(merchantRules: [rule(RuleField.accountSuffix, '7731', isIn: true, name: 'Mum', category: 'family', business: false)]);
      expect(MoneySettings.fromJson(s.toJson()), s);
    });

    test('an entry’s business flag, doubts and foreign amount round-trip', () {
      final e = spend(rent, 'x', 1).copyWith(
          business: true, doubts: {EntryDoubt.sign, EntryDoubt.payee}, foreign: const ForeignAmount(amount: 2500, currency: 'USD', billed: 9400));
      expect(BookEntry.fromJson(e.toJson()), e);
      expect(e.foreign!.rate('SAR'), closeTo(3.76, 1e-9));
    });
  });

  group('on import', () {
    final row = StatementRow(date: DateTime(2026, 11, 3), description: 'ONSA BOUR LIMITED COMPANY', detail: 'POS 0091', amount: -84.5);

    test('a rule names, categorizes and flags the row, and the entry keeps the bank’s text', () {
      final book = Book([bank, dining, rent], const []);
      final plan = ImportPlanner.plan(
        files: [('f', [row])],
        account: bank,
        book: book,
        learned: [rule(RuleField.merchant, 'onsa bour', name: 'Byzade restaurant', category: 'dining', business: true)],
      );
      final c = plan.single;
      expect(c.categoryId, 'dining');
      expect(c.source, CategorySource.rule);
      expect(c.alias, 'Byzade restaurant');
      expect(c.business, isTrue);
      final e = ImportPlanner.entryFor(builder: builder(), account: bank, category: dining, row: row, isIn: false, alias: c.alias, business: c.business);
      expect(e.merchant, 'Byzade restaurant');
      expect(e.rawMerchant, 'ONSA BOUR LIMITED COMPANY · POS 0091');
      expect(e.business, isTrue);
    });

    test('a merchant rule wins over a category picked for the merchant key', () {
      final book = Book([bank, dining, rent], const []);
      final plan = ImportPlanner.plan(
        files: [('f', [row])],
        account: bank,
        book: book,
        rules: const {'out:onsa bour': 'rent'},
        learned: [rule(RuleField.descriptor, '0091', category: 'dining')],
      );
      expect(plan.single.categoryId, 'dining');
    });

    test('an unknown merchant is Uncategorized with nothing behind it', () {
      final plan = ImportPlanner.plan(files: [('f', [row])], account: bank, book: Book([bank, dining], const []));
      expect(plan.single.source, CategorySource.none);
    });
  });
}
