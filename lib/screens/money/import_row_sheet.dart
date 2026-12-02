import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart' as intl;

import '../../blocs/import_cubit.dart';
import '../../blocs/money_cubit.dart';
import '../../l10n/app_localizations.dart';
import '../../models/book_account.dart';
import '../../models/book_entry.dart';
import '../../models/categorizer.dart';
import '../../models/import_plan.dart';
import '../../models/minor_units.dart';
import '../../models/money_settings.dart';
import '../../models/statement_facts.dart';
import '../../models/statement_reader.dart';
import '../../theme/design_system.dart';
import '../../theme/money_labels.dart';
import '../../theme/qima_colors.dart';
import '../../widgets/money_widgets.dart';

/// What the person set on a row in [showImportRowSheet].
typedef ImportRowEdit = ({bool isIn, String categoryId, StatementRow row, String accountId, bool always});

/// What a row is, as the review shows it: a category, a move to or from
/// another of the person's accounts, or money lent, borrowed or paid back.
String importCategoryName(AppLocalizations l10n, BookAccount a, {required bool isIn}) {
  final person = ImportPlanner.personTemplate(a, isIn: isIn);
  if (person != null) return '${l10n.template(person)} · ${l10n.accountName(a)}';
  return a.side.onBalanceSheet ? l10n.importTransferWith(l10n.accountName(a)) : l10n.accountName(a);
}

/// Where in [text] the row's [name] and [amount] were written, in order,
/// for the message to show what was read from it. The amount is found
/// however the bank grouped it ("1,980.00", "1980", "١٬٩٨٠٫٠٠").
List<TextRange> readSpans(String text, {required String name, required double amount}) {
  final out = <TextRange>[];
  final wanted = amount.abs();
  for (final m in RegExp(r'[0-9٠-٩]+(?:[.,٫٬][0-9٠-٩]+)*').allMatches(text)) {
    final ascii = m[0]!.replaceAllMapped(RegExp('[٠-٩]'), (d) => String.fromCharCode(d[0]!.codeUnitAt(0) - 0x0660 + 0x30)).replaceAll('٬', ',').replaceAll('٫', '.');
    // "1,980.00" groups with commas; "1.980,00" groups with dots.
    final readings = [double.tryParse(ascii.replaceAll(',', '')), double.tryParse(ascii.replaceAll('.', '').replaceAll(',', '.'))];
    if (readings.any((v) => v != null && (v - wanted).abs() < 0.005)) {
      out.add(TextRange(start: m.start, end: m.end));
      break;
    }
  }
  final wantedName = name.trim();
  if (wantedName.length >= 2) {
    var at = text.indexOf(wantedName);
    if (at < 0 && text.toLowerCase().length == text.length) at = text.toLowerCase().indexOf(wantedName.toLowerCase());
    final range = TextRange(start: at, end: at + wantedName.length);
    if (at >= 0 && !out.any((r) => r.start < range.end && range.start < r.end)) out.add(range);
  }
  return out..sort((a, b) => a.start.compareTo(b.start));
}

bool _isRepayment(EntryTemplate t) => t == EntryTemplate.repaymentIn || t == EntryTemplate.repaymentOut;

