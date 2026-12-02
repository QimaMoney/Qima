import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart' hide TextDirection;

import '../../blocs/settings_cubit.dart';
import '../../blocs/money_cubit.dart';
import '../../l10n/app_localizations.dart';
import '../../models/book.dart';
import '../../models/book_account.dart';
import '../../models/book_entry.dart';
import '../../models/categorizer.dart';
import '../../models/merchant_rule.dart';
import '../../theme/design_system.dart';
import '../../theme/help_topics.dart';
import '../../theme/money_labels.dart';
import '../../theme/qima_colors.dart';
import '../../widgets/confirm_delete_dialog.dart';
import '../../widgets/help_button.dart';
import '../../widgets/money_widgets.dart';

/// The person's merchant rules (Categories › Rules): what each matches and
/// what it does, newest first.
class RulesScreen extends StatelessWidget {
  const RulesScreen({super.key});

  static Future<void> open(BuildContext context) => Navigator.of(context).push(MaterialPageRoute(settings: const RouteSettings(name: 'Rules'), builder: (_) => const RulesScreen()));

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final state = context.watch<MoneyCubit>().state;
    final rules = state.settings.merchantRules;
    return ScreenBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          title: Text(l10n.rulesTitle),
          actions: [
            const HelpButton(topic: HelpTopicId.rules),
            IconButton(key: const ValueKey('ruleAdd'), tooltip: l10n.ruleNew, icon: const Icon(Icons.add), onPressed: () => RuleEditorScreen.open(context)),
          ],
        ),
        body: ListView(
          padding: const EdgeInsets.all(DS.spaceMD),
          children: [
            if (rules.isEmpty)
              MoneyEmpty(icon: Icons.rule_outlined, title: l10n.rulesEmpty, message: l10n.rulesEmptyBody, action: l10n.ruleNew, onAction: () => RuleEditorScreen.open(context))
            else
              MoneySection(children: [
                for (final r in rules)
                  MoneyRow(
                    key: ValueKey('rule-${r.id}'),
                    icon: Icons.rule_outlined,
                    title: ruleCondition(l10n, r),
                    subtitle: ruleEffect(l10n, r, state.book),
                    onTap: () => RuleEditorScreen.open(context, existing: r),
                  ),
              ]),
          ],
        ),
      ),
    );
  }
}

/// "Merchant name contains “onsa bour”".
String ruleCondition(AppLocalizations l10n, MerchantRule r) {
  final field = ruleFieldLabel(l10n, r.field);
  final direction = switch (r.isIn) {
    true => ' · ${l10n.moneyIn}',
    false => ' · ${l10n.moneyOut}',
    null => '',
  };
  return '$field “${r.pattern}”$direction';
}

/// "Shown as Byzade restaurant · Dining · Business".
String ruleEffect(AppLocalizations l10n, MerchantRule r, Book book) {
  final category = r.categoryId == null ? null : book.accounts[r.categoryId];
  return [
    if (r.displayName != null && r.displayName!.isNotEmpty) l10n.ruleShownAs(r.displayName!),
    if (category != null) l10n.accountName(category),
    if (r.business == true) l10n.entryBusiness,
    if (r.business == false) l10n.entryPersonal,
  ].join(' · ');
}

String ruleFieldLabel(AppLocalizations l10n, RuleField f) => switch (f) {
      RuleField.merchant => l10n.ruleFieldMerchant,
      RuleField.descriptor => l10n.ruleFieldDescriptor,
      RuleField.beneficiary => l10n.ruleFieldBeneficiary,
      RuleField.accountSuffix => l10n.ruleFieldAccountSuffix,
      RuleField.note => l10n.ruleFieldNote,
    };

/// After the person renamed, recategorized or marked [entry]: offers to
/// do the same for every transaction like it, prefilled with the change.
void offerRule(BuildContext context, BookEntry entry, {String? name, String? categoryId, bool? business}) {
  final l10n = AppLocalizations.of(context)!;
  final money = context.read<MoneyCubit>();
  final base = RuleEngine.suggest(entry, money.state.book, id: money.newId());
  final rule = base.copyWith(displayName: name, categoryId: categoryId, business: business);
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(
      content: Text(l10n.ruleOffer),
      action: SnackBarAction(label: l10n.ruleAlwaysDoThis, onPressed: () => RuleEditorScreen.open(context, existing: rule, isNew: true)),
    ));
}

