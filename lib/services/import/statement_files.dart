import 'dart:convert';

import '../../models/bank_profiles.dart';
import '../../models/message_shape.dart';
import '../../models/statement_confidence.dart';
import '../../models/statement_facts.dart';
import '../../models/statement_reader.dart';
import '../ai_assist_provider.dart';
import '../csv/csv_reader.dart';
import '../csv/xlsx_reader.dart';
import '../text_recognition_service.dart';
import 'import_inbox.dart';

/// What reading one file gave.
enum ReadOutcome {
  read,
  unsupported,
  unreadable,

  /// A PDF that needs its password.
  locked,
}

/// One file, read: its rows and what it says about itself.
class StatementRead {
  final ReadOutcome outcome;
  final List<StatementRow> rows;
  final StatementFacts facts;

  /// Pages of a long PDF left out.
  final int pagesNotRead;

  const StatementRead(this.outcome, [this.rows = const [], this.facts = StatementFacts.none, this.pagesNotRead = 0]);

  StatementRead withPagesNotRead(int n) => StatementRead(outcome, rows, facts, n);
}

/// Turns one inbox file into statement rows, whatever it is: a PDF (text or
/// scanned, tables included), a screenshot or photo, a CSV or Excel export,
/// or shared text such as a bank message.
class StatementFiles {
  static const images = {'png', 'jpg', 'jpeg', 'heic', 'heif', 'webp', 'tif', 'tiff', 'gif', 'bmp'};
  static const tables = {'csv', 'tsv', 'xlsx'};
  static const supported = {'pdf', 'txt', ...images, ...tables};

  final TextRecognitionService recognition;
  final ImportInbox inbox;

  /// The on-device model, when the person turned it on; it only labels
  /// lines the reader then checks.
  final AiAssistProvider Function() assist;

  /// The banks Qima knows ([BankProfiles.all]).
  final List<BankProfile>? banks;

  const StatementFiles({required this.recognition, required this.inbox, this.assist = _noModel, this.banks});

  static AiAssistProvider _noModel() => const NullAiAssistProvider();

  /// [shapes] are how senders write their messages, learned from messages
  /// the person corrected. [password] opens a locked PDF, once.
  Future<StatementRead> read(ImportFile file, {required List<String> languages, List<MessageShape> shapes = const [], String? password}) async {
    final reader = StatementReader(received: file.receivedAt);
    final ext = file.extension;
    if (!supported.contains(ext)) return const StatementRead(ReadOutcome.unsupported);
    try {
      if (ext == 'pdf' || images.contains(ext)) {
        final doc = await recognition.readDocument(file.path, languages, password: password);
        if (doc == null) return const StatementRead(ReadOutcome.unreadable);
        if (doc.locked) return const StatementRead(ReadOutcome.locked);
        return (await _labelled(reader, doc.pages, languages.first)).withPagesNotRead(doc.pagesNotRead);
      }
      final bytes = await inbox.bytes(file);
      if (ext == 'xlsx') {
        final rows = XlsxReader.read(bytes);
        if (rows == null) return const StatementRead(ReadOutcome.unreadable);
        return _table(reader, [DocPage.fromTable(rows)]);
      }
      final text = utf8.decode(bytes, allowMalformed: true);
      final table = _tablePages(text);
      final asTable = table == null ? null : _table(reader, table);
      if (ext == 'txt' && (asTable == null || asTable.rows.isEmpty)) {
        // A shared message, unless it is really a table.
        return _message(reader, file, text, languages.first, shapes);
      }
      return asTable ?? const StatementRead(ReadOutcome.read);
    } catch (_) {
      return const StatementRead(ReadOutcome.unreadable);
    }
  }

  /// A CSV or Excel export: its columns are named, so no model is needed.
  StatementRead _table(StatementReader reader, List<DocPage> pages) {
    _knowBank(reader, pages);
    final (rows, facts) = reader.read(pages);
    return _scored(rows, facts);
  }

  /// A PDF's or a picture's [pages] read by the rules alone, as the import
  /// reads them before asking the model: with what their bank says, and
  /// with how sure each row is.
  StatementRead readByRules(StatementReader reader, List<DocPage> pages) {
    _knowBank(reader, pages);
    final (_, rows, facts) = best(reader, pages);
    return _scored(rows, facts);
  }

  /// What the statement's bank says about how it writes dates and minus
  /// signs, for the reader to use where the document doesn't show it.
  void _knowBank(StatementReader reader, List<DocPage> pages) {
    final bank = BankProfiles.forDocument(pages, profiles: banks);
    if (bank == null) return;
    reader.knownDayFirst = bank.dayFirst;
    reader.knownTrailingMinusCredit = bank.trailingMinusCredit;
  }

  /// A statement's rows with how sure each is: a statement whose balances
  /// add up backs every row it kept.
  static StatementRead _scored(List<StatementRow> rows, StatementFacts facts) {
    final check = Reconciliation.of(facts, [for (final r in rows) if (!r.doubtful) r]);
    return StatementRead(ReadOutcome.read, StatementConfidence.score(rows, reconciled: check?.addsUp ?? false), facts);
  }

