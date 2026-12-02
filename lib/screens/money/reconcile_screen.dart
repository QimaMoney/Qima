import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart' hide TextDirection;

import '../../blocs/settings_cubit.dart';
import '../../blocs/money_cubit.dart';
import '../../l10n/app_localizations.dart';
import '../../models/book_account.dart';
import '../../models/entry_builder.dart';
import '../../models/reconciliation.dart';
import '../../theme/design_system.dart';
import '../../theme/help_topics.dart';
import '../../theme/money_labels.dart';
import '../../theme/qima_colors.dart';
import '../../widgets/confirm_delete_dialog.dart';
import '../../widgets/help_button.dart';
import '../../widgets/money_widgets.dart';
import 'entry_detail_screen.dart';

/// Balance checks for one account: the balances the bank showed, what the
/// book expected on each day, the gap and its likeliest explanation.
class ReconcileScreen extends StatefulWidget {
  final String accountId;

  const ReconcileScreen({super.key, required this.accountId});

  static Future<void> open(BuildContext context, String accountId) =>
      Navigator.of(context).push(MaterialPageRoute(settings: const RouteSettings(name: 'Reconcile'), builder: (_) => ReconcileScreen(accountId: accountId)));

  @override
  State<ReconcileScreen> createState() => _ReconcileScreenState();
}

class _ReconcileScreenState extends State<ReconcileScreen> {
  /// The check shown in full; the newest when null.
  String? _selected;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;
    final hidden = context.select<SettingsCubit, bool>((c) => c.state.hideBalances);
    final state = context.watch<MoneyCubit>().state;
    final a = state.book.accounts[widget.accountId];
    if (a == null) return Scaffold(appBar: AppBar());
    final checks = state.reconciliations(a.id);
    final shown = checks.where((c) => c.snapshot.id == _selected).firstOrNull ?? checks.firstOrNull;
    final locale = Localizations.localeOf(context).toLanguageTag();

    return ScreenBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(backgroundColor: Colors.transparent, title: Text(l10n.reconcileTitle), actions: const [HelpButton(topic: HelpTopicId.reconcile)]),
        body: ListView(
          padding: const EdgeInsets.all(DS.spaceMD),
          children: [
            Padding(
              padding: const EdgeInsets.only(bottom: DS.spaceSM),
              child: Text(a.name, style: TextStyle(color: colors.textSecondary, fontSize: 13)),
            ),
            FilledButton.icon(
              key: const ValueKey('reconcileAdd'),
              onPressed: () => _add(context, a),
              icon: const Icon(Icons.add),
              label: Text(l10n.reconcileAdd),
            ),
            const SizedBox(height: DS.spaceMD),
            if (shown == null)
              MoneyEmpty(icon: Icons.fact_check_outlined, title: l10n.reconcileEmpty, message: l10n.reconcileEmptyBody)
            else
              _CheckCard(key: ValueKey('reconcileCheck-${shown.snapshot.id}'), check: shown, account: a, hidden: hidden),
            if (checks.length > 1 || (checks.isNotEmpty && shown != checks.first))
              MoneySection(title: l10n.reconcileHistory, children: [
                for (final c in checks)
                  MoneyRow(
                    key: ValueKey('reconcileRow-${c.snapshot.id}'),
                    icon: _sourceIcon(c.snapshot.source),
                    title: DateFormat.yMMMd(locale).format(c.snapshot.date),
                    subtitle: '${l10n.reconcileSource(c.snapshot.source)} · ${l10n.reconcileStatus(c.status)}',
                    trailing: minorText(c.snapshot.amount, a.currency!, hidden: hidden),
                    trailingSub: c.gap == 0 ? null : minorText(c.gap, a.currency!, hidden: hidden),
                    trailingColor: _statusColor(context, c.status),
                    bold: c.snapshot.id == shown?.snapshot.id,
                    onTap: () => setState(() => _selected = c.snapshot.id),
                  ),
              ]),
          ],
        ),
      ),
    );
  }

  Future<void> _add(BuildContext context, BookAccount a) async {
    final money = context.read<MoneyCubit>();
    final tracked = money.state.book.balanceOf(a.id);
    final answer = await showDialog<(int, DateTime, SnapshotSource)>(context: context, builder: (_) => _SnapshotDialog(account: a, suggested: tracked));
    if (answer == null) return;
    final (amount, date, source) = answer;
    final snapshot = BalanceSnapshot(id: money.newId(), accountId: a.id, date: date, amount: amount, source: source);
    await money.saveSnapshot(snapshot);
    if (mounted) setState(() => _selected = snapshot.id);
  }
}

