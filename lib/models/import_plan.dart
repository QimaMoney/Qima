import 'package:equatable/equatable.dart';

import 'book.dart';
import 'book_account.dart';
import 'book_entry.dart';
import 'categorizer.dart';
import 'default_categories.dart';
import 'entry_builder.dart';
import 'merchant_rule.dart';
import 'message_shape.dart';
import 'minor_units.dart';
import 'statement_confidence.dart';
import 'statement_facts.dart';
import 'statement_reader.dart';

/// Why a row starts unticked on the review screen.
enum ImportFlag {
  /// The book already has this transaction: the same amount, the same way,
  /// on this account within two days, or within [ImportPlanner.matchDays]
  /// when one side is told and the other billed, from the same merchant
  /// (or one with no merchant, such as a transfer).
  inBook,

  /// The book has an entry that may be this one, for the person to decide:
  /// the same amount from a different merchant, or a charge in another
  /// currency whose amount is only close (the rate moved before it posted).
  maybeInBook,

  /// The same transaction is in another file of this batch: an overlapping
  /// screenshot, or a bank message next to the statement that has it.
  repeated,

  /// Another of the person's accounts has this transaction from the same
  /// merchant, told there by a message and billed here by the statement
  /// (or the other way round): a message that went to the wrong account.
  inOtherAccount,

  /// Written in another currency than the account's.
  otherCurrency,

  /// The on-device model reads the line as the bank's own text (a balance,
  /// the account number), not a transaction.
  notTransaction,
}

/// The balance a statement ends at, for bringing the account to it.
class StatementBalance extends Equatable {
  /// As people read it, in the account's currency.
  final double closing;
  final DateTime date;

  const StatementBalance(this.closing, this.date);

  @override
  List<Object?> get props => [closing, date];
}

/// One file of an import, as [ImportPlanner.accountsFor] needs it.
typedef ImportSource = ({String id, bool message, String? sender, List<StatementRow> rows, StatementFacts facts});

/// One row on the review screen, with what Qima suggests for it.
class ImportCandidate extends Equatable {
  /// `fileId:index`, stable while the batch is reviewed.
  final String key;
  final String fileId;
  final StatementRow row;
  final ImportFlag? flag;
  final String categoryId;

  /// The entry already in the book that [flag] ([ImportFlag.inBook],
  /// [ImportFlag.maybeInBook] or [ImportFlag.inOtherAccount]) is about.
  final BookEntry? match;

  /// The account [match] is on, for [ImportFlag.inOtherAccount].
  final String? otherAccountId;

  /// [match] is a charge in another currency whose amount is only close
  /// to the row's, for [ImportFlag.maybeInBook].
  final bool closeAmount;

  /// Where [categoryId] came from: a guess with [CategorySource.none] goes
  /// to Ask me.
  final CategorySource source;

  /// The name the person's rules give the merchant, shown instead of the
  /// bank's text (which the entry keeps).
  final String? alias;

  /// Business or personal, when a rule says.
  final bool? business;

  const ImportCandidate(
      {required this.key,
      required this.fileId,
      required this.row,
      required this.categoryId,
      this.flag,
      this.match,
      this.otherAccountId,
      this.closeAmount = false,
      this.source = CategorySource.keyword,
      this.alias,
      this.business});

  /// The row's place in its file.
  int get index => int.parse(key.substring(fileId.length + 1));

  bool get suggested => flag == null;

  @override
  List<Object?> get props => [key, fileId, row, flag, categoryId, match?.id, otherAccountId, closeAmount, source, alias, business];
}

/// Plans a batch of statement rows against the book: which account they
/// belong to, which ones look like duplicates, and a category for each.
class ImportPlanner {
  ImportPlanner._();

  /// Accounts a statement can be from: money, cards and loans the person
  /// keeps (a loan's statement or app screen gives what is still owed).
  static bool canHoldStatement(BookAccount a) =>
      !a.archived &&
      (a.type == AccountType.debit || a.type == AccountType.cash || a.type == AccountType.credit || a.type == AccountType.loan);

  /// The account the rows most likely come from: one that an earlier
  /// statement with the same account or card number went to, else one whose
  /// currency the rows are written in, a bank account before a card, the
  /// most used.
  static BookAccount? guessAccount(List<BookAccount> accounts, List<StatementRow> rows, List<BookEntry> entries,
          {Iterable<StatementRef> refs = const [], String? senderAccountId}) =>
      accountGuess(accounts, rows, entries, refs: refs, senderAccountId: senderAccountId)?.account;

