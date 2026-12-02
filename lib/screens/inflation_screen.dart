import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart' hide TextDirection;

import '../blocs/inflation_cubit.dart';
import '../blocs/inflation_state.dart';
import '../blocs/settings_cubit.dart';
import '../l10n/app_localizations.dart';
import '../models/chart_range.dart';
import '../models/display_point.dart';
import '../models/inflation.dart';
import '../models/inflation_country.dart';
import '../models/price_levels.dart';
import '../theme/design_system.dart';
import '../theme/help_topics.dart';
import '../theme/inflation_labels.dart';
import '../theme/price_chart.dart';
import '../theme/qima_colors.dart';
import '../widgets/help_button.dart';
import '../widgets/money_widgets.dart';
import '../widgets/period_bars.dart';
import '../widgets/range_selector.dart';
import '../widgets/section_header.dart';
import 'inflation_country_picker.dart';

/// How fast prices are rising in the country chosen in Settings: the latest
/// yearly rate and how old it is, the rate over time, every period with its
/// rate and its change from the one before, and how much prices rose between
/// any two periods. The figures are the IMF's and the World Bank's, kept on
/// the device, so the last ones stay when the sources can't be reached.
class InflationScreen extends StatefulWidget {
  const InflationScreen({super.key});

  static Future<void> open(BuildContext context) =>
      Navigator.of(context).push(MaterialPageRoute<void>(settings: const RouteSettings(name: 'Inflation'), builder: (_) => const InflationScreen()));

  @override
  State<InflationScreen> createState() => _InflationScreenState();
}

class _InflationScreenState extends State<InflationScreen> {
  /// The frequency the person picked; null until they pick one, which shows
  /// the finest the country has.
  InflationFrequency? _picked;
  ChartRange? _range;
  InflationPeriod? _from;
  InflationPeriod? _to;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<InflationCubit>().ensure();
    });
  }

  Future<void> _chooseCountry() async {
    final settings = context.read<SettingsCubit>();
    final choice = await InflationCountryPicker.show(context, selected: settings.state.inflationCountry, baseCurrency: settings.state.baseCurrency);
    if (choice != null) await settings.setInflationCountry(choice.code);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final language = Localizations.localeOf(context).languageCode;
    return BlocBuilder<InflationCubit, InflationState>(
      builder: (context, state) {
        final country = InflationCountries.byCode(state.country);
        // Choices made on another country's figures do not carry over.
        final body = switch (state) {
          InflationState(country: null) => _Message(
              icon: Icons.public,
              title: l10n.inflationCountryNotChosen,
              message: l10n.inflationNoCountryMessage,
              action: l10n.inflationCountryNotChosen,
              onAction: _chooseCountry,
            ),
          InflationState(status: InflationStatus.failed) => _Message(
              icon: Icons.cloud_off_outlined,
              title: l10n.inflationErrorTitle,
              message: l10n.inflationErrorMessage,
              action: l10n.inflationRetry,
              onAction: () => context.read<InflationCubit>().refresh(),
            ),
          InflationState(series: null) => Center(
              child: Semantics(label: l10n.inflationLoading, child: const CircularProgressIndicator()),
            ),
          InflationState(:final series?) when series.isEmpty => _Message(
              icon: Icons.query_stats,
              title: l10n.inflationEmptyTitle(country?.name(language) ?? state.country!),
              message: l10n.inflationEmptyMessage,
              action: l10n.inflationCountryTitle,
              onAction: _chooseCountry,
            ),
          InflationState(:final series?) => _Figures(
              key: ValueKey('inflationFigures.${state.country}'),
              series: series,
              offline: state.offline,
              countryName: country?.name(language) ?? state.country!,
              picked: _picked,
              range: _range,
              from: _from,
              to: _to,
              onCountry: _chooseCountry,
              onFrequency: (f) => setState(() {
                _picked = f;
                _range = null;
                _from = _to = null;
              }),
              onRange: (r) => setState(() => _range = r),
              onFrom: (p) => setState(() => _from = p),
              onTo: (p) => setState(() => _to = p),
            ),
        };
        return ScreenBackground(
          child: Scaffold(
            backgroundColor: Colors.transparent,
            appBar: AppBar(
              backgroundColor: Colors.transparent,
              title: Text(l10n.inflationTitle),
              actions: const [HelpButton(topic: HelpTopicId.inflation)],
              bottom: state.status == InflationStatus.loading && state.series != null
                  ? PreferredSize(
                      preferredSize: const Size.fromHeight(2),
                      child: LinearProgressIndicator(minHeight: 2, color: context.colors.brand, backgroundColor: Colors.transparent),
                    )
                  : null,
            ),
            body: body,
          ),
        );
      },
    );
  }
}