/// Asks which of [accounts] a message or a row belongs to; null when the
/// person backs out.
Future<String?> pickImportAccount(BuildContext context, BookAccount current, List<BookAccount> accounts) {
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

/// Asks who a row was lent to, borrowed from or settled with. A repayment
/// picks from [known], the people something is open with; lending and
/// borrowing take a name, which may be someone new. Null when the person
/// backs out.
Future<BookAccount?> pickImportPerson(BuildContext context, MoneyCubit money, EntryTemplate template, List<BookAccount> known, String currency) async {
  final l10n = AppLocalizations.of(context)!;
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

/// Shows one row of the review: the bank's own message when it came as
/// one, with what was read from it marked, and under it that reading for
/// the person to correct (amount, direction, name, date, the card or
/// account it was on, and what it is). The account is the whole file's: a
/// message is one row, and a statement's rows all came from the one
/// account, so changing it moves them together. Null when the person backs
/// out.
Future<ImportRowEdit?> showImportRowSheet(
  BuildContext context, {
  required MoneyCubit money,
  required ImportCandidate candidate,
  required ImportItem item,
  required BookAccount account,
  required List<BookAccount> accounts,
  required bool isIn,
  required String categoryId,
  required bool always,
  Future<String?>? original,
}) =>
    showModalBottomSheet<ImportRowEdit>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => _ImportRowSheet(
          money: money, candidate: candidate, item: item, account: account, accounts: accounts, isIn: isIn, categoryId: categoryId, always: always, original: original),
    );

class _ImportRowSheet extends StatefulWidget {
  final MoneyCubit money;
  final ImportCandidate candidate;
  final ImportItem item;
  final BookAccount account;
  final List<BookAccount> accounts;
  final bool isIn;
  final String categoryId;
  final bool always;
  final Future<String?>? original;

  const _ImportRowSheet({
    required this.money,
    required this.candidate,
    required this.item,
    required this.account,
    required this.accounts,
    required this.isIn,
    required this.categoryId,
    required this.always,
    required this.original,
  });

  @override
  State<_ImportRowSheet> createState() => _ImportRowSheetState();
}

class _ImportRowSheetState extends State<_ImportRowSheet> {
  /// The picker's answer for "not a move, not a person after all".
  static const _takeBack = '\u0000back';

  StatementRow get _row => widget.candidate.row;
  late final String _currency = widget.account.currency ?? 'SAR';
  late final String _nameText = _row.description.isEmpty ? _row.detail : _row.description;
  late final _name = TextEditingController(text: _nameText);
  late final _amount = TextEditingController(text: minorFieldText(MinorUnits.fromMajor(_row.amount.abs(), _currency), _currency));
  late bool _isIn = widget.isIn;
  late bool _always = widget.always;
  late String _category = widget.categoryId;
  late DateTime _date = _row.date;
  late BookAccount _paidWith = widget.account;

  @override
  void initState() {
    super.initState();
    // A row whose category is no longer on offer starts on the first one.
    if (_kind(widget.money.state) == null) _category = widget.money.state.categories(_isIn ? AccountSide.income : AccountSide.spending).firstOrNull?.id ?? _category;
  }

  @override
  void dispose() {
    _name.dispose();
    _amount.dispose();
    super.dispose();
  }

  /// The categories on offer: money back from a shop keeps its spending
  /// category (a refund).
  List<BookAccount> _categories(MoneyState money) =>
      _isIn ? [...money.categories(AccountSide.income), ...money.categories(AccountSide.spending)] : money.categories(AccountSide.spending);

  List<BookAccount> _others(MoneyState money) => ImportPlanner.counterparts(money.balanceAccounts, _paidWith);

  /// People in the account's currency: who owes the person, and whom the
  /// person owes.
  List<BookAccount> _people(MoneyState money) => [
        for (final a in money.accounts)
          if (!a.archived && a.currency == _paidWith.currency && (a.type == AccountType.receivable || a.type == AccountType.payable)) a,
      ];

  /// The account [_category] names, among what is on offer.
  BookAccount? _kind(MoneyState money) =>
      [..._categories(money), ..._others(money), ..._people(money)].where((a) => a.id == _category).firstOrNull;

  String _guessed(MoneyState money) => ImportPlanner.guessCategory(_row.description,
          detail: _row.detail, isIn: _isIn, categorizer: Categorizer(money.book, rules: money.settings.categoryRules, learned: money.settings.merchantRules))
      .categoryId;

  StatementRow? _edited() {
    final minor = parseMinor(_amount.text, _currency);
    if (minor == null || minor <= 0) return null;
    final text = _name.text.trim();
    final major = MinorUnits.toMajor(minor, _currency);
    final changedName = text != _nameText;
    return StatementRow(
      date: _date,
      dateGuessed: _row.dateGuessed && _date == _row.date,
      description: changedName ? text : _row.description,
      detail: changedName ? '' : _row.detail,
      amount: _isIn ? major : -major,
      signGuessed: false,
      currency: _row.currency,
      balance: _row.balance,
      line: _row.line,
      doubtful: _row.doubtful,
    );
  }

  void _done() {
    final row = _edited();
    if (row == null) return;
    Navigator.of(context).pop((isIn: _isIn, categoryId: _category, row: row, accountId: _paidWith.id, always: _always));
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    // A date read ahead of today still opens the picker, on itself.
    final picked = await showDatePicker(context: context, initialDate: _date, firstDate: DateTime(1950), lastDate: _date.isAfter(now) ? _date : now);
    if (picked != null && mounted) setState(() => _date = DateTime(picked.year, picked.month, picked.day, _date.hour, _date.minute));
  }

  Future<void> _pickPaidWith() async {
    final picked = await pickImportAccount(context, _paidWith, widget.accounts);
    final to = widget.accounts.where((a) => a.id == picked).firstOrNull;
    if (to == null || !mounted) return;
    setState(() {
      _paidWith = to;
      // It can't be a move to the account it is on.
      if (_category == to.id) _category = _guessed(widget.money.state);
    });
  }

  /// What the row is: a category, a move to or from another account, or
  /// money lent, borrowed or paid back. Tapping the ticked move or person
  /// takes it back: the row is then an ordinary one, in the category it
  /// would have had.
  Future<void> _pickKind(MoneyState money) async {
    final l10n = AppLocalizations.of(context)!;
    final categories = _categories(money), others = _others(money), people = _people(money);
    final withPerson = people.where((a) => a.id == _category).firstOrNull;
    final picked = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (sheet) {
        final colors = sheet.colors;
        final heading = TextStyle(color: colors.textSecondary, fontSize: 13, fontWeight: FontWeight.w700);
        Widget header(String text) => Padding(padding: const EdgeInsets.fromLTRB(DS.spaceMD, DS.spaceMD, DS.spaceMD, DS.spaceXS), child: Text(text, style: heading));
        return SafeArea(
          child: ListView(shrinkWrap: true, padding: const EdgeInsets.only(bottom: DS.spaceMD), children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: DS.spaceMD),
              child: Text(l10n.importCategory, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(DS.spaceMD, DS.spaceSM, DS.spaceMD, 0),
              child: Wrap(spacing: DS.spaceXS, runSpacing: DS.spaceXS, children: [
                for (final a in categories)
                  _KindChip(
                    key: ValueKey('importPick-${a.id}'),
                    icon: MoneyIcons.account(a),
                    label: l10n.accountName(a),
                    selected: a.id == _category,
                    onTap: () => Navigator.of(sheet).pop(a.id),
                  ),
              ]),
            ),
            if (others.isNotEmpty) ...[
              header(l10n.importBetweenAccounts),
              for (final a in others)
                ListTile(
                  key: ValueKey('importPick-${a.id}'),
                  leading: Icon(MoneyIcons.account(a)),
                  title: Text(l10n.accountName(a)),
                  trailing: a.id == _category ? Icon(Icons.check, color: colors.brandText) : null,
                  onTap: () => Navigator.of(sheet).pop(a.id == _category ? _takeBack : a.id),
                ),
            ],
            if (money.settings.has(MoneyFeature.people)) ...[
              header(l10n.featPeople),
              // Money out is lent or pays someone back; money in is
              // borrowed or someone paying back. A repayment needs someone
              // there is something open with.
              for (final template in _isIn ? const [EntryTemplate.borrowed, EntryTemplate.repaymentIn] : const [EntryTemplate.lent, EntryTemplate.repaymentOut])
                if (!_isRepayment(template) || people.any((a) => ImportPlanner.personTemplate(a, isIn: _isIn) == template))
                  if (withPerson != null && ImportPlanner.personTemplate(withPerson, isIn: _isIn) == template)
                    ListTile(
                      key: ValueKey('importPerson-${template.name}'),
                      leading: Icon(MoneyIcons.template(template)),
                      title: Text(l10n.template(template)),
                      subtitle: Text(l10n.accountName(withPerson)),
                      trailing: Icon(Icons.check, color: colors.brandText),
                      onTap: () => Navigator.of(sheet).pop(_takeBack),
                    )
                  else
                    ListTile(
                      key: ValueKey('importPerson-${template.name}'),
                      leading: Icon(MoneyIcons.template(template)),
                      title: Text(l10n.template(template)),
                      onTap: () async {
                        final known = [for (final a in people) if (ImportPlanner.personTemplate(a, isIn: _isIn) == template) a];
                        final person = await pickImportPerson(sheet, widget.money, template, known, _paidWith.currency ?? _currency);
                        if (person != null && sheet.mounted) Navigator.of(sheet).pop(person.id);
                      },
                    ),
            ],
          ]),
        );
      },
    );
    if (picked == null || !mounted) return;
    setState(() => _category = picked == _takeBack ? _guessed(widget.money.state) : picked);
  }

  @override
  Widget build(BuildContext context) => BlocBuilder<MoneyCubit, MoneyState>(bloc: widget.money, builder: _sheet);

  Widget _sheet(BuildContext context, MoneyState money) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final kind = _kind(money);
    final person = kind == null ? null : ImportPlanner.personTemplate(kind, isIn: _isIn);
    final label = TextStyle(color: colors.textTertiary, fontSize: 12);
    final value = TextStyle(color: colors.textPrimary, fontSize: 15, fontWeight: FontWeight.w500);
    final heading = TextStyle(color: colors.textSecondary, fontSize: 13, fontWeight: FontWeight.w700);
    final note = TextStyle(color: colors.brandText, fontSize: 12);
    final divider = Divider(height: 1, thickness: 1, indent: DS.spaceMD + 20 + DS.spaceSM, color: colors.hairline);

    Widget line({Key? key, required IconData icon, required String title, required Widget child, Widget? trailing, VoidCallback? onTap}) => InkWell(
          key: key,
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: DS.spaceMD, vertical: DS.spaceSM),
            child: Row(children: [
              Icon(icon, size: 20, color: colors.textSecondary),
              const SizedBox(width: DS.spaceSM),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(title, style: label), const SizedBox(height: 2), child]),
              ),
              ?trailing,
            ]),
          ),
        );

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Padding(
            padding: const EdgeInsetsDirectional.only(start: DS.spaceMD, end: DS.spaceXS),
            child: Row(children: [
              Expanded(child: Text(l10n.importEditRow, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700))),
              IconButton(
                key: const ValueKey('importRowClose'),
                tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
                icon: const Icon(Icons.close),
                onPressed: () => Navigator.of(context).pop(),
              ),
            ]),
          ),
          Flexible(
            child: ListView(shrinkWrap: true, padding: const EdgeInsets.fromLTRB(DS.spaceMD, DS.spaceXS, DS.spaceMD, DS.spaceMD), children: [
              if (widget.original != null)
                FutureBuilder<String?>(
                  future: widget.original,
                  builder: (context, read) {
                    final text = read.data?.trim() ?? '';
                    if (text.isEmpty) return const SizedBox.shrink();
                    return Padding(
                      padding: const EdgeInsets.only(bottom: DS.spaceMD),
                      child: _OriginalMessage(
                        text: text,
                        title: widget.item.file.sender == null ? l10n.importRowOriginal : l10n.importMessageFrom(widget.item.file.sender!),
                        received: intl.DateFormat.MMMd(locale).add_jm().format(widget.item.file.receivedAt),
                        refs: [
                          for (final r in widget.item.facts.refs.take(2))
                            switch (r.kind) {
                              StatementRefKind.card => l10n.importRefCard(r.last4),
                              StatementRefKind.account => l10n.importRefAccount(r.last4),
                              StatementRefKind.iban => l10n.importRefIban(r.last4),
                            },
                        ],
                        marked: readSpans(text, name: _nameText, amount: _row.amount),
                      ),
                    );
                  },
                ),
              Padding(padding: const EdgeInsets.only(bottom: DS.spaceXS), child: Text(l10n.importRowRead, style: heading)),
              DSTile(
                padding: const EdgeInsets.all(DS.spaceMD),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(l10n.entryAmount, style: label),
                  Directionality(
                    textDirection: TextDirection.ltr,
                    child: Row(crossAxisAlignment: CrossAxisAlignment.baseline, textBaseline: TextBaseline.alphabetic, children: [
                      Text(_isIn ? '+' : '−', style: TextStyle(color: _isIn ? colors.up : colors.textSecondary, fontSize: 30, fontWeight: FontWeight.w700)),
                      const SizedBox(width: DS.space2XS),
                      Expanded(
                        child: TextField(
                          key: const ValueKey('importRowAmount'),
                          controller: _amount,
                          keyboardType: const TextInputType.numberWithOptions(decimal: true),
                          inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.,٠-٩٫٬]')), const GroupedAmountFormatter()],
                          style: TextStyle(color: _isIn ? colors.up : colors.textPrimary, fontSize: 30, fontWeight: FontWeight.w700),
                          decoration: const InputDecoration(
                              isCollapsed: true, filled: false, border: InputBorder.none, enabledBorder: InputBorder.none, focusedBorder: InputBorder.none, hintText: '0'),
                        ),
                      ),
                      Text(_currency, style: TextStyle(color: colors.textSecondary, fontSize: 15, fontWeight: FontWeight.w600)),
                    ]),
                  ),
                  const SizedBox(height: DS.spaceSM),
                  SizedBox(
                    width: double.infinity,
                    child: SegmentedButton<bool>(
                      segments: [
                        ButtonSegment(value: false, label: Text(l10n.moneyOut), icon: const Icon(Icons.north_east, size: 16)),
                        ButtonSegment(value: true, label: Text(l10n.moneyIn), icon: const Icon(Icons.south_west, size: 16)),
                      ],
                      selected: {_isIn},
                      onSelectionChanged: (v) => setState(() {
                        _isIn = v.first;
                        // A move or a person stays; a category follows the direction.
                        if (_others(money).any((a) => a.id == _category) || _people(money).any((a) => a.id == _category)) return;
                        _category = _guessed(money);
                        if (_kind(money) == null) _category = _categories(money).firstOrNull?.id ?? _category;
                      }),
                    ),
                  ),
                  if (_row.signGuessed && _isIn == _row.isIn) Padding(padding: const EdgeInsets.only(top: DS.spaceXS), child: Text(l10n.importSignGuessed, style: note)),
                ]),
              ),
              const SizedBox(height: DS.spaceSM),
              Container(
                decoration: DS.tile(colors),
                clipBehavior: Clip.antiAlias,
                child: Material(
                  type: MaterialType.transparency,
                  child: Column(children: [
                    line(
                      icon: Icons.storefront_outlined,
                      title: l10n.importRowName,
                      child: TextField(
                        key: const ValueKey('importRowName'),
                        controller: _name,
                        style: value,
                        textInputAction: TextInputAction.done,
                        decoration: const InputDecoration(
                            isCollapsed: true, filled: false, border: InputBorder.none, enabledBorder: InputBorder.none, focusedBorder: InputBorder.none),
                      ),
                    ),
                    divider,
                    line(
                      key: const ValueKey('importRowDate'),
                      icon: Icons.calendar_today_outlined,
                      title: l10n.entryDate,
                      onTap: _pickDate,
                      trailing: Icon(Icons.chevron_right, color: colors.textTertiary),
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(intl.DateFormat.yMMMd(locale).format(_date), style: value),
                        if (_row.dateGuessed && _date == _row.date) Text(l10n.importDateGuessed, style: note),
                      ]),
                    ),
                    if (widget.accounts.length > 1) ...[
                      divider,
                      line(
                        key: const ValueKey('importRowAccount'),
                        icon: MoneyIcons.account(_paidWith),
                        title: l10n.importRowAccount,
                        onTap: _pickPaidWith,
                        trailing: Icon(Icons.unfold_more, color: colors.textTertiary),
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text(l10n.accountName(_paidWith), style: value),
                          if (widget.item.rows.length > 1) Text(l10n.importRowAccountWholeFile, style: label),
                        ]),
                      ),
                    ],
                    divider,
                    line(
                      key: const ValueKey('importRowCategory'),
                      icon: kind == null ? Icons.category_outlined : (person != null ? MoneyIcons.template(person) : MoneyIcons.account(kind)),
                      title: l10n.importCategory,
                      onTap: () => _pickKind(money),
                      trailing: Icon(Icons.chevron_right, color: colors.textTertiary),
                      child: Text(kind == null ? '' : importCategoryName(l10n, kind, isIn: _isIn), style: value),
                    ),
                  ]),
                ),
              ),
              const SizedBox(height: DS.spaceSM),
              Container(
                decoration: DS.tile(colors),
                clipBehavior: Clip.antiAlias,
                child: Material(
                  type: MaterialType.transparency,
                  child: SwitchListTile(
                    key: const ValueKey('importAlways'),
                    value: _always,
                    onChanged: (v) => setState(() => _always = v),
                    title: Text(l10n.ruleAlwaysDoThis, style: value),
                    subtitle: Text(l10n.importAlwaysHint, style: label),
                  ),
                ),
              ),
            ]),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(DS.spaceMD, DS.spaceXS, DS.spaceMD, DS.spaceSM),
            child: FilledButton(key: const ValueKey('importRowDone'), onPressed: _done, child: Text(l10n.commonDone)),
          ),
        ]),
      ),
    );
  }
}