  /// [guessAccount], and whether the rows themselves name the account: a
  /// remembered account or card number, a number in its name, the card's
  /// name, or the sender whose messages went there before
  /// ([senderAccountId]). Only a named account is sure enough to add a
  /// message to without review.
  static ({BookAccount account, bool named})? accountGuess(List<BookAccount> accounts, List<StatementRow> rows, List<BookEntry> entries,
      {Iterable<StatementRef> refs = const [], String? senderAccountId}) {
    final named = refs.toList();
    final options = accounts.where(canHoldStatement).toList();
    if (options.isEmpty) return null;
    final currencies = <String, int>{};
    for (final r in rows) {
      if (r.currency != null) currencies[r.currency!] = (currencies[r.currency!] ?? 0) + 1;
    }
    final use = <String, int>{};
    for (final e in entries) {
      for (final l in e.lines) {
        use[l.accountId] = (use[l.accountId] ?? 0) + 1;
      }
    }
    // A card's number in the account's name or note ("Visa 4821").
    bool namesNumber(BookAccount a) => named.any((r) => RegExp('(?<!\\d)${r.last4}(?!\\d)').hasMatch('${a.name} ${a.note}'));
    // A card message about a limit is from a credit card.
    final creditCard = named.any((r) => r.kind == StatementRefKind.card) &&
        !named.any((r) => r.kind != StatementRefKind.card) &&
        rows.any((r) => _creditWords.hasMatch('${r.detail} ${r.description}'));
    final preferred = creditCard ? AccountType.credit : AccountType.debit;
    // The card a message names by its name, as Wallet does for Apple Pay
    // ("Card: SNB Visa"): the account with the longest name in it.
    final cardNames = [
      for (final r in rows)
        for (final m in _cardField.allMatches(r.detail)) m[1]!.toLowerCase(),
    ];
    int nameFit(BookAccount a) {
      final n = a.name.trim().toLowerCase();
      return n.length >= 3 && cardNames.any((c) => c.contains(n)) ? n.length : 0;
    }
    int score(BookAccount a) =>
        (a.statementRefs.any((k) => named.any((r) => r.matches(k))) ? 1 << 40 : 0) +
        (namesNumber(a) ? 1 << 39 : 0) +
        (nameFit(a) > 0 ? (1 << 38) + (nameFit(a) << 20) : 0) +
        (a.id == senderAccountId ? 1 << 37 : 0) +
        (currencies[a.currency] ?? 0) * 1000 +
        (a.type == preferred ? 500 : 0) +
        (use[a.id] ?? 0).clamp(0, 499);
    options.sort((a, b) => score(b) - score(a));
    return (account: options.first, named: score(options.first) >= 1 << 37);
  }

  /// The account each of [files] goes to, by file id, and whether the file
  /// names it ([accountGuess]). Statements and screenshots are guessed
  /// together, as one batch is usually one account; each bank message is
  /// guessed on its own, by its account or card number and its sender
  /// ([senders], by `senderKey`), since messages from different banks wait
  /// together. [chosen] holds the person's own picks, by file id.
  static Map<String, ({BookAccount account, bool named})> accountsFor({
    required List<ImportSource> files,
    required List<BookAccount> accounts,
    required List<BookEntry> entries,
    Map<String, String> senders = const {},
    Map<String, String> chosen = const {},
  }) {
    final options = accounts.where(canHoldStatement).toList();
    final out = <String, ({BookAccount account, bool named})>{};
    if (options.isEmpty) return out;
    final statements = files.where((f) => !f.message).toList();
    final batch = statements.isEmpty
        ? null
        : accountGuess(options, [for (final f in statements) ...f.rows], entries, refs: [for (final f in statements) ...f.facts.refs]);
    for (final f in files) {
      final picked = options.where((a) => a.id == chosen[f.id]).firstOrNull;
      if (picked != null) {
        out[f.id] = (account: picked, named: true);
        continue;
      }
      final guess = f.message
          ? accountGuess(options, f.rows, entries, refs: f.facts.refs, senderAccountId: senders[senderKey(f.sender)])
          : batch;
      if (guess != null) out[f.id] = guess;
    }
    return out;
  }