/// A centred message with an optional button: empty, error and no country.
class _Message extends StatelessWidget {
  final IconData icon;
  final String title;
  final String message;
  final String action;
  final VoidCallback onAction;

  const _Message({required this.icon, required this.title, required this.message, required this.action, required this.onAction});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(DS.spaceMD),
      children: [
        const SizedBox(height: DS.spaceXL),
        MoneyEmpty(icon: icon, title: title, message: message, action: action, onAction: onAction),
      ],
    );
  }
}

/// Everything shown once there are figures.
class _Figures extends StatelessWidget {
  final InflationSeries series;
  final bool offline;
  final String countryName;
  final InflationFrequency? picked;
  final ChartRange? range;
  final InflationPeriod? from;
  final InflationPeriod? to;
  final VoidCallback onCountry;
  final ValueChanged<InflationFrequency> onFrequency;
  final ValueChanged<ChartRange> onRange;
  final ValueChanged<InflationPeriod> onFrom;
  final ValueChanged<InflationPeriod> onTo;

  const _Figures({
    super.key,
    required this.series,
    required this.offline,
    required this.countryName,
    required this.picked,
    required this.range,
    required this.from,
    required this.to,
    required this.onCountry,
    required this.onFrequency,
    required this.onRange,
    required this.onFrom,
    required this.onTo,
  });

