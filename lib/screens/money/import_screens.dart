import 'dart:async';

import 'package:file_selector/file_selector.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart' hide TextDirection;

import '../../blocs/import_cubit.dart';
import '../../blocs/money_cubit.dart';
import '../../l10n/app_localizations.dart';
import '../../models/book.dart';
import '../../models/book_account.dart';
import '../../models/book_entry.dart';
import '../../models/categorizer.dart';
import '../../models/entry_builder.dart';
import '../../models/import_plan.dart';
import '../../models/merchant_rule.dart';
import '../../models/reconciliation.dart';
import '../../models/message_shape.dart';
import '../../models/minor_units.dart';
import '../../models/money_settings.dart';
import '../../models/statement_facts.dart';
import '../../models/statement_reader.dart';
import '../../services/import/bank_messages.dart';
import '../../services/import/pasted_files.dart';
import '../../services/import/statement_files.dart';
import '../../theme/design_system.dart';
import '../../theme/money_labels.dart';
import '../../theme/qima_colors.dart';
import '../../widgets/money_widgets.dart';
import '../../theme/help_topics.dart';
import '../../widgets/help_button.dart';
import 'accounts_screens.dart';
import 'bank_messages_screen.dart';

/// Import a statement: from Files (PDF, Excel, CSV), screenshots from
/// Photos, or whatever of those is on the clipboard. Share › Qima from another app
/// lands in the same place.
Future<void> showImportSheet(BuildContext context) async {
  final l10n = AppLocalizations.of(context)!;
  final importer = context.read<ImportCubit>();
  final canPaste = await PastedFiles.available();
  if (!context.mounted) return;
  // The system Paste button hands the content over while the sheet, the
  // top route of this navigator, is open.
  final navigator = Navigator.of(context);
  if (canPaste) {
    PastedFiles.listen((files) {
      PastedFiles.stopListening();
      navigator.pop(files);
    });
  }
  final choice = await showModalBottomSheet<Object>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (sheet) => SafeArea(
      child: SingleChildScrollView(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          ListTile(
            leading: const Icon(Icons.description_outlined),
            title: Text(l10n.importFromFiles),
            subtitle: Text(l10n.importFromFilesHint),
            onTap: () => Navigator.of(sheet).pop('files'),
          ),
          ListTile(
            leading: const Icon(Icons.photo_library_outlined),
            title: Text(l10n.importFromPhotos),
            subtitle: Text(l10n.importFromPhotosHint),
            onTap: () => Navigator.of(sheet).pop('photos'),
          ),
          if (canPaste)
            ListTile(
              key: const ValueKey('importPaste'),
              leading: const Icon(Icons.content_paste_outlined),
              title: Text(l10n.importFromClipboard),
              subtitle: Text(l10n.importFromClipboardHint),
              trailing: PastedFiles.button(background: sheet.colors.brand, foreground: sheet.colors.onBrand),
            ),
          if (BankMessages.way != BankMessagesWay.none)
            ListTile(
              key: const ValueKey('importBankMessages'),
              leading: const Icon(Icons.sms_outlined),
              title: Text(l10n.bankMessagesEntry),
              subtitle: Text(l10n.bankMessagesEntryHint),
              onTap: () => Navigator.of(sheet).pop('messages'),
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(DS.spaceMD, DS.spaceXS, DS.spaceMD, DS.spaceMD),
            child: Row(children: [
              Icon(Icons.ios_share, size: 16, color: sheet.colors.textTertiary),
              const SizedBox(width: DS.spaceXS),
              Expanded(child: Text(l10n.importShareTip, style: TextStyle(color: sheet.colors.textTertiary, fontSize: 13))),
            ]),
          ),
        ]),
      ),
    ),
  );
  if (canPaste) PastedFiles.stopListening();
  if (choice == null || !context.mounted) return;
  if (choice == 'messages') return BankMessagesScreen.open(context);
  final picked = <(String, List<int>)>[];
  if (choice == 'files') {
    final files = await openFiles(acceptedTypeGroups: [
      XTypeGroup(
        label: l10n.importStatement,
        extensions: const ['pdf', 'csv', 'tsv', 'xlsx', 'txt', ...StatementFiles.images],
        uniformTypeIdentifiers: const [
          'com.adobe.pdf',
          'public.comma-separated-values-text',
          'public.tab-separated-values-text',
          'org.openxmlformats.spreadsheetml.sheet',
          'public.plain-text',
          'public.image',
        ],
      ),
    ]);
    for (final f in files) {
      picked.add((f.name, await f.readAsBytes()));
    }
  } else if (choice is List<PastedFile>) {
    final when = DateFormat('yyyy-MM-dd HH.mm').format(DateTime.now());
    for (final f in choice) {
      final name = f.name ?? '${l10n.importPastedName} $when';
      picked.add((name.toLowerCase().endsWith('.${f.extension}') ? name : '$name.${f.extension}', f.bytes));
    }
  } else {
    final images = await ImagePicker().pickMultiImage(requestFullMetadata: false);
    for (final f in images) {
      picked.add((f.name, await f.readAsBytes()));
    }
  }
  if (picked.isEmpty || !context.mounted) return;
  unawaited(importer.addFiles(picked));
  unawaited(ImportReviewScreen.open(context));
}

/// On Home while something shared to Qima is being read or waits for
/// review.
class ImportBanner extends StatelessWidget {
  const ImportBanner({super.key});

  @override
  Widget build(BuildContext context) {
    final cubit = maybeImportCubit(context);
    if (cubit == null) return const SizedBox.shrink();
    return BlocBuilder<ImportCubit, ImportState>(bloc: cubit, builder: (context, state) => _banner(context, state));
  }

  Widget _banner(BuildContext context, ImportState state) {
    if (state.isEmpty) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;
    final waiting = state.items.where((i) => !i.done).length;
    return Padding(
      padding: const EdgeInsets.only(bottom: DS.spaceMD),
      child: DSCard(
        padding: EdgeInsets.zero,
        child: InkWell(
          key: const ValueKey('importBanner'),
          onTap: () => ImportReviewScreen.open(context),
          child: Padding(
            padding: const EdgeInsets.all(DS.spaceMD),
            child: Row(children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(color: colors.brand.withValues(alpha: 0.14), borderRadius: BorderRadius.circular(12)),
                child: state.reading
                    ? Padding(padding: const EdgeInsets.all(11), child: CircularProgressIndicator(strokeWidth: 2, color: colors.brandText))
                    : Icon(Icons.inbox_outlined, color: colors.brandText),
              ),
              const SizedBox(width: DS.spaceSM),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(l10n.importBannerTitle, style: TextStyle(color: colors.textPrimary, fontSize: 15, fontWeight: FontWeight.w700)),
                  Text(
                    state.reading
                        ? l10n.importReadingFiles(waiting)
                        // A screenshot of an account screen: a balance and no rows.
                        : state.rowCount == 0 && state.items.any((i) => i.facts.closing != null)
                            ? l10n.importReadyBalance
                            : l10n.importReadyRows(state.rowCount),
                    style: TextStyle(color: colors.textSecondary, fontSize: 13),
                  ),
                ]),
              ),
              Icon(Icons.chevron_right, color: colors.textTertiary),
            ]),
          ),
        ),
      ),
    );
  }
}