  /// The bank messages among [files] Qima is sure enough of to add without
  /// review, each with its entry: the message names its account (by number
  /// or by a sender that went there before), it holds one transaction read
  /// by its bank's template or the shape the person taught for its sender
  /// ([StatementConfidence.sure]), with its direction, in the account's
  /// currency, and the book doesn't
  /// have anything like it already. Each one added counts as in the book
  /// for the next: the bank's message and the wallet's notice of the same
  /// purchase, read in one pass, give one entry and the other waits in
  /// review.
  static List<({String fileId, BookEntry entry})> sureMessages({
    required List<ImportSource> files,
    required List<BookAccount> accounts,
    required Book book,
    required EntryBuilder builder,
    Map<String, String> senders = const {},
    Map<String, String> rules = const {},
    List<MerchantRule> learned = const [],
  }) {
    final out = <({String fileId, BookEntry entry})>[];
    final placed = accountsFor(files: files, accounts: accounts, entries: book.entries, senders: senders);
    final adding = <BookEntry>[];
    for (final f in files) {
      final guess = placed[f.id];
      if (!f.message || guess == null || !guess.named || f.rows.length != 1) continue;
      final row = f.rows.single;
      // A guessed direction or a doubtful line already keeps a row below sure.
      if (row.confidence < StatementConfidence.sure || (row.currency != null && row.currency != guess.account.currency)) continue;
      final plan = ImportPlanner.plan(files: [(f.id, f.rows)], account: guess.account, book: book, rules: rules, learned: learned, told: {f.id}, adding: adding);
      // One Qima can't place still goes in, Uncategorized, and waits in Ask me.
      if (plan.length != 1 || !plan.single.suggested) continue;
      final category = book.accounts[plan.single.categoryId];
      if (category == null) continue;
      final c = plan.single;
      final entry = entryFor(builder: builder, account: guess.account, category: category, row: row, isIn: row.isIn, alias: c.alias, business: c.business);
      out.add((fileId: f.id, entry: entry));
      adding.add(entry);
    }
    return out;
  }

  static final _cardField = RegExp(r'(?:^|\s)(?:card|بطاقة|carte|tarjeta)\s*:\s*(.+?)(?=\s+\p{L}+\s*:|$)', caseSensitive: false, unicode: true);
  static final _creditWords = RegExp(r'credit|limit|ائتمان|ائتمانية|الحد|crédit|plafond|crédito|límite', caseSensitive: false);