  /// The groups of the periods list: newest year first, each with its rows
  /// newest first. A yearly list is one group with no heading.
  static List<(String?, List<InflationPoint>)> groups(List<InflationPoint> points, InflationFrequency frequency) {
    final newestFirst = points.reversed.toList();
    if (frequency == InflationFrequency.annual) return [(null, newestFirst)];
    final out = <(String?, List<InflationPoint>)>[];
    for (final point in newestFirst) {
      final heading = '${point.period.year}';
      if (out.isEmpty || out.last.$1 != heading) out.add((heading, []));
      out.last.$2.add(point);
    }
    return out;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;
    final available = [for (final f in InflationFrequency.values) if (series.latest(f) != null) f];
    if (available.isEmpty) {
      // Index levels with no two a year apart: figures exist, rates do not.
      return _Message(
        icon: Icons.query_stats,
        title: l10n.inflationEmptyTitle(countryName),
        message: l10n.inflationEmptyMessage,
        action: l10n.inflationCountryTitle,
        onAction: onCountry,
      );
    }
    final frequency = available.contains(picked) ? picked! : available.first;
    final points = series.history(frequency, estimates: true);
    final groups = _Figures.groups(points, frequency);
    // The headline is the newest figure a source published; a later year
    // worked out here is named under it, as what it is.
    final latest = points.lastWhere((p) => !p.estimated);
    final worked = points.last.estimated ? points.last : null;
    final ytd = series.yearToDate;

    return RefreshIndicator(
      onRefresh: () => context.read<InflationCubit>().refresh(),
      child: ListView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.fromLTRB(DS.spaceMD, DS.spaceSM, DS.spaceMD, DS.spaceMD + MediaQuery.paddingOf(context).bottom),
        // The header cards, then one card per group, built as it scrolls.
        itemCount: groups.length + 1,
        itemBuilder: (context, index) {
          if (index == 0) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (offline) _OfflineNote(fetchedAt: series.fetchedAt),
                _CountryRow(name: countryName, onTap: onCountry),
                const SizedBox(height: DS.spaceSM),
                if (available.length > 1) ...[
                  SegmentedButton<InflationFrequency>(
                    key: const ValueKey('inflationFrequency'),
                    segments: [for (final f in available) ButtonSegment(value: f, label: Text(inflationFrequencyLabel(l10n, f)))],
                    selected: {frequency},
                    onSelectionChanged: (s) => onFrequency(s.first),
                    showSelectedIcon: false,
                    style: const ButtonStyle(visualDensity: VisualDensity.compact, tapTargetSize: MaterialTapTargetSize.shrinkWrap),
                  ),
                  const SizedBox(height: DS.spaceMD),
                ],
                _LatestCard(point: latest, ytd: ytd, worked: worked),
                const _SourceLine(),
                const SizedBox(height: DS.spaceSM),
                _RateChart(points: points, frequency: frequency, range: range, onRange: onRange, ytd: ytd),
                const SizedBox(height: DS.spaceMD),
                _PricesBetween(series: series, frequency: frequency, from: from, to: to, onFrom: onFrom, onTo: onTo),
                const SizedBox(height: DS.spaceMD),
                SectionHeader(l10n.inflationPeriodsHeader),
              ],
            );
          }
          final (heading, rows) = groups[index - 1];
          return Padding(
            key: ValueKey('inflationGroup.${frequency.name}.$heading'),
            padding: const EdgeInsets.only(bottom: DS.spaceMD),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (heading != null) Padding(
                  padding: const EdgeInsetsDirectional.only(bottom: DS.spaceXS, start: 4),
                  child: Text(heading, style: TextStyle(color: colors.textTertiary, fontSize: 12, fontWeight: FontWeight.w600)),
                ),
                DSCard(
                  padding: const EdgeInsets.symmetric(vertical: DS.spaceXS),
                  child: Column(children: [
                    // The year under way leads the list of years, named as
                    // what it is: part of a year.
                    if (frequency == InflationFrequency.annual && index == 1 && ytd != null)
                      MoneyRow(
                        key: const ValueKey('inflationYtdRow'),
                        title: l10n.inflationYtdRow('${ytd.year}'),
                        subtitle: l10n.inflationYtdSpan(inflationPeriodLabel(context, ytd.from), inflationPeriodLabel(context, ytd.through)),
                        trailing: inflationSignedLabel(context, ytd.change),
                      ),
                    for (final row in rows) _PeriodRow(series: series, point: row),
                  ]),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _OfflineNote extends StatelessWidget {
  final DateTime fetchedAt;

  const _OfflineNote({required this.fetchedAt});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;
    // A series the sources never both answered for has no date to give.
    final known = fetchedAt.year > 2000;
    return Container(
      key: const ValueKey('inflationOffline'),
      margin: const EdgeInsets.only(bottom: DS.spaceSM),
      padding: const EdgeInsets.all(DS.spaceSM),
      decoration: BoxDecoration(color: colors.accentGold.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(DS.radiusTile)),
      child: Row(children: [
        Icon(Icons.cloud_off_outlined, size: 18, color: colors.textSecondary),
        const SizedBox(width: DS.spaceSM),
        Expanded(
          child: Text(
            known ? l10n.inflationOffline(_savedOn(context, fetchedAt)) : l10n.inflationOfflineNoDate,
            style: TextStyle(color: colors.textSecondary, fontSize: 13),
          ),
        ),
      ]),
    );
  }
}

/// "27 Feb 2026" for the day a copy was saved, in the person's time zone.
String _savedOn(BuildContext context, DateTime date) =>
    (DateFormat.yMMMd(Localizations.localeOf(context).toString())..useNativeDigits = false).format(date.toLocal());

class _CountryRow extends StatelessWidget {
  final String name;
  final VoidCallback onTap;

  const _CountryRow({required this.name, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = AppLocalizations.of(context)!;
    return Semantics(
      button: true,
      hint: l10n.inflationCountryTitle,
      child: InkWell(
        key: const ValueKey('inflationCountryRow'),
        onTap: onTap,
        borderRadius: BorderRadius.circular(DS.radiusTile),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: DS.spaceXS),
          child: Row(children: [
            Icon(Icons.public, size: 18, color: colors.textSecondary),
            const SizedBox(width: DS.spaceXS),
            Flexible(child: Text(name, overflow: TextOverflow.ellipsis, style: TextStyle(color: colors.textPrimary, fontSize: 15, fontWeight: FontWeight.w700))),
            Icon(Icons.chevron_right, size: 18, color: colors.textTertiary),
          ]),
        ),
      ),
    );
  }
}

/// The latest yearly rate, what it covers, and how old it is.
class _LatestCard extends StatelessWidget {
  final InflationPoint point;
  final InflationYearToDate? ytd;

  /// A newer year with no published figure, worked out from its months.
  final InflationPoint? worked;

