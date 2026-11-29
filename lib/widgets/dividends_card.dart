import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../l10n/app_localizations.dart';
import '../models/instrument_facts.dart';
import '../theme/design_system.dart';
import '../theme/qima_colors.dart';
import 'key_stats_grid.dart';
import 'stat_pill.dart';

/// What a stock has paid its shareholders: the last twelve months per
/// share, the yield they make on today's price, the last payment with its
/// date, and the recent payments. Dates are ex-dividend dates, the day the
/// exchange states them.
class DividendsCard extends StatelessWidget {
  final InstrumentFacts facts;
  final DateTime now;

  /// Writes a per-share amount, quoted in the facts' currency, in the
  /// currency the screen shows.
  final String Function(double) money;

  /// How many payments the list shows.
  static const int listed = 6;

  const DividendsCard({super.key, required this.facts, required this.now, required this.money});

  /// The fraction digits a per-share amount is shown with: two, or up to
  /// four when it has them (0.27 as 0.27, 0.2625 as 0.2625). A price's own
  /// precision would show a small dividend with six.
  static int decimalsFor(double perShare) {
    final text = perShare.abs().toStringAsFixed(4);
    var digits = 4;
    while (digits > 2 && text.endsWith('0' * (5 - digits))) {
      digits--;
    }
    return digits;
  }

  /// Whether [facts] has any dividend to show.
  static bool hasData(InstrumentFacts facts, DateTime now) => facts.paidDividends(now).isNotEmpty;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;
    final locale = Localizations.localeOf(context).toString();
    String day(DateTime d) => (DateFormat.yMMMd(locale)..useNativeDigits = false).format(d.toUtc());
    final paid = facts.paidDividends(now);
    final last = paid.first;
    final rate = facts.yieldOn(now);
    return DSCard(
      key: const ValueKey('dividendsCard'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.dividendsTitle, style: TextStyle(color: colors.textPrimary, fontWeight: FontWeight.w700)),
          const SizedBox(height: DS.spaceSM),
          StatGrid(pills: [
            StatPill(title: l10n.dividendsTrailing, value: money(facts.trailingDividends(now))),
            StatPill(title: l10n.statDividendYield, value: rate == null ? '—' : '${(rate * 100).toStringAsFixed(2)}%'),
            StatPill(title: l10n.dividendsLastPayment, value: money(last.amount)),
            StatPill(title: l10n.dividendsExDate, value: day(last.date)),
          ]),
          const SizedBox(height: DS.spaceSM),
          Text(l10n.dividendsRecent, style: TextStyle(color: colors.textSecondary, fontSize: 12)),
          const SizedBox(height: DS.spaceXS),
          for (final d in paid.take(listed))
            Padding(
              key: ValueKey('dividend-${d.date.toUtc().millisecondsSinceEpoch}'),
              padding: const EdgeInsets.symmetric(vertical: 3),
              child: Row(
                children: [
                  Expanded(child: Text(day(d.date), style: TextStyle(color: colors.textSecondary, fontSize: 13))),
                  Text(money(d.amount), style: TextStyle(color: colors.textPrimary, fontSize: 13, fontWeight: FontWeight.w600)),
                ],
              ),
            ),
          const SizedBox(height: DS.spaceXS),
          Text(l10n.dividendsNote, style: TextStyle(color: colors.textTertiary, fontSize: 11)),
        ],
      ),
    );
  }
}