  /// Each row with a flag when it should start unticked and a category.
  ///
  /// A row is "in the book" only when an entry not already matched to
  /// another row has its amount going the same way on [account]: two
  /// equal charges on one day stay two, and a purchase never hides its
  /// refund. How many days apart the two may be goes by what each is
  /// ([_daysFor]): a purchase told by a message or a picture ([told], by
  /// file id) and the statement row that bills it may be [matchDays]
  /// apart; two of a kind, two days. [adding] are entries on their way
  /// into the book, counted as in it. Every row and entry that could
  /// be the same are weighed together, the same merchant first, then the
  /// exact amount, then the closest day, so a row that only shares the
  /// amount never takes the entry from the row that is really it. Rows the
  /// person already added from this batch ([added], by candidate key) are
  /// matched to their entries first, so an equal row still waiting never
  /// takes one of them.
  ///
  /// A row is "repeated" when a file before it has the same transaction,
  /// each of that file's rows answering for one: equal rows in one file
  /// are all kept. Two files of a kind (overlapping screenshots, two
  /// statements) repeat each other only on the same day. Of a told row
  /// and a statement row, the told one is the repeat: the statement is
  /// what the bank settled.
  static List<ImportCandidate> plan({
    required List<(String fileId, List<StatementRow> rows)> files,
    required BookAccount account,
    required Book book,
    Map<String, String> rules = const {},
    Set<String> added = const {},
    List<MerchantRule> learned = const [],
    Set<String> told = const {},
    List<BookEntry> adding = const [],
  }) {
    final categorizer = Categorizer(book, rules: rules, learned: learned);
    final currency = account.currency ?? 'SAR';
    final flags = <String, ImportFlag>{};
    final rows = <(String key, String fileId, StatementRow row)>[];
    final byFile = <List<(String key, StatementRow row)>>[];
    for (final (fileId, fileRows) in files) {
      final here = <(String, StatementRow)>[];
      for (var i = 0; i < fileRows.length; i++) {
        final r = fileRows[i];
        final key = '$fileId:$i';
        rows.add((key, fileId, r));
        here.add((key, r));
        if (r.doubtful) {
          flags[key] = ImportFlag.notTransaction;
        } else if (r.currency != null && r.currency != account.currency) {
          flags[key] = ImportFlag.otherCurrency;
        }
      }
      byFile.add(here);
    }

    // Repeats across the files of the batch.
    for (var f = 1; f < files.length; f++) {
      final answered = <String>{};
      for (final (key, r) in byFile[f]) {
        if (flags.containsKey(key)) continue;
        ({String key, int file, int rank, int days})? best;
        for (var e = 0; e < f; e++) {
          // Only what was told and what bills it are days apart.
          final window = told.contains(files[e].$1) == told.contains(files[f].$1) ? 0 : matchDays(account);
          for (final (earlier, other) in byFile[e]) {
            if (flags.containsKey(earlier) || answered.contains(earlier)) continue;
            final rank = _sameRow(r, other, currency);
            final days = _daysApart(r.date, other.date);
            if (rank == null || days > window || !_sameMerchant(_rowWords(r), _rowWords(other))) continue;
            final b = best;
            if (b == null || rank < b.rank || (rank == b.rank && days < b.days)) best = (key: earlier, file: e, rank: rank, days: days);
          }
        }
        final b = best;
        if (b == null) continue;
        answered.add(b.key);
        final earlierIsTold = told.contains(files[b.file].$1) && !told.contains(files[f].$1);
        flags[earlierIsTold ? b.key : key] = ImportFlag.repeated;
      }
    }

    // Rows the book already has, on this account.
    final matches = <String, BookEntry>{};
    final close = <String>{};
    final claimed = <String>{};
    // One pass over the book: what is on this account, and what is on
    // another that could hold the same statement and not on this one.
    final others = {
      for (final a in book.accounts.values)
        if (a.id != account.id && canHoldStatement(a) && a.currency == account.currency) a.id: a,
    };
    final onAccount = <BookEntry>[];
    final elsewhereEntries = <(BookEntry, BookAccount)>[];
    for (final e in [...book.entries, ...adding]) {
      if (!_matchable(e)) continue;
      if (e.lines.any((l) => l.accountId == account.id)) {
        onAccount.add(e);
      } else if (others.isNotEmpty) {
        final on = e.lines.map((l) => others[l.accountId]).nonNulls.firstOrNull;
        if (on != null) elsewhereEntries.add((e, on));
      }
    }
    final pairs = <({int at, String key, BookEntry entry, _Fit fit})>[];
    for (var i = 0; i < rows.length; i++) {
      final (key, fileId, r) = rows[i];
      if (flags.containsKey(key)) continue;
      for (final e in onAccount) {
        final fit = _fit(r, e, account, _daysFor(account, rowTold: told.contains(fileId), entry: e));
        if (fit != null) pairs.add((at: i, key: key, entry: e, fit: fit));
      }
    }
    int order(({int at, String key, BookEntry entry, _Fit fit}) p) => (p.fit.sameMerchant ? 0 : 1 << 20) + (added.contains(p.key) ? 0 : 1 << 19) + (p.fit.rank << 16) + p.fit.days;
    pairs.sort((a, b) {
      final byFit = order(a) - order(b);
      return byFit != 0 ? byFit : a.at - b.at;
    });
    for (final p in pairs) {
      if (matches.containsKey(p.key) || claimed.contains(p.entry.id)) continue;
      claimed.add(p.entry.id);
      matches[p.key] = p.entry;
      if (p.fit.rank >= _near) close.add(p.key);
      flags[p.key] = p.fit.sameMerchant && p.fit.rank < _near ? ImportFlag.inBook : ImportFlag.maybeInBook;
    }

    // Rows another account already has: only one named the same, with the
    // amount sure, told there and billed here (or the other way round).
    // Two accounts each billed for the same bill are two payments.
    final elsewhere = <String, String>{};
    if (elsewhereEntries.isNotEmpty) {
      for (final (key, fileId, r) in rows) {
        if (flags.containsKey(key)) continue;
        final rowTold = told.contains(fileId);
        ({BookEntry entry, BookAccount on, int days})? best;
        for (final (e, on) in elsewhereEntries) {
          if (claimed.contains(e.id) || rowTold != _billed(e)) continue;
          final fit = _fit(r, e, on, matchDays(account), named: true);
          if (fit == null || fit.rank >= _near) continue;
          final b = best;
          if (b == null || fit.days < b.days) best = (entry: e, on: on, days: fit.days);
        }
        final b = best;
        if (b == null) continue;
        claimed.add(b.entry.id);
        matches[key] = b.entry;
        elsewhere[key] = b.on.id;
        flags[key] = ImportFlag.inOtherAccount;
      }
    }
    final out = <ImportCandidate>[];
    for (final (key, fileId, r) in rows) {
      final guess = guessCategory(r.description, detail: r.detail, isIn: r.isIn, categorizer: categorizer);
      final ruled = learned.isEmpty ? const RuleOutcome() : RuleEngine.outcome(learned, RuleSubject.ofRow(r));
      out.add(ImportCandidate(
        key: key,
        fileId: fileId,
        row: r,
        flag: flags[key],
        match: matches[key],
        otherAccountId: elsewhere[key],
        closeAmount: close.contains(key),
        categoryId: guess.categoryId,
        source: guess.source,
        alias: ruled.displayName,
        business: ruled.business,
      ));
    }
    return out;
  }

  /// What the importer could not settle about [row], for Ask me: money
  /// sent or received with no name to say who it was ([betweenOwnAccounts]
  /// excepted: the person said where it went), a direction or date it
  /// guessed, or a picture it read with doubt. An uncategorized row waits
  /// in Ask me anyway.
  static Set<EntryDoubt> doubtsOf(StatementRow row, {required bool betweenOwnAccounts, bool fromPicture = false}) => {
        if (!betweenOwnAccounts && Categorizer.merchantKey(row.description).isEmpty && Categorizer.merchantKey(row.detail).isEmpty && RuleSubject.ofRow(row).payee.isEmpty)
          EntryDoubt.payee,
        if (row.signGuessed) EntryDoubt.sign,
        if (row.dateGuessed) EntryDoubt.date,
        if (fromPicture && row.doubtful) EntryDoubt.reading,
      };

