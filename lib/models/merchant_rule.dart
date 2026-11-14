import 'package:equatable/equatable.dart';

import 'book.dart';
import 'book_account.dart';
import 'book_entry.dart';
import 'categorizer.dart';
import 'statement_reader.dart';

/// What part of a transaction a [MerchantRule] looks at.
enum RuleField {
  /// The merchant's name ("Onsa Bour Limited Company").
  merchant,

  /// Any part of the text as the bank wrote it ("POS 4412 ONSA BOUR LTD").
  descriptor,

  /// Who a transfer went to or came from.
  beneficiary,

  /// The last digits of an IBAN, account or card number in the text.
  accountSuffix,

  /// The entry's note.
  note;

  static RuleField fromName(String? name) => RuleField.values.firstWhere((f) => f.name == name, orElse: () => RuleField.merchant);
}

/// The texts of one transaction a rule can match: an entry in the book or
/// a row about to be imported.
class RuleSubject {
  /// The name as it arrived, before any alias.
  final String merchant;

  /// Everything the bank wrote about it.
  final String descriptor;
  final String note;
  final bool isIn;

  const RuleSubject({required this.merchant, required this.descriptor, this.note = '', required this.isIn});

  /// An entry as it arrived: its raw text when it has one (an alias only
  /// changes [BookEntry.merchant]), else its name.
  factory RuleSubject.ofEntry(BookEntry e, {required bool isIn}) {
    final raw = e.rawMerchant.trim();
    final first = raw.split(' · ').first.trim();
    return RuleSubject(merchant: first.isNotEmpty ? first : e.merchant, descriptor: raw.isNotEmpty ? raw : e.merchant, note: e.note, isIn: isIn);
  }

  /// A statement row or bank message about to be imported.
  factory RuleSubject.ofRow(StatementRow r, {bool? isIn}) => RuleSubject(
        merchant: r.description.isNotEmpty ? r.description : r.detail,
        descriptor: [r.description, r.detail].where((s) => s.isNotEmpty).join(' · '),
        isIn: isIn ?? r.isIn,
      );

  // Field labels banks put before the person paid ("PayeeName", "إلى").
  static final _payee = RegExp(
    r'(?<![\p{L}\p{N}])(?:payee\s*name|beneficiary(?:\s*name)?|benef|to|ifo|من|إلى|الى|لصالح|اسم المستفيد|المستفيد|bénéficiaire|beneficiario)(?:\s*[:\-]\s*|\s+)(\S[^·|]{1,60})',
    caseSensitive: false,
    unicode: true,
  );

  /// The name after a payee label ("المستفيد: أحمد علي SA03…" gives
  /// "أحمد علي"), up to the first figure; empty when there is no label.
  String get payee {
    final m = _payee.firstMatch(descriptor);
    final found = m?[1]?.trim() ?? '';
    final words = <String>[];
    for (final w in found.split(RegExp(r'\s+'))) {
      if (RegExp(r'[\d٠-٩*]').hasMatch(w)) break;
      words.add(w);
    }
    return words.join(' ').trim();
  }

  /// Who a transfer was with: the words after a payee label, else the name.
  String get beneficiary {
    final m = _payee.firstMatch(descriptor);
    final found = m?[1]?.trim() ?? '';
    return found.isNotEmpty ? found : merchant;
  }

  /// Every run of digits in the text, masks taken out ("SA03 **** 1234",
  /// "٤٤١٢").
  List<String> get digitRuns => [
        for (final m in RegExp(r'\d+').allMatches(StatementReader.normalize('$descriptor $note'))) m[0]!,
      ];
}

/// What the person taught Qima about a merchant: when a transaction
/// matches, show it under another name, book it to a category, and mark it
/// personal or business. Applied on import and, after a preview, to what
/// is already in the book. The original text stays on the entry.
class MerchantRule extends Equatable {
  final String id;
  final RuleField field;

  /// As the person wrote it (or as Qima offered it); compared folded, see
  /// [MerchantRule.fold].
  final String pattern;

  /// Money in only, money out only, or either when null.
  final bool? isIn;

  /// The name to show instead ("Byzade restaurant").
  final String? displayName;
  final String? categoryId;

  /// True for business, false for personal, null to leave it.
  final bool? business;

