import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:qima/models/bank_profiles.dart';
import 'package:qima/models/statement_confidence.dart';
import 'package:qima/models/statement_reader.dart';
import 'package:qima/services/ai_assist_provider.dart';
import 'package:qima/services/import/import_inbox.dart';
import 'package:qima/services/import/statement_files.dart';
import 'package:qima/services/text_recognition_service.dart';

/// A made-up bank whose wording is invented for these tests only: real
/// templates come from redacted real messages.
final _testBank = BankProfile(
  id: 'test',
  currency: 'SAR',
  dayFirst: true,
  senderMatch: [RegExp(r'^testbank$')],
  headerMatch: [RegExp(r'test bank')],
  sms: [
    SmsTemplate(RegExp(r'^Your OTP is \d+'), MessageIntent.code),
    SmsTemplate(RegExp(r'will be deducted'), MessageIntent.notice),
    SmsTemplate(
      RegExp(r'^Purchase (?<ccy>SAR) (?<amount>[\d,]+\.\d{2}) at (?<merchant>.+?) card (?<card>\d{4}) on (?<date>\d{2}/\d{2}/\d{4}) \d{2}:\d{2} Bal SAR (?<balance>[\d,]+\.\d{2})$'),
      MessageIntent.purchase,
    ),
    SmsTemplate(RegExp(r'^شراء بمبلغ (?<amount>[\d.]+) ر\.س لدى (?<merchant>\S+)$'), MessageIntent.purchase),
  ],
);

class _Inbox implements ImportInbox {
  final files = <String, List<int>>{};