  /// A PDF or a picture, read by the rules and then, when the model is on,
  /// checked against what the model says each line is.
  Future<StatementRead> _labelled(StatementReader reader, List<DocPage> read, String localeTag) async {
    _knowBank(reader, read);
    var (pages, rows, facts) = best(reader, read);
    final model = assist();
    if (await _available(model, 'statement lines')) {
      final lines = reader.lineTexts(pages);
      final labels = await model.labelStatementLines(lines, localeTag);
      // An empty answer is an answer: a page of headings has no lines to label.
      ModelUsage.record(answered: labels != null, what: 'statement lines');
      if (labels != null && labels.isNotEmpty) (rows, facts) = reader.withLabels(rows, facts, lines, labels);
    }
    return _scored(rows, facts);
  }

  /// The pages to read, and what they read as: their own text, or, when
  /// some page was also read from its picture, whichever reading scores
  /// higher ([score]). A tie keeps the text, which is exact when it is
  /// clean.
  static (List<DocPage>, List<StatementRow>, StatementFacts) best(StatementReader reader, List<DocPage> pages) {
    if (!pages.any((p) => p.recognized != null)) {
      final (rows, facts) = reader.read(pages);
      return (pages, rows, facts);
    }
    final text = [for (final p in pages) DocPage(p.tokens)];
    final pictures = [for (final p in pages) p.asRecognized];
    // The text is read last: the reader keeps what it decided about the
    // document it read last, and a tie keeps the text.
    final (pictureRows, pictureFacts) = reader.read(pictures);
    final pictureScore = score(pictureRows, pictureFacts);
    final (textRows, textFacts) = reader.read(text);
    if (pictureScore <= score(textRows, textFacts)) return (text, textRows, textFacts);
    final (rows, facts) = reader.read(pictures);
    return (pictures, rows, facts);
  }

  /// How well a reading reads the statement: a statement whose opening
  /// balance and rows come to its closing balance beats any that doesn't;
  /// then more rows with a date, a name and a direction of their own.
  static int score(List<StatementRow> rows, StatementFacts facts) {
    var n = 0;
    final check = Reconciliation.of(facts, rows);
    if (check != null && check.addsUp) n += 100000;
    for (final r in rows) {
      n += 10;
      if (r.dateGuessed) n -= 4;
      if (r.signGuessed) n -= 2;
      if (r.description.isEmpty) n -= 3;
      if (r.doubtful) n -= 5;
    }
    if (facts.closing != null) n += 5;
    if (facts.opening != null) n += 5;
    return n;
  }

  /// Bank messages. One message on its own is read by its bank's template
  /// when one fits; else by the rules, then the way its sender's learned
  /// shape says; else, when the model is on, with what the model says it
  /// is about. Several pasted together are read by the rules alone. Only
  /// a template or a learned shape makes a message sure enough to add
  /// without review ([StatementConfidence.sure]).
  Future<StatementRead> _message(StatementReader reader, ImportFile file, String text, String localeTag, List<MessageShape> shapes) async {
    final one = StatementReader.normalize(text).trim().split(RegExp(r'\n\s*\n')).length == 1;
    if (one) {
      final templated = BankProfiles.readMessage(text, sender: file.sender, received: file.receivedAt, profiles: banks);
      if (templated != null) {
        final row = templated.row;
        final rows = row == null ? const <StatementRow>[] : StatementConfidence.score([row], template: true);
        var facts = reader.messageFacts(text, rows);
        // The card the template read, for finding its account.
        final card = templated.card;
        if (card != null && !facts.refs.any((r) => r.last4 == card)) facts = facts.copyWith(refs: [...facts.refs, StatementRef(StatementRefKind.card, card)]);
        return StatementRead(ReadOutcome.read, rows, facts);
      }
    }
    var rows = reader.readMessages(text);
    var template = false;
    if (one && rows.length <= 1) {
      // A shape only reads a message that says money moved.
      final learned = rows.isNotEmpty || messageIntent(StatementReader.normalize(text)).transaction ? MessageShape.read(shapes, file.sender, text, rows, reader) : null;
      if (learned != null) {
        rows = [learned];
        template = true;
      } else {
        final model = assist();
        if (await _available(model, 'a message')) {
          final labels = await model.readMessage(text, localeTag);
          ModelUsage.record(answered: labels != null, what: 'a message');
          if (labels != null) rows = reader.withMessageLabels(text, rows, labels);
        }
      }
    }
    rows = StatementConfidence.score(rows, template: template);
    return StatementRead(ReadOutcome.read, rows, reader.messageFacts(text, rows));
  }

  /// Whether the model can be asked. A model the person turned on that
  /// can't be asked counts as saying nothing ([ModelUsage]); one turned off
  /// ([NullAiAssistProvider] itself) is not counted.
  static Future<bool> _available(AiAssistProvider model, String what) async {
    final available = await model.isAvailable();
    if (!available && model.runtimeType != NullAiAssistProvider) ModelUsage.record(answered: false, what: '$what (model unavailable)');
    return available;
  }

  List<DocPage>? _tablePages(String text) {
    final table = CsvReader.parse(text);
    if (table.rows.length < 2 || table.header.length < 2) return null;
    return [DocPage.fromTable(table.rows)];
  }
  /// The languages to read images in: the app's first.
  static List<String> languagesFor(String languageCode) => switch (languageCode) {
        'ar' => ['ar-SA', 'en-US'],
        'fr' => ['fr-FR', 'en-US', 'ar-SA'],
        'es' => ['es-ES', 'en-US', 'ar-SA'],
        _ => ['en-US', 'ar-SA'],
      };
}