/// Everything read from the files in the inbox, ticked where Qima is
/// fairly sure, for the person to check before anything is added.
class ImportReviewScreen extends StatefulWidget {
  const ImportReviewScreen({super.key});

  static Future<void> open(BuildContext context) =>
      Navigator.of(context).push(MaterialPageRoute(builder: (_) => const ImportReviewScreen()));

  /// Whether the review is on screen: nothing is added behind the person's
  /// back while they check it.
  static bool get showing => _showing > 0;
  static int _showing = 0;

  @override
  State<ImportReviewScreen> createState() => _ImportReviewScreenState();
}

class _ImportReviewScreenState extends State<ImportReviewScreen> {
  /// The person's own account for a file, by file id.
  final Map<String, String> _accountOf = {};
  final Map<String, bool> _ticked = {};
  final Map<String, bool> _isIn = {};
  final Map<String, String> _category = {};

  /// Rows the person corrected (name, amount, date), by candidate key.
  final Map<String, StatementRow> _edited = {};

  /// Rows whose correction the person wants kept as a rule.
  final Map<String, bool> _always = {};

  /// Per account id: whether to bring it to the balance read, and how.
  final Map<String, bool> _fixBalance = {};
  final Map<String, BalanceWay> _balanceWay = {};
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    ImportReviewScreen._showing++;
    // The review is open: the "messages to check" notification has done its job.
    unawaited(BankMessages.clearNotification());
  }

  @override
  void dispose() {
    ImportReviewScreen._showing--;
    super.dispose();
  }

  bool _tickedOf(ImportCandidate c) => _ticked[c.key] ?? c.suggested;

  /// The inbox's files by the account each goes to, in the order the
  /// accounts first come up, each with its rows planned against it.
  List<_Group> _groups(MoneyState money, ImportState imports) {
    final accounts = money.balanceAccounts.where(ImportPlanner.canHoldStatement).toList();
    final placed = ImportPlanner.accountsFor(
      files: [for (final i in imports.items) (id: i.id, message: i.file.message, sender: i.file.sender, rows: _rowsOf(i), facts: i.facts)],
      accounts: accounts,
      entries: money.entries,
      senders: money.settings.messageSenders,
      chosen: _accountOf,
    );
    final byAccount = <String, List<ImportItem>>{};
    final account = <String, BookAccount>{};
    for (final i in imports.items) {
      final a = placed[i.id]?.account;
      if (a == null) continue;
      account[a.id] = a;
      (byAccount[a.id] ??= []).add(i);
    }
    // Rows added or skipped one at a time are out of the review.
    String key(ImportItem i, int row) => '${i.id}:$row';
    final settled = {
      for (final i in imports.items)
        for (final row in i.settled.keys) key(i, row),
    };
    final added = {
      for (final i in imports.items)
        for (final MapEntry(key: row, value: wasAdded) in i.settled.entries)
          if (wasAdded) key(i, row),
    };
    return [
      for (final MapEntry(key: id, value: items) in byAccount.entries)
        _Group(account[id]!, items, [
          for (final c in ImportPlanner.plan(
              files: [for (final i in items) (i.id, _rowsOf(i))],
              account: account[id]!,
              book: money.book,
              rules: money.settings.categoryRules,
              added: added,
              learned: money.settings.merchantRules))
            if (!settled.contains(c.key)) c,
        ]),
    ];
  }

  /// A row as it goes into the book: corrected, and the way it was set to go.
  StatementRow _asAdded(String key, StatementRow row) => row.copyWith(amount: (_isIn[key] ?? row.isIn) ? row.amount.abs() : -row.amount.abs());

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;
    final money = context.watch<MoneyCubit>().state;
    final imports = context.watch<ImportCubit>().state;
    final builder = context.read<MoneyCubit>().builder;
    final accounts = money.balanceAccounts.where(ImportPlanner.canHoldStatement).toList();
    final groups = _groups(money, imports);
    final chosenCount = groups.fold(0, (n, g) => n + g.candidates.where(_tickedOf).length);
    final balances = {
      for (final g in groups)
        if (!imports.reading) g.account.id: _balance(g, money.book, builder),
    };
    // A statement or loan screen with no new rows can still set the balance.
    bool applies(_Group g) {
      final b = balances[g.account.id];
      return b != null && (_fixBalance[g.account.id] ?? b.suggested);
    }

    final applyBalance = groups.any(applies);

    final body = <Widget>[];
    if (accounts.isEmpty) {
      body.add(MoneyEmpty(
        icon: Icons.account_balance_outlined,
        title: l10n.importNoAccountTitle,
        message: imports.items.every((i) => i.file.message) ? l10n.importNoAccountMessagesBody : l10n.importNoAccountBody,
        action: l10n.accountAdd,
        onAction: () => AccountEditorScreen.open(context, types: const [AccountType.debit, AccountType.credit, AccountType.cash]),
      ));
    }
    body.add(Padding(
      padding: const EdgeInsets.only(bottom: DS.spaceMD),
      child: Row(children: [
        Icon(Icons.lock_outline, size: 14, color: colors.textTertiary),
        const SizedBox(width: DS.spaceXS),
        Expanded(child: Text(l10n.importReadOnDevice, style: TextStyle(color: colors.textTertiary, fontSize: 12))),
      ]),
    ));
    // A Shortcuts automation made before senders were passed sends every
    // bank's messages without one, so they can't find their own account.
    if (imports.items.any((i) => i.file.message && i.file.sender == null)) {
      body.add(Padding(
        padding: const EdgeInsets.only(bottom: DS.spaceMD),
        child: InkWell(
          key: const ValueKey('importNoSender'),
          borderRadius: BorderRadius.circular(DS.radiusTile),
          onTap: () => BankMessagesScreen.open(context),
          child: Row(children: [
            Icon(Icons.info_outline, size: 16, color: colors.textSecondary),
            const SizedBox(width: DS.spaceXS),
            Expanded(child: Text(l10n.importMessageNoSender, style: TextStyle(color: colors.textSecondary, fontSize: 13))),
            Icon(Icons.chevron_right, size: 16, color: colors.textTertiary),
          ]),
        ),
      ));
    }
    if (imports.isEmpty) {
      body.add(MoneyEmpty(icon: Icons.inbox_outlined, title: l10n.importEmpty, message: l10n.importShareTip));
    }

    for (final g in groups) {
      final account = g.account;
      final byFile = <String, List<ImportCandidate>>{};
      for (final c in g.candidates) {
        (byFile[c.fileId] ??= []).add(c);
      }
      final messagesOnly = g.items.every((i) => i.file.message);
      body.add(Padding(
        padding: const EdgeInsets.only(bottom: DS.spaceSM),
        child: AccountPicker(
          key: ValueKey('importAccount-${account.id}'),
          label: messagesOnly ? l10n.importMessagesInto : l10n.importIntoAccount,
          accounts: accounts,
          value: account,
          onChanged: (a) => setState(() {
            if (a == null) return;
            for (final i in g.items) {
              _accountOf[i.id] = a.id;
            }
            _fixBalance.remove(a.id);
            _balanceWay.remove(a.id);
          }),
        ),
      ));
      final balance = balances[account.id];
      if (balance != null) body.add(_balanceTile(account, balance));

      for (final item in g.items) {
        final rows = byFile[item.id] ?? const <ImportCandidate>[];
        final status = switch (item.status) {
          ImportStatus.waiting => l10n.importStatusWaiting,
          ImportStatus.reading => l10n.importStatusReading,
          ImportStatus.alreadyImported => l10n.importStatusAlready,
          ImportStatus.unsupported => l10n.importStatusUnsupported,
          ImportStatus.unreadable => l10n.importStatusUnreadable,
          ImportStatus.read => item.rows.isEmpty ? l10n.importStatusNothing : l10n.importRowFound(item.rows.length),
        };
        body.add(MoneySection(
          title: _title(item, l10n),
          trailing: Row(mainAxisSize: MainAxisSize.min, children: [
            // A message that went to the wrong account moves on its own;
            // the picker above moves the whole group.
            if (item.file.message && g.items.length > 1 && accounts.length > 1)
              IconButton(
                key: ValueKey('importMove-${item.id}'),
                tooltip: l10n.importMoveMessage,
                visualDensity: VisualDensity.compact,
                icon: const Icon(Icons.drive_file_move_outline, size: 18),
                onPressed: _saving ? null : () => _move(item, account, accounts),
              ),
            IconButton(
              tooltip: l10n.importRemoveFile,
              visualDensity: VisualDensity.compact,
              icon: const Icon(Icons.close, size: 18),
              onPressed: _saving ? null : () => context.read<ImportCubit>().remove([item.id]),
            ),
          ]),
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(DS.spaceMD, 0, DS.spaceMD, DS.spaceXS),
              child: Row(children: [
                if (!item.done) ...[
                  const SizedBox(width: 12, height: 12, child: CircularProgressIndicator(strokeWidth: 1.5)),
                  const SizedBox(width: DS.spaceXS),
                ],
                Expanded(child: Text(status, style: TextStyle(color: colors.textTertiary, fontSize: 12))),
              ]),
            ),
            if (item.status == ImportStatus.read && !item.facts.isEmpty)
              _FactsLine(
                facts: item.facts,
                // The check runs on what was added one at a time and what
                // will be added: the ticked rows, as corrected, each the
                // way it was set to go.
                rows: [
                  for (final MapEntry(key: row, value: wasAdded) in item.settled.entries)
                    if (wasAdded) _asAdded('${item.id}:$row', _rowsOf(item)[row]),
                  for (final c in rows)
                    if (_tickedOf(c)) _asAdded(c.key, c.row),
                ],
                currency: item.facts.currency ?? account.currency ?? '',
              ),
            for (final c in rows)
              _CandidateRow(
                candidate: c,
                alias: _edited.containsKey(c.key) ? null : c.alias,
                currency: c.row.currency ?? account.currency ?? '',
                ticked: _tickedOf(c),
                isIn: _isIn[c.key] ?? c.row.isIn,
                categoryName: _categoryName(l10n, money.book.accounts[_category[c.key] ?? c.categoryId] ?? money.book.accounts.values.first, isIn: _isIn[c.key] ?? c.row.isIn),
                onTicked: (v) => setState(() => _ticked[c.key] = v),
                onTap: () => _edit(c, money, account, item, accounts),
                onAdd: _saving ? null : () => _addOne(c),
                onSkip: _saving ? null : () => _skipOne(c),
              ),
          ],
        ));
      }
    }
    // Without an account to put them in, files are listed without rows.
    if (groups.isEmpty) {
      for (final item in imports.items) {
        body.add(MoneySection(
          title: _title(item, l10n),
          trailing: IconButton(
            tooltip: l10n.importRemoveFile,
            visualDensity: VisualDensity.compact,
            icon: const Icon(Icons.close, size: 18),
            onPressed: _saving ? null : () => context.read<ImportCubit>().remove([item.id]),
          ),
          children: const [],
        ));
      }
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.importReviewTitle),
        actions: [
          const HelpButton(topic: HelpTopicId.importStatement),
          if (!imports.isEmpty)
            TextButton(onPressed: _saving ? null : () => _discardAll(imports), child: Text(l10n.importDiscardAll)),
        ],
      ),
      body: ListView(padding: const EdgeInsets.fromLTRB(DS.spaceMD, DS.spaceSM, DS.spaceMD, DS.spaceLG), children: body),
      bottomNavigationBar: groups.isEmpty || imports.isEmpty
          ? null
          : SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(DS.spaceMD, DS.spaceXS, DS.spaceMD, DS.spaceSM),
                child: FilledButton(
                  key: const ValueKey('importAdd'),
                  onPressed: _saving || (chosenCount == 0 && imports.reading)
                      ? null
                      : chosenCount == 0 && !applyBalance
                          ? () => _discardAll(imports)
                          : () => _add(imports),
                  child: Text(chosenCount > 0
                      ? l10n.importAddCount(chosenCount)
                      : applyBalance
                          ? l10n.importApplyBalance
                          : l10n.importDiscardAll),
                ),
              ),
            ),
    );
  }

  /// Puts one message in another account.
  Future<void> _move(ImportItem item, BookAccount current, List<BookAccount> accounts) async {
    final picked = await _pickAccount(context, current, accounts);
    if (picked == null || picked == current.id || !mounted) return;
    setState(() => _accountOf[item.id] = picked);
  }

  static bool _isRepayment(EntryTemplate t) => t == EntryTemplate.repaymentIn || t == EntryTemplate.repaymentOut;

  /// Asks who a row was lent to, borrowed from or settled with. A repayment
  /// picks from [known], the people something is open with; lending and
  /// borrowing take a name, which may be someone new. Null when the person
  /// backs out.
  Future<BookAccount?> _pickPerson(BuildContext context, EntryTemplate template, List<BookAccount> known, String currency) async {
    final l10n = AppLocalizations.of(context)!;
    final money = context.read<MoneyCubit>();
    if (_isRepayment(template)) {
      final id = await showModalBottomSheet<String>(
        context: context,
        showDragHandle: true,
        useSafeArea: true,
        builder: (sheet) => SafeArea(
          child: ListView(shrinkWrap: true, children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(DS.spaceMD, 0, DS.spaceMD, DS.spaceXS),
              child: Text(l10n.template(template), style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
            ),
            for (final a in known)
              ListTile(
                key: ValueKey('importPersonPick-${a.id}'),
                leading: Icon(MoneyIcons.account(a)),
                title: Text(l10n.accountName(a)),
                onTap: () => Navigator.of(sheet).pop(a.id),
              ),
          ]),
        ),
      );
      return known.where((a) => a.id == id).firstOrNull;
    }
    final name = await showDialog<String>(context: context, builder: (_) => _PersonNameDialog(title: l10n.template(template)));
    if (name == null || name.isEmpty) return null;
    return money.personAccount(name, currency, owesMe: template == EntryTemplate.lent);
  }

  /// Asks which of [accounts] a message or a row belongs to; null when the
  /// person backs out.
  Future<String?> _pickAccount(BuildContext context, BookAccount current, List<BookAccount> accounts) {
    final l10n = AppLocalizations.of(context)!;
    return showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      useSafeArea: true,
      builder: (sheet) => SafeArea(
        child: ListView(shrinkWrap: true, children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(DS.spaceMD, 0, DS.spaceMD, DS.spaceXS),
            child: Text(l10n.importMoveMessage, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
          ),
          for (final a in accounts)
            ListTile(
              key: ValueKey('importMoveTo-${a.id}'),
              leading: Icon(MoneyIcons.account(a)),
              title: Text(l10n.accountName(a)),
              trailing: a.id == current.id ? Icon(Icons.check, color: sheet.colors.brandText) : null,
              onTap: () => Navigator.of(sheet).pop(a.id),
            ),
        ]),
      ),
    );
  }

  /// A file's rows with the person's corrections in.
  List<StatementRow> _rowsOf(ImportItem item) => [
        for (var i = 0; i < item.rows.length; i++) _edited['${item.id}:$i'] ?? item.rows[i],
      ];

  String _categoryName(AppLocalizations l10n, BookAccount a, {required bool isIn}) {
    final person = ImportPlanner.personTemplate(a, isIn: isIn);
    if (person != null) return '${l10n.template(person)} · ${l10n.accountName(a)}';
    return a.side.onBalanceSheet ? l10n.importTransferWith(l10n.accountName(a)) : l10n.accountName(a);
  }

  /// Lets the person correct a row before it is added: its name, amount,
  /// date and direction, the card or account it was on, and what it is (a
  /// category, or a move to or from another of their accounts). The account
  /// is the whole file's: a message is one row, and a statement's rows all
  /// came from the one account, so changing it moves them together.
  Future<void> _edit(ImportCandidate c, MoneyState money, BookAccount account, ImportItem item, List<BookAccount> accounts) async {
    final l10n = AppLocalizations.of(context)!;
    final currency = account.currency ?? 'SAR';
    var isIn = _isIn[c.key] ?? c.row.isIn;
    var category = _category[c.key] ?? c.categoryId;
    var date = c.row.date;
    var always = _always[c.key] ?? false;
    final nameText = c.row.description.isEmpty ? c.row.detail : c.row.description;
    final amountText = minorFieldText(MinorUnits.fromMajor(c.row.amount.abs(), currency), currency);
    var paidWith = account;
    String guessed() => ImportPlanner.guessCategory(c.row.description,
            detail: c.row.detail, isIn: isIn, categorizer: Categorizer(money.book, rules: money.settings.categoryRules, learned: money.settings.merchantRules))
        .categoryId;
    final result = await showModalBottomSheet<(bool, String, StatementRow, String, bool)>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => _SheetFields(name: nameText, amount: amountText, builder: (sheet, name, amount) => StatefulBuilder(builder: (sheet, setSheet) {
        final side = isIn ? AccountSide.income : AccountSide.spending;
        final cats = money.categories(side);
        final others = ImportPlanner.counterparts(money.balanceAccounts, paidWith);
        // Money back from a shop keeps its spending category (a refund).
        final options = isIn ? [...cats, ...money.categories(AccountSide.spending)] : cats;
        // People in the account's currency: who owes the person, and whom
        // the person owes.
        final people = [
          for (final a in money.accounts)
            if (!a.archived && a.currency == paidWith.currency && (a.type == AccountType.receivable || a.type == AccountType.payable)) a,
        ];
        final withPerson = people.where((a) => a.id == category).firstOrNull;
        if (!options.any((a) => a.id == category) && !others.any((a) => a.id == category) && withPerson == null) category = cats.firstOrNull?.id ?? category;
        StatementRow? edited() {
          final minor = parseMinor(amount.text, currency);
          if (minor == null || minor <= 0) return null;
          final text = name.text.trim();
          final major = MinorUnits.toMajor(minor, currency);
          final changedName = text != nameText;
          return StatementRow(
            date: date,
            dateGuessed: c.row.dateGuessed && date == c.row.date,
            description: changedName ? text : c.row.description,
            detail: changedName ? '' : c.row.detail,
            amount: isIn ? major : -major,
            signGuessed: false,
            currency: c.row.currency,
            balance: c.row.balance,
            line: c.row.line,
            doubtful: c.row.doubtful,
          );
        }

        void done(String id) {
          final row = edited();
          if (row == null) return;
          Navigator.of(sheet).pop((isIn, id, row, paidWith.id, always));
        }

        Widget tile(BookAccount a, {required String title}) => ListTile(
              key: ValueKey('importPick-${a.id}'),
              leading: Icon(MoneyIcons.account(a)),
              title: Text(title),
              trailing: a.id == category ? Icon(Icons.check, color: sheet.colors.brandText) : null,
              onTap: () => done(a.id),
            );
        // A move between accounts is taken back by tapping it again: the
        // row is then an ordinary one, in the category it would have had.
        Widget otherTile(BookAccount a) => ListTile(
              key: ValueKey('importPick-${a.id}'),
              leading: Icon(MoneyIcons.account(a)),
              title: Text(l10n.accountName(a)),
              trailing: a.id == category ? Icon(Icons.check, color: sheet.colors.brandText) : null,
              onTap: () => a.id == category ? setSheet(() => category = guessed()) : done(a.id),
            );
        final heading = TextStyle(color: sheet.colors.textSecondary, fontSize: 13, fontWeight: FontWeight.w700);
        return SafeArea(
          child: Padding(
            padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(sheet).bottom),
            child: ListView(shrinkWrap: true, padding: const EdgeInsets.only(bottom: DS.spaceMD), children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: DS.spaceMD),
                child: Row(children: [
                  Expanded(child: Text(l10n.importEditRow, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700))),
                  TextButton(key: const ValueKey('importRowDone'), onPressed: () => done(category), child: Text(l10n.commonDone)),
                ]),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(DS.spaceMD, DS.spaceSM, DS.spaceMD, 0),
                child: TextField(
                  key: const ValueKey('importRowName'),
                  controller: name,
                  decoration: InputDecoration(labelText: l10n.importRowName, border: const OutlineInputBorder()),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(DS.spaceMD, DS.spaceSM, DS.spaceMD, 0),
                child: AmountField(key: const ValueKey('importRowAmount'), controller: amount, label: l10n.entryAmount, currency: currency),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(DS.spaceMD, DS.spaceSM, DS.spaceMD, 0),
                child: DateField(label: l10n.entryDate, value: date, onChanged: (d) => setSheet(() => date = DateTime(d.year, d.month, d.day, date.hour, date.minute))),
              ),
              Padding(
                padding: const EdgeInsets.all(DS.spaceMD),
                child: SegmentedButton<bool>(
                  segments: [
                    ButtonSegment(value: false, label: Text(l10n.moneyOut), icon: const Icon(Icons.north_east, size: 16)),
                    ButtonSegment(value: true, label: Text(l10n.moneyIn), icon: const Icon(Icons.south_west, size: 16)),
                  ],
                  selected: {isIn},
                  onSelectionChanged: (v) => setSheet(() {
                    isIn = v.first;
                    if (others.any((a) => a.id == category) || withPerson != null) return;
                    category = guessed();
                  }),
                ),
              ),
              if (accounts.length > 1) ...[
                Padding(padding: const EdgeInsets.symmetric(horizontal: DS.spaceMD), child: Text(l10n.importRowAccount, style: heading)),
                ListTile(
                  key: const ValueKey('importRowAccount'),
                  leading: Icon(MoneyIcons.account(paidWith)),
                  title: Text(l10n.accountName(paidWith)),
                  subtitle: item.rows.length > 1 ? Text(l10n.importRowAccountWholeFile) : null,
                  trailing: const Icon(Icons.unfold_more),
                  onTap: () async {
                    final picked = await _pickAccount(sheet, paidWith, accounts);
                    final to = accounts.where((a) => a.id == picked).firstOrNull;
                    if (to == null || !sheet.mounted) return;
                    setSheet(() {
                      paidWith = to;
                      // It can't be a move to the account it is on.
                      if (category == to.id) category = guessed();
                    });
                  },
                ),
                const SizedBox(height: DS.spaceSM),
              ],
              SwitchListTile(
                key: const ValueKey('importAlways'),
                value: always,
                onChanged: (v) => setSheet(() => always = v),
                title: Text(l10n.ruleAlwaysDoThis),
                subtitle: Text(l10n.importAlwaysHint),
              ),
              if (others.isNotEmpty) ...[
                Padding(padding: const EdgeInsets.symmetric(horizontal: DS.spaceMD), child: Text(l10n.importBetweenAccounts, style: heading)),
                for (final a in others) otherTile(a),
                const SizedBox(height: DS.spaceSM),
              ],
              if (money.settings.has(MoneyFeature.people)) ...[
                Padding(padding: const EdgeInsets.symmetric(horizontal: DS.spaceMD), child: Text(l10n.featPeople, style: heading)),
                // Money out is lent or pays someone back; money in is
                // borrowed or someone paying back. A repayment needs someone
                // there is something open with.
                for (final template in isIn ? const [EntryTemplate.borrowed, EntryTemplate.repaymentIn] : const [EntryTemplate.lent, EntryTemplate.repaymentOut])
                  if (!_isRepayment(template) || people.any((a) => ImportPlanner.personTemplate(a, isIn: isIn) == template))
                    ListTile(
                      key: ValueKey('importPerson-${template.name}'),
                      leading: Icon(MoneyIcons.template(template)),
                      title: Text(l10n.template(template)),
                      subtitle: withPerson != null && ImportPlanner.personTemplate(withPerson, isIn: isIn) == template ? Text(l10n.accountName(withPerson)) : null,
                      trailing: withPerson != null && ImportPlanner.personTemplate(withPerson, isIn: isIn) == template ? Icon(Icons.check, color: sheet.colors.brandText) : null,
                      onTap: () async {
                        // Tapping the ticked one takes it back, as for a move.
                        if (withPerson != null && ImportPlanner.personTemplate(withPerson, isIn: isIn) == template) return setSheet(() => category = guessed());
                        final person = await _pickPerson(sheet, template, [for (final a in people) if (ImportPlanner.personTemplate(a, isIn: isIn) == template) a], paidWith.currency ?? currency);
                        if (person != null && sheet.mounted) done(person.id);
                      },
                    ),
                const SizedBox(height: DS.spaceSM),
              ],
              Padding(padding: const EdgeInsets.symmetric(horizontal: DS.spaceMD), child: Text(l10n.importCategory, style: heading)),
              for (final a in options) tile(a, title: l10n.accountName(a)),
            ]),
          ),
        );
      })),
    );
    if (result == null || !mounted) return;
    setState(() {
      _isIn[c.key] = result.$1;
      _category[c.key] = result.$2;
      if (result.$4 != account.id) _accountOf[item.id] = result.$4;
      if (result.$3 != c.row) _edited[c.key] = result.$3;
      _always[c.key] = result.$5;
      _ticked[c.key] = true;
    });
  }

  Future<void> _add(ImportState imports) async {
    final l10n = AppLocalizations.of(context)!;
    final money = context.read<MoneyCubit>();
    final importer = context.read<ImportCubit>();
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    setState(() => _saving = true);
    try {
      final book = money.state.book;
      final builder = money.builder;
      final groups = _groups(money.state, imports);
      final entries = <BookEntry>[], fixes = <BookEntry>[];
      final snapshots = <BalanceSnapshot>[];
      final chosen = <ImportCandidate>[];
      for (final g in groups) {
        final ticked = g.candidates.where(_tickedOf).toList();
        chosen.addAll(ticked);
        final added = _entries(g.account, ticked, book, builder, fromPicture: g.items.any((i) => _picture(i.file.name)));
        entries.addAll(added);
        final fix = _balance(g, book, builder, entries: added);
        final booked = fix != null && (_fixBalance[g.account.id] ?? fix.suggested);
        if (booked) fixes.add(fix.entry);
        // The balance the files gave, kept to check the book against later.
        final shown = ImportPlanner.statementBalance([for (final i in g.items) if (i.status == ImportStatus.read) (i.facts, i.rows)], g.account);
        if (shown != null) {
          snapshots.add(BalanceSnapshot(
            id: money.newId(),
            accountId: g.account.id,
            date: shown.date,
            amount: MinorUnits.fromMajor(shown.closing, g.account.currency ?? 'SAR'),
            source: g.items.every((i) => StatementFiles.images.contains(i.file.name.split('.').last.toLowerCase())) ? SnapshotSource.screenshot : SnapshotSource.statement,
            resolution: booked ? SnapshotResolution.booked : SnapshotResolution.none,
            bookedEntryId: booked ? fix.entry.id : null,
          ));
        }
      }
      final finished = [for (final i in imports.items) if (i.done) i];
      // Learned before the files leave the inbox: shapes need their text.
      final shapes = await _shapes(groups, importer);
      // Only a file that added something counts as imported, so one left
      // out whole can be shared again.
      final addedFrom = {for (final c in chosen) c.fileId};
      await money.importEntries([...entries, ...fixes], fileHashes: [
        for (final i in finished)
          if (i.status == ImportStatus.read && (addedFrom.contains(i.id) || i.settled.containsValue(true))) ?i.hash,
      ]);
      for (final g in groups) {
        await _keepRefs(money, g);
      }
      for (final s in snapshots) {
        await money.saveSnapshot(s);
      }
      await money.learnCategories(_picked(chosen.where((c) => _always[c.key] != true).toList(), book));
      for (final rule in _rules(chosen, groups, book, money)) {
        await money.saveRule(rule);
      }
      await money.learnMessages(senders: _senders(groups), shapes: shapes);
      await importer.remove(finished.map((i) => i.id));
      if (entries.isNotEmpty) messenger.showSnackBar(SnackBar(content: Text(l10n.importAdded(entries.length))));
      if (importer.state.isEmpty) navigator.pop();
    } on BookRejected catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(e.issues.map((i) => i.detail).join('\n'))));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  /// Adds one row now, as it stands on the screen, and takes it out of the
  /// review. The rest of its file waits.
  Future<void> _addOne(ImportCandidate c) async {
    final l10n = AppLocalizations.of(context)!;
    final money = context.read<MoneyCubit>();
    final importer = context.read<ImportCubit>();
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    final group = _groups(money.state, importer.state).where((g) => g.candidates.any((x) => x.key == c.key)).firstOrNull;
    final item = group?.items.where((i) => i.id == c.fileId).firstOrNull;
    if (group == null || item == null) return;
    setState(() {
      _saving = true;
      _ticked[c.key] = true;
    });
    try {
      // What the bulk add learns from a batch, from this row alone.
      final alone = _Group(group.account, [item], [c]);
      final book = money.state.book;
      final shapes = await _shapes([alone], importer);
      await money.importEntries(_entries(group.account, [c], book, money.builder));
      importer.settle(item.id, c.index, added: true);
      await _keepRefs(money, alone);
      await money.learnCategories(_picked([c], book));
      await money.learnMessages(senders: _senders([alone]), shapes: shapes);
      messenger.showSnackBar(SnackBar(content: Text(l10n.importAdded(1))));
      await _clearSettled(money, importer, navigator);
    } on BookRejected catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(e.issues.map((i) => i.detail).join('\n'))));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  /// Leaves one row out and takes it out of the review.
  Future<void> _skipOne(ImportCandidate c) async {
    final importer = context.read<ImportCubit>();
    final money = context.read<MoneyCubit>();
    final navigator = Navigator.of(context);
    setState(() => _saving = true);
    try {
      importer.settle(c.fileId, c.index, added: false);
      await _clearSettled(money, importer, navigator);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  /// Takes out of the inbox the files whose rows were all dealt with one at
  /// a time, remembering the ones that added something. A statement whose
  /// balance the book doesn't agree with yet stays, for the offer to bring
  /// the account to it.
  Future<void> _clearSettled(MoneyCubit money, ImportCubit importer, NavigatorState navigator) async {
    final finished = <ImportItem>[];
    for (final g in _groups(money.state, importer.state)) {
      final offer = _balance(g, money.state.book, money.builder);
      finished.addAll(g.items.where((i) => i.rows.isNotEmpty && i.openRows == 0 && (i.file.message || offer == null)));
    }
    if (finished.isEmpty) return;
    await money.markImported([for (final i in finished) if (i.settled.containsValue(true)) ?i.hash]);
    await importer.remove(finished.map((i) => i.id));
    if (importer.state.isEmpty && mounted) navigator.pop();
  }

  /// The account each sender's messages went to, from messages that added
  /// something.
  Map<String, String> _senders(List<_Group> groups) => {
        for (final g in groups)
          for (final i in g.items)
            if (i.file.message && senderKey(i.file.sender).isNotEmpty && g.candidates.any((c) => c.fileId == i.id && _tickedOf(c)))
              senderKey(i.file.sender): g.account.id,
      };

  /// How senders write the messages the person corrected (amount, name or
  /// direction), so the next one like it is read right.
  Future<List<MessageShape>> _shapes(List<_Group> groups, ImportCubit importer) async {
    final out = <MessageShape>[];
    for (final g in groups) {
      for (final item in g.items) {
        if (!item.file.message || item.status != ImportStatus.read) continue;
        String? text;
        for (var i = 0; i < item.rows.length; i++) {
          final key = '${item.id}:$i';
          if (!g.candidates.any((c) => c.key == key && _tickedOf(c))) continue;
          // Only what the person set themselves teaches a shape; a guess
          // they let through does not.
          if (!_edited.containsKey(key) && !_isIn.containsKey(key)) continue;
          final read = item.rows[i];
          final row = _edited[key] ?? read;
          final isIn = _isIn[key] ?? row.isIn;
          final corrected = row.copyWith(amount: isIn ? row.amount.abs() : -row.amount.abs());
          final changed = (corrected.amount.abs() - read.amount.abs()).abs() > 0.0005 ||
              corrected.description != read.description ||
              corrected.isIn != read.isIn ||
              read.signGuessed;
          if (!changed) continue;
          text ??= await importer.text(item.file);
          if (text == null) break;
          final shape = MessageShape.learn(text: text, sender: item.file.sender ?? '', corrected: corrected, reader: StatementReader(received: item.file.receivedAt));
          if (shape != null) out.add(shape);
        }
      }
    }
    return out;
  }

  /// The categories the person picked over the guess, to use for those
  /// merchants next time.
  Map<String, String> _picked(List<ImportCandidate> chosen, Book book) {
    final out = <String, String>{};
    for (final c in chosen) {
      final picked = _category[c.key];
      final category = picked == null ? null : book.accounts[picked];
      if (category == null || picked == c.categoryId || Categorizer.isUncategorized(picked!) || category.side.onBalanceSheet) continue;
      var key = Categorizer.merchantKey(c.row.description);
      if (key.isEmpty) key = Categorizer.merchantKey(c.row.detail);
      if (key.isNotEmpty) out[Categorizer.ruleKey(key, isIn: category.side == AccountSide.income)] = category.id;
    }
    return out;
  }

  /// The rules the person asked for with Always do this: the row's
  /// merchant (or payee), the name they gave it and the category they
  /// picked.
  List<MerchantRule> _rules(List<ImportCandidate> chosen, List<_Group> groups, Book book, MoneyCubit money) {
    final out = <MerchantRule>[];
    for (final c in chosen) {
      if (_always[c.key] != true) continue;
      final item = [for (final g in groups) ...g.items].where((i) => i.id == c.fileId).firstOrNull;
      final read = item == null ? c.row : item.rows[int.parse(c.key.substring(c.key.lastIndexOf(':') + 1))];
      final isIn = _isIn[c.key] ?? c.row.isIn;
      final category = book.accounts[_category[c.key] ?? c.categoryId];
      final renamed = c.row.description != read.description ? c.row.description.trim() : null;
      final suggested = RuleEngine.suggestFor(RuleSubject.ofRow(read, isIn: isIn), id: money.newId());
      final rule = MerchantRule(
        id: suggested.id,
        field: suggested.field,
        pattern: suggested.pattern,
        isIn: isIn,
        displayName: renamed == null || renamed.isEmpty ? c.alias : renamed,
        categoryId: category == null || category.side.onBalanceSheet || Categorizer.isUncategorized(category.id) ? null : category.id,
        business: c.business,
      );
      if (!rule.isEmpty && rule.isValid) out.add(rule);
    }
    return out;
  }

  List<BookEntry> _entries(BookAccount account, List<ImportCandidate> chosen, Book book, EntryBuilder builder, {bool fromPicture = false}) => [
        for (final c in chosen)
          if (book.accounts[_category[c.key] ?? c.categoryId]! case final category)
            ImportPlanner.entryFor(
              builder: builder,
              account: account,
              category: category,
              row: c.row,
              isIn: _isIn[c.key] ?? c.row.isIn,
              // A name the person typed wins over the rule's.
              alias: _edited.containsKey(c.key) ? null : c.alias,
              business: c.business,
              // A row the person looked at and set needs no question later.
              doubts: _touched(c.key) ? const {} : ImportPlanner.doubtsOf(c.row, betweenOwnAccounts: category.side.onBalanceSheet, fromPicture: fromPicture),
            ),
      ];

  bool _touched(String key) => _edited.containsKey(key) || _isIn.containsKey(key) || _category.containsKey(key);

  /// The entry that brings [g]'s account to the closing balance its files
  /// give, with the ticked rows in, and the figures to explain it. Null
  /// when they give no balance or the book already agrees.
  _BalanceFix? _balance(_Group g, Book book, EntryBuilder builder, {List<BookEntry>? entries}) {
    final account = g.account;
    final readFiles = [for (final i in g.items) if (i.status == ImportStatus.read) i];
    final balance = ImportPlanner.statementBalance([for (final i in readFiles) (i.facts, i.rows)], account);
    if (balance == null) return null;
    final added = entries ?? _entries(account, g.candidates.where(_tickedOf).toList(), book, builder);
    final fix = ImportPlanner.balanceEntry(
        builder: builder, book: book, account: account, added: added, balance: balance, way: _balanceWay[account.id] ?? BalanceWay.opening);
    if (fix == null) return null;
    return _BalanceFix(fix.entry, balance, account.currency ?? '',
        delta: fix.statement - fix.tracked, tracked: fix.tracked, opening: fix.fresh, balanceOnly: readFiles.every((i) => i.rows.isEmpty));
  }

  Widget _balanceTile(BookAccount account, _BalanceFix fix) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;
    final locale = Localizations.localeOf(context).toLanguageTag();
    String amount(int minor) => moneyText(MinorUnits.toMajor(minor, fix.currency), fix.currency, hidden: false);
    final on = _fixBalance[account.id] ?? fix.suggested;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        CheckboxListTile(
          key: ValueKey('importBalance-${account.id}'),
          contentPadding: EdgeInsets.zero,
          controlAffinity: ListTileControlAffinity.leading,
          value: on,
          onChanged: _saving ? null : (v) => setState(() => _fixBalance[account.id] = v ?? false),
          title: Text(
            fix.opening ? l10n.importOpeningBalance(amount(fix.delta)) : l10n.importMatchBalance(amount(fix.delta + fix.tracked)),
            style: TextStyle(color: colors.textPrimary, fontSize: 15, fontWeight: FontWeight.w500),
          ),
          subtitle: Text(
            l10n.importBalanceDetail(DateFormat.yMMMd(locale).format(fix.balance.date), amount(fix.tracked)),
            style: TextStyle(color: colors.textTertiary, fontSize: 12),
          ),
        ),
        // A first balance is simply the opening; a later one can be either.
        if (on && !fix.opening)
          Padding(
            padding: const EdgeInsetsDirectional.only(start: 40),
            child: BalanceWayPicker(
                value: _balanceWay[account.id] ?? BalanceWay.opening,
                onChanged: _saving ? null : (w) => setState(() => _balanceWay[account.id] = w)),
          ),
      ],
    );
  }

  /// Remembers on [g]'s account the account or card numbers its files name,
  /// and takes them off any other account, so the next statement or message
  /// from it is matched straight away: one set shared by all its
  /// statements, and each message's own (from messages that added
  /// something).
  Future<void> _keepRefs(MoneyCubit money, _Group g) async {
    final read = [for (final i in g.items) if (i.status == ImportStatus.read) i];
    final keep = {
      ...ImportPlanner.refsToKeep([for (final i in read) if (!i.file.message) i.facts]),
      for (final i in read)
        if (i.file.message && g.candidates.any((c) => c.fileId == i.id && _tickedOf(c))) ...ImportPlanner.refsToKeep([i.facts]),
    };
    if (keep.isEmpty) return;
    final current = money.state.book.accounts[g.account.id] ?? g.account;
    if (keep.every(current.statementRefs.contains)) return;
    await money.giveStatementRefs(current, {...current.statementRefs, ...keep}.toList());
  }

  Future<void> _discardAll(ImportState imports) async {
    final l10n = AppLocalizations.of(context)!;
    final importer = context.read<ImportCubit>();
    final navigator = Navigator.of(context);
    final yes = await showDialog<bool>(
      context: context,
      builder: (d) => AlertDialog(
        content: Text(l10n.importDiscardConfirm),
        actions: [
          TextButton(onPressed: () => Navigator.of(d).pop(false), child: Text(l10n.commonCancel)),
          TextButton(onPressed: () => Navigator.of(d).pop(true), child: Text(l10n.importDiscard)),
        ],
      ),
    );
    if (yes != true) return;
    await importer.remove(imports.items.map((i) => i.id));
    if (mounted) navigator.pop();
  }
}