  const _LatestCard({required this.point, required this.ytd, this.worked});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;
    final months = inflationAgeInMonths(point.period, DateTime.now());
    return DSHeroCard(
      accent: colors.brand,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(inflationRateInFull(context, point.period), key: const ValueKey('inflationRateInFull'), style: TextStyle(color: colors.textTertiary, fontSize: 12)),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: AlignmentDirectional.centerStart,
            child: Text(
              inflationRateLabel(context, point.rate),
              key: const ValueKey('inflationLatestRate'),
              textDirection: TextDirection.ltr,
              style: TextStyle(color: colors.textPrimary, fontSize: DS.figureDisplay, fontWeight: FontWeight.w800),
            ),
          ),
          const SizedBox(height: DS.spaceXS),
          Text(
            // A year's figure is as new as the last year that ended; "11
            // months ago" would read as stale.
            point.period.frequency == InflationFrequency.annual ? l10n.inflationLatestFullYear : l10n.inflationDataAge(months),
            key: const ValueKey('inflationAge'),
            style: TextStyle(color: colors.textSecondary, fontSize: 12),
          ),
          if (worked case final w?) ...[
            const SizedBox(height: DS.spaceXS),
            Text(
              l10n.inflationEstimateLine('${w.period.year}', inflationRateLabel(context, w.rate), '${w.monthsUsed}'),
              key: const ValueKey('inflationEstimateLine'),
              style: TextStyle(color: colors.textPrimary, fontSize: 13, fontWeight: FontWeight.w600),
            ),
          ],
          if (ytd case final soFar?) ...[
            const SizedBox(height: DS.spaceXS),
            Text(
              inflationYearToDateLine(context, soFar),
              key: const ValueKey('inflationYtd'),
              style: TextStyle(color: colors.textPrimary, fontSize: 13, fontWeight: FontWeight.w600),
            ),
          ],
        ],
      ),
    );
  }
}

/// "Source: IMF, World Bank", opening the credits the two sources' terms ask
/// for.
class _SourceLine extends StatelessWidget {
  const _SourceLine();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: TextButton.icon(
        key: const ValueKey('inflationSource'),
        onPressed: () => showInflationCredits(context),
        icon: Icon(Icons.info_outline, size: 16, color: colors.textTertiary),
        label: Text(l10n.inflationSourceLine, style: TextStyle(color: colors.textTertiary, fontSize: 12)),
      ),
    );
  }
}

/// The credits for the IMF and World Bank figures: what each source asks to
/// be credited as, that the figures were changed, and that neither endorses
/// Qima.
Future<void> showInflationCredits(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (sheetContext) {
      final l10n = AppLocalizations.of(sheetContext)!;
      final colors = sheetContext.colors;
      Widget paragraph(String text, {Key? key}) => Padding(
            padding: const EdgeInsets.only(bottom: DS.spaceSM),
            child: Text(text, key: key, style: TextStyle(color: colors.textSecondary, height: 1.35)),
          );
      return SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(DS.spaceMD, 0, DS.spaceMD, DS.spaceMD),
        child: Column(
          key: const ValueKey('inflationCredits'),
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l10n.inflationCreditsTitle, style: Theme.of(sheetContext).textTheme.headlineSmall),
            const SizedBox(height: DS.spaceSM),
            paragraph(l10n.inflationCreditsImf),
            paragraph(l10n.inflationCreditsWorldBank),
            paragraph(l10n.inflationCreditsChanges),
            paragraph(l10n.inflationCreditsNoEndorsement),
          ],
        ),
      );
    },
  );
}

/// The rate of every period as a chart, over the range picked.
class _RateChart extends StatelessWidget {
  final List<InflationPoint> points;
  final InflationFrequency frequency;
  final ChartRange? range;
  final ValueChanged<ChartRange> onRange;

  /// The year under way, drawn as a last, lighter bar among the years.
  final InflationYearToDate? ytd;

  const _RateChart({required this.points, required this.frequency, required this.range, required this.onRange, required this.ytd});

  /// The name under a bar: "Q3" over "2026", or the year alone.
  static List<String> axisOf(InflationPeriod period) =>
      period.frequency == InflationFrequency.quarterly ? ['Q${period.part}', '${period.year}'] : ['${period.year}'];

