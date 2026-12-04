import 'message_shape.dart';
import 'statement_reader.dart';

/// What a trailing minus ("3,075.00-") means on a bank's statements.
enum TrailingMinus {
  /// Money in: a card statement marking its refunds and payments.
  credit,

  /// Money out.
  debit,

  /// Decided from the document itself.
  auto,
}

/// One way a bank writes one kind of message, taken from the bank's real
/// messages. The pattern runs on the message as [StatementReader.normalize]
/// gives it (Arabic-Indic digits folded), with named groups: `amount`
/// (required), and any of `ccy`, `merchant`, `card`, `date`, `balance`.
class SmsTemplate {
  final RegExp pattern;

  /// What the message says happened: its direction, and whether it is a
  /// transaction at all (a code or a notice gives no row).
  final MessageIntent intent;

  const SmsTemplate(this.pattern, this.intent);
}

/// What Qima knows for sure about one bank, so its files are read by rule
/// instead of by guess. Only what the bank's own files show goes here:
/// a template exists only once a real (redacted) message backs it.
class BankProfile {
  /// A short id: 'snb', 'enbd', 'sab', 'rajhi', 'cib_eg', 'stc_bank'.
  final String id;

  /// Matched against [senderKey] of a message's sender.
  final List<RegExp> senderMatch;

  /// Words the bank's statements print about itself (its name), in English
  /// and Arabic, matched on the first page in lower case.
  final List<RegExp> headerMatch;

  /// Whether dates in figures put the day first; null when the document
  /// decides.
  final bool? dayFirst;
  final TrailingMinus trailingMinus;

  /// The currency the bank's accounts are usually in.
  final String currency;
  final List<SmsTemplate> sms;

  const BankProfile({
    required this.id,
    required this.currency,
    this.senderMatch = const [],
    this.headerMatch = const [],
    this.dayFirst,
    this.trailingMinus = TrailingMinus.auto,
    this.sms = const [],
  });
}

/// A bank message read by one of its bank's templates.
class TemplateRead {
  final BankProfile profile;

  /// Null when the template says the message holds no transaction (a code,
  /// a notice, a declined payment).
  final StatementRow? row;

  /// The card or account number the message names, last four digits.
  final String? card;

  const TemplateRead(this.profile, this.row, {this.card});
}

/// The banks Qima knows, and reading their files with that knowledge.
///
/// The bank names were checked against the statements in the reader bench.
/// Every bank's statements there write dates day first. No bank's message
/// wording is here yet: templates are added from redacted real messages
/// (see `test/fixtures/banks/`), never written from memory.
abstract final class BankProfiles {
  static final all = <BankProfile>[
    BankProfile(id: 'snb', currency: 'SAR', dayFirst: true, headerMatch: [
      RegExp(r'saudi national bank'),
      RegExp(r'\balahli\b'),
      RegExp(r'البنك الأهلي'),
      RegExp(r'البنك الاهلي'),
    ]),
    BankProfile(id: 'enbd', currency: 'SAR', dayFirst: true, headerMatch: [
      RegExp(r'emirates nbd'),
      RegExp(r'الإمارات دبي الوطني'),
    ]),
    BankProfile(id: 'sab', currency: 'SAR', dayFirst: true, headerMatch: [
      RegExp(r'saudi awwal'),
      RegExp(r'البنك السعودي الأول'),
    ]),
    BankProfile(id: 'rajhi', currency: 'SAR', dayFirst: true, headerMatch: [
      RegExp(r'al ?rajhi'),
      RegExp(r'مصرف الراجحي'),
    ]),
    BankProfile(id: 'cib_eg', currency: 'EGP', dayFirst: true, headerMatch: [
      RegExp(r'commercial international bank'),
      RegExp(r'البنك التجاري الدولي'),
    ]),
    BankProfile(id: 'stc_bank', currency: 'SAR', dayFirst: true, headerMatch: [
      RegExp(r'stc bank'),
    ]),
  ];

  /// The bank that sent a message, by its sender.
  static BankProfile? forSender(String? sender, {List<BankProfile>? profiles}) {
    final key = senderKey(sender);
    if (key.isEmpty) return null;
    return (profiles ?? all).where((p) => p.senderMatch.any((m) => m.hasMatch(key))).firstOrNull;
  }