/// Owns the row editor's text fields for as long as the sheet is on
/// screen, closing animation included.
/// Asks for a person's name, offering the people already in the book.
class _PersonNameDialog extends StatefulWidget {
  final String title;

  const _PersonNameDialog({required this.title});

  @override
  State<_PersonNameDialog> createState() => _PersonNameDialogState();
}

class _PersonNameDialogState extends State<_PersonNameDialog> {
  final _name = TextEditingController();

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return AlertDialog(
      title: Text(widget.title),
      content: PersonField(key: const ValueKey('importPersonName'), controller: _name, label: l10n.entryPerson),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(l10n.commonCancel)),
        FilledButton(key: const ValueKey('importPersonSave'), onPressed: () => Navigator.of(context).pop(_name.text.trim()), child: Text(l10n.commonDone)),
      ],
    );
  }
}

class _SheetFields extends StatefulWidget {
  final String name;
  final String amount;
  final Widget Function(BuildContext context, TextEditingController name, TextEditingController amount) builder;

  const _SheetFields({required this.name, required this.amount, required this.builder});

  @override
  State<_SheetFields> createState() => _SheetFieldsState();
}

class _SheetFieldsState extends State<_SheetFields> {
  late final _name = TextEditingController(text: widget.name);
  late final _amount = TextEditingController(text: widget.amount);