  /// The closing balance of the newest statement that gives one in the
  /// account's currency, or null.
  static StatementBalance? statementBalance(List<(StatementFacts, List<StatementRow>)> files, BookAccount account) {
    StatementBalance? best;
    for (final (facts, rows) in files) {
      final closing = facts.closing;
      if (closing == null || (facts.currency != null && facts.currency != account.currency)) continue;
      // A card's "available balance" is the credit left, not what is owed.
      if (facts.closingAvailable && account.side == AccountSide.owe) continue;
      final date = facts.to ?? rows.map((r) => r.date).fold<DateTime?>(null, (a, b) => a == null || b.isAfter(a) ? b : a);
      if (date == null) continue;
      if (best == null || date.isAfter(best.date)) best = StatementBalance(closing, date);
    }
    return best;
  }

  /// What brings [account] to the statement's [balance] once [added] are in
  /// [book]: an opening balance when the account had nothing before (dated
  /// at its first row), else the difference brought in [way]: a changed
  /// opening balance, or a transaction on the statement's last day. Null
  /// when the book already agrees.
  static BalanceEntry? balanceEntry({
    required EntryBuilder builder,
    required Book book,
    required BookAccount account,
    required List<BookEntry> added,
    required StatementBalance balance,
    BalanceWay way = BalanceWay.opening,
  }) {
    final currency = account.currency ?? 'SAR';
    final ids = {for (final e in added) e.id};
    final before = [for (final e in book.entries) if (!ids.contains(e.id)) e];
    final fresh = !before.any((e) => e.lines.any((l) => l.accountId == account.id));
    final withAdded = Book(book.accounts.values, [...before, ...added]);
    final end = DateTime(balance.date.year, balance.date.month, balance.date.day, 23, 59, 59, 999);
    final tracked = withAdded.balanceOf(account.id, asOf: end);
    final statement = MinorUnits.fromMajor(balance.closing, currency);
    if (statement == tracked) return null;
    if (fresh) {
      final first = added.map((e) => e.date).fold<DateTime>(balance.date, (a, b) => b.isBefore(a) ? b : a);
      return (entry: builder.opening(account, statement - tracked, first).copyWith(source: EntrySource.import), tracked: tracked, statement: statement, fresh: true);
    }
    final entry = builder.balanceBy(way, book: withAdded, account: account, tracked: tracked, target: statement, date: balance.date);
    if (entry == null) return null;
    // A changed opening balance keeps where it came from.
    final isNew = !book.entries.any((e) => e.id == entry.id);
    return (entry: isNew ? entry.copyWith(source: EntrySource.import) : entry, tracked: tracked, statement: statement, fresh: false);
  }

  /// The numbers of the statements a batch came from, to remember on the
  /// account they were added to. Empty when the files disagree, so one
  /// account never takes another's number.
  static List<String> refsToKeep(List<StatementFacts> files) {
    final sets = [for (final f in files) if (f.refs.isNotEmpty) {for (final r in f.refs) r.key}];
    if (sets.isEmpty) return const [];
    final first = sets.first;
    if (sets.any((s) => s.length != first.length || !s.containsAll(first))) return const [];
    return first.toList()..sort();
  }

  /// How many days apart a purchase as it was told (a message, a picture
  /// of the app) and as it was billed (a statement row) may be on
  /// [account]: a card purchase is billed days after it is made (a
  /// weekend, the scheme's settlement); a bank account moves the same day
  /// or the next.
  static int matchDays(BookAccount account) => account.type == AccountType.credit ? 5 : 2;

  /// Two of a kind (two statements, two messages) are the same
  /// transaction only this close.
  static const _sameKindDays = 2;

  /// A statement billed [e] already: it carries the day ([entryFor]).
  static bool _billed(BookEntry e) => e.postedDate != null;

  /// How many days apart a row and [entry] may be and still be one
  /// transaction: [matchDays] when one was told and the other billed.
  /// Last week's coffee, billed, is never this week's on a new statement.
  static int _daysFor(BookAccount account, {required bool rowTold, required BookEntry entry}) =>
      rowTold == _billed(entry) ? matchDays(account) : _sameKindDays;

  /// A charge in another currency whose amounts are only close.
  static const _near = 2;

  /// How far the billed amount of a charge in another currency may move
  /// between the message, at the day's rate, and the statement, in
  /// hundredths.
  static const _nearPercent = 4;

