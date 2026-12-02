import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../blocs/holdings_cubit.dart';
import '../blocs/market_cubit.dart';
import '../blocs/market_state.dart';
import '../blocs/settings_cubit.dart';
import '../blocs/watchlist_cubit.dart';
import '../l10n/app_localizations.dart';
import '../models/asset.dart';
import '../models/chart_range.dart';
import '../models/compared_series.dart';
import '../models/display_point.dart';
import '../models/holding_transaction.dart';
import '../models/instrument_catalog.dart';
import '../models/instrument_facts.dart';
import '../models/instrument_presentation.dart';
import '../models/market_hours.dart';
import '../models/price_bar.dart';
import '../models/watch_card.dart';
import '../theme/design_system.dart';
import '../theme/help_topics.dart';
import '../theme/instrument_theme.dart';
import '../theme/price_chart.dart';
import '../theme/qima_colors.dart';
import '../theme/strings.dart';
import '../widgets/alerts_card.dart';
import '../widgets/chart_style_switch.dart';
import '../widgets/fundamentals_cards.dart';
import '../widgets/help_button.dart';
import '../widgets/dividends_card.dart';
import '../widgets/instrument_facts_widgets.dart';
import '../widgets/instrument_icon.dart';
import '../widgets/key_stats_grid.dart';
import '../widgets/market_status.dart';
import '../widgets/price_history.dart';
import '../widgets/range_selector.dart';
import '../widgets/unit_price_carousel.dart';
import 'compare_picker.dart';
import 'currency_picker.dart';
import 'holdings_card.dart';
import 'holdings_screen.dart';
import 'price_history_screen.dart';
import 'share_asset_sheet.dart';

/// Chart-first ranges offered on the instrument detail screen. Every range
/// is always shown — none are gated behind a "load history" action; picking
/// one that needs data beyond what's cached triggers a lazy background load
/// instead (spec §v2-A "Instrument detail").
const List<ChartRange> _detailRanges = [
  ChartRange.day1,
  ChartRange.day3,
  ChartRange.day7,
  ChartRange.month1,
  ChartRange.month3,
  ChartRange.month6,
  ChartRange.ytd,
  ChartRange.year1,
  ChartRange.all,
];

/// What a price is most often measured against, offered first when picking
/// a comparison: gold, the US dollar (in the card's currency, so a falling
/// local currency shows) and the S&P 500.
const List<String> _benchmarkIDs = ['metal.XAU', 'fx.USD', 'index.GSPC'];

/// How many prices can be drawn against the one the screen is of. More
/// lines than this on one scale stop being readable on a phone.
const int _maxCompares = 3;

/// The dash of each comparison slot's line: dashes, dots, long dashes.
const List<(double, double)> _compareDashes = [(5, 4), (1.5, 4), (10, 4)];

/// The colour of each comparison slot's line. None is a trend colour, which
/// the price's own line takes.
List<Color> _compareColors(QimaColors colors) => [colors.accentIndex, colors.accentGold, colors.accentFiat];

/// The main instrument screen: an open (no-card) price header, a full-width
/// chart with range chips, key stats, a price-per-unit carousel (metals
/// only), and a compact holdings summary. Mirrors
/// `InstrumentDetailView.swift`.
class InstrumentDetailScreen extends StatefulWidget {
  final WatchCard card;

  const InstrumentDetailScreen({super.key, required this.card});

  @override
  State<InstrumentDetailScreen> createState() => _InstrumentDetailScreenState();
}

class _InstrumentDetailScreenState extends State<InstrumentDetailScreen> {
  late WatchCard _card;
  late ChartRange _range;

  /// What the price is drawn against, by the slot each took when it was
  /// picked. A slot fixes the colour and dash of its line, so taking one
  /// comparison away leaves the others looking as they did.
  final Map<int, Instrument> _compares = {};

  /// What the History card lists the price by.
  BarPeriod _historyPeriod = BarPeriod.month;

  /// Benchmark history already asked for, per range, so a failed download
  /// isn't retried on every rebuild.
  final Set<String> _compareRequested = {};

