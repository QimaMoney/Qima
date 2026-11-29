import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';

import '../l10n/app_localizations.dart';
import '../models/inflation.dart';
import '../models/price_levels.dart';
import 'strings.dart';

/// "Oct 2026", "Q3 2026" or "2026", in the app's language. Digits stay
/// Western in Arabic, like the dates and amounts beside them.
String inflationPeriodLabel(BuildContext context, InflationPeriod period) {
  final l10n = AppLocalizations.of(context)!;
  final locale = Localizations.localeOf(context).toString();
  return switch (period.frequency) {
    InflationFrequency.monthly => (DateFormat.yMMM(locale)..useNativeDigits = false).format(DateTime(period.year, period.part)),
    InflationFrequency.quarterly => l10n.inflationQuarter('${period.part}', '${period.year}'),
    InflationFrequency.annual => '${period.year}',
  };
}

/// "Oct 2025" or "Oct 2025, Nov 2025": periods named one after another.
String inflationPeriodsList(BuildContext context, List<InflationPeriod> periods) {
  final comma = Localizations.localeOf(context).languageCode == 'ar' ? '، ' : ', ';
  return [for (final p in periods) inflationPeriodLabel(context, p)].join(comma);
}

/// "13.9%" for a rate or change given as a fraction (0.139), to one decimal.
String inflationRateLabel(BuildContext context, double fraction) => percentLabel(context, _tenths(fraction));

/// "+0.8%" or "-1.2%": like [inflationRateLabel], with its sign.
String inflationSignedLabel(BuildContext context, double fraction) {
  final percent = _tenths(fraction);
  return '${percent > 0 ? '+' : ''}${percentLabel(context, percent)}';
}

/// A fraction as percent points rounded to one decimal.
// Adding zero turns a rounded -0.0 into 0.0, so nothing reads "-0%".
double _tenths(double fraction) => double.parse((fraction * 100).toStringAsFixed(1)) + 0.0;

/// "By month", "By quarter" or "By year": how often a figure comes, since
/// every rate shown is a yearly one.
String inflationFrequencyLabel(AppLocalizations l10n, InflationFrequency frequency) => switch (frequency) {
      InflationFrequency.monthly => l10n.inflationMonthly,
      InflationFrequency.quarterly => l10n.inflationQuarterly,
      InflationFrequency.annual => l10n.inflationYearly,
    };

/// What the big rate is, in full: "Annual rate · Sep 2026 against Sep 2025"
/// or "Full year 2025".
String inflationRateInFull(BuildContext context, InflationPeriod period) {
  final l10n = AppLocalizations.of(context)!;
  final label = inflationPeriodLabel(context, period);
  return period.frequency == InflationFrequency.annual
      ? l10n.inflationRateYear(label)
      : l10n.inflationAnnualRateVs(label, inflationPeriodLabel(context, period.yearBefore));
}

/// "2026 so far (Jan 2026 to Sep 2026): +1.4%".
String inflationYearToDateLine(BuildContext context, InflationYearToDate ytd) => AppLocalizations.of(context)!.inflationYtdLine(
      '${ytd.year}',
      inflationPeriodLabel(context, ytd.from),
      inflationPeriodLabel(context, ytd.through),
      inflationSignedLabel(context, ytd.change),
    );

/// The short form for a row: what the rate covers.
String inflationRateCovers(BuildContext context, InflationPeriod period) {
  final l10n = AppLocalizations.of(context)!;
  final label = inflationPeriodLabel(context, period);
  return period.frequency == InflationFrequency.annual ? l10n.inflationRateYear(label) : l10n.inflationRateTo(label);
}

/// Whole months (of 30 days) since [period] ended, which is how old its
/// figure is; 0 for less than a month, and for a period still under way.
int inflationAgeInMonths(InflationPeriod period, DateTime now) {
  final days = now.difference(PriceLevels.endOf(period)).inDays;
  return days < 0 ? 0 : days ~/ 30;
}
