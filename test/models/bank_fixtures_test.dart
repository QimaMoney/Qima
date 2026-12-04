import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:qima/models/statement_facts.dart';
import 'package:qima/models/statement_reader.dart';
import 'package:qima/services/import/import_inbox.dart';
import 'package:qima/services/import/statement_files.dart';
import 'package:qima/services/text_recognition_service.dart';

/// Reads every redacted bank sample under `test/fixtures/banks/<bank>/`
/// and holds the reading to what `expected.json` says (see the README
/// there). With no samples yet, there is nothing to check.
void main() {
  final root = Directory('test/fixtures/banks');
  final banks = root.existsSync() ? (root.listSync().whereType<Directory>().toList()..sort((a, b) => a.path.compareTo(b.path))) : <Directory>[];

  test('each bank folder holds messages, statement pages or both, each with its expected.json', () {
    for (final bank in banks) {
      final parts = bank.listSync().map((e) => e.path.split(Platform.pathSeparator).last).where((n) => !n.startsWith('.')).toSet();
      expect(parts.difference({'sms', 'pages', 'README.md'}), isEmpty, reason: bank.path);
      for (final part in parts.intersection({'sms', 'pages'})) {
        expect(File('${bank.path}/$part/expected.json').existsSync(), isTrue, reason: '${bank.path}/$part');
      }
    }
  });

  for (final bank in banks) {
    final name = bank.path.split(Platform.pathSeparator).last;
    final sms = Directory('${bank.path}/sms');
    if (File('${sms.path}/expected.json').existsSync()) {
      test('$name: bank messages read as expected', () async {
        final expected = jsonDecode(File('${sms.path}/expected.json').readAsStringSync()) as Map<String, dynamic>;
        final received = DateTime.parse(expected['received'] as String);
        final sender = expected['sender'] as String?;
        final messages = (expected['messages'] as Map<String, dynamic>);
        final inbox = _Inbox();
        final files = StatementFiles(recognition: const NoTextRecognition(), inbox: inbox);
        var rows = 0, exact = 0, named = 0;
        final wrong = <String>[];
        for (final MapEntry(key: file, value: want) in messages.entries) {
          final read = await files.read(
              ImportFile(id: file, name: 'Bank message.txt', receivedAt: received, path: '${sms.path}/$file', message: true, sender: sender),
              languages: const ['en-US']);
          if (want == null) {
            // A code, a notice or a declined payment: no row at all.
            if (read.rows.isNotEmpty) wrong.add('$file gave a row');
            continue;
          }
          final w = want as Map<String, dynamic>;
          rows++;
          final row = read.rows.length == 1 ? read.rows.single : null;
          if (row == null) {
            wrong.add('$file gave ${read.rows.length} rows');
            continue;
          }
          final card = w['card'] as String?;
          final same = _day(row.date) == w['date'] &&
              (row.amount - (w['amount'] as num)).abs() < 0.005 &&
              row.currency == w['currency'] &&
              (card == null || read.facts.refs.any((r) => r.last4 == card));
          if (same) {
            exact++;
          } else {
            wrong.add('$file: ${_day(row.date)} ${row.amount} ${row.currency}');
          }
          if (StatementReader.normalize(row.description).trim().toLowerCase() == StatementReader.normalize(w['description'] as String? ?? '').trim().toLowerCase()) named++;
        }
        expect(wrong.where((w) => w.endsWith('gave a row')), isEmpty, reason: 'Messages that hold no transaction');
        if (rows > 0) {
          expect(exact / rows, greaterThanOrEqualTo(0.95), reason: wrong.join('\n'));
          expect(named / rows, greaterThanOrEqualTo(0.90), reason: 'Merchant names');
        }
      });
    }

    final pages = Directory('${bank.path}/pages');
    if (File('${pages.path}/expected.json').existsSync()) {
      test('$name: statements add up, with every date and direction read', () {
        final expected = jsonDecode(File('${pages.path}/expected.json').readAsStringSync()) as Map<String, dynamic>;
        final received = DateTime.parse(expected['received'] as String);
        for (final MapEntry(key: file, value: want) in (expected['statements'] as Map<String, dynamic>).entries) {
          final doc = [
            for (final p in jsonDecode(File('${pages.path}/$file').readAsStringSync()) as List)
              DocPage([for (final t in (p as Map)['tokens'] as List) DocToken.fromJson(t as Map)]),
          ];
          // Read as the import reads it, with the bank's profile.
          final read = StatementFiles(recognition: const NoTextRecognition(), inbox: _Inbox()).readByRules(StatementReader(received: received), doc);
          final (rows, facts) = (read.rows, read.facts);
          final w = want as Map<String, dynamic>;
          expect(rows, hasLength(w['rows'] as int), reason: file);
          expect(Reconciliation.of(facts, rows)?.addsUp, isTrue, reason: '$file: opening and rows come to closing');
          expect(rows.where((r) => r.dateGuessed || r.signGuessed), isEmpty, reason: '$file: guessed dates or directions');
        }
      });
    }
  }
}

String _day(DateTime d) => '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

class _Inbox implements ImportInbox {

  @override
  Future<List<int>> bytes(ImportFile file) => File(file.path).readAsBytes();

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
