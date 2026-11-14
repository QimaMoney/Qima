import 'package:flutter_test/flutter_test.dart';
import 'package:qima/models/book.dart';
import 'package:qima/models/book_account.dart';
import 'package:qima/models/book_entry.dart';
import 'package:qima/models/default_categories.dart';
import 'package:qima/models/entry_builder.dart';
import 'package:qima/models/import_plan.dart';
import 'package:qima/models/minor_units.dart';
import 'package:qima/models/money.dart';
import 'package:qima/models/statement_reader.dart';
import 'package:qima/services/import/statement_files.dart';

List<DocToken> line(double y, List<(String, double, double)> cells, {double h = 0.012}) => [for (final (t, x, w) in cells) DocToken(t, x, y, w, h)];

void main() {
  final reader = StatementReader(received: DateTime(2026, 11, 20));

  // A clean statement table, as a PDF's own text or as its picture.
  final clean = [
    ...line(0.10, [('Date', 0.05, 0.08), ('Description', 0.18, 0.2), ('Debit', 0.55, 0.08), ('Credit', 0.68, 0.08), ('Balance', 0.82, 0.1)]),
    ...line(0.13, [('Opening balance', 0.18, 0.2), ('22,020.35', 0.82, 0.1)]),
    ...line(0.16, [('01/11/2026', 0.05, 0.1), ('SALARY NOV', 0.18, 0.2), ('18,000.00', 0.68, 0.1), ('40,020.35', 0.82, 0.1)]),
    ...line(0.19, [('03/11/2026', 0.05, 0.1), ('PANDA RIYADH', 0.18, 0.2), ('642.10', 0.55, 0.08), ('39,378.25', 0.82, 0.1)]),
    ...line(0.23, [('04/11/2026', 0.05, 0.1), ('STC BILL', 0.18, 0.2), ('300', 0.55, 0.08), ('39,078.25', 0.82, 0.1)]),
  ];
  // The same page's text with labels laid over values: figures run into
  // letters and the table falls apart.
  final jumbled = [
    ...line(0.10, [('Dﺎate Desﻘcription', 0.05, 0.4), ('Debﻕit Credit Bﻞalance', 0.55, 0.4)]),
    ...line(0.16, [('01/11/2026 SALﺎARY 18,0ﻘ00.00', 0.05, 0.9)]),
    ...line(0.19, [('03/11/2026 PANﻕDA 64ﺎ2.10 39,3ﻞ78.25', 0.05, 0.9)]),
  ];

  group('a PDF read two ways', () {
    test('the picture wins when the page’s own text reads worse', () {
      final (picked, rows, _) = StatementFiles.best(reader, [DocPage(jumbled, recognized: clean)]);
      expect(picked.single.tokens, clean);
      expect(rows, hasLength(3));
    });

    test('a clean text layer is never thrown away for a worse or equal picture', () {
      expect(StatementFiles.best(reader, [DocPage(clean, recognized: jumbled)]).$1.single.tokens, clean);
      final tie = StatementFiles.best(reader, [DocPage(clean, recognized: [...clean])]);
      expect(identical(tie.$1.single.tokens, clean), isTrue);
    });

    test('pages read only one way are kept as they are', () {
      final pages = [DocPage(clean)];
      expect(identical(StatementFiles.best(reader, pages).$1, pages), isTrue);
    });

    test('a statement that adds up beats more rows that don’t', () {
      final (rows, facts) = reader.read([DocPage(clean)]);
      final extra = [...rows, StatementRow(date: DateTime(2026, 11, 5), description: 'NOISE', amount: -1)];
      expect(StatementFiles.score(rows, facts), greaterThan(StatementFiles.score(extra, facts)));
    });
  });

  group('foreign currency charges', () {
    final purchase = StatementRow(date: DateTime(2026, 11, 3), description: 'AMAZON US', amount: -375, foreignAmount: 100, foreignCurrency: 'USD');
    test('the bank’s fee row is folded into the charge before it; the total stays', () {
      final rows = StatementReader.withFxFees([
        purchase,
        StatementRow(date: DateTime(2026, 11, 4), description: 'FOREIGN TRANSACTION FEE', amount: -9.38),
        StatementRow(date: DateTime(2026, 11, 5), description: 'PANDA', amount: -50),
      ]);
      expect(rows, hasLength(2));
      expect(rows.first.amount, closeTo(-384.38, 1e-9));
      expect(rows.first.fxFee, closeTo(9.38, 1e-9));
      expect(rows.first.foreignAmount, 100);
    });

    test('Arabic, French and Spanish fee rows are found; one with no foreign charge stays', () {
      for (final name in ['رسوم معاملات دولية', 'Frais de change', 'Comisión por divisa']) {
        final rows = StatementReader.withFxFees([purchase, StatementRow(date: DateTime(2026, 11, 3), description: name, amount: -9.38)]);
        expect(rows.single.fxFee, closeTo(9.38, 1e-9), reason: name);
      }
      final alone = StatementReader.withFxFees([StatementRow(date: DateTime(2026, 11, 3), description: 'International fee', amount: -5)]);
      expect(alone.single.fxFee, isNull);
    });

    test('the entry keeps the foreign amount, the billed amount and the fee as its own line', () {
      final card = BookAccount(id: 'card', name: 'Card', side: AccountSide.owe, type: AccountType.credit, currency: 'SAR');
      final shopping = Book(DefaultCategories.all, const []).accounts['category.shopping']!;
      final b = EntryBuilder(baseCurrency: 'SAR', rates: FXRates(base: 'SAR', rates: const {'SAR': 1, 'USD': 0.2667}, updatedAt: DateTime.utc(2026, 11, 1)), newId: () => 'e');
      final row = StatementReader.withFxFees([purchase, StatementRow(date: DateTime(2026, 11, 3), description: 'FX fee', amount: -9.38)]).single;
      final e = ImportPlanner.entryFor(builder: b, account: card, category: shopping, row: row, isIn: false);
      int sar(num v) => MinorUnits.fromMajor(v, 'SAR');
      expect({for (final l in e.lines) l.accountId: l.amount}, {'category.shopping': sar(375), SystemAccount.interestAndFees.id: sar(9.38), 'card': -sar(384.38)});
      expect(e.foreign, ForeignAmount(amount: MinorUnits.fromMajor(100, 'USD'), currency: 'USD', billed: sar(375)));
      expect(e.foreign!.rate('SAR'), closeTo(3.75, 1e-9));
      expect(e.template, EntryTemplate.spend);
    });
  });

  test('a transfer with an Arabic payee field goes by that name and asks nothing about it', () {
    final bank = BookAccount(id: 'bank', name: 'Bank', side: AccountSide.own, type: AccountType.debit, currency: 'SAR');
    final other = Book(DefaultCategories.all, const []).accounts['category.other']!;
    final b = EntryBuilder(baseCurrency: 'SAR', rates: FXRates(base: 'SAR', rates: const {'SAR': 1}, updatedAt: DateTime.utc(2026, 11, 1)), newId: () => 'e');
    final row = StatementRow(date: DateTime(2026, 11, 3), description: '', detail: 'المستفيد: سالم ناصر SA03 8000 0000 6080 1016 7519', amount: -250);
    final e = ImportPlanner.entryFor(builder: b, account: bank, category: other, row: row, isIn: false);
    expect(e.merchant, 'سالم ناصر');
    expect(ImportPlanner.doubtsOf(row, betweenOwnAccounts: false), isNot(contains(EntryDoubt.payee)));
  });
}