  /// Each rate sits on the first day of its period, where the period's own
  /// label begins.
  static List<DisplayPoint> displayPoints(List<InflationPoint> points) => [
        for (final p in points) DisplayPoint(date: PriceLevels.startOf(p.period), value: p.rate * 100),
      ];

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;
    final ranges = frequency == InflationFrequency.annual ? const [ChartRange.year5, ChartRange.all] : const [ChartRange.year1, ChartRange.year5, ChartRange.all];
    final selected = ranges.contains(range) ? range! : (frequency == InflationFrequency.annual ? ChartRange.all : ChartRange.year5);
    final all = displayPoints(points);
    final shown = selected.filter(all, DateTime.now());
    String label(double v) => percentLabelOneDecimal(context, v);
    final description = shown.length < 2
        ? null
        : l10n.inflationChartDescription(
            inflationPeriodLabel(context, points[all.indexOf(shown.first)].period),
            inflationPeriodLabel(context, points[all.indexOf(shown.last)].period),
            label(shown.first.value),
            label(shown.last.value),
            label(shown.map((p) => p.value).reduce((a, b) => a > b ? a : b)),
            label(shown.map((p) => p.value).reduce((a, b) => a < b ? a : b)),
          );
    return DSCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SectionHeader(l10n.inflationRateOverTime),
          SizedBox(
            key: const ValueKey('inflationChart'),
            height: 200,
            child: shown.isNotEmpty && frequency != InflationFrequency.monthly
                // Quarters and years are few and whole: bars, so one can be
                // weighed against another.
                ? PeriodBars(
                    key: const ValueKey('inflationBars'),
                    color: colors.accentGold,
                    formatValue: label,
                    semanticsLabel: description,
                    bars: [
                      for (final p in points.sublist(all.indexOf(shown.first)))
                        PeriodBar(label: inflationPeriodLabel(context, p.period), axis: axisOf(p.period), value: p.rate * 100, estimated: p.estimated),
                      if (frequency == InflationFrequency.annual && ytd != null && ytd!.year > points.last.period.year)
                        PeriodBar(label: l10n.inflationYtdRow('${ytd!.year}'), axis: ['${ytd!.year}'], value: ytd!.change * 100, partial: true),
                    ],
                  )
                : shown.length >= 2
                ? PriceChartView(
                    points: shown,
                    isTrendingUp: shown.last.value >= shown.first.value,
                    accent: colors.brand,
                    lineColor: colors.accentGold,
                    isInteractive: true,
                    formatValue: label,
                    showsRelativeChange: false,
                    semanticsLabel: description,
                  )
                : Center(child: Text(l10n.detailNoHistoryTitle, style: TextStyle(color: colors.textTertiary, fontSize: 12))),
          ),
          if (shown.isNotEmpty && frequency != InflationFrequency.monthly)
            for (final p in points.sublist(all.indexOf(shown.first)))
              if (p.estimated) ...[
                const SizedBox(height: DS.spaceXS),
                Text(
                  l10n.inflationEstimateLegend('${p.period.year}', '${p.monthsUsed}', inflationPeriodsList(context, p.missing)),
                  key: ValueKey('inflationEstimateLegend.${p.period.year}'),
                  style: TextStyle(color: colors.textTertiary, fontSize: 12),
                ),
              ],
          if (frequency == InflationFrequency.annual && ytd != null && ytd!.year > points.last.period.year && shown.isNotEmpty) ...[
            const SizedBox(height: DS.spaceXS),
            Text(
              l10n.inflationYtdLegend('${ytd!.year}', inflationPeriodLabel(context, ytd!.from), inflationPeriodLabel(context, ytd!.through)),
              key: const ValueKey('inflationYtdLegend'),
              style: TextStyle(color: colors.textTertiary, fontSize: 12),
            ),
          ],
          const SizedBox(height: DS.spaceSM),
          RangeSelector(ranges: ranges, selected: selected, onSelected: onRange, accent: colors.brand, fill: true),
        ],
      ),
    );
  }
}

/// "13.9%" for a value already in percent points.
String percentLabelOneDecimal(BuildContext context, double percent) => inflationRateLabel(context, percent / 100);

/// How much prices rose between two periods of the series.
class _PricesBetween extends StatelessWidget {
  final InflationSeries series;
  final InflationFrequency frequency;
  final InflationPeriod? from;
  final InflationPeriod? to;
  final ValueChanged<InflationPeriod> onFrom;
  final ValueChanged<InflationPeriod> onTo;

  const _PricesBetween({required this.series, required this.frequency, required this.from, required this.to, required this.onFrom, required this.onTo});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;
    final levels = PriceLevels.ofFrequency(series, frequency);
    // Rates without two levels to compare (one lone index period): nothing
    // to compute, so the card is left out.
    if (levels == null) return const SizedBox.shrink();
    final periods = levels.periods.toList().reversed.toList();
    final end = to != null && levels.contains(to!) ? to! : levels.last;
    final start = from != null && levels.contains(from!) ? from! : (levels.contains(end.yearBefore) ? end.yearBefore : levels.first);

