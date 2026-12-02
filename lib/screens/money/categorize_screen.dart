import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart' hide TextDirection;

import '../../blocs/settings_cubit.dart';
import '../../blocs/money_cubit.dart';
import '../../l10n/app_localizations.dart';
import '../../models/book_account.dart';
import '../../models/categorizer.dart';
import '../../models/clarification.dart';
import '../../models/default_categories.dart';
import '../../models/merchant_rule.dart';
import '../../theme/design_system.dart';
import '../../theme/help_topics.dart';
import '../../theme/money_labels.dart';
import '../../theme/qima_colors.dart';
import '../../widgets/help_button.dart';
import '../../widgets/money_widgets.dart';
import 'entry_detail_screen.dart';

/// Ask me (Money › Ask me): what imports left Qima unsure of, one question
/// per item, each answered with a tap. Unknown merchants come grouped, so
/// one answer sorts every entry from them. With Remember my answers on,
/// each answer becomes a rule for the next import.
class AskMeScreen extends StatelessWidget {
  const AskMeScreen({super.key});

  static Future<void> open(BuildContext context) => Navigator.of(context).push(MaterialPageRoute(settings: const RouteSettings(name: 'AskMe'), builder: (_) => const AskMeScreen()));

  /// How many questions wait.
  static int count(MoneyState state) => state.askMe.length;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;
    final state = context.watch<MoneyCubit>().state;
    final items = state.askMe;
    return ScreenBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(backgroundColor: Colors.transparent, title: Text(l10n.askMeTitle), actions: const [HelpButton(topic: HelpTopicId.askMe)]),
        body: ListView(
          padding: const EdgeInsets.all(DS.spaceMD),
          children: [
            MoneySection(children: [
              SwitchListTile(
                key: const ValueKey('askMeRemember'),
                secondary: const Icon(Icons.rule_outlined),
                value: state.settings.askMeRemembers,
                onChanged: (v) => context.read<MoneyCubit>().setAskMeRemembers(v),
                title: Text(l10n.askRemember),
                subtitle: Text(l10n.askRememberHint, style: TextStyle(color: colors.textSecondary, fontSize: 12)),
              ),
            ]),
            if (items.isEmpty) MoneyEmpty(icon: Icons.task_alt, title: l10n.askMeEmpty, message: l10n.askMeEmptyBody),
            for (final item in items) _Question(key: ValueKey('ask-${item.id}'), item: item),
          ],
        ),
      ),
    );
  }
}

class _Question extends StatelessWidget {
  final AskItem item;

  const _Question({super.key, required this.item});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;
    final hidden = context.select<SettingsCubit, bool>((c) => c.state.hideBalances);
    final money = context.read<MoneyCubit>();
    final book = money.state.book;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final e = item.first;
    final question = switch (item.kind) {
      AskKind.merchant => l10n.askMerchant(item.name),
      AskKind.transfer => item.isIn ? l10n.askTransferIn : l10n.askTransferOut,
      AskKind.direction => l10n.askDirection,
      AskKind.date => l10n.askDate(DateFormat.yMMMd(locale).format(e.date)),
      AskKind.reading => l10n.askReading,
    };

    Widget chip(String key, String label, VoidCallback onTap, {IconData? icon}) => ActionChip(
          key: ValueKey('ask-${item.id}-$key'),
          avatar: icon == null ? null : Icon(icon, size: 18),
          label: Text(label),
          onPressed: onTap,
        );

    final answers = <Widget>[
      if (item.kind == AskKind.merchant || item.kind == AskKind.transfer) ...[
        for (final id in item.picks)
          if (book.accounts[id] case final c?) chip(id, l10n.accountName(c), () => _category(context, c), icon: MoneyIcons.account(c)),
        chip('more', l10n.askMoreCategories, () => _moreCategories(context), icon: Icons.more_horiz),
        if (item.kind == AskKind.transfer && _ownAccounts(money).isNotEmpty)
          chip('own', item.isIn ? l10n.askFromMyAccount : l10n.askToMyAccount, () => _ownAccount(context), icon: Icons.swap_horiz),
      ],
      if (item.kind == AskKind.direction) ...[
        chip('out', l10n.moneyOut, () => money.setDirection(e.id, isIn: false), icon: Icons.north_east),
        chip('in', l10n.moneyIn, () => money.setDirection(e.id, isIn: true), icon: Icons.south_west),
      ],
      if (item.kind == AskKind.date) ...[
        chip('yes', l10n.askYes, () => money.confirmDate(e.id), icon: Icons.check),
        chip('date', l10n.askChangeDate, () => _date(context), icon: Icons.calendar_today_outlined),
      ],
      if (item.kind == AskKind.reading) ...[
        chip('keep', l10n.askKeep, () => money.keepAsRead(e.id), icon: Icons.check),
        chip('delete', l10n.askDelete, () => money.deleteEntry(e.id), icon: Icons.delete_outline),
      ],
    ];