/// Makes or changes a rule: what to look for, and what to do.
class RuleEditorScreen extends StatefulWidget {
  final MerchantRule? existing;

  /// [existing] is a suggestion not saved yet.
  final bool isNew;

  const RuleEditorScreen({super.key, this.existing, this.isNew = false});

  static Future<void> open(BuildContext context, {MerchantRule? existing, bool isNew = false}) =>
      Navigator.of(context).push(MaterialPageRoute(settings: const RouteSettings(name: 'RuleEditor'), builder: (_) => RuleEditorScreen(existing: existing, isNew: isNew)));

  @override
  State<RuleEditorScreen> createState() => _RuleEditorScreenState();
}

class _RuleEditorScreenState extends State<RuleEditorScreen> {
  late final _pattern = TextEditingController(text: widget.existing?.pattern ?? '');
  late final _name = TextEditingController(text: widget.existing?.displayName ?? '');
  late RuleField _field = widget.existing?.field ?? RuleField.merchant;
  late bool? _isIn = widget.existing?.isIn;
  late String? _category = widget.existing?.categoryId;
  late bool? _business = widget.existing?.business;
  bool _applyExisting = true;

  @override
  void initState() {
    super.initState();
    _pattern.addListener(_changed);
  }

  void _changed() => setState(() {});

  @override
  void dispose() {
    _pattern.dispose();
    _name.dispose();
    super.dispose();
  }

  MerchantRule _rule(MoneyCubit money) => MerchantRule(
        id: widget.existing?.id ?? money.newId(),
        field: _field,
        pattern: _pattern.text.trim(),
        isIn: _isIn,
        displayName: _name.text.trim().isEmpty ? null : _name.text.trim(),
        categoryId: _category,
        business: _business,
      );

  Future<void> _save() async {
    final money = context.read<MoneyCubit>();
    final navigator = Navigator.of(context);
    final rule = _rule(money);
    if (!rule.isValid || rule.isEmpty) return;
    await money.saveRule(rule);
    if (!mounted) return;
    final matches = money.previewRules([rule]);
    if (_applyExisting && matches.isNotEmpty) {
      await navigator.pushReplacement(MaterialPageRoute(settings: const RouteSettings(name: 'RulePreview'), builder: (_) => RulePreviewScreen(rules: [rule])));
    } else {
      navigator.pop();
    }
  }