/// The bank's message as it arrived, in its own direction, with the parts
/// that were read from it marked.
class _OriginalMessage extends StatelessWidget {
  final String text;
  final String title;
  final String received;
  final List<String> refs;
  final List<TextRange> marked;

  const _OriginalMessage({required this.text, required this.title, required this.received, required this.refs, required this.marked});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final plain = TextStyle(color: colors.textPrimary, fontSize: 14, height: 1.45);
    final mark = plain.copyWith(color: colors.brandText, fontWeight: FontWeight.w700, backgroundColor: colors.brand.withValues(alpha: 0.16));
    final spans = <TextSpan>[];
    var at = 0;
    for (final r in marked) {
      if (r.start > at) spans.add(TextSpan(text: text.substring(at, r.start)));
      spans.add(TextSpan(text: text.substring(r.start, r.end), style: mark));
      at = r.end;
    }
    if (at < text.length) spans.add(TextSpan(text: text.substring(at)));
    final small = TextStyle(color: colors.textTertiary, fontSize: 12);
    return Container(
      key: const ValueKey('importRowOriginal'),
      padding: const EdgeInsets.all(DS.spaceMD),
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(DS.radiusTile), border: Border.all(color: colors.hairlineStrong)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Icon(Icons.sms_outlined, size: 16, color: colors.textSecondary),
          const SizedBox(width: DS.spaceXS),
          Expanded(
            child: Text(title, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: colors.textSecondary, fontSize: 13, fontWeight: FontWeight.w700)),
          ),
          const SizedBox(width: DS.spaceSM),
          Text(received, style: small),
        ]),
        const SizedBox(height: DS.spaceSM),
        // A long message scrolls in place, so the reading under it stays in reach.
        ConstrainedBox(
          constraints: const BoxConstraints(maxHeight: 200),
          child: SingleChildScrollView(
            child: SizedBox(
              width: double.infinity,
              child: SelectableText.rich(
                TextSpan(children: spans),
                style: plain,
                textDirection: intl.Bidi.detectRtlDirectionality(text) ? TextDirection.rtl : TextDirection.ltr,
              ),
            ),
          ),
        ),
        if (refs.isNotEmpty) ...[const SizedBox(height: DS.spaceSM), Text(refs.join(' · '), style: small)],
      ]),
    );
  }
}

/// One category in the picker.
class _KindChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _KindChip({super.key, required this.icon, required this.label, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final radius = BorderRadius.circular(DS.radiusPill);
    return Material(
      color: selected ? colors.brand.withValues(alpha: 0.16) : colors.tileTop,
      shape: RoundedRectangleBorder(borderRadius: radius, side: BorderSide(color: selected ? colors.brand : Colors.transparent)),
      child: InkWell(
        borderRadius: radius,
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: DS.spaceSM + 2, vertical: DS.spaceSM),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            Icon(selected ? Icons.check : icon, size: 16, color: selected ? colors.brandText : colors.textSecondary),
            const SizedBox(width: DS.spaceXS),
            Flexible(
              child: Text(label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: selected ? colors.brandText : colors.textPrimary, fontSize: 14, fontWeight: FontWeight.w600)),
            ),
          ]),
        ),
      ),
    );
  }
}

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
