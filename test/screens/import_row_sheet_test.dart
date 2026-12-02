import 'package:flutter_test/flutter_test.dart';
import 'package:qima/screens/money/import_row_sheet.dart';

void main() {
  String marked(String text, {required String name, required double amount}) =>
      [for (final r in readSpans(text, name: name, amount: amount)) text.substring(r.start, r.end)].join('|');

  test('the amount is found however the bank grouped it', () {
    expect(marked('Purchase of EGP 1,980.00 at CARREFOUR', name: 'CARREFOUR', amount: -1980), '1,980.00|CARREFOUR');
    expect(marked('Paid 1980 EGP', name: '', amount: 1980), '1980');
    expect(marked('Betrag 1.980,00 EUR', name: '', amount: -1980), '1.980,00');
    expect(marked('تم خصم ١٬٩٨٠٫٠٠ جم من بطاقتك', name: '', amount: -1980), '١٬٩٨٠٫٠٠');
  });

  test('the card number and the balance are not taken for the amount', () {
    expect(marked('Card 1016 charged 1,980.00 EGP. Balance 12,500.00', name: '', amount: -1980), '1,980.00');
  });

  test('a name that is not in the message marks nothing', () {
    expect(marked('Paid 50.00 at KUDU', name: 'Kudu Olaya', amount: -50), '50.00');
    expect(marked('Paid 50.00 at KUDU', name: 'kudu', amount: -50), '50.00|KUDU');
    expect(marked('No figures here', name: '', amount: -50), '');
  });
}