    return MoneySection(
      title: question,
      children: [
        for (final x in item.entries.take(3)) EntryRow(entry: x, book: book, hidden: hidden, onTap: () => EntryDetailScreen.open(context, x.id)),
        if (item.entries.length > 3)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: DS.spaceMD),
            child: Text(l10n.askMoreEntries(item.entries.length - 3), style: TextStyle(color: colors.textTertiary, fontSize: 12)),
          ),
        if (item.kind == AskKind.transfer && e.rawMerchant.isNotEmpty && e.merchant.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: DS.spaceMD),
            child: Text(l10n.entryOriginal(e.rawMerchant), maxLines: 2, overflow: TextOverflow.ellipsis, style: TextStyle(color: colors.textTertiary, fontSize: 12)),
          ),
        Padding(
          padding: const EdgeInsets.fromLTRB(DS.spaceMD, DS.spaceXS, DS.spaceMD, 0),
          child: Wrap(spacing: 8, runSpacing: 8, children: answers),
        ),
      ],
    );
  }

  List<String> get _ids => [for (final e in item.entries) e.id];

  List<BookAccount> _ownAccounts(MoneyCubit money) {
    final from = {for (final l in item.first.lines) if (money.state.book.accounts[l.accountId]?.side.onBalanceSheet ?? false) l.accountId};
    final currency = item.first.lines.first.currency;
    return [
      for (final a in money.state.balanceAccounts)
        if (!a.archived && !from.contains(a.id) && a.currency == currency && a.type != AccountType.asset) a,
    ];
  }

  /// Books every entry of the item to [category]; with Remember my answers,
  /// keeps it as a rule. A merchant whose earlier entries sit in Other is
  /// offered to move them too.
  Future<void> _category(BuildContext context, BookAccount category) async {
    final l10n = AppLocalizations.of(context)!;
    final money = context.read<MoneyCubit>();
    final book = money.state.book;
    final rule = money.state.settings.askMeRemembers ? RuleEngine.suggest(item.first, book, id: money.newId()).copyWith(categoryId: category.id) : null;
    await money.answer(_ids, categoryId: category.id, rule: rule);

    // Earlier entries from the same merchant that went to Other: offered,
    // never moved silently.
    if (item.merchantKey.isEmpty || !context.mounted) return;
    final otherId = item.isIn ? DefaultCategories.otherIncome : DefaultCategories.other;
    final other = money.state.book.accounts[otherId];
    if (other == null || category.id == otherId) return;
    final earlier = Categorizer.withMerchantIn(money.state.book, item.merchantKey, otherId);
    if (earlier.isEmpty) return;
    final yes = await showDialog<bool>(
      context: context,
      builder: (d) => AlertDialog(
        content: Text(l10n.toCategorizeAlso(earlier.length, item.name, l10n.accountName(category), l10n.accountName(other))),
        actions: [
          TextButton(onPressed: () => Navigator.of(d).pop(false), child: Text(l10n.commonCancel)),
          FilledButton(onPressed: () => Navigator.of(d).pop(true), child: Text(l10n.toCategorizeAlsoYes)),
        ],
      ),
    );
    if (yes == true) await money.categorize([for (final e in earlier) e.id], category.id);
  }

  Future<void> _moreCategories(BuildContext context) async {
    final l10n = AppLocalizations.of(context)!;
    final money = context.read<MoneyCubit>();
    final side = item.isIn ? AccountSide.income : AccountSide.spending;
    final options = [for (final c in money.state.categories(side)) if (!Categorizer.isUncategorized(c.id)) c];
    final picked = await _pick(context, [for (final c in options) (c, l10n.accountName(c))]);
    if (picked != null && context.mounted) await _category(context, picked);
  }

  Future<void> _ownAccount(BuildContext context) async {
    final l10n = AppLocalizations.of(context)!;
    final money = context.read<MoneyCubit>();
    final picked = await _pick(context, [for (final a in _ownAccounts(money)) (a, l10n.accountName(a))]);
    if (picked != null) await money.answerTransfer(_ids, picked.id);
  }

  Future<void> _date(BuildContext context) async {
    final money = context.read<MoneyCubit>();
    final e = item.first;
    final now = DateTime.now();
    final picked = await showDatePicker(context: context, initialDate: e.date.isAfter(now) ? now : e.date, firstDate: DateTime(1950), lastDate: now);
    if (picked != null) await money.confirmDate(e.id, date: picked);
  }

  Future<BookAccount?> _pick(BuildContext context, List<(BookAccount, String)> options) => showModalBottomSheet<BookAccount>(
        context: context,
        showDragHandle: true,
        isScrollControlled: true,
        useSafeArea: true,
        builder: (sheet) => SafeArea(
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: DS.spaceMD),
              child: Text(item.name, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
            ),
            Flexible(
              child: ListView(shrinkWrap: true, children: [
                for (final (a, name) in options)
                  ListTile(key: ValueKey('askPick-${a.id}'), leading: Icon(MoneyIcons.account(a)), title: Text(name), onTap: () => Navigator.of(sheet).pop(a)),
              ]),
            ),
          ]),
        ),
      );
}