  @override
  Future<List<int>> bytes(ImportFile file) async => files[file.id]!;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

DocPage _page(List<String> lines) => DocPage([for (var i = 0; i < lines.length; i++) DocToken(lines[i], 0.05, i * 0.05, 0.6, 0.03)]);

void main() {
  final received = DateTime(2026, 12, 4, 9);

  group('the bank a file is from', () {
    test('a statement is from the bank its first page names most; a tie names none', () {
      expect(BankProfiles.forDocument([_page(['The Saudi National Bank', 'Account statement'])])?.id, 'snb');
      // A transfer to another bank names it too.
      expect(BankProfiles.forDocument([_page(['Saudi National Bank', 'AlAhli', 'Transfer to Saudi Awwal Bank'])])?.id, 'snb');
      expect(BankProfiles.forDocument([_page(['Emirates NBD', 'Saudi Awwal Bank'])]), isNull);
      // Transfers to another bank on the page are its rows, not its name.
      expect(
          BankProfiles.forDocument([
            _page(['AlAhli eStatement', '01/11/2026 Transfer to Saudi Awwal Bank 500.00', '02/11/2026 Transfer to Saudi Awwal Bank 300.00'])
          ])?.id,
          'snb');
      expect(BankProfiles.forDocument([_page(['Statement of account'])]), isNull);
      expect(BankProfiles.forDocument([_page(['البنك التجاري الدولي'])])?.id, 'cib_eg');
      expect(BankProfiles.forDocument(const []), isNull);
    });

    test('a message is from the bank its sender is, however the sender is written', () {
      expect(BankProfiles.forSender('Test-Bank', profiles: [_testBank])?.id, 'test');
      expect(BankProfiles.forSender('Other', profiles: [_testBank]), isNull);
      expect(BankProfiles.forSender(null, profiles: [_testBank]), isNull);
    });

    test('no bank\'s wording is written in until a real message backs it', () {
      expect(BankProfiles.all.expand((p) => p.sms), isEmpty);
      expect(BankProfiles.all.map((p) => p.id).toSet(), {'snb', 'enbd', 'sab', 'rajhi', 'cib_eg', 'stc_bank'});
    });
  });

  group('templates', () {
    TemplateRead? read(String text, {String sender = 'TestBank'}) => BankProfiles.readMessage(text, sender: sender, received: received, profiles: [_testBank]);

    test('a purchase gives its amount, merchant, card, date and balance', () {
      final t = read('Purchase SAR 45.50 at TEST CAFE card 1234 on 03/12/2026 14:05 Bal SAR 1,200.00')!;
      final row = t.row!;
      expect(row.date, DateTime(2026, 12, 3));
      expect(row.dateGuessed, isFalse);
      expect(row.amount, -45.5);
      expect(row.currency, 'SAR');
      expect(row.description, 'TEST CAFE');
      expect(row.balance, 1200);
      expect(t.card, '1234');
    });

    test('Arabic-Indic digits, and a message with no date is dated the day it came', () {
      final row = read('شراء بمبلغ ١٢٣٫٤٥ ر.س لدى تست')!.row!;
      expect(row.amount, -123.45);
      expect(row.currency, 'SAR');
      expect(row.description, 'تست');
      expect(row.date, DateTime(2026, 12, 4));
      expect(row.dateGuessed, isTrue);
    });

    test('a code or a payment still to come gives no row', () {
      expect(read('Your OTP is 123456. Do not share.')!.row, isNull);
      expect(read('SAR 500 will be deducted on 05/12')!.row, isNull);
    });

    test('a template\'s date is read the way the rules read one: a month name, a Hijri date', () {
      final bank = BankProfile(id: 'dates', currency: 'SAR', dayFirst: true, senderMatch: [RegExp(r'^datebank$')], sms: [
        SmsTemplate(RegExp(r'^Paid SAR (?<amount>[\d.]+) on (?<date>.+)$'), MessageIntent.purchase),
      ]);
      DateTime? date(String text) => BankProfiles.readMessage(text, sender: 'DateBank', received: received, profiles: [bank])?.row?.date;
      expect(date('Paid SAR 5.00 on 03 Dec'), DateTime(2026, 12, 3));
      expect(date('Paid SAR 5.00 on 03/12/2026'), DateTime(2026, 12, 3));
      expect(date('Paid SAR 5.00 on 12/06/1448'), StatementReader.hijriToGregorian(1448, 6, 12));
    });

    test('a message no template fits, or from another sender, is left to the rules', () {
      expect(read('Something else entirely'), isNull);
      expect(read('Purchase SAR 45.50 at TEST CAFE card 1234 on 03/12/2026 14:05 Bal SAR 1,200.00', sender: 'Other'), isNull);
    });
  });

  group('reading with the bank in mind', () {
    test('a statement whose dates never show their order goes by its bank', () {
      final page = DocPage.fromTable([
        ['Date', 'Description', 'Amount'],
        ['03/04/2026', 'TEST CAFE', '-5.00'],
      ]);
      final monthFirst = StatementReader(received: received)..knownDayFirst = false;
      expect(monthFirst.read([page]).$1.single.date, DateTime(2026, 3, 4));
      expect(StatementReader(received: received).read([page]).$1.single.date, DateTime(2026, 4, 3));
      // A day over 12 shows the order, whatever the bank says.
      final shown = DocPage.fromTable([
        ['Date', 'Description', 'Amount'],
        ['23/04/2026', 'TEST CAFE', '-5.00'],
      ]);
      expect(monthFirst.read([shown]).$1.single.date, DateTime(2026, 4, 23));
    });

    test('a message its bank\'s template reads is sure; one the rules read is not', () async {
      final inbox = _Inbox();
      final files = StatementFiles(recognition: const NoTextRecognition(), inbox: inbox, banks: [_testBank]);
      ImportFile file(String id, String text, String sender) {
        inbox.files[id] = utf8.encode(text);
        return ImportFile(id: id, name: 'Bank message.txt', receivedAt: received, path: '', message: true, sender: sender);
      }

      final templated = await files.read(file('a', 'Purchase SAR 45.50 at TEST CAFE card 1234 on 03/12/2026 14:05 Bal SAR 1,200.00', 'TestBank'), languages: const ['en-US']);
      expect(templated.rows.single.confidence, greaterThanOrEqualTo(StatementConfidence.sure));
      expect(templated.facts.refs.map((r) => r.last4), contains('1234'));

      final generic = await files.read(file('b', 'Purchase of SAR 89.00 at JARIR on 03/12/26', 'Other'), languages: const ['en-US']);
      expect(generic.rows.single.amount, -89);
      expect(generic.rows.single.confidence, lessThan(StatementConfidence.sure));

      final code = await files.read(file('c', 'Your OTP is 123456. Do not share.', 'TestBank'), languages: const ['en-US']);
      expect(code.rows, isEmpty);
    });
  });

  group('the on-device model', () {
    test('each time the import asks, whether it answered is counted', () async {
      ModelUsage.counts.value = (answered: 0, silent: 0);
      addTearDown(() => ModelUsage.counts.value = (answered: 0, silent: 0));
      final inbox = _Inbox();
      final files = StatementFiles(recognition: const NoTextRecognition(), inbox: inbox, assist: () => _QuietModel());
      inbox.files['a'] = utf8.encode('Something happened on your account');
      await files.read(ImportFile(id: 'a', name: 'Bank message.txt', receivedAt: received, path: ''), languages: const ['en-US']);
      expect(ModelUsage.counts.value, (answered: 0, silent: 1));

      // A model turned on that can't be asked says nothing too; one turned
      // off is not counted.
      ModelUsage.counts.value = (answered: 0, silent: 0);
      await StatementFiles(recognition: const NoTextRecognition(), inbox: inbox, assist: () => _GoneModel())
          .read(ImportFile(id: 'a', name: 'Bank message.txt', receivedAt: received, path: ''), languages: const ['en-US']);
      expect(ModelUsage.counts.value, (answered: 0, silent: 1));
      await StatementFiles(recognition: const NoTextRecognition(), inbox: inbox)
          .read(ImportFile(id: 'a', name: 'Bank message.txt', receivedAt: received, path: ''), languages: const ['en-US']);
      expect(ModelUsage.counts.value, (answered: 0, silent: 1));
    });
  });

  group('confidence', () {
    final row = StatementRow(date: received, description: 'TEST CAFE', amount: -5);

    test('backed by a template or by balances that add up, guessed parts take away', () {
      expect(StatementConfidence.of(row), StatementRow.plain);
      expect(StatementConfidence.of(row, template: true), StatementConfidence.sure);
      expect(StatementConfidence.of(row, reconciled: true), StatementConfidence.sure);
      expect(StatementConfidence.of(row, template: true, reconciled: true), 1.0);
      expect(StatementConfidence.of(row.copyWith(signGuessed: true), template: true), lessThan(StatementConfidence.sure));
      expect(StatementConfidence.of(row.copyWith(dateGuessed: true), template: true), lessThan(StatementConfidence.sure));
      expect(StatementConfidence.of(row.copyWith(doubtful: true, signGuessed: true, dateGuessed: true)), 0.0);
    });
  });
}

/// A model the person turned on that the device can't run.
class _GoneModel extends NullAiAssistProvider {}

/// A model that is there but answers nothing.
class _QuietModel extends NullAiAssistProvider {
  @override
  Future<bool> isAvailable() async => true;
}
