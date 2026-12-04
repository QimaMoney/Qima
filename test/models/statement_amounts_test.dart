import 'package:flutter_test/flutter_test.dart';
import 'package:qima/models/statement_reader.dart';

/// Probes for a space between digit groups: a thousands separator in some
/// banks' text ("SAR 50 000.00"), but also just the gap between an amount
/// and the number after it ("50 123").
void main() {
  final received = DateTime(2026, 12, 4);
  StatementReader reader() => StatementReader(received: received);

  List<double> amounts(List<List<String>> table) => [for (final r in reader().read([DocPage.fromTable(table)]).$1) r.amount];

  group('a space between digit groups', () {
    test('is a thousands separator with decimals or a currency beside it', () {
      expect(reader().readMessages('Purchase of SAR 50 000.00 at TEST SHOP on 03/12/26').single.amount, -50000);
      expect(reader().readMessages('Purchase of SAR 1 250 at TEST SHOP on 03/12/26').single.amount, -1250);
      expect(amounts([
        ['Date', 'Description', 'Amount'],
        ['03/12/2026', 'TEST SHOP', '-1 250.00'],
      ]), [-1250]);
    });

    test('never joins an amount to the number after it', () {
      expect(reader().readMessages('Purchase of SAR 45.50 at TEST CAFE 123 on 03/12/26').single.amount, -45.5);
      expect(amounts([
        ['Date', 'Description', 'Amount', 'Ref'],
        ['03/12/2026', 'TEST CAFE', '-50', '123'],
      ]), [-50]);
      expect(amounts([
        ['Date', 'Description', 'Amount'],
        ['03/12/2026', 'TEST CAFE 50 123', '-45.50'],
      ]), [-45.5]);
    });

    test('a balance written with spaces is not the amount', () {
      final row = reader().readMessages('Purchase of SAR 45.50 at TEST CAFE on 03/12/26. Balance SAR 1 200.00').single;
      expect(row.amount, -45.5);
    });
  });
}
