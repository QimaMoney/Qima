import 'package:flutter_test/flutter_test.dart';
import 'package:qima/models/statement_facts.dart';
import 'package:qima/models/statement_reader.dart';

List<DocToken> line(double y, List<(String, double, double)> cells, {double h = 0.014}) => [for (final (t, x, w) in cells) DocToken(t, x, y, w, h)];

void main() {
  final reader = StatementReader(received: DateTime(2026, 11, 20));

  List<DocToken> header(double y) => line(y, [('Transaction Date', 0.08, 0.12), ('Posting Date', 0.24, 0.1), ('Transaction Details', 0.40, 0.2), ('Amount', 0.86, 0.08)]);
  List<DocToken> row(double y, String day, String posted, String name, String amount) =>
      line(y, [(day, 0.08, 0.05), (posted, 0.24, 0.05), (name, 0.40, 0.2), (amount, 0.87, 0.06)]);
  // What a card prints under its table: the due date, the minimum payment,
  // what is overdue and what to pay, with no words beside them.
  List<DocToken> footer(double y, String due, String minimum) =>
      line(y, [(due, 0.14, 0.17), ('${minimum}0', 0.31, 0.2), ('0.00', 0.50, 0.17), (minimum, 0.68, 0.17)]);

  group('several statements in one file, each on pages of its own', () {
    // Two months of a card, one page each: the second page starts with the
    // bank's address, at the height the first page's footer sits.
    final pages = [
      DocPage([
        ...line(0.05, [('Total Amount Due', 0.08, 0.2), ('1,250.00', 0.40, 0.1)]),
        ...header(0.10),
        ...line(0.13, [('Jan-26', 0.08, 0.06), ('OPENING BALANCE', 0.40, 0.2), ('1,000.00', 0.86, 0.08)]),
        ...row(0.16, '03-01', '04-01', 'CORNER BOOKSHOP', '150.00'),
        ...row(0.19, '09-01', '10-01', 'CITY PHARMACY', '100.00'),
        ...line(0.22, [('Jan-26', 0.08, 0.06), ('CLOSING BALANCE', 0.40, 0.2), ('1,250.00', 0.86, 0.08)]),
        ...footer(0.30, '2026-02-05', '62.50'),
      ]),
      DocPage([
        ...line(0.02, [('Statement of Account', 0.08, 0.3)]),
        ...line(0.29, [('For any inquiries please call', 0.08, 0.3), ('19555', 0.86, 0.08)]),
        ...line(0.318, [('or visit our web site www.bank.example', 0.08, 0.4)]),
        ...line(0.36, [('Total Amount Due', 0.08, 0.2), ('1,330.00', 0.40, 0.1)]),
        ...header(0.40),
        ...line(0.43, [('Feb-26', 0.08, 0.06), ('OPENING BALANCE', 0.40, 0.2), ('1,250.00', 0.86, 0.08)]),
        ...row(0.46, '11-01', '12-01', 'CORNER BOOKSHOP', '80.00'),
        ...line(0.49, [('Feb-26', 0.08, 0.06), ('CLOSING BALANCE', 0.40, 0.2), ('1,330.00', 0.86, 0.08)]),
        ...footer(0.57, '2026-03-05', '66.50'),
      ]),
    ];

    test('a footer line never takes its name from the top of the next page', () {
      final (rows, _) = reader.read(pages);
      final footers = rows.where((r) => r.amount.abs() == 62.5 || r.amount.abs() == 66.5).toList();
      expect(footers, isNotEmpty);
      expect(footers.map((r) => r.description), everyElement(isEmpty));
      expect(footers.map((r) => r.doubtful), everyElement(isTrue));
    });

    test('the rows left ticked come to the last closing balance', () {
      final (rows, facts) = reader.read(pages);
      final kept = rows.where((r) => !r.doubtful).toList();
      expect(kept.map((r) => r.amount.abs()), [150, 100, 80]);
      expect(facts.opening, 1000);
      expect(facts.closing, 1330);
      expect(Reconciliation.of(facts, kept)?.addsUp, isTrue);
    });
  });

  test('a closing balance at the top of a page with no column names still ends the table above it', () {
    final (rows, facts) = reader.read([
      DocPage([
        ...header(0.10),
        ...line(0.13, [('Mar-26', 0.08, 0.06), ('OPENING BALANCE', 0.40, 0.2), ('500.00', 0.86, 0.08)]),
        ...row(0.16, '03-03', '04-03', 'CORNER BOOKSHOP', '150.00'),
        ...row(0.19, '09-03', '10-03', 'CITY PHARMACY', '100.00'),
        ...row(0.22, '12-03', '13-03', 'GREEN GROCER', '40.00'),
      ]),
      DocPage([
        ...line(0.03, [('Mar-26', 0.08, 0.06), ('CLOSING BALANCE', 0.40, 0.2), ('790.00', 0.86, 0.08)]),
        ...footer(0.11, '2026-04-05', '39.50'),
        ...line(0.20, [('For card terms and conditions please visit our web site', 0.08, 0.6)]),
      ]),
    ]);
    final kept = rows.where((r) => !r.doubtful).toList();
    expect(kept.map((r) => r.amount.abs()), [150, 100, 40]);
    expect(rows.where((r) => r.doubtful).map((r) => r.amount.abs()), everyElement(39.5));
    expect(Reconciliation.of(facts, kept)?.addsUp, isTrue);
  });

  test('a balance in the box above a page’s own column names does not end the table', () {
    // The box at the top of the second page repeats the closing balance;
    // the rows under that page's column names are still transactions.
    final (rows, _) = reader.read([
      DocPage([
        ...header(0.10),
        ...line(0.13, [('Mar-26', 0.08, 0.06), ('OPENING BALANCE', 0.40, 0.2), ('500.00', 0.86, 0.08)]),
        ...row(0.16, '03-03', '04-03', 'CORNER BOOKSHOP', '150.00'),
        ...row(0.19, '09-03', '10-03', 'CITY PHARMACY', '100.00'),
      ]),
      DocPage([
        ...line(0.03, [('Closing balance', 0.08, 0.2), ('790.00', 0.40, 0.1)]),
        ...header(0.10),
        ...row(0.13, '12-03', '13-03', 'GREEN GROCER', '40.00'),
        ...line(0.16, [('14-03', 0.08, 0.05), ('15-03', 0.24, 0.05), ('25.00', 0.87, 0.06)]),
      ]),
    ]);
    expect(rows.where((r) => r.doubtful), isEmpty);
    expect(rows.map((r) => r.amount.abs()), [150, 100, 40, 25]);
  });

  group('a screenshot of a thread of messages, cut off by the top of the screen', () {
    test('the end of the cut-off bubble is not a row: its time is no amount', () {
      // "at 16:40 15/11" with the colon read as a point, then what is left.
      final (rows, _) = reader.read([
        DocPage([
          ...line(0.025, [('5:57', 0.14, 0.09), ('59', 0.84, 0.07)]),
          ...line(0.075, [('<', 0.07, 0.03), ('16.40 15/11', 0.24, 0.19)]),
          ...line(0.098, [('المتبقي 302.15', 0.18, 0.24)]),
          ...line(0.13, [('Bank Name ›', 0.39, 0.23)]),
          ...line(0.157, [('POS-شراء', 0.4, 0.16)]),
          ...line(0.18, [('SAR 37.00-', 0.36, 0.2)]),
          ...line(0.205, [('Lemon Mart من', 0.3, 0.27)]),
          ...line(0.23, [('في 10:20 18/11/26', 0.25, 0.31)]),
          ...line(0.255, [('9510.39', 0.07, 0.08), ('الصرف المتبقي', 0.34, 0.23)]),
          ...line(0.32, [('Yesterday 8:40 PM', 0.38, 0.24)], h: 0.013),
          ...line(0.36, [('POS-شراء', 0.4, 0.16)]),
          ...line(0.385, [('SAR 24.75-', 0.36, 0.2)]),
          ...line(0.41, [('Garden Cafe من', 0.3, 0.27)]),
          ...line(0.435, [('في 20:39 20/11/26', 0.25, 0.31)]),
        ]),
      ]);
      expect(rows.map((r) => r.amount), [-37, -24.75]);
      expect(rows.any((r) => r.signGuessed || r.dateGuessed), isFalse);
    });

    test('the same when the cut-off bubble runs into the first whole one', () {
      final (rows, _) = reader.read([
        DocPage([
          ...line(0.025, [('5:57', 0.14, 0.09), ('59', 0.84, 0.07)]),
          ...line(0.075, [('<', 0.07, 0.03), ('16.40 15/11', 0.24, 0.19)]),
          ...line(0.098, [('المتبقي 302.15', 0.18, 0.24)]),
          ...line(0.121, [('Bank Name ›', 0.39, 0.23)]),
          ...line(0.144, [('POS-شراء', 0.4, 0.16)]),
          ...line(0.167, [('SAR 37.00-', 0.36, 0.2)]),
          ...line(0.190, [('Lemon Mart من', 0.3, 0.27)]),
          ...line(0.213, [('في 10:20 18/11/26', 0.25, 0.31)]),
          ...line(0.236, [('9510.39', 0.07, 0.08), ('الصرف المتبقي', 0.34, 0.23)]),
          ...line(0.32, [('Yesterday 8:40 PM', 0.38, 0.24)], h: 0.013),
          ...line(0.36, [('POS-شراء', 0.4, 0.16)]),
          ...line(0.385, [('SAR 24.75-', 0.36, 0.2)]),
          ...line(0.41, [('Garden Cafe من', 0.3, 0.27)]),
          ...line(0.435, [('في 20:39 20/11/26', 0.25, 0.31)]),
        ]),
      ]);
      expect(rows.map((r) => r.amount), [-37, -24.75]);
    });

    test('a cut-off message that still shows its amount is kept, and never named by the clock or the battery level', () {
      final (rows, _) = reader.read([
        DocPage([
          ...line(0.025, [('6:04', 0.14, 0.09), ('58', 0.84, 0.07)]),
          ...line(0.070, [('SAR 38.00', 0.09, 0.2)]),
          ...line(0.095, [('In: RIVERSIDE*', 0.09, 0.3)]),
          ...line(0.120, [('Remaining limit SAR 2,490.40', 0.09, 0.5)]),
          ...line(0.145, [('On: 2026-11-03 20:36:46', 0.09, 0.45)]),
          ...line(0.21, [('Wed, 4 Nov at 2:54 PM', 0.36, 0.28)], h: 0.013),
          ...line(0.25, [('POS Purchase (Apple Pay)', 0.09, 0.45)]),
          ...line(0.275, [('Card: Visa card XX1234', 0.09, 0.4)]),
          ...line(0.30, [('Amount: SAR 45.90', 0.09, 0.35)]),
          ...line(0.325, [('Merchant: Corner Bakery', 0.09, 0.45)]),
          ...line(0.35, [('Remaining limit SAR 2,444.50', 0.09, 0.5)]),
          ...line(0.375, [('On: 2026-11-04 14:54:05', 0.09, 0.45)]),
        ]),
      ]);
      expect(rows.map((r) => r.amount.abs()), [38, 45.9]);
      expect(rows.first.description, isNot(contains('58')));
      expect(rows.last.description, 'Corner Bakery');
    });
  });
}