  /// The bank a statement is from: the one its first page names most. A
  /// statement names other banks too (a transfer to one), so a tie names
  /// none.
  static BankProfile? forDocument(List<DocPage> pages, {List<BankProfile>? profiles}) {
    if (pages.isEmpty) return null;
    final text = StatementReader.normalize(pages.first.tokens.map((t) => t.text).join(' ')).toLowerCase();
    BankProfile? best;
    var top = 0, tie = false;
    for (final p in profiles ?? all) {
      final n = p.headerMatch.fold<int>(0, (s, m) => s + m.allMatches(text).length);
      if (n > top) {
        best = p;
        top = n;
        tie = false;
      } else if (n == top && n > 0) {
        tie = true;
      }
    }
    return tie ? null : best;
  }

  /// [text] read by the first template of its sender's bank that matches
  /// it, or null when none does (the message is then read by the rules).
  /// [received] dates a message that carries no date.
  static TemplateRead? readMessage(String text, {String? sender, required DateTime received, List<BankProfile>? profiles}) {
    final profile = forSender(sender, profiles: profiles);
    if (profile == null || profile.sms.isEmpty) return null;
    final flat = StatementReader.normalize(text).replaceAll(RegExp(r'\s+'), ' ').trim();
    for (final t in profile.sms) {
      final m = t.pattern.firstMatch(flat);
      if (m == null) continue;
      if (!t.intent.transaction) return TemplateRead(profile, null);
      final ccy = _group(m, 'ccy');
      final currency = ccy == null ? profile.currency : StatementReader.currencyOf(ccy) ?? profile.currency;
      final amount = StatementReader.parseNumber(_group(m, 'amount') ?? '', currency: currency);
      if (amount == null || amount == 0 || t.intent.direction == 0) continue;
      final rawDate = _group(m, 'date');
      final date = rawDate == null ? null : _date(rawDate, dayFirst: profile.dayFirst ?? true, received: received);
      final balance = _group(m, 'balance');
      final card = _group(m, 'card')?.replaceAll(RegExp(r'\D'), '');
      return TemplateRead(
        profile,
        StatementRow(
          date: date ?? DateTime(received.year, received.month, received.day),
          dateGuessed: date == null,
          description: _group(m, 'merchant')?.trim() ?? '',
          detail: flat,
          amount: amount.abs() * t.intent.direction,
          currency: currency,
          balance: balance == null ? null : StatementReader.parseNumber(balance, currency: currency),
        ),
        card: card == null || card.length < 4 ? null : card.substring(card.length - 4),
      );
    }
    return null;
  }

  static String? _group(RegExpMatch m, String name) {
    if (!m.groupNames.contains(name)) return null;
    final v = m.namedGroup(name)?.trim();
    return v == null || v.isEmpty ? null : v;
  }

  /// A date in figures ("03/12/2026", "03-12-26", "2026-12-03", "03/12"),
  /// in the bank's order. A year left out is the one that puts the day
  /// nearest before [received].
  static DateTime? _date(String raw, {required bool dayFirst, required DateTime received}) {
    final parts = raw.split(RegExp(r'[-/.]')).map((p) => int.tryParse(p.trim())).toList();
    if (parts.length < 2 || parts.any((p) => p == null)) return null;
    int y, mo, d;
    if (parts.length == 3 && parts[0]! > 31) {
      (y, mo, d) = (parts[0]!, parts[1]!, parts[2]!);
    } else {
      (d, mo) = dayFirst ? (parts[0]!, parts[1]!) : (parts[1]!, parts[0]!);
      if (parts.length == 3) {
        y = parts[2]! < 100 ? 2000 + parts[2]! : parts[2]!;
      } else {
        y = received.year;
        if (DateTime(y, mo, d).isAfter(received.add(const Duration(days: 1)))) y--;
      }
    }
    if (mo < 1 || mo > 12 || d < 1 || d > 31) return null;
    final date = DateTime(y, mo, d);
    return date.month == mo ? date : null;
  }
}