  const MerchantRule({
    required this.id,
    required this.field,
    required this.pattern,
    this.isIn,
    this.displayName,
    this.categoryId,
    this.business,
  });

  /// Sets nothing: not worth keeping.
  bool get isEmpty => (displayName == null || displayName!.trim().isEmpty) && categoryId == null && business == null;

  /// Whether the rule can match anything at all.
  bool get isValid => field == RuleField.accountSuffix ? _digits(pattern).length >= 3 : fold(pattern).length >= 2;

  bool matches(RuleSubject s) {
    if (isIn != null && isIn != s.isIn) return false;
    if (!isValid) return false;
    if (field == RuleField.accountSuffix) {
      final want = _digits(pattern);
      return s.digitRuns.any((run) => run.endsWith(want));
    }
    final text = switch (field) {
      RuleField.merchant => s.merchant,
      RuleField.descriptor => s.descriptor,
      RuleField.beneficiary => s.beneficiary,
      RuleField.note => s.note,
      RuleField.accountSuffix => '',
    };
    return ' ${fold(text)} '.contains(' ${fold(pattern)} ');
  }

  MerchantRule copyWith({RuleField? field, String? pattern, bool? isIn, bool clearIsIn = false, String? displayName, bool clearName = false, String? categoryId, bool clearCategory = false, bool? business, bool clearBusiness = false}) =>
      MerchantRule(
        id: id,
        field: field ?? this.field,
        pattern: pattern ?? this.pattern,
        isIn: clearIsIn ? null : (isIn ?? this.isIn),
        displayName: clearName ? null : (displayName ?? this.displayName),
        categoryId: clearCategory ? null : (categoryId ?? this.categoryId),
        business: clearBusiness ? null : (business ?? this.business),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'field': field.name,
        'pattern': pattern,
        if (isIn != null) 'isIn': isIn,
        if (displayName != null) 'name': displayName,
        if (categoryId != null) 'category': categoryId,
        if (business != null) 'business': business,
      };

  static MerchantRule? fromJson(Object? json) {
    if (json is! Map) return null;
    final id = json['id'], pattern = json['pattern'];
    if (id is! String || pattern is! String) return null;
    return MerchantRule(
      id: id,
      field: RuleField.fromName(json['field'] as String?),
      pattern: pattern,
      isIn: json['isIn'] as bool?,
      displayName: json['name'] as String?,
      categoryId: json['category'] as String?,
      business: json['business'] as bool?,
    );
  }

  static String _digits(String s) => StatementReader.normalize(s).replaceAll(RegExp(r'\D'), '');

  /// Text reduced for matching in Arabic and English alike: Arabic
  /// presentation forms and digits folded, vowel marks and tatweel dropped,
  /// the alef, yeh and teh marbuta spellings made one, lower case, and
  /// every run of punctuation one space. "أُنسة بور ـ LTD." and "انسه بور
  /// ltd" fold the same.
  static String fold(String text) {
    var s = StatementReader.normalize(text).toLowerCase();
    s = s.replaceAll(RegExp('[ً-ْٰـ]'), '');
    s = s.replaceAll(RegExp('[أإآٱ]'), 'ا').replaceAll('ى', 'ي').replaceAll('ة', 'ه').replaceAll('ؤ', 'و').replaceAll('ئ', 'ي');
    s = s.replaceAll(RegExp(r'[^\p{L}\p{N}]+', unicode: true), ' ');
    return s.trim();
  }

  @override
  List<Object?> get props => [id, field, pattern, isIn, displayName, categoryId, business];
}

/// What the rules say about one transaction; each part from the first
/// rule (newest first) that sets it.
class RuleOutcome extends Equatable {
  final String? displayName;
  final String? categoryId;
  final bool? business;

  const RuleOutcome({this.displayName, this.categoryId, this.business});

  bool get isEmpty => displayName == null && categoryId == null && business == null;

  @override
  List<Object?> get props => [displayName, categoryId, business];
}

/// One entry a rule would change, as the preview shows it.
class RuleChange {
  final BookEntry before;
  final BookEntry after;

  const RuleChange(this.before, this.after);
}

/// Applies the person's rules.
class RuleEngine {
  RuleEngine._();