IconData _sourceIcon(SnapshotSource s) => switch (s) {
      SnapshotSource.manual => Icons.edit_outlined,
      SnapshotSource.screenshot => Icons.screenshot_outlined,
      SnapshotSource.statement => Icons.description_outlined,
    };

Color _statusColor(BuildContext context, GapStatus s) {
  final colors = context.colors;
  return switch (s) {
    GapStatus.resolved => colors.up,
    GapStatus.explained => colors.accentGold,
    GapStatus.open => colors.down,
  };
}

IconData _statusIcon(GapStatus s) => switch (s) {
      GapStatus.resolved => Icons.task_alt,
      GapStatus.explained => Icons.lightbulb_outline,
      GapStatus.open => Icons.error_outline,
    };

/// One check in full: how the expected balance is made up, the gap, the
/// likely explanation and what can be done about it.
class _CheckCard extends StatelessWidget {
  final BalanceCheck check;
  final BookAccount account;
  final bool hidden;

  const _CheckCard({super.key, required this.check, required this.account, required this.hidden});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;
    final money = context.read<MoneyCubit>();
    final locale = Localizations.localeOf(context).toLanguageTag();
    final ccy = account.currency!;
    final owed = account.side == AccountSide.owe;
    final s = check.snapshot;
    final status = check.status;
    String amount(int minor) => minorText(minor, ccy, hidden: hidden);
    String signed(int minor) => minor == 0 ? amount(0) : '${minor > 0 ? '+' : '−'}${amount(minor.abs())}';
    final anchor = check.anchor;