  static bool _matchable(BookEntry e) => e.counts && e.template != EntryTemplate.opening;

  /// The statement rows a [plan] found in the book as they were told, as
  /// entries that now say when the bank billed them: the row's date. Only
  /// rows the statement gave ([statements], by file id) that are surely
  /// the entry, and never one billed before it was made. An entry a
  /// statement billed is not found by a later statement's row days away.
  static List<BookEntry> posted(Iterable<ImportCandidate> candidates, {required Set<String> statements}) => [
        for (final c in candidates)
          if (c.flag == ImportFlag.inBook && statements.contains(c.fileId) && !c.row.dateGuessed)
            if (c.match case final e? when !_billed(e) && _daysBetween(e.date, c.row.date) >= 0) e.copyWith(postedDate: c.row.date),
      ];

  /// Whether [r] is [e] on [account]: its amount going the same way,
  /// [window] days apart at most, counted from the day it was made or the
  /// day it was billed. [named]: only when both name the same merchant.
  static _Fit? _fit(StatementRow r, BookEntry e, BookAccount account, int window, {bool named = false}) {
    var days = _daysApart(r.date, e.date);
    final billed = e.postedDate;
    if (billed != null && _daysApart(r.date, billed) < days) days = _daysApart(r.date, billed);
    if (days > window) return null;
    final currency = account.currency ?? 'SAR';
    final minor = MinorUnits.fromMajor(r.amount.abs(), currency);
    final fee = r.fxFee == null ? 0 : MinorUnits.fromMajor(r.fxFee!, currency);
    final paid = r.foreignAmount == null || r.foreignCurrency == null ? null : MinorUnits.fromMajor(r.foreignAmount!.abs(), r.foreignCurrency!);
    int? rank;
    for (final l in e.lines) {
      // A row whose sign was guessed matches either way.
      if (l.accountId != account.id || !(r.signGuessed || (l.amount > 0) == r.isIn)) continue;
      final line = l.amount.abs();
      final foreign = e.foreign;
      final int? fits;
      if (line == minor) {
        fits = 0;
      } else if ((fee > 0 && line == minor - fee) || foreign?.billed == minor || (foreign != null && foreign.currency == r.foreignCurrency && foreign.amount == paid)) {
        // The same charge with and without the bank's fee, or the same
        // sum paid in the other currency.
        fits = 1;
      } else if ((paid != null || foreign != null) && _close(line, minor, fee)) {
        fits = _near;
      } else {
        fits = null;
      }
      if (fits != null && (rank == null || fits < rank)) rank = fits;
    }
    if (rank == null) return null;
    final rowWords = _rowWords(r), entryWords = _words('${e.merchant} ${e.rawMerchant}');
    if (named && !rowWords.any(entryWords.contains)) return null;
    return (sameMerchant: _sameMerchant(rowWords, entryWords), rank: rank, days: days);
  }

  static bool _close(int line, int minor, int fee) {
    bool near(int a, int b) => (a - b).abs() * 100 <= _nearPercent * (a > b ? a : b);
    return near(line, minor) || (fee > 0 && near(line, minor - fee));
  }

  /// Whether two rows of a batch are one transaction by their amounts and
  /// the way they went: 0 when the amounts are equal, 1 when they differ
  /// by the bank's fee or are the same sum in another currency.
  static int? _sameRow(StatementRow a, StatementRow b, String currency) {
    if (!(a.signGuessed || b.signGuessed || a.isIn == b.isIn)) return null;
    final x = MinorUnits.fromMajor(a.amount.abs(), currency), y = MinorUnits.fromMajor(b.amount.abs(), currency);
    if (x == y) return 0;
    final gap = (x - y).abs();
    for (final r in [a, b]) {
      if (r.fxFee != null && MinorUnits.fromMajor(r.fxFee!, currency) == gap) return 1;
    }
    if (a.foreignAmount != null && a.foreignCurrency != null && a.foreignCurrency == b.foreignCurrency && a.foreignAmount!.abs() == b.foreignAmount?.abs()) return 1;
    return null;
  }

  /// No merchant on one side (a transfer, a row with only a code) can't
  /// contradict the other.
  static bool _sameMerchant(Set<String> a, Set<String> b) => a.isEmpty || b.isEmpty || a.any(b.contains);

  static Set<String> _rowWords(StatementRow r) => _words('${r.description} ${r.detail}');

  /// Whole days from [a] to [b] by the calendar, whatever the hour.
  static int _daysBetween(DateTime a, DateTime b) => DateTime.utc(b.year, b.month, b.day).difference(DateTime.utc(a.year, a.month, a.day)).inDays;

  static int _daysApart(DateTime a, DateTime b) => _daysBetween(a, b).abs();