  /// The rules' outcome for [s]. [usable] says whether a category may be
  /// used for money going this way (a spending category for money out);
  /// a rule naming one that can't is skipped for its category only.
  static RuleOutcome outcome(List<MerchantRule> rules, RuleSubject s, {bool Function(String categoryId)? usable}) {
    String? name, category;
    bool? business;
    for (final r in rules) {
      if (!r.matches(s)) continue;
      final n = r.displayName?.trim();
      if (name == null && n != null && n.isNotEmpty) name = n;
      if (category == null && r.categoryId != null && (usable?.call(r.categoryId!) ?? true)) category = r.categoryId;
      business ??= r.business;
      if (name != null && category != null && business != null) break;
    }
    return RuleOutcome(displayName: name, categoryId: category, business: business);
  }

  /// Whether [e] is money coming in, by its category or, without one, by
  /// the account it touched.
  static bool entryIsIn(BookEntry e, Book book) {
    final category = Categorizer.categoryOf(e, book);
    if (category != null) return category.side == AccountSide.income || e.template == EntryTemplate.refund;
    // A positive line raises what is owned and lowers what is owed: money in.
    for (final l in e.lines) {
      if (book.accounts[l.accountId]?.side.onBalanceSheet ?? false) return l.amount > 0;
    }
    return false;
  }

  /// [e] with the rules' outcome in: the alias as its name (the text it
  /// arrived as kept in [BookEntry.rawMerchant]), the category in place of
  /// its current one when that is the same kind, and the business flag.
  static BookEntry apply(BookEntry e, Book book, List<MerchantRule> rules) {
    if (!e.counts || e.template == EntryTemplate.opening) return e;
    final isIn = entryIsIn(e, book);
    final current = Categorizer.categoryOf(e, book);
    final o = outcome(rules, RuleSubject.ofEntry(e, isIn: isIn), usable: (id) {
      final c = book.accounts[id];
      return c != null && current != null && c.type == AccountType.category && !c.archived && c.side == current.side;
    });
    if (o.isEmpty) return e;
    var out = e;
    if (o.displayName != null && o.displayName != e.merchant) {
      out = out.copyWith(merchant: o.displayName, rawMerchant: e.rawMerchant.isEmpty ? e.merchant : e.rawMerchant);
    }
    if (o.categoryId != null && current != null && current.id != o.categoryId) out = Categorizer.recategorized(out, book, o.categoryId!);
    if (o.business != null && o.business != e.business) out = out.copyWith(business: o.business);
    return out;
  }

  /// The entries in the book [rule] matches, whatever it would change.
  static List<BookEntry> matching(Book book, MerchantRule rule) => [
        for (final e in book.entries)
          if (e.counts && e.template != EntryTemplate.opening && rule.matches(RuleSubject.ofEntry(e, isIn: entryIsIn(e, book)))) e,
      ];

  /// The entries [rules] would change, newest first.
  static List<RuleChange> preview(Book book, List<MerchantRule> rules) {
    final sorted = [...book.entries]..sort((a, b) => b.date.compareTo(a.date));
    return [
      for (final e in sorted)
        if (apply(e, book, rules) case final after when after != e) RuleChange(e, after),
    ];
  }

  /// A first rule for [e], offered after the person renamed or
  /// recategorized it: its merchant when it has one that names someone,
  /// else who a transfer went to, else the bank's text.
  static MerchantRule suggest(BookEntry e, Book book, {required String id}) => suggestFor(RuleSubject.ofEntry(e, isIn: entryIsIn(e, book)), id: id);

  /// [suggest] for a transaction not in the book yet (a row on the review).
  static MerchantRule suggestFor(RuleSubject s, {required String id}) {
    // The words that name someone, without codes and labels, so the next
    // transaction from them (with another reference) matches too.
    final merchant = Categorizer.merchantKey(s.merchant);
    final beneficiary = Categorizer.merchantKey(s.beneficiary);
    // A transfer that names no one but an account: its last four digits.
    final numbers = [for (final run in s.digitRuns) if (run.length >= 6) run];
    final (field, pattern) = merchant.isNotEmpty
        ? (RuleField.merchant, merchant)
        : beneficiary.isNotEmpty
            ? (RuleField.beneficiary, beneficiary)
            : numbers.isNotEmpty
                ? (RuleField.accountSuffix, numbers.last.substring(numbers.last.length - 4))
                : (RuleField.descriptor, s.descriptor.trim());
    return MerchantRule(id: id, field: field, pattern: pattern, isIn: s.isIn);
  }
}