    Widget line(String key, String label, String value, {bool bold = false, Color? color}) => Padding(
          key: ValueKey(key),
          padding: const EdgeInsets.symmetric(horizontal: DS.spaceMD, vertical: DS.space2XS),
          child: Row(children: [
            Expanded(
              child: Text(label,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: bold ? colors.textPrimary : colors.textSecondary, fontSize: 14, fontWeight: bold ? FontWeight.w700 : FontWeight.w400)),
            ),
            const SizedBox(width: DS.spaceSM),
            Directionality(
              textDirection: TextDirection.ltr,
              child: Text(value, style: TextStyle(color: color ?? colors.textPrimary, fontSize: 14, fontWeight: bold ? FontWeight.w700 : FontWeight.w500)),
            ),
          ]),
        );

    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      MoneySection(
        title: l10n.reconcileOn(DateFormat.yMMMd(locale).format(s.date), l10n.reconcileSource(s.source)),
        trailing: PopupMenuButton<String>(
          key: const ValueKey('reconcileMenu'),
          icon: Icon(Icons.more_horiz, size: 18, color: colors.textTertiary),
          onSelected: (v) async {
            if (v != 'delete') return;
            final ok = await confirmDelete(context, title: l10n.reconcileDelete, message: l10n.reconcileDeleteMessage, confirmLabel: l10n.commonDelete);
            if (ok) await money.deleteSnapshot(s.id);
          },
          itemBuilder: (_) => [PopupMenuItem(value: 'delete', child: Text(l10n.reconcileDelete))],
        ),
        children: [
          line('reconcileStart', anchor == null ? l10n.reconcileOpening : l10n.reconcileStart(DateFormat.yMMMd(locale).format(anchor.date)), amount(check.start)),
          line('reconcileRaised', owed ? l10n.reconcileCharges : l10n.reconcileMoneyIn, signed(check.raised)),
          line('reconcileLowered', owed ? l10n.reconcilePayments : l10n.reconcileMoneyOut, signed(-check.lowered)),
          if (check.pending != 0) line('reconcilePending', l10n.reconcilePending, signed(check.pending)),
          const Divider(height: DS.spaceMD),
          line('reconcileExpected', l10n.reconcileExpected, amount(check.expected), bold: true),
          line('reconcileShown', l10n.reconcileBankShows, amount(s.amount), bold: true),
          line('reconcileGap', l10n.reconcileGap, signed(check.gap), bold: true, color: _statusColor(context, status)),
          Padding(
            padding: const EdgeInsets.fromLTRB(DS.spaceMD, DS.spaceXS, DS.spaceMD, 0),
            child: Row(children: [
              Icon(_statusIcon(status), size: 18, color: _statusColor(context, status)),
              const SizedBox(width: DS.spaceXS),
              Expanded(
                child: Text(
                  key: const ValueKey('reconcileStatus'),
                  l10n.reconcileStatus(status),
                  style: TextStyle(color: _statusColor(context, status), fontSize: 13, fontWeight: FontWeight.w600),
                ),
              ),
            ]),
          ),
        ],
      ),
      if (check.gap != 0 && (check.explanation.isNotEmpty || check.gap.abs() <= check.tolerance))
        MoneySection(title: l10n.reconcileLikely, children: [
          if (check.explanation.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: DS.spaceMD, vertical: DS.spaceXS),
              child: Text(l10n.reconcileSmall, style: TextStyle(color: colors.textSecondary, fontSize: 13)),
            ),
          for (final i in check.explanation)
            MoneyRow(
              key: ValueKey('reconcileItem-${i.entry.id}'),
              icon: _reasonIcon(i.reason),
              title: _entryName(l10n, i),
              subtitle: '${DateFormat.MMMd(locale).format(i.entry.date)} · ${l10n.reconcileReason(i.reason)}',
              trailing: signed(i.effect),
              onTap: () => EntryDetailScreen.open(context, i.entry.id),
            ),
          if (check.explanation.isNotEmpty && check.unexplained != 0)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: DS.spaceMD, vertical: DS.spaceXS),
              child: Text(l10n.reconcileLeft(signed(check.unexplained)), style: TextStyle(color: colors.textTertiary, fontSize: 12)),
            ),
        ]),
      if (check.gap != 0 || s.resolution != SnapshotResolution.none)
        Wrap(spacing: 8, runSpacing: 8, children: [
          if (s.resolution == SnapshotResolution.none && check.gap != 0) ...[
            if (status == GapStatus.explained)
              FilledButton.icon(
                key: const ValueKey('reconcileConfirm'),
                onPressed: () => money.confirmSnapshot(s.id),
                icon: const Icon(Icons.check),
                label: Text(l10n.reconcileConfirm),
              ),
            OutlinedButton.icon(
              key: const ValueKey('reconcileBook'),
              onPressed: () => _book(context),
              icon: const Icon(Icons.playlist_add_check),
              label: Text(l10n.reconcileBook),
            ),
          ],
          if (s.resolution == SnapshotResolution.confirmed)
            OutlinedButton.icon(
              key: const ValueKey('reconcileReopen'),
              onPressed: () => money.confirmSnapshot(s.id, resolved: false),
              icon: const Icon(Icons.undo),
              label: Text(l10n.reconcileReopen),
            ),
          if (s.resolution == SnapshotResolution.booked && s.bookedEntryId != null)
            OutlinedButton.icon(
              key: const ValueKey('reconcileBooked'),
              onPressed: () => EntryDetailScreen.open(context, s.bookedEntryId!),
              icon: const Icon(Icons.receipt_long_outlined),
              label: Text(l10n.reconcileBookedEntry),
            ),
        ]),
    ]);
  }

  String _entryName(AppLocalizations l10n, GapItem i) {
    final e = i.entry;
    if (e.merchant.trim().isNotEmpty) return e.merchant.trim();
    if (e.rawMerchant.trim().isNotEmpty) return e.rawMerchant.split(' · ').first.trim();
    return l10n.template(e.template);
  }

  Future<void> _book(BuildContext context) async {
    final l10n = AppLocalizations.of(context)!;
    final money = context.read<MoneyCubit>();
    final messenger = ScaffoldMessenger.of(context);
    var way = BalanceWay.transaction;
    final ok = await showDialog<bool>(
      context: context,
      builder: (d) => StatefulBuilder(
        builder: (d, set) => AlertDialog(
          title: Text(l10n.reconcileBook),
          content: SingleChildScrollView(child: BalanceWayPicker(value: way, onChanged: (w) => set(() => way = w))),
          actions: [
            TextButton(onPressed: () => Navigator.of(d).pop(false), child: Text(l10n.commonCancel)),
            FilledButton(key: const ValueKey('reconcileBookDone'), onPressed: () => Navigator.of(d).pop(true), child: Text(l10n.commonDone)),
          ],
        ),
      ),
    );
    if (ok != true) return;
    final e = await money.bookDifference(check.snapshot.id, way);
    if (e != null) messenger.showSnackBar(SnackBar(content: Text(l10n.reconcileBookedNote)));
  }
}