  /// The words a merchant is known by, without codes, places and labels.
  static Set<String> _words(String text) => {
        for (final w in text.toLowerCase().split(RegExp(r'[^\p{L}]+', unicode: true)))
          if (w.length >= 3 && !Categorizer.isNoiseWord(w)) w,
      };


  /// The bank's own charges go to Interest & fees. Whole phrases only, and
  /// first: a lone "fee" is also school fees and a word inside "coffee",
  /// and "maintenance" alone is the home.
  static const _bankFees = [
    'transaction fee', 'transfer fee', 'withdrawal fee', 'atm fee', 'annual fee', 'late fee', 'late payment', 'card fee', 'account fee',
    'maintenance fee', 'issuance fee', 'replacement fee', 'statement fee', 'bank fee', 'bank charge', 'service charge', 'finance charge',
    'interest charge', 'fx fee', 'currency fee', 'conversion fee', 'markup fee', 'overdraft', 'vat on fee', 'fee vat', 'commission',
    'رسوم تحويل', 'رسوم التحويل', 'رسوم سحب', 'رسوم السحب', 'رسوم عملية', 'رسوم العملية', 'رسوم دولية', 'رسوم سنوية', 'الرسوم السنوية',
    'رسوم البطاقة', 'رسوم بطاقة', 'رسوم إصدار', 'رسوم اصدار', 'رسوم الحساب', 'رسوم تأخير', 'رسوم خدمة', 'رسوم الخدمة', 'ضريبة الرسوم', 'عمولة', 'عموله',
    'frais bancaires', 'frais de tenue', 'frais de virement', 'frais de retrait', 'frais de change', 'frais de carte', 'agios', 'cotisation carte',
    'comisión', 'comision', 'comisiones', 'gastos bancarios', 'cuota anual', 'intereses de demora',
  ];

  static const Map<String, List<String>> _keywords = {
    'category.interest_and_fees': _bankFees,
    'category.groceries': ['panda', 'danube', 'tamimi', 'carrefour', 'lulu', 'othaim', 'farm superstore', 'nesto', 'spinneys', 'grocery', 'supermarket', 'hypermarket', 'بنده', 'الدانوب', 'التميمي', 'كارفور', 'العثيم', 'لولو', 'سوبرماركت', 'تموينات', 'بقالة'],
    'category.dining': ['albaik', 'al baik', 'starbucks', 'mcdonald', 'kfc', 'burger', 'pizza', 'cafe', 'café', 'coffee', 'restaurant', 'hungerstation', 'jahez', 'talabat', 'mrsool', 'careem food', 'dunkin', 'shawarma', 'البيك', 'مطعم', 'مطاعم', 'كوفي', 'كافيه', 'قهوة', 'مقهى', 'ستاربكس', 'ماكدونالدز', 'كنتاكي', 'دانكن', 'بيتزا', 'برجر', 'شاورما', 'هنقرستيشن', 'جاهز', 'طلبات', 'مرسول'],
    'category.transport': ['uber', 'careem', 'aldrees', 'sasco', 'petrol', 'fuel', 'gas station', 'parking', 'saptco', 'metro', 'taxi', 'بنزين', 'محطة', 'وقود', 'الدريس', 'ساسكو', 'مواقف', 'أوبر', 'اوبر', 'كريم', 'تاكسي', 'سابتكو'],
    'category.bills': ['stc', 'mobily', 'zain', 'saudi electricity', 'electricity', 'الكهربائية', 'كهرباء', 'السعودية للطاقة', 'water', 'vodafone', 'etisalat', 'orange', 'we ', 'internet', 'netflix', 'shahid', 'spotify', 'apple.com', 'icloud', 'فاتورة', 'الكهرباء', 'المياه', 'اتصالات', 'موبايلي', 'زين'],
    'category.shopping': ['amazon', 'noon', 'namshi', 'jarir', 'extra', 'ikea', 'centrepoint', 'h&m', 'zara', 'shein', 'mall', 'جرير', 'اكسترا', 'نون', 'أمازون', 'امازون', 'ايكيا'],
    'category.health': ['pharmacy', 'nahdi', 'dawaa', 'al-dawaa', 'hospital', 'clinic', 'medical', 'dental', 'lab', 'صيدلية', 'النهدي', 'الدواء', 'مستشفى', 'عيادة', 'مستوصف'],
    'category.home': ['rent', 'ejar', 'furniture', 'maintenance', 'إيجار', 'ايجار', 'أثاث', 'صيانة'],
    'category.salary': ['salary', 'payroll', 'wages', 'راتب', 'رواتب', 'salaire', 'nómina', 'nomina'],
  };