  @override
  void dispose() {
    _name.dispose();
    _amount.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.builder(context, _name, _amount);
}

/// What a matched entry is called on a flag: its merchant, else the text
/// it arrived as, else "Transaction".
String _matchName(AppLocalizations l10n, BookEntry? e) {
  if (e == null) return l10n.importEditRow;
  if (e.merchant.trim().isNotEmpty) return e.merchant.trim();
  if (e.rawMerchant.trim().isNotEmpty) return e.rawMerchant.trim();
  return l10n.importEditRow;
}

class _CandidateRow extends StatelessWidget {
  final ImportCandidate candidate;

  /// The rule's name for the row, unless the person renamed it.
  final String? alias;
  final String currency;
  final bool ticked;
  final bool isIn;
  final String categoryName;
  final ValueChanged<bool> onTicked;
  final VoidCallback onTap;

  /// Adds or skips this row alone; null while something is being saved.
  final VoidCallback? onAdd;
  final VoidCallback? onSkip;

  const _CandidateRow({
    required this.candidate,
    this.alias,
    required this.currency,
    required this.ticked,
    required this.isIn,
    required this.categoryName,
    required this.onTicked,
    required this.onTap,
    required this.onAdd,
    required this.onSkip,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;
    final row = candidate.row;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final notes = <(String, bool)>[
      if (candidate.flag == ImportFlag.inBook) (l10n.importFlagInBook, true),
      if (candidate.flag == ImportFlag.maybeInBook)
        (l10n.importFlagMaybeInBook(_matchName(l10n, candidate.match), DateFormat.MMMd(locale).format(candidate.match?.date ?? row.date)), true),
      if (candidate.flag == ImportFlag.repeated) (l10n.importFlagRepeated, true),
      if (candidate.flag == ImportFlag.otherCurrency) (l10n.importFlagCurrency(row.currency ?? ''), true),
      if (candidate.flag == ImportFlag.notTransaction) (l10n.importFlagNotTransaction, true),
      if (row.signGuessed && candidate.flag == null) (l10n.importSignGuessed, false),
      if (row.dateGuessed) (l10n.importDateGuessed, false),
    ];
    final amount = moneyText(row.amount.abs(), currency, hidden: false);
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(DS.spaceXS, DS.space2XS, DS.spaceXS, DS.space2XS),
        child: LayoutBuilder(builder: (context, constraints) => Row(children: [
          Checkbox(value: ticked, onChanged: (v) => onTicked(v ?? false)),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(alias ?? (row.description.isEmpty ? row.detail : row.description),
                  maxLines: 2, overflow: TextOverflow.ellipsis, style: TextStyle(color: colors.textPrimary, fontSize: 15, fontWeight: FontWeight.w500)),
              if (alias != null)
                Text(row.description.isEmpty ? row.detail : row.description,
                    maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: colors.textTertiary, fontSize: 12)),
              Text('${DateFormat.yMMMd(locale).format(row.date)} · $categoryName',
                  maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: colors.textTertiary, fontSize: 12)),
              for (final (text, warn) in notes)
                Text(text, maxLines: 2, overflow: TextOverflow.ellipsis, style: TextStyle(color: warn ? colors.down : colors.brandText, fontSize: 12)),
            ]),
          ),
          const SizedBox(width: DS.spaceSM),
          ConstrainedBox(
            constraints: BoxConstraints(maxWidth: constraints.maxWidth * 0.3),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: AlignmentDirectional.centerEnd,
              child: Directionality(
                textDirection: TextDirection.ltr,
                child: Text(isIn ? '+$amount' : '-$amount',
                    maxLines: 1, style: TextStyle(color: isIn ? colors.up : colors.textPrimary, fontSize: 15, fontWeight: FontWeight.w600)),
              ),
            ),
          ),
          IconButton(
            key: ValueKey('importAddRow-${candidate.key}'),
            tooltip: l10n.importAddRow,
            visualDensity: VisualDensity.compact,
            icon: Icon(Icons.check, size: 20, color: onAdd == null ? null : colors.up),
            onPressed: onAdd,
          ),
          IconButton(
            key: ValueKey('importSkipRow-${candidate.key}'),
            tooltip: l10n.importSkipRow,
            visualDensity: VisualDensity.compact,
            icon: const Icon(Icons.close, size: 20),
            onPressed: onSkip,
          ),
        ])),
      ),
    );
  }
}