IconData _reasonIcon(GapReason r) => switch (r) {
      GapReason.pending => Icons.hourglass_top,
      GapReason.notYetPosted => Icons.schedule,
      GapReason.postedEarly => Icons.fast_forward_outlined,
      GapReason.fee => Icons.receipt_outlined,
      GapReason.fxFee => Icons.currency_exchange,
      GapReason.refund => Icons.undo,
    };

/// The balance the bank shows, the day and where it was read.
class _SnapshotDialog extends StatefulWidget {
  final BookAccount account;
  final int suggested;

  const _SnapshotDialog({required this.account, required this.suggested});

  @override
  State<_SnapshotDialog> createState() => _SnapshotDialogState();
}

class _SnapshotDialogState extends State<_SnapshotDialog> {
  late final _controller = TextEditingController(text: minorFieldText(widget.suggested, widget.account.currency!));
  var _date = DateUtils.dateOnly(DateTime.now());
  var _source = SnapshotSource.manual;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final ccy = widget.account.currency!;
    return AlertDialog(
      title: Text(l10n.reconcileAdd),
      content: SingleChildScrollView(
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          AmountField(key: const ValueKey('reconcileAmount'), controller: _controller, autofocus: true, label: l10n.reconcileStatement, currency: ccy),
          const SizedBox(height: DS.spaceSM),
          ListTile(
            key: const ValueKey('reconcileDate'),
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.calendar_today_outlined),
            title: Text(DateFormat.yMMMd(locale).format(_date)),
            onTap: () async {
              final now = DateTime.now();
              final picked = await showDatePicker(context: context, initialDate: _date, firstDate: DateTime(1950), lastDate: now);
              if (picked != null) setState(() => _date = picked);
            },
          ),
          const SizedBox(height: DS.spaceXS),
          Wrap(spacing: 8, runSpacing: 8, children: [
            for (final s in SnapshotSource.values)
              ChoiceChip(
                key: ValueKey('reconcileSource-${s.name}'),
                avatar: Icon(_sourceIcon(s), size: 18),
                label: Text(l10n.reconcileSource(s)),
                selected: _source == s,
                onSelected: (_) => setState(() => _source = s),
              ),
          ]),
        ]),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(l10n.commonCancel)),
        FilledButton(
          key: const ValueKey('reconcileSave'),
          onPressed: () {
            final amount = parseMinor(_controller.text, ccy);
            if (amount == null) return;
            Navigator.of(context).pop((amount, _date, _source));
          },
          child: Text(l10n.commonDone),
        ),
      ],
    );
  }
}