  /// A category for a row, the way the person would pick it (see
  /// [Categorizer.guess]): Uncategorized when nothing places it.
  static CategoryGuess guessCategory(String description, {String detail = '', required bool isIn, required Categorizer categorizer}) =>
      categorizer.guess(description, detail: detail, isIn: isIn, keywords: _keywords, isIncomeKeyword: DefaultCategories.income.containsKey);

  /// The other accounts a row can move money to or from, in the account's
  /// currency: a transfer, a card or loan payment.
  static List<BookAccount> counterparts(Iterable<BookAccount> accounts, BookAccount account) => [
        for (final a in accounts)
          if (a.id != account.id && canHoldStatement(a) && a.currency == account.currency) a,
      ];

  /// The entry for a row: a spend from the account or money into it, or,
  /// when [category] is another of the person's accounts, a move between
  /// the two (a card payment when money goes from a bank account to a
  /// card). When [category] is what a person owes or is owed, the row is
  /// money lent or borrowed, or its repayment, by which way it went.
  /// What a row booked against the person account [a] is, by the way the
  /// money went.
  static EntryTemplate? personTemplate(BookAccount a, {required bool isIn}) => switch (a.type) {
        AccountType.receivable => isIn ? EntryTemplate.repaymentIn : EntryTemplate.lent,
        AccountType.payable => isIn ? EntryTemplate.borrowed : EntryTemplate.repaymentOut,
        _ => null,
      };

  static BookEntry entryFor({
    required EntryBuilder builder,
    required BookAccount account,
    required BookAccount category,
    required StatementRow row,
    required bool isIn,
    String? alias,
    bool? business,
    Set<EntryDoubt> doubts = const {},
    bool billed = false,
  }) {
    final ccy = account.currency ?? 'SAR';
    final amount = MinorUnits.fromMajor(row.amount.abs(), ccy);
    // A transfer whose line names no one but carries a payee field
    // ("المستفيد: …", "Beneficiary name: …") goes by that name.
    final payee = Categorizer.merchantKey(row.description).isEmpty ? RuleSubject.ofRow(row).payee : '';
    final read = payee.isNotEmpty ? payee : (row.description.isEmpty ? row.detail : row.description);
    final name = alias == null || alias.trim().isEmpty ? read : alias.trim();
    // The bank's fee on a charge in another currency, folded into the row
    // by the reader: a line of its own when the row is spending.
    final fee = !isIn && row.fxFee != null ? MinorUnits.fromMajor(row.fxFee!, ccy) : 0;
    // What was paid in the currency of the purchase, kept beside what the
    // bank billed for it (the fee apart).
    final foreign = row.foreignAmount != null && row.foreignCurrency != null && row.foreignCurrency != ccy
        ? ForeignAmount(amount: MinorUnits.fromMajor(row.foreignAmount!.abs(), row.foreignCurrency!), currency: row.foreignCurrency!, billed: amount - fee)
        : null;
    final BookEntry made;
    if (fee > 0 && fee < amount && !category.side.onBalanceSheet) {
      made = builder.spendWithFee(account, category, amount - fee, fee, row.date, merchant: name);
    } else if (category.type == AccountType.receivable) {
      // Someone who owes the person: money out is lent, money in pays it back.
      made = isIn ? builder.repaymentIn(account, category, amount, row.date) : builder.lent(account, category, amount, row.date);
    } else if (category.type == AccountType.payable) {
      // Someone the person owes: money in is borrowed, money out pays it back.
      made = isIn ? builder.borrowed(account, category, amount, row.date) : builder.repaymentOut(account, category, amount, row.date);
    } else if (category.side.onBalanceSheet) {
      final from = isIn ? category : account, to = isIn ? account : category;
      made = to.type == AccountType.credit && from.type != AccountType.credit
          ? builder.cardPayment(from, to, amount, row.date)
          : builder.transfer(from, to, amount, row.date);
    } else {
      made = isIn
          ? (category.side == AccountSide.spending
              ? builder.refund(account, category, amount, row.date, merchant: name)
              : builder.income(account, category, amount, row.date, merchant: name))
          : builder.spend(account, category, amount, row.date, merchant: name);
    }
    return made.copyWith(
      source: EntrySource.import,
      rawMerchant: [row.description, row.detail].where((s) => s.isNotEmpty).join(' · '),
      business: business,
      doubts: doubts,
      foreign: foreign,
      // A statement's row is dated the day the bank billed it.
      postedDate: billed && !row.dateGuessed ? row.date : null,
    );
  }
}

/// The entry that brings an account to a statement's balance, with the
/// balances it bridges, as people read them, in minor units. [fresh]: the
/// account had nothing before, so the entry is simply its opening balance
/// and there is no way to choose.
typedef BalanceEntry = ({BookEntry entry, int tracked, int statement, bool fresh});

/// How well a row fits an entry of the book.
typedef _Fit = ({bool sameMerchant, int rank, int days});