    Widget picker(String label, InflationPeriod value, ValueChanged<InflationPeriod> onChanged, Key key) => Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(label, style: TextStyle(color: colors.textTertiary, fontSize: 12)),
            DropdownButton<InflationPeriod>(
              key: key,
              isExpanded: true,
              value: value,
              items: [for (final p in periods) DropdownMenuItem(value: p, child: Text(inflationPeriodLabel(context, p)))],
              onChanged: (p) {
                if (p != null) onChanged(p);
              },
            ),
          ]),
        );

    final change = start.compareTo(end) < 0 ? levels.change(start, end) : null;
    final changeText = change == null ? null : inflationRateLabel(context, change.abs());
    final fromText = inflationPeriodLabel(context, start), toText = inflationPeriodLabel(context, end);
    final sentence = changeText == null
        ? l10n.inflationPickEarlier
        : end == levels.last
            ? (change! >= 0 ? l10n.inflationRoseSince(changeText, fromText) : l10n.inflationFellSince(changeText, fromText))
            : (change! >= 0 ? l10n.inflationRoseBetween(changeText, fromText, toText) : l10n.inflationFellBetween(changeText, fromText, toText));

    return DSCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SectionHeader(l10n.inflationPricesHeader),
          Row(children: [
            picker(l10n.inflationFrom, start, onFrom, const ValueKey('inflationFromPicker')),
            const SizedBox(width: DS.spaceMD),
            picker(l10n.inflationTo, end, onTo, const ValueKey('inflationToPicker')),
          ]),
          const SizedBox(height: DS.spaceXS),
          Text(sentence, key: const ValueKey('inflationBetween'), style: TextStyle(color: colors.textPrimary, fontSize: 15, fontWeight: FontWeight.w600)),
          if (levels.chained && change != null) ...[
            const SizedBox(height: DS.space2XS),
            Text(l10n.inflationChained, style: TextStyle(color: colors.textTertiary, fontSize: 12)),
          ],
        ],
      ),
    );
  }
}

/// One period: its yearly rate, and how prices moved from the one before.
class _PeriodRow extends StatelessWidget {
  final InflationSeries series;
  final InflationPoint point;

  const _PeriodRow({required this.series, required this.point});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final previous = series.changeFromPrevious(point.period);
    return MoneyRow(
      key: ValueKey('inflationRow.${point.period.key}'),
      title: inflationPeriodLabel(context, point.period),
      // A year's change from the year before is its rate, already on the row.
      subtitle: point.estimated
          ? l10n.inflationEstimateRow('${point.monthsUsed}', inflationPeriodsList(context, point.missing))
          : previous == null || point.period.frequency == InflationFrequency.annual
              ? null
              : l10n.inflationChangeFrom(inflationSignedLabel(context, previous), inflationPeriodLabel(context, point.period.previous)),
      trailing: point.estimated ? '≈ ${inflationRateLabel(context, point.rate)}' : inflationRateLabel(context, point.rate),
    );
  }
}

/// The Home card: the latest rate for the chosen country, opening the
/// screen. It asks for the figures when it first shows.
class InflationCard extends StatefulWidget {
  const InflationCard({super.key});

  @override
  State<InflationCard> createState() => _InflationCardState();
}

class _InflationCardState extends State<InflationCard> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<InflationCubit>().ensure();
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final language = Localizations.localeOf(context).languageCode;
    final state = context.watch<InflationCubit>().state;
    final country = InflationCountries.byCode(state.country);
    final countryName = country?.name(language) ?? state.country;
    final series = state.series;
    final frequency = series?.finestFrequency;
    final latest = frequency == null ? null : series!.latest(frequency);

    final (String title, String? subtitle) = switch (state) {
      InflationState(country: null) => (l10n.inflationCountryNotChosen, l10n.inflationNoCountryMessage),
      _ when latest != null => (inflationRateLabel(context, latest.rate), '$countryName · ${inflationRateCovers(context, latest.period)}'),
      InflationState(status: InflationStatus.failed) => ('—', '$countryName · ${l10n.inflationErrorTitle}'),
      InflationState(series: final s?) when s.isEmpty => ('—', l10n.inflationEmptyTitle(countryName!)),
      _ => ('—', countryName),
    };
    return MoneySection(
      key: const ValueKey('inflationCard'),
      title: l10n.inflationTitle,
      onTitleTap: () => InflationScreen.open(context),
      children: [
        MoneyRow(
          key: const ValueKey('inflationCardRow'),
          icon: Icons.trending_up,
          title: title,
          subtitle: subtitle,
          onTap: () => InflationScreen.open(context),
        ),
      ],
    );
  }
}