  Future<void> _delete() async {
    final l10n = AppLocalizations.of(context)!;
    final money = context.read<MoneyCubit>();
    final navigator = Navigator.of(context);
    final ok = await confirmDelete(context, title: l10n.ruleDeleteTitle, message: l10n.ruleDeleteMessage, confirmLabel: l10n.commonDelete);
    if (!ok) return;
    await money.deleteRule(widget.existing!.id);
    navigator.pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;
    final money = context.read<MoneyCubit>();
    final state = context.watch<MoneyCubit>().state;
    final rule = _rule(money);
    final matches = rule.isValid ? RuleEngine.matching(state.book, rule).length : 0;
    final changes = rule.isValid && !rule.isEmpty ? money.previewRules([rule]).length : 0;
    final sides = switch (_isIn) {
      true => [AccountSide.income, AccountSide.spending],
      false => [AccountSide.spending],
      null => [AccountSide.spending, AccountSide.income],
    };
    final categories = [
      for (final side in sides)
        for (final c in state.categories(side))
          if (!Categorizer.isUncategorized(c.id)) c,
    ];
    final heading = TextStyle(color: colors.textSecondary, fontSize: 13, fontWeight: FontWeight.w700);
    final saved = widget.existing != null && !widget.isNew;

    return ScreenBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          title: Text(saved ? l10n.ruleEditTitle : l10n.ruleNew),
          actions: [
            const HelpButton(topic: HelpTopicId.rules),
            TextButton(
              key: const ValueKey('ruleSave'),
              onPressed: rule.isValid && !rule.isEmpty ? _save : null,
              child: Text(l10n.holdingsSave),
            ),
          ],
        ),
        body: ListView(
          padding: const EdgeInsets.all(DS.spaceMD),
          children: [
            Text(l10n.ruleWhen, style: heading),
            const SizedBox(height: DS.spaceXS),
            DropdownButtonFormField<RuleField>(
              key: const ValueKey('ruleField'),
              initialValue: _field,
              isExpanded: true,
              decoration: const InputDecoration(border: OutlineInputBorder()),
              items: [for (final f in RuleField.values) DropdownMenuItem(value: f, child: Text(ruleFieldLabel(l10n, f)))],
              onChanged: (f) => setState(() => _field = f ?? _field),
            ),
            const SizedBox(height: DS.spaceSM),
            TextField(
              key: const ValueKey('rulePattern'),
              controller: _pattern,
              keyboardType: _field == RuleField.accountSuffix ? TextInputType.number : TextInputType.text,
              decoration: InputDecoration(
                labelText: _field == RuleField.accountSuffix ? l10n.rulePatternDigits : l10n.rulePattern,
                border: const OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: DS.spaceSM),
            SegmentedButton<int>(
              // As everywhere else in Qima: the tick takes the room a long label needs.
              showSelectedIcon: false,
              segments: [
                ButtonSegment(value: 0, label: Text(l10n.ruleEitherWay)),
                ButtonSegment(value: -1, label: Text(l10n.moneyOut)),
                ButtonSegment(value: 1, label: Text(l10n.moneyIn)),
              ],
              selected: {_isIn == null ? 0 : (_isIn! ? 1 : -1)},
              onSelectionChanged: (v) => setState(() {
                _isIn = v.first == 0 ? null : v.first == 1;
                final c = _category == null ? null : state.book.accounts[_category];
                if (c != null && !sides.contains(c.side)) _category = null;
              }),
            ),
            const SizedBox(height: DS.spaceMD),
            Text(l10n.ruleThen, style: heading),
            const SizedBox(height: DS.spaceXS),
            TextField(
              key: const ValueKey('ruleName'),
              controller: _name,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(labelText: l10n.ruleShowAsLabel, helperText: l10n.ruleShowAsHint, border: const OutlineInputBorder()),
            ),
            const SizedBox(height: DS.spaceSM),
            DropdownButtonFormField<String?>(
              key: const ValueKey('ruleCategory'),
              initialValue: categories.any((c) => c.id == _category) ? _category : null,
              isExpanded: true,
              decoration: InputDecoration(labelText: l10n.entryCategory, border: const OutlineInputBorder()),
              items: [
                DropdownMenuItem<String?>(value: null, child: Text(l10n.ruleKeepCategory)),
                for (final c in categories) DropdownMenuItem<String?>(value: c.id, child: Text(l10n.accountName(c))),
              ],
              onChanged: (v) => setState(() => _category = v),
            ),
            const SizedBox(height: DS.spaceSM),
            SegmentedButton<int>(
              // As everywhere else in Qima: the tick takes the room a long label needs.
              showSelectedIcon: false,
              key: const ValueKey('ruleBusiness'),
              segments: [
                ButtonSegment(value: 0, label: Text(l10n.ruleLeaveAsIs)),
                ButtonSegment(value: -1, label: Text(l10n.entryPersonal)),
                ButtonSegment(value: 1, label: Text(l10n.entryBusiness)),
              ],
              selected: {_business == null ? 0 : (_business! ? 1 : -1)},
              onSelectionChanged: (v) => setState(() => _business = v.first == 0 ? null : v.first == 1),
            ),
            const SizedBox(height: DS.spaceMD),
            if (rule.isValid)
              Row(children: [
                Icon(Icons.manage_search, size: 18, color: colors.textSecondary),
                const SizedBox(width: DS.spaceXS),
                Expanded(child: Text(l10n.ruleMatchesExisting(matches), key: const ValueKey('ruleMatches'), style: TextStyle(color: colors.textSecondary))),
              ]),
            if (changes > 0)
              SwitchListTile(
                key: const ValueKey('ruleApplyExisting'),
                contentPadding: EdgeInsets.zero,
                value: _applyExisting,
                onChanged: (v) => setState(() => _applyExisting = v),
                title: Text(l10n.ruleApplyExisting),
              ),
            if (saved) ...[
              const SizedBox(height: DS.spaceLG),
              OutlinedButton.icon(
                key: const ValueKey('ruleDelete'),
                icon: const Icon(Icons.delete_outline),
                label: Text(l10n.ruleDeleteTitle),
                onPressed: _delete,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// The transactions already in the book a rule would change, each with
/// what changes, to tick before anything moves.
class RulePreviewScreen extends StatefulWidget {
  final List<MerchantRule> rules;

  const RulePreviewScreen({super.key, required this.rules});

  @override
  State<RulePreviewScreen> createState() => _RulePreviewScreenState();
}

class _RulePreviewScreenState extends State<RulePreviewScreen> {
  final Set<String> _off = {};
  bool _saving = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;
    final hidden = context.select<SettingsCubit, bool>((c) => c.state.hideBalances);
    final money = context.read<MoneyCubit>();
    final book = context.watch<MoneyCubit>().state.book;
    final changes = money.previewRules(widget.rules);
    final locale = Localizations.localeOf(context).toLanguageTag();
    final count = changes.where((c) => !_off.contains(c.before.id)).length;

    String what(RuleChange c) {
      final before = Categorizer.categoryOf(c.before, book), after = Categorizer.categoryOf(c.after, book);
      return [
        if (c.after.merchant != c.before.merchant) '${_name(c.before, l10n)} → ${c.after.merchant}',
        if (before?.id != after?.id && before != null && after != null) '${l10n.accountName(before)} → ${l10n.accountName(after)}',
        if (c.after.business != c.before.business) c.after.business ? l10n.entryBusiness : l10n.entryPersonal,
      ].join(' · ');
    }

    return ScreenBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(backgroundColor: Colors.transparent, title: Text(l10n.rulePreviewTitle), actions: const [HelpButton(topic: HelpTopicId.rules)]),
        body: ListView(
          padding: const EdgeInsets.all(DS.spaceMD),
          children: [
            if (changes.isEmpty)
              MoneyEmpty(icon: Icons.done_all, title: l10n.rulePreviewEmpty, message: l10n.rulePreviewEmptyBody)
            else
              MoneySection(children: [
                for (final c in changes)
                  CheckboxListTile(
                    key: ValueKey('rulePreview-${c.before.id}'),
                    value: !_off.contains(c.before.id),
                    onChanged: _saving ? null : (v) => setState(() => v == true ? _off.remove(c.before.id) : _off.add(c.before.id)),
                    controlAffinity: ListTileControlAffinity.leading,
                    title: Text(_name(c.before, l10n), maxLines: 1, overflow: TextOverflow.ellipsis),
                    subtitle: Text(
                      '${DateFormat.MMMd(locale).format(c.before.date)} · ${minorText(EntrySummary.of(c.before, book, l10n).amount.abs(), EntrySummary.of(c.before, book, l10n).currency, hidden: hidden)}\n${what(c)}',
                      style: TextStyle(color: colors.textSecondary, fontSize: 12),
                    ),
                  ),
              ]),
          ],
        ),
        bottomNavigationBar: changes.isEmpty
            ? null
            : SafeArea(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(DS.spaceMD, DS.spaceXS, DS.spaceMD, DS.spaceSM),
                  child: FilledButton(
                    key: const ValueKey('rulePreviewApply'),
                    onPressed: _saving || count == 0
                        ? null
                        : () async {
                            final messenger = ScaffoldMessenger.of(context);
                            final navigator = Navigator.of(context);
                            setState(() => _saving = true);
                            final ids = {for (final c in changes) if (!_off.contains(c.before.id)) c.before.id};
                            final n = await money.applyRules(widget.rules, only: ids);
                            messenger.showSnackBar(SnackBar(content: Text(l10n.rulePreviewDone(n))));
                            navigator.pop();
                          },
                    child: Text(l10n.rulePreviewApply(count)),
                  ),
                ),
              ),
      ),
    );
  }

  static String _name(BookEntry e, AppLocalizations l10n) {
    if (e.merchant.isNotEmpty) return e.merchant;
    if (e.rawMerchant.isNotEmpty) return e.rawMerchant;
    return l10n.template(e.template);
  }
}