  @override
  void initState() {
    super.initState();
    _card = widget.card;
    final cubit = context.read<MarketCubit>();
    final preferred = context.read<SettingsCubit>().state.preferredChartRange;
    _range = _detailRanges.contains(preferred) ? preferred : ChartRange.fallbackDefault;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final presentation = cubit.presentation(_card);
      if (presentation.series.isEmpty) {
        cubit.refresh(presentation.instrument);
      }
      _ensureHistoryFor(_range);
    });
  }

  /// Triggers a lazy history backfill the first time a range that needs
  /// data older than what's cached is selected — the replacement for the
  /// old explicit "Load history" button. Cheap to call repeatedly:
  /// `MarketCubit.loadHistory` itself no-ops while already loading, and this
  /// only fires when the currently available points don't reach back far
  /// enough for the requested range.
  void _ensureHistoryFor(ChartRange range) {
    final cubit = context.read<MarketCubit>();
    final presentation = cubit.presentation(_card);
    final now = DateTime.now();
    final points = presentation.points;
    final start = range.startDate(now);
    final reachesBack = points.length >= 2 &&
        (start == null ? true : !points.first.date.isAfter(start));
    if (reachesBack) return;
    cubit.loadHistory(presentation.instrument, _card.currency);
  }

  void _select(ChartRange range) {
    setState(() => _range = range);
    if (!range.isExtended) {
      context.read<SettingsCubit>().setPreferredChartRange(range);
    }
    _ensureHistoryFor(range);
  }

  /// The comparisons in slot order, each with its slot.
  List<(int, Instrument)> get _compared => [
        for (var slot = 0; slot < _maxCompares; slot++)
          if (_compares[slot] case final benchmark?) (slot, benchmark),
      ];

  /// [benchmark]'s prices in the card's currency.
  List<DisplayPoint> _comparePoints(MarketCubit cubit, Instrument benchmark) => cubit
      .presentation(WatchCard(
        id: 'compare.${benchmark.id}',
        instrumentID: benchmark.id,
        currency: _card.currency,
        unit: benchmark.quotation.defaultUnit,
      ))
      .points;

  /// Downloads a comparison's history once per range and currency when
  /// what's cached doesn't reach back far enough. The cubit takes one
  /// download at a time, so this starts the first one still needed and the
  /// rebuild at its end comes back here for the next.
  void _ensureCompareHistory() {
    if (_compares.isEmpty || !mounted) return;
    final cubit = context.read<MarketCubit>();
    if (cubit.state.isLoadingHistory) return;
    final start = _range.startDate(DateTime.now());
    for (final (_, benchmark) in _compared) {
      final points = _comparePoints(cubit, benchmark);
      final reachesBack = points.length >= 2 && (start == null || !points.first.date.isAfter(start));
      if (reachesBack || !_compareRequested.add('${benchmark.id}|${_range.name}|${_card.currency}')) continue;
      cubit.loadHistory(benchmark, _card.currency);
      return;
    }
  }

  /// Asks what to compare with and draws it in the first free slot.
  Future<void> _addCompare(Instrument instrument) async {
    final picked = await ComparePicker.show(
      context,
      suggested: InstrumentCatalog.instruments(_benchmarkIDs),
      excludedIDs: {
        instrument.id,
        for (final benchmark in _compares.values) benchmark.id,
        // A currency priced in itself never moves.
        for (final fiat in InstrumentCatalog.fiat)
          if (fiat.symbol == _card.currency) fiat.id,
      },
    );
    if (picked == null || !mounted) return;
    for (var slot = 0; slot < _maxCompares; slot++) {
      if (_compares.containsKey(slot)) continue;
      setState(() => _compares[slot] = picked);
      _ensureCompareHistory();
      return;
    }
  }

  void _removeCompare(int slot) => setState(() => _compares.remove(slot));

  /// The person's own transactions on this instrument, and the dividends
  /// it paid, for the chart.
  List<ChartMark> _marks(BuildContext context, InstrumentPresentation presentation, InstrumentFacts? facts) {
    final l10n = AppLocalizations.of(context)!;
    final instrument = presentation.instrument;
    return [
      if (facts != null)
        for (final d in facts.dividends)
          ChartMark(
            date: d.date,
            kind: ChartMarkKind.dividend,
            label: l10n.chartDividendMark(presentation.exchangeMoney(d.amount, facts.currency).formatted()),
          ),
      for (final t in context.read<HoldingsCubit>().transactionsFor(instrument))
        ChartMark(
          date: t.date,
          kind: switch (t.kind) {
            TransactionKind.buy => ChartMarkKind.buy,
            TransactionKind.sell => ChartMarkKind.sell,
            _ => ChartMarkKind.other,
          },
          label: t.kind.movesQuantity
              ? '${transactionKindLabel(l10n, t.kind)} · ${quantityWithUnitKaratLabel(context, t.quantity, t.unit, t.karat)}'
              : transactionKindLabel(l10n, t.kind),
        ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<MarketCubit>();
    final watchlist = context.read<WatchlistCubit>();
    // The trades and answered splits: the split notice and the chart's
    // marks follow them.
    final holdings = context.watch<HoldingsCubit>();
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;
    final wantsCandles = context.select((SettingsCubit settings) => settings.state.candleCharts);

    return BlocBuilder<MarketCubit, MarketState>(
      builder: (context, state) {
        final presentation = cubit.presentation(_card);
        final instrument = presentation.instrument;
        final now = DateTime.now();
        final windowed = _range.filter(presentation.points, now);
        // Candles are offered where the history says enough to draw them,
        // and not over a comparison.
        final market = MarketHours.marketOf(instrument);
        final candleBars = PriceBars.build(windowed, BarPeriod.forChart(_range), now: now, market: market);
        final canCandle = _compares.isEmpty && PriceBars.drawable(candleBars);
        final asCandles = canCandle && wantsCandles;
        final facts = state.factsByID[instrument.id];
        // A day's change is against the previous close, as exchanges quote it.
        final windowChange = (_range == ChartRange.day1 ? presentation.dayChange(facts, now) : null) ??
            presentation.change(_range, now);
        final pendingSplits = holdings.pendingSplitsFor(instrument);
        final accent = InstrumentTheme.accentColor(instrument, colors);
        final lastQuoteTime = presentation.series.latest?.timestamp.toLocal();
        if (_compares.isNotEmpty && !state.isLoadingHistory) {
          WidgetsBinding.instance.addPostFrameCallback((_) => _ensureCompareHistory());
        }

        return ScreenBackground(
          child: Scaffold(
            backgroundColor: Colors.transparent,
            appBar: AppBar(
              backgroundColor: Colors.transparent,
              title: Text(displayLabel(context, instrument.nameKey)),
              actions: [
                const HelpButton(topic: HelpTopicId.assetDetail),
                if (presentation.hasData)
                  IconButton(
                    icon: Icon(Icons.adaptive.share),
                    tooltip: l10n.shareAction,
                    onPressed: () => ShareAssetSheet.show(context, card: _card, range: _range),
                  ),
                PopupMenuButton<String>(
                  icon: const Icon(Icons.tune),
                  onSelected: (value) async {
                    if (value == 'currency') {
                      final selected = await CurrencyPicker.show(
                        context,
                        selected: _card.currency,
                        currencies: state.rates.availableCurrencies,
                      );
                      if (selected != null) {
                        final updated = _card.copyWith(currency: selected);
                        setState(() => _card = updated);
                        await watchlist.updateCard(updated);
                      }
                    } else if (value.startsWith('unit:')) {
                      final unit = PriceUnit.values.byName(value.substring(5));
                      final updated = _card.copyWith(unit: unit);
                      setState(() => _card = updated);
                      await watchlist.updateCard(updated);
                    }
                  },
                  itemBuilder: (context) => [
                    PopupMenuItem(value: 'currency', child: Text(l10n.detailChangeCurrency)),
                    for (final unit in instrument.supportedUnits)
                      PopupMenuItem(
                        value: 'unit:${unit.name}',
                        child: Text(l10n.detailShowPerUnit(displayLabel(context, unit.labelKey))),
                      ),
                  ],
                ),
                // Alerts are added from the Alerts card's +, and prices refresh
                // by pulling down, so the bar keeps just help and display
                // options.
              ],
            ),
            body: RefreshIndicator(
              onRefresh: () => cubit.refresh(instrument),
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: DS.spaceMD, vertical: DS.spaceSM),
                children: [
                  // Open header — no card background, per spec: icon, name,
                  // symbol/unit line, big price, change pill.
                  Row(
                    children: [
                      InstrumentIcon(instrument: instrument, size: 40),
                      const SizedBox(width: DS.spaceSM),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (facts?.name case final name?)
                              Text(
                                name,
                                key: const ValueKey('fullName'),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(color: colors.textSecondary, fontSize: 14, fontWeight: FontWeight.w600),
                              ),
                            Text(
                              '${presentation.symbol} · ${presentation.displayCurrency}'
                              '${presentation.unitSuffix != null ? ' / ${displayLabel(context, presentation.unitSuffix!)}' : ''}',
                              style: TextStyle(color: colors.textTertiary, fontSize: 13),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: DS.spaceSM),
                  Row(
                    children: [
                      Expanded(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: AlignmentDirectional.centerStart,
                          child: Text(
                            presentation.latestPrice,
                            maxLines: 1,
                            style: TextStyle(color: colors.textPrimary, fontSize: DS.figureDisplay, fontWeight: FontWeight.w800),
                          ),
                        ),
                      ),
                      if (canCandle) ...[
                        const SizedBox(width: DS.spaceSM),
                        ChartStyleSwitch(
                          selected: asCandles ? ChartStyle.candles : ChartStyle.line,
                          onSelected: (style) => context.read<SettingsCubit>().setCandleCharts(style == ChartStyle.candles),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: DS.spaceXS),
                  Row(
                    children: [
                      if (windowChange != null)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: DS.spaceSM, vertical: 4),
                          decoration: BoxDecoration(
                            color: QimaColors.trendColor(windowChange.isUp, colors).withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(DS.radiusPill),
                          ),
                          child: Text(
                            signedFigure('${(windowChange.percentValue * 100).toStringAsFixed(2)}%', isUp: windowChange.isUp),
                            style: TextStyle(
                              color: QimaColors.trendColor(windowChange.isUp, colors),
                              fontWeight: FontWeight.w700,
                              fontSize: 13,
                            ),
                          ),
                        )
                      else if (!presentation.hasData)
                        Text(l10n.pricePullToRefresh, style: TextStyle(color: colors.textTertiary, fontSize: 12)),
                      const SizedBox(width: DS.spaceSM),
                      Expanded(
                        child: Text(
                          lastQuoteTime == null
                              ? ''
                              : '${displayLabel(context, _range.labelKey)} · ${l10n.detailUpdatedAt(_updatedLabel(context, lastQuoteTime, now))}',
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(color: colors.textTertiary, fontSize: 12),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: DS.spaceXS),
                  MarketStatusLine(
                    instrument: instrument,
                    now: now,
                    lastTraded: facts?.lastTraded,
                    session: facts?.sessionStart != null && facts?.sessionEnd != null
                        ? (facts!.sessionStart!, facts.sessionEnd!)
                        : null,
                  ),
                  if (facts != null && facts.isStale(now)) ...[
                    const SizedBox(height: DS.spaceXS),
                    StaleQuoteLine(lastTraded: facts.lastTraded!),
                  ],
                  if (pendingSplits.isNotEmpty) ...[
                    const SizedBox(height: DS.spaceMD),
                    SplitNoticeCard(
                      split: pendingSplits.first,
                      onAdjust: () => holdings.applySplit(instrument, pendingSplits.first),
                      onKeep: () => holdings.keepSplit(instrument, pendingSplits.first),
                    ),
                  ],
                  const SizedBox(height: DS.spaceMD),
                  AlertsCard(card: _card),
                  const SizedBox(height: DS.spaceMD),
                  RangeSelector(
                    ranges: _detailRanges,
                    selected: _range,
                    onSelected: _select,
                    accent: accent,
                  ),
                  const SizedBox(height: DS.spaceSM),
                  SizedBox(
                    height: 260,
                    child: KeyedSubtree(
                      key: ValueKey((_range, asCandles)),
                      child: _buildChart(
                        context,
                        colors,
                        presentation,
                        asCandles ? [for (final bar in candleBars) bar.toPoint()] : windowed,
                        windowChange,
                        accent,
                        state,
                        asCandles ? ChartStyle.candles : ChartStyle.line,
                      ),
                    ),
                  ),
                  // Offered once there is a line to compare with.
                  if (windowed.length >= 2 || _compares.isNotEmpty)
                    _CompareBar(
                      entries: [
                        for (final (slot, benchmark) in _compared)
                          _CompareEntry(
                            slot: slot,
                            name: displayLabel(context, benchmark.nameKey),
                            // Over the stretch the chart shows, as its line is.
                            change: windowed.length < 2
                                ? null
                                : ComparedSeries.over(
                                    _comparePoints(cubit, benchmark),
                                    windowed.first.date,
                                    windowed.last.date,
                                  )?.change,
                          ),
                      ],
                      onAdd: windowed.length >= 2 && _compares.length < _maxCompares ? () => _addCompare(instrument) : null,
                      onRemove: _removeCompare,
                    ),
                  const SizedBox(height: DS.spaceMD),
                  _keyStats(context, presentation, facts, windowed, windowChange, now),
                  if (PriceBars.build(presentation.points, _historyPeriod, now: now, market: market) case final bars
                      when bars.isNotEmpty) ...[
                    const SizedBox(height: DS.spaceMD),
                    PriceHistoryCard(
                      bars: bars,
                      period: _historyPeriod,
                      onPeriod: (period) => setState(() => _historyPeriod = period),
                      currencyCode: presentation.displayCurrency,
                      now: now,
                      onShowAll: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          settings: const RouteSettings(name: 'PriceHistory'),
                          builder: (_) => PriceHistoryScreen(card: _card, initialPeriod: _historyPeriod),
                        ),
                      ),
                    ),
                  ],
                  if (facts?.fundamentals case final f? when f.hasValuation) ...[
                    const SizedBox(height: DS.spaceMD),
                    ValuationCard(fundamentals: f),
                  ],
                  if (facts?.fundamentals case final f? when f.hasFinancials) ...[
                    const SizedBox(height: DS.spaceMD),
                    FinancialsCard(fundamentals: f),
                  ],
                  if (instrument.assetClass == AssetClass.stock && facts != null && DividendsCard.hasData(facts, now)) ...[
                    const SizedBox(height: DS.spaceMD),
                    DividendsCard(
                      facts: facts,
                      now: now,
                      money: (v) => presentation.exchangeMoney(v, facts.currency).formatted(decimals: DividendsCard.decimalsFor(v)),
                    ),
                  ],
                  if (instrument.assetClass == AssetClass.metal) ...[
                    const SizedBox(height: DS.spaceMD),
                    UnitPriceCarousel(rows: presentation.metalBreakdown),
                  ],
                  const SizedBox(height: DS.spaceMD),
                  HoldingsCard(
                    instrument: instrument,
                    facts: pendingSplits.isEmpty ? facts : null,
                    displayCurrency: _card.currency,
                    refUnit: _card.unit,
                    refKarat: _card.karat,
                  ),
                  if (state.phase == RefreshPhase.failed && state.errorMessage != null) ...[
                    const SizedBox(height: DS.spaceMD),
                    DSCard(
                      child: Text(
                        displayLabel(context, state.errorMessage!),
                        style: TextStyle(color: colors.down),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  /// Key stats for [_range], with the exchange's figures when there are
  /// any: the previous close, yield and the day's and year's ranges, all in
  /// the card's currency and unit.
  Widget _keyStats(
    BuildContext context,
    InstrumentPresentation presentation,
    InstrumentFacts? facts,
    List<DisplayPoint> windowed,
    RangeChange? windowChange,
    DateTime now,
  ) {
    final current = presentation.latestMoney?.amount;
    final fresh = facts != null && !facts.isStale(now);
    double? display(double? v) => v == null || facts == null ? null : presentation.exchangeMoney(v, facts.currency).amount;
    PriceSpan? span(double? low, double? high) =>
        low == null || high == null || current == null || high < low ? null : PriceSpan(low: low, high: high, current: current);
    final yearFromHistory = facts == null ? presentation.yearRangeFromHistory(now) : null;
    final earnings = facts?.fundamentals?.nextEarnings;
    final l10n = AppLocalizations.of(context)!;
    final earningsText = earnings == null
        ? null
        : (DateFormat.yMMMd(Localizations.localeOf(context).toString())..useNativeDigits = false).format(earnings); // Yahoo's day, as the exchange gives it.
    return KeyStatsGrid(
      windowed: windowed,
      changePercent: windowChange?.percentValue,
      changeIsUp: windowChange?.isUp,
      currencyCode: presentation.displayCurrency,
      previousClose: fresh ? display(facts.previousClose) : null,
      dividendYield: facts?.yieldOn(now),
      daySpan: fresh ? span(display(facts.dayLow), display(facts.dayHigh)) : null,
      open: fresh ? display(facts.open) : null,
      volume: fresh ? facts.volume : null,
      averageVolume: facts?.fundamentals?.averageVolume,
      earningsDate: earningsText == null
          ? null
          : facts!.fundamentals!.earningsEstimated
              ? l10n.statEarningsEstimated(earningsText)
              : earningsText,
      yearSpan: facts != null
          ? span(display(facts.yearLow), display(facts.yearHigh))
          : yearFromHistory == null
              ? null
              : span(yearFromHistory.$1, yearFromHistory.$2),
    );
  }

  /// "14:32" for a quote from today, "Sep 25, 14:32" for an older one, so a
  /// stale price never reads as fresh.
  String _updatedLabel(BuildContext context, DateTime time, DateTime now) {
    final locale = Localizations.localeOf(context).toString();
    final isToday = time.year == now.year && time.month == now.month && time.day == now.day;
    final format = isToday ? DateFormat.Hm(locale) : DateFormat.MMMd(locale).add_Hm();
    return format.format(time);
  }

  Widget _buildChart(
    BuildContext context,
    QimaColors colors,
    InstrumentPresentation presentation,
    List<DisplayPoint> windowed,
    RangeChange? windowChange,
    Color accent,
    MarketState state,
    ChartStyle style,
  ) {
    if (windowed.length < 2) {
      if (state.isLoadingHistory) {
        return const Center(child: CircularProgressIndicator());
      }
      final l10n = AppLocalizations.of(context)!;
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.show_chart, color: colors.textTertiary, size: 32),
            const SizedBox(height: DS.spaceSM),
            Text(l10n.detailNoHistoryTitle, style: TextStyle(color: colors.textSecondary)),
            const SizedBox(height: 2),
            Text(l10n.detailNoHistoryMessage, style: TextStyle(color: colors.textTertiary, fontSize: 12)),
          ],
        ),
      );
    }
    final cubit = context.read<MarketCubit>();
    final compareColors = _compareColors(colors);
    final chart = PriceChartView(
      points: windowed,
      isTrendingUp: windowChange?.isUp ?? presentation.isTrendingUp,
      accent: QimaColors.trendColor(windowChange?.isUp ?? presentation.isTrendingUp, colors),
      isInteractive: true,
      currencyCode: presentation.displayCurrency,
      market: MarketHours.marketOf(presentation.instrument),
      marks: _marks(context, presentation, state.factsByID[presentation.instrument.id]),
      compares: [
        for (final (slot, benchmark) in _compared)
          ChartCompare(
            label: displayLabel(context, benchmark.nameKey),
            points: _comparePoints(cubit, benchmark),
            color: compareColors[slot],
            dash: _compareDashes[slot],
          ),
      ],
      style: style,
    );
    if (!state.isLoadingHistory) return chart;
    // What's cached shows at once; a thin bar says older prices are on the way.
    return Stack(
      children: [
        Positioned.fill(child: chart),
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          child: Semantics(
            label: AppLocalizations.of(context)!.chartLoadingOlder,
            child: LinearProgressIndicator(minHeight: 2, color: accent, backgroundColor: Colors.transparent),
          ),
        ),
      ],
    );
  }
}

/// One comparison as the bar under the chart lists it.
class _CompareEntry {
  final int slot;
  final String name;

  /// Its change over what the chart shows, as a fraction; null until its
  /// prices are in.
  final double? change;

  const _CompareEntry({required this.slot, required this.name, required this.change});
}

/// The row under the chart that says what the price is compared with: a
/// chip for each comparison, with a swatch like its line, its name and its
/// change over the range, which takes it away when tapped, then a chip that
/// adds another while there is room for one.
class _CompareBar extends StatelessWidget {
  final List<_CompareEntry> entries;

  /// Null once no more comparisons can be added.
  final VoidCallback? onAdd;
  final ValueChanged<int> onRemove;

  const _CompareBar({required this.entries, required this.onAdd, required this.onRemove});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = AppLocalizations.of(context)!;
    final lineColors = _compareColors(colors);
    return Padding(
      padding: const EdgeInsets.only(top: DS.spaceSM),
      child: Wrap(
        spacing: DS.spaceXS,
        runSpacing: DS.spaceXS,
        children: [
          for (final entry in entries)
            _CompareChip(
              key: ValueKey('compare-${entry.slot}'),
              leading: CustomPaint(
                size: const Size(18, 2),
                painter: _DashSwatch(color: lineColors[entry.slot], dash: _compareDashes[entry.slot]),
              ),
              label: switch (entry.change) {
                null => entry.name,
                final change =>
                  '${entry.name} ${signedFigure(percentLabel(context, double.parse((change * 100).toStringAsFixed(2))), isUp: change >= 0)}',
              },
              trailing: Icon(Icons.close, size: 14, color: colors.textTertiary),
              semanticsLabel: l10n.chartStopComparingWith(entry.name),
              onTap: () => onRemove(entry.slot),
            ),
          if (onAdd != null)
            _CompareChip(
              key: const ValueKey('compareAdd'),
              leading: Icon(Icons.add, size: 16, color: colors.textSecondary),
              label: l10n.chartCompare,
              onTap: onAdd!,
            ),
        ],
      ),
    );
  }
}

/// A pill in the compare bar. Tapping anywhere on it does its one thing, so
/// the small close mark never has to be hit exactly.
class _CompareChip extends StatelessWidget {
  final Widget leading;
  final String label;
  final Widget? trailing;

  /// What a screen reader says it does, when [label] alone doesn't.
  final String? semanticsLabel;
  final VoidCallback onTap;

  const _CompareChip({
    super.key,
    required this.leading,
    required this.label,
    required this.onTap,
    this.trailing,
    this.semanticsLabel,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Semantics(
      button: true,
      label: semanticsLabel,
      child: Material(
        color: colors.tileTop,
        shape: const StadiumBorder(),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 36),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: DS.spaceSM),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  leading,
                  const SizedBox(width: DS.spaceXS),
                  Flexible(
                    child: Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(color: colors.textSecondary, fontSize: 12, fontWeight: FontWeight.w600),
                    ),
                  ),
                  if (trailing case final trailing?) ...[const SizedBox(width: DS.spaceXS), trailing],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A short stretch of a comparison's line, for its chip.
class _DashSwatch extends CustomPainter {
  final Color color;
  final (double, double) dash;

  const _DashSwatch({required this.color, required this.dash});

  @override
  void paint(Canvas canvas, Size size) {
    final (on, off) = dash;
    final paint = Paint()
      ..color = color
      ..strokeWidth = size.height
      ..strokeCap = StrokeCap.round;
    final y = size.height / 2;
    for (var x = 0.0; x < size.width; x += on + off) {
      canvas.drawLine(Offset(x, y), Offset((x + on).clamp(0.0, size.width), y), paint);
    }
  }

  @override
  bool shouldRepaint(covariant _DashSwatch oldDelegate) => oldDelegate.color != color || oldDelegate.dash != dash;
}