/// A screenshot, photo or PDF: read from a picture or a page, where a
/// row read with doubt waits in Ask me.
bool _picture(String name) {
  final dot = name.lastIndexOf('.');
  final ext = dot < 0 ? '' : name.substring(dot + 1).toLowerCase();
  return ext == 'pdf' || StatementFiles.images.contains(ext);
}

/// A bank message by who sent it; a file by its name.
String _title(ImportItem item, AppLocalizations l10n) =>
    item.file.message && item.file.sender != null ? l10n.importMessageFrom(item.file.sender!) : item.file.name;

/// The files going to one account, and their rows planned against it.
class _Group {
  final BookAccount account;
  final List<ImportItem> items;
  final List<ImportCandidate> candidates;

  const _Group(this.account, this.items, this.candidates);
}

/// A balance entry offered on the review screen, with what it explains.
class _BalanceFix {
  final BookEntry entry;
  final StatementBalance balance;
  final String currency;

  /// What the entry adds to the account, as people read it, in minor units.
  final int delta;

  /// The account's balance on the statement's last day without the entry.
  final int tracked;

  /// The files gave a balance and no transactions, such as a screenshot of
  /// a banking app's account screen: setting the balance is why they came.
  final bool balanceOnly;

  /// The account had nothing before this import: the entry is its opening
  /// balance.
  final bool opening;

  const _BalanceFix(this.entry, this.balance, this.currency, {required this.delta, required this.tracked, required this.opening, required this.balanceOnly});

  /// Offered ticked: an opening balance, or a balance that came alone.
  /// A correction next to imported rows stays unticked, as the rows may
  /// already explain it.
  bool get suggested => opening || balanceOnly;
}

/// What a statement says about itself, under its file name: the account,
/// the period, the balances and whether the rows read add up to them.
class _FactsLine extends StatelessWidget {
  final StatementFacts facts;
  final List<StatementRow> rows;
  final String currency;

  const _FactsLine({required this.facts, required this.rows, required this.currency});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;
    final locale = Localizations.localeOf(context).toLanguageTag();
    String amount(double v) => moneyText(v, currency, hidden: false);
    final from = facts.from, to = facts.to;
    final about = [
      for (final r in facts.refs.take(2))
        switch (r.kind) {
          StatementRefKind.card => l10n.importRefCard(r.last4),
          StatementRefKind.account => l10n.importRefAccount(r.last4),
          StatementRefKind.iban => l10n.importRefIban(r.last4),
        },
      if (from != null && to != null) '${DateFormat.yMMMd(locale).format(from)} – ${DateFormat.yMMMd(locale).format(to)}',
    ];
    final opening = facts.opening, closing = facts.closing;
    final check = Reconciliation.of(facts, [for (final r in rows) if (!r.doubtful) r]);
    final style = TextStyle(color: colors.textTertiary, fontSize: 12);
    return Padding(
      padding: const EdgeInsets.fromLTRB(DS.spaceMD, 0, DS.spaceMD, DS.spaceXS),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        if (about.isNotEmpty) Text(about.join(' · '), maxLines: 2, overflow: TextOverflow.ellipsis, style: style),
        if (opening != null && closing != null)
          Text(l10n.importBalances(amount(opening), amount(closing)), maxLines: 2, overflow: TextOverflow.ellipsis, style: style),
        if (check != null)
          Row(children: [
            Icon(check.addsUp ? Icons.check_circle_outline : Icons.error_outline, size: 14, color: check.addsUp ? colors.up : colors.down),
            const SizedBox(width: DS.spaceXS),
            Expanded(
              child: Text(check.addsUp ? l10n.importAddsUp : l10n.importGap(amount(check.gap.abs())),
                  maxLines: 2, overflow: TextOverflow.ellipsis, style: TextStyle(color: check.addsUp ? colors.up : colors.down, fontSize: 12)),
            ),
          ]),
      ]),
    );
  }
}
