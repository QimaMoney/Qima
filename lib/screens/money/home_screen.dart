import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart' hide TextDirection;

import '../../blocs/alerts_cubit.dart';
import '../../blocs/app_cubit.dart';
import '../../blocs/holdings_cubit.dart';
import '../../blocs/inflation_cubit.dart';
import '../../blocs/inflation_state.dart';
import '../../blocs/market_cubit.dart';
import '../../blocs/market_state.dart';
import '../../blocs/money_cubit.dart';
import '../../blocs/settings_cubit.dart';
import '../../blocs/settings_state.dart';
import '../../blocs/zakat_cubit.dart';
import '../../l10n/app_localizations.dart';
import '../../models/book.dart';
import '../../models/book_account.dart';
import '../../models/book_figures.dart';
import '../../models/chart_range.dart';
import '../../models/display_point.dart';
import '../../models/holding.dart';
import '../../models/inflation_country.dart';
import '../../models/price_levels.dart';
import '../../models/net_worth_history.dart';
import '../../models/portfolio_history.dart';
import '../../models/minor_units.dart';
import '../../models/money_analysis.dart';
import '../../models/money_settings.dart';
import '../../models/net_worth.dart';
import '../../models/zakat_book.dart';
import '../../theme/design_system.dart';
import '../../theme/help_topics.dart';
import '../../theme/inflation_labels.dart';
import '../../theme/instrument_theme.dart';
import '../../theme/price_chart.dart';
import '../../theme/money_labels.dart';
import '../../theme/qima_colors.dart';
import '../../theme/strings.dart';
import '../../widgets/get_started_card.dart';
import '../../widgets/help_button.dart';
import '../../widgets/money_widgets.dart';
import '../../widgets/portfolio_hero.dart';
import '../../widgets/range_selector.dart';
import '../../widgets/split_donut.dart';
import '../../widgets/update_available_card.dart';
import '../add_instrument_screen.dart';
import '../inflation_screen.dart';
import '../portfolio_detail_screen.dart';
import '../zakat_screen.dart';
import 'accounts_screens.dart';
import 'asset_screens.dart';
import 'balance_sheet_screen.dart';
import 'bank_messages_screen.dart';
import 'categorize_screen.dart';
import 'import_screens.dart';
import 'more_money_screens.dart';

/// The Home tab: "where do I stand?" The total first (it opens the balance
/// sheet), then the person's cards in their order.
class HomeScreen extends StatelessWidget {
  final ScrollController? scrollController;
  final VoidCallback? onOpenSettings;

  const HomeScreen({super.key, this.scrollController, this.onOpenSettings});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final settingsCubit = context.read<SettingsCubit>();
    return BlocBuilder<SettingsCubit, SettingsState>(
      builder: (context, app) {
        final money = context.watch<MoneyCubit>().state;
        final holdings = context.watch<HoldingsCubit>();
        final market = context.watch<MarketCubit>().state;
        // The zakat card reads its choices through this cubit's assessment.
        final zakat = context.watch<ZakatCubit>();
        final hidden = app.hideBalances;
        final valuation = holdings.portfolioValuation;
        final summary = netWorthOf(holdings, market, app.baseCurrency, money);
        final hasHoldings = valuation != null;
        final started = showsGetStarted(context.watch<AppCubit>().state, holdings.state, context.watch<AlertsCubit>().state, money);

        final children = <Widget>[const UpdateAvailableCard(), const ImportBanner(), const BankMessagesOffer()];
        // The total. Until the first account or asset, it is the Portfolio,
        // with its chart and ranges, as current users know it.
        final Widget? total;
        if (!money.hasBook && hasHoldings) {
          total = PortfolioHero(
            valuation: valuation,
            history: holdings.portfolioHistory(app.preferredPortfolioRange),
            change: holdings.portfolioChange(app.preferredPortfolioRange),
            selectedRange: app.preferredPortfolioRange,
            onSelectRange: settingsCubit.setPreferredPortfolioRange,
            onTap: () => BalanceSheetScreen.open(context),
            hideBalances: hidden,
            onToggleHideBalances: settingsCubit.toggleHideBalances,
          );
        } else if (money.hasBook) {
          total = _NetWorthCard(
            summary: summary,
            hidden: hidden,
            book: money.book,
            holdings: holdings.portfolioHistory(app.preferredPortfolioRange),
            settings: app,
            market: market,
            onSelectRange: settingsCubit.setPreferredPortfolioRange,
          );
        } else {
          // With nothing added yet: after setup, the first steps for what
          // the person came for; otherwise three ways to start.
          total = started ? null : const _StartCard();
        }
        if (total != null) children..add(total)..add(const SizedBox(height: DS.spaceMD));
        // The Get started card stays until its steps are done or it is closed.
        if (started) children..add(const GetStartedCard())..add(const SizedBox(height: DS.spaceMD));

        for (final card in money.settings.visibleCards) {
          final w = _card(context, card, app, market, holdings, zakat, money, summary, hidden);
          if (w == null) continue;
          children.add(GestureDetector(
            onLongPress: () => EditHomeScreen.open(context),
            child: w,
          ));
        }
        children.add(Center(
          child: TextButton.icon(onPressed: () => EditHomeScreen.open(context), icon: const Icon(Icons.tune), label: Text(l10n.editHome)),
        ));

        return ScreenBackground(
          child: Scaffold(
            backgroundColor: Colors.transparent,
            appBar: AppBar(
              backgroundColor: Colors.transparent,
              automaticallyImplyLeading: false,
              titleSpacing: 16,
              title: Text(l10n.navHome),
              actions: [
                const HelpButton(topic: HelpTopicId.home),
                IconButton(
                  icon: Icon(hidden ? Icons.visibility_off_outlined : Icons.visibility_outlined),
                  tooltip: hidden ? l10n.privacyShowBalances : l10n.privacyHideBalances,
                  onPressed: settingsCubit.toggleHideBalances,
                ),
                if (onOpenSettings != null) IconButton(icon: const Icon(Icons.settings_outlined), tooltip: l10n.settingsTitle, onPressed: onOpenSettings),
              ],
            ),
            body: ListView(
              controller: scrollController,
              padding: EdgeInsets.fromLTRB(DS.spaceMD, DS.spaceSM, DS.spaceMD, DS.tabListEnd(context)),
              children: children,
            ),
          ),
        );
      },
    );
  }

  /// One Home card, or null when it has nothing to show right now.
  Widget? _card(BuildContext context, HomeCard card, SettingsState app, MarketState market, HoldingsCubit holdings, ZakatCubit zakat, MoneyState money, NetWorthSummary summary, bool hidden) {
    final l10n = AppLocalizations.of(context)!;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final ccy = app.baseCurrency;
    final cubit = context.read<MoneyCubit>();
    final book = money.book;
    switch (card) {
      case HomeCard.needsReview:
        final stale = staleAssets(money, cubit, DateTime.now());
        final questions = AskMeScreen.count(money);
        final loans = money.loansToReview;
        if (stale.isEmpty && questions == 0 && loans.isEmpty) return null;
        return MoneySection(title: l10n.cardNeedsReview, children: [
          if (questions > 0)
            MoneyRow(key: const ValueKey('homeAskMe'), icon: Icons.help_center_outlined, title: l10n.askMeCount(questions), onTap: () => AskMeScreen.open(context)),
          for (final c in loans)
            MoneyRow(
              key: ValueKey('homeLoan-${c.account.id}'),
              icon: Icons.request_quote_outlined,
              title: l10n.loanReview(c.account.name, minorText(c.excess, c.account.currency!, hidden: hidden)),
              onTap: () => AccountDetailScreen.open(context, c.account.id),
            ),
          for (final (a, since) in stale)
            MoneyRow(
              icon: Icons.update,
              title: l10n.reviewValue(a.name),
              subtitle: since == null ? null : l10n.assetUpdated(DateFormat.yMMMd(locale).format(since)),
              onTap: () => showUpdateValueSheet(context, a),
            ),
        ]);
      case HomeCard.comingUp:
        final due = cubit.comingUp();
        if (due.isEmpty) return null;
        return MoneySection(title: l10n.cardComingUp, children: [
          for (final (r, date) in due)
            MoneyRow(
              icon: r.incoming ? Icons.south_west : Icons.event_repeat,
              title: r.name,
              subtitle: date.isBefore(DateUtils.dateOnly(DateTime.now())) ? l10n.planOverdue(DateFormat.MMMd(locale).format(date)) : DateFormat.MMMEd(locale).format(date),
              trailing: book.accounts[r.fromAccountId] == null
                  ? null
                  : '${r.incoming ? '+' : ''}${minorText(r.amount, book.accounts[r.fromAccountId]!.currency!, hidden: hidden)}',
              trailingColor: r.incoming ? context.colors.up : null,
              onTap: () => Navigator.of(context).push(MaterialPageRoute(settings: const RouteSettings(name: 'Recurring'), builder: (_) => const RecurringScreen())),
            ),
        ]);
      case HomeCard.leftToSpend:
        final a = cubit.monthAnalysis(DateTime.now(), currency: ccy, rates: market.rates);
        return MoneySection(
          title: l10n.cardLeftToSpend,
          onTitleTap: () => Navigator.of(context).push(MaterialPageRoute(settings: const RouteSettings(name: 'Budget'), builder: (_) => const BudgetScreen())),
          children: [
            if (!a.hasBudget)
              MoneyRow(icon: Icons.donut_large, title: l10n.budgetSet, onTap: () => Navigator.of(context).push(MaterialPageRoute(settings: const RouteSettings(name: 'Budget'), builder: (_) => const BudgetScreen())))
            else
              MoneyRow(
                key: const ValueKey('leftToSpend'),
                icon: Icons.donut_large,
                title: minorText(a.leftToSpend, ccy, hidden: hidden),
                subtitle: [
                  l10n.moneySpentOf(minorText(a.spent, ccy, hidden: hidden), minorText(a.budget, ccy, hidden: hidden)),
                  if (a.planned > 0) l10n.plannedThisMonth(minorText(a.planned, ccy, hidden: hidden)),
                ].join(' · '),
              ),
            if (a.hasBudget && !a.complete) MissingRatesNote(a.missingRates),
          ],
        );
      case HomeCard.holdings:
        final v = holdings.portfolioValuation;
        // Before the first account, the total above already is the holdings.
        if (v == null || !money.hasBook) return null;
        return _HoldingsCard(
          valuation: v,
          held: holdings.heldInstruments,
          history: holdings.portfolioHistory(app.preferredPortfolioRange),
          pricesAt: market.lastRefresh,
          hidden: hidden,
        );
      case HomeCard.accounts:
        final accounts = [
          for (final a in money.balanceAccounts)
            if (!a.archived && {AccountType.cash, AccountType.debit, AccountType.credit, AccountType.loan}.contains(a.type)) a,
        ];
        if (accounts.isEmpty) return null;
        return MoneySection(
          title: l10n.cardAccounts,
          onTitleTap: () => AccountsScreen.open(context),
          children: [
            for (final a in accounts.take(5))
              MoneyRow(
                icon: MoneyIcons.account(a),
                title: a.name,
                subtitle: l10n.accountType(a.type),
                trailing: minorText(book.balanceOf(a.id), a.currency!, hidden: hidden),
                onTap: () => AccountDetailScreen.open(context, a.id),
              ),
          ],
        );
      case HomeCard.assets:
        final assets = money.ofType(AccountType.asset);
        if (assets.isEmpty) return null;
        return MoneySection(
          title: l10n.sheetAssets,
          onTitleTap: () => AssetsScreen.open(context),
          children: [
            for (final a in assets.take(4))
              MoneyRow(
                icon: MoneyIcons.account(a),
                title: a.name,
                trailing: minorText(book.balanceOf(a.id), a.currency!, hidden: hidden),
                onTap: () => AssetDetailScreen.open(context, a.id),
              ),
          ],
        );
      case HomeCard.people:
        final owed = summary.group(SheetGroup.owedToYou), owe = summary.group(SheetGroup.youOwe);
        return MoneySection(
          title: l10n.featPeople,
          onTitleTap: () => Navigator.of(context).push(MaterialPageRoute(settings: const RouteSettings(name: 'People'), builder: (_) => const PeopleScreen())),
          children: [
            GestureDetector(
              key: const ValueKey('peopleDonut'),
              onTap: () => Navigator.of(context).push(MaterialPageRoute(settings: const RouteSettings(name: 'People'), builder: (_) => const PeopleScreen())),
              behavior: HitTestBehavior.opaque,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: DS.spaceMD, vertical: DS.spaceSM),
                child: SplitDonut(
                  size: 96,
                  centerValue: moneyText(owed.amount - owe.amount, ccy, hidden: hidden),
                  centerLabel: l10n.netLabel,
                  parts: [
                    DonutPart(label: l10n.sheetOwedToYou, value: owed.amount, figure: moneyText(owed.amount, ccy, hidden: hidden), color: context.colors.accentGold),
                    DonutPart(label: l10n.sheetYouOwe, value: owe.amount, figure: moneyText(owe.amount, ccy, hidden: hidden), color: context.colors.down),
                  ],
                ),
              ),
            ),
          ],
        );
      case HomeCard.zakat:
        final z = ZakatOnBook.of(book: book, holdings: zakat.assessment, currency: ccy, rates: market.rates);
        return MoneySection(
          title: l10n.featZakat,
          onTitleTap: () => ZakatScreen.open(context),
          children: [
            MoneyRow(
              icon: Icons.volunteer_activism_outlined,
              // Always the amount to pay, 0 below the nisab, then why.
              title: l10n.zakatDueLine(moneyText(z.due, ccy, hidden: hidden)),
              subtitle: [if (z.thresholdKnown && !z.above) l10n.zakatBelowLine, l10n.zakatBaseLine(moneyText(z.base, ccy, hidden: hidden))].join(' · '),
              onTap: () => ZakatScreen.open(context),
            ),
          ],
        );
      case HomeCard.inflation:
        return const InflationCard();
    }
  }
}

/// Assets whose value hasn't been reviewed for the reminder period.
List<(BookAccount, DateTime?)> staleAssets(MoneyState money, MoneyCubit cubit, DateTime now) {
  final months = money.settings.valueReviewMonths;
  if (months <= 0) return const [];
  final cutoff = DateTime(now.year, now.month - months, now.day);
  return [
    for (final a in money.ofType(AccountType.asset))
      if (cubit.valueHistory(a.id).lastOrNull case final last? when last.$1.isBefore(cutoff)) (a, last.$1),
  ];
}

/// The total on Home (S.2): net worth, what's owned and owed, its chart
/// and the ranges. The ranges are the Portfolio's, so the holdings card
/// below moves with them. Tapping anywhere but the ranges opens the
/// balance sheet.
class _NetWorthCard extends StatefulWidget {
  final NetWorthSummary summary;
  final bool hidden;
  final Book book;
  final List<PortfolioHistoryPoint> holdings;
  final SettingsState settings;
  final MarketState market;
  final ValueChanged<ChartRange> onSelectRange;

  const _NetWorthCard({
    required this.summary,
    required this.hidden,
    required this.book,
    required this.holdings,
    required this.settings,
    required this.market,
    required this.onSelectRange,
  });

  @override
  State<_NetWorthCard> createState() => _NetWorthCardState();
}

class _NetWorthCardState extends State<_NetWorthCard> {
  /// Whether the line is drawn in today's purchasing power. A choice for
  /// this visit, like the range: the ranges on Home don't outlast the app
  /// either (see `SettingsCubit.setPreferredPortfolioRange`).
  bool _real = false;

  /// A signed amount that never breaks across lines, sign included.
  static String _signed(double v, String ccy, bool hidden) =>
      signedFigure(moneyText(v, ccy, hidden: hidden), isUp: v >= 0).replaceAll(' ', '\u00A0').replaceFirst('+', '+\u2060');

  // One walk over the book per change, not per rebuild: the inputs are
  // immutable, so identity says when they changed.
  List<Object?> _inputs = const [];
  List<DisplayPoint> _points = const [];
  List<Object?> _monthInputs = const [];
  NetWorthChange? _month;

  /// What changed net worth since the month began: what was saved, and
  /// prices and everything else. Walked once a day per change, like
  /// [points].
  NetWorthChange? get monthChange {
    final app = widget.settings;
    final market = widget.market;
    final now = DateTime.now();
    final inputs = [widget.book, widget.holdings, market.fxHistory, market.rates, app.baseCurrency, DateUtils.dateOnly(now)];
    final same = _monthInputs.length == inputs.length &&
        [for (var i = 0; i < inputs.length; i++) i < 4 ? identical(_monthInputs[i], inputs[i]) : _monthInputs[i] == inputs[i]].every((x) => x);
    if (same) return _month;
    _monthInputs = inputs;
    // A book begun this month has no start to measure from: its opening
    // balances would read as prices.
    final first = BookFigures.firstMonth(widget.book);
    if (first == null || !first.isBefore(DateTime(now.year, now.month))) return _month = null;
    final history = NetWorthHistory.build(
      book: widget.book,
      holdings: widget.holdings,
      currency: app.baseCurrency,
      rates: market.rates,
      fxHistory: market.fxHistory,
      range: ChartRange.month3,
      now: now,
    );
    final net = MonthAnalysis.of(widget.book, now, currency: app.baseCurrency, rates: market.rates).net;
    return _month = BookFigures.monthChange(history, now, MinorUnits.toMajor(net, app.baseCurrency));
  }

  List<DisplayPoint> get points {
    final app = widget.settings;
    final market = widget.market;
    final now = DateTime.now();
    final inputs = [widget.book, widget.holdings, market.fxHistory, market.rates, app.preferredPortfolioRange, app.baseCurrency, DateUtils.dateOnly(now)];
    final same = _inputs.length == inputs.length &&
        [for (var i = 0; i < inputs.length; i++) i < 4 ? identical(_inputs[i], inputs[i]) : _inputs[i] == inputs[i]].every((x) => x);
    if (same) return _points;
    _inputs = inputs;
    return _points = NetWorthHistory.build(
      book: widget.book,
      holdings: widget.holdings,
      currency: app.baseCurrency,
      rates: market.rates,
      fxHistory: market.fxHistory,
      range: app.preferredPortfolioRange,
      now: now,
    );
  }

  /// What the real-terms switch can do with the inflation figures of the
  /// chosen country: whether it can be switched, the line when it is on and
  /// can be drawn, and the note under it.
  _RealTerms _realTermsFor(BuildContext context, List<DisplayPoint> nominal) {
    final l10n = AppLocalizations.of(context)!;
    final inflation = context.watch<InflationCubit>().state;
    final language = Localizations.localeOf(context).languageCode;
    final countryName = InflationCountries.byCode(inflation.country)?.name(language) ?? inflation.country ?? '';
    if (inflation.country == null) return _RealTerms(canSwitch: false, note: l10n.realTermsNoCountry);
    final series = inflation.series;
    // Nothing is downloaded until the person asks for real terms.
    if (series == null) {
      if (inflation.status == InflationStatus.failed) return _RealTerms(canSwitch: true, note: _real ? l10n.inflationErrorTitle : null);
      return _RealTerms(canSwitch: true, note: _real ? l10n.inflationLoading : null);
    }
    final levels = PriceLevels.finest(series);
    if (levels == null) return _RealTerms(canSwitch: false, note: l10n.realTermsNoData(countryName));
    if (!_real) return const _RealTerms(canSwitch: true);
    final line = RealTerms.deflate(nominal, levels);
    if (line.points.length < 2) {
      return _RealTerms(
        canSwitch: false,
        note: l10n.realTermsAfterRange(countryName, DateFormat.yMMM(Localizations.localeOf(context).toString()).format(levels.coveredFrom)),
      );
    }
    final through = l10n.realTermsDataThrough(inflationPeriodLabel(context, line.through));
    final from = line.coveredFrom;
    return _RealTerms(
      canSwitch: true,
      line: line,
      note: [
        if (from != null) l10n.realTermsFrom(DateFormat.yMMM(Localizations.localeOf(context).toString()).format(from)),
        through,
      ].join('\n'),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;
    final summary = widget.summary;
    final hidden = widget.hidden;
    final ccy = summary.currency;
    final nominal = points;
    final realTerms = _realTermsFor(context, nominal);
    final usable = _real && realTerms.line != null;
    final shown = usable ? realTerms.line!.points : nominal;
    final up = shown.length < 2 || shown.last.value >= shown.first.value;
    return Semantics(
      button: true,
      child: GestureDetector(
        onTap: () => BalanceSheetScreen.open(context),
        child: DSHeroCard(
          accent: colors.brand,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(children: [
                Expanded(child: Text(l10n.netWorth, style: TextStyle(color: colors.textTertiary, fontSize: 12))),
                Icon(Icons.chevron_right, size: 18, color: colors.textTertiary),
              ]),
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: AlignmentDirectional.centerStart,
                child: Directionality(
                  textDirection: TextDirection.ltr,
                  child: Text(moneyText(summary.netWorth, ccy, hidden: hidden),
                      style: TextStyle(color: colors.textPrimary, fontSize: DS.figureDisplay, fontWeight: FontWeight.w800)),
                ),
              ),
              const SizedBox(height: DS.spaceSM),
              Row(children: [
                Expanded(child: _Side(label: l10n.youOwn, value: moneyText(summary.owned, ccy, hidden: hidden))),
                Expanded(child: _Side(label: l10n.youOweSide, value: moneyText(summary.owed, ccy, hidden: hidden))),
              ]),
              if (monthChange case final change?) ...[
                const SizedBox(height: DS.spaceXS),
                Text(
                  l10n.netWorthThisMonth(
                    _signed(change.total, ccy, hidden),
                    _signed(change.saved, ccy, hidden),
                    _signed(change.other, ccy, hidden),
                  ),
                  key: const ValueKey('netWorthThisMonth'),
                  style: TextStyle(color: colors.textSecondary, fontSize: 12),
                ),
              ],
              const SizedBox(height: DS.spaceSM),
              SizedBox(
                key: const ValueKey('netWorthChart'),
                height: 100,
                child: shown.length >= 2
                    ? PriceChartView(
                        points: shown,
                        isTrendingUp: up,
                        accent: colors.brand,
                        lineColor: colors.accentGold,
                        showsAxes: false,
                        lineWidth: 2.25,
                        maskValues: hidden,
                      )
                    : Center(child: Text(l10n.portfolioNoHistory, style: TextStyle(color: colors.textTertiary, fontSize: 12))),
              ),
              const SizedBox(height: DS.spaceSM),
              // Keeps a tap on the switch and the ranges from opening the
              // balance sheet.
              GestureDetector(
                onTap: () {},
                child: _RealTermsSwitch(
                  on: _real && realTerms.canSwitch,
                  enabled: realTerms.canSwitch,
                  note: realTerms.note,
                  onChanged: (on) {
                    setState(() => _real = on);
                    if (on) context.read<InflationCubit>().ensure();
                  },
                ),
              ),
              GestureDetector(
                onTap: () {},
                child: RangeSelector(
                  ranges: ChartRange.portfolioSelectable,
                  selected: widget.settings.preferredPortfolioRange,
                  onSelected: widget.onSelectRange,
                  accent: colors.brand,
                  fill: true,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The real-terms switch under the net worth line: a chip, and a note
/// saying what the line is (or why the chip is off).
class _RealTerms {
  final bool canSwitch;
  final RealTerms? line;
  final String? note;

  const _RealTerms({required this.canSwitch, this.line, this.note});
}

class _RealTermsSwitch extends StatelessWidget {
  final bool on;
  final bool enabled;
  final String? note;
  final ValueChanged<bool> onChanged;

  const _RealTermsSwitch({required this.on, required this.enabled, required this.note, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: Opacity(
            opacity: enabled ? 1 : 0.5,
            child: DSChoiceChip(
              key: const ValueKey('realTermsSwitch'),
              label: l10n.netWorthRealTerms,
              selected: on,
              onSelected: (v) {
                if (enabled) onChanged(v);
              },
            ),
          ),
        ),
        if (note != null)
          Padding(
            padding: const EdgeInsets.only(top: DS.space2XS, bottom: DS.spaceXS),
            child: Text(note!, key: const ValueKey('realTermsNote'), style: TextStyle(color: colors.textTertiary, fontSize: 12)),
          ),
      ],
    );
  }
}

/// Holdings on Home (S.2): the total, how many and when prices came, the
/// chart for the same range as the total, and the split: the two largest
/// holdings and the rest as Other.
class _HoldingsCard extends StatelessWidget {
  final HoldingValuation valuation;
  final List<HeldInstrument> held;
  final List<PortfolioHistoryPoint> history;
  final DateTime? pricesAt;
  final bool hidden;

  const _HoldingsCard({required this.valuation, required this.held, required this.history, required this.pricesAt, required this.hidden});

  static void _open(BuildContext context) => Navigator.of(context).push(MaterialPageRoute(settings: const RouteSettings(name: 'PortfolioDetail'), builder: (_) => const PortfolioDetailScreen()));

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;
    final total = valuation.value;
    final points = [for (final p in history) DisplayPoint(date: p.date, value: p.value)];
    final up = points.length < 2 || points.last.value >= points.first.value;

    // held is largest first. Three or fewer show by name; more keep the
    // two largest and fold the rest into Other.
    final parts = <(String, Color, double)>[];
    final sum = held.fold(0.0, (x, h) => x + h.valuation.value.amount);
    if (sum > 0) {
      final named = held.length <= 3 ? held : held.take(2).toList();
      for (final h in named) {
        parts.add((displayLabel(context, h.instrument.nameKey), InstrumentTheme.accentColor(h.instrument, colors), h.valuation.value.amount));
      }
      if (held.length > 3) {
        parts.add((l10n.catOther, colors.textTertiary, held.skip(2).fold(0.0, (x, h) => x + h.valuation.value.amount)));
      }
    }
    final caption = [
      l10n.holdingsCount(held.length),
      if (pricesAt != null) l10n.pricesAt(DateFormat.Hm(Localizations.localeOf(context).toLanguageTag()).format(pricesAt!)),
    ].join(' · ');

    // The same gap below as the section cards around it.
    return Padding(
      padding: const EdgeInsets.only(bottom: DS.spaceMD),
      child: Semantics(
      button: true,
      child: GestureDetector(
        key: const ValueKey('holdingsCard'),
        onTap: () => _open(context),
        child: DSCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(children: [
                Expanded(child: Text(l10n.sheetHoldings, style: TextStyle(color: colors.textPrimary, fontWeight: FontWeight.w700))),
                Icon(Icons.chevron_right, size: 18, color: colors.textTertiary),
              ]),
              const SizedBox(height: DS.space2XS),
              Row(crossAxisAlignment: CrossAxisAlignment.baseline, textBaseline: TextBaseline.alphabetic, children: [
                Directionality(
                  textDirection: TextDirection.ltr,
                  child: Text(moneyText(total.amount, total.currencyCode, hidden: hidden),
                      style: TextStyle(color: colors.textPrimary, fontSize: 20, fontWeight: FontWeight.w800)),
                ),
                const SizedBox(width: DS.spaceSM),
                Expanded(
                  child: Text(caption,
                      textAlign: TextAlign.end, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: colors.textTertiary, fontSize: 12)),
                ),
              ]),
              if (points.length >= 2) ...[
                const SizedBox(height: DS.spaceSM),
                SizedBox(
                  height: 72,
                  child: PriceChartView(points: points, isTrendingUp: up, accent: colors.brand, lineColor: colors.accentGold, showsAxes: false, lineWidth: 2, maskValues: hidden),
                ),
              ],
              if (parts.isNotEmpty) ...[
                const SizedBox(height: DS.spaceSM),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: SizedBox(
                    key: const ValueKey('holdingsSplit'),
                    height: 8,
                    child: Row(children: [
                      for (final (_, color, value) in parts)
                        if (value > 0) Expanded(flex: (value / sum * 1000).round().clamp(1, 1000), child: ColoredBox(color: color)),
                    ]),
                  ),
                ),
                const SizedBox(height: DS.spaceXS),
                Wrap(spacing: DS.spaceMD, runSpacing: 4, children: [
                  for (final (name, color, value) in parts)
                    Row(mainAxisSize: MainAxisSize.min, children: [
                      Container(width: 8, height: 8, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
                      const SizedBox(width: 6),
                      Text(name, style: TextStyle(color: colors.textSecondary, fontSize: 12)),
                      const SizedBox(width: 4),
                      Directionality(
                        textDirection: TextDirection.ltr,
                        child: Text('${(value / sum * 100).round()}%', style: TextStyle(color: colors.textSecondary, fontSize: 12, fontWeight: FontWeight.w600)),
                      ),
                    ]),
                ]),
              ],
            ],
          ),
        ),
      ),
    ),
    );
  }
}

class _Side extends StatelessWidget {
  final String label;
  final String value;

  const _Side({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: TextStyle(color: colors.textTertiary, fontSize: 12)),
        Directionality(textDirection: TextDirection.ltr, child: Text(value, style: TextStyle(color: colors.textPrimary, fontWeight: FontWeight.w700))),
      ],
    );
  }
}

/// Home before anything is added: three ways to start.
class _StartCard extends StatelessWidget {
  const _StartCard();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;
    return DSHeroCard(
      accent: colors.brand,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.startTitle, style: TextStyle(color: colors.textPrimary, fontSize: 20, fontWeight: FontWeight.w800)),
          const SizedBox(height: DS.space2XS),
          Text(l10n.startMessage, style: TextStyle(color: colors.textSecondary)),
          const SizedBox(height: DS.spaceMD),
          Wrap(spacing: 8, runSpacing: 8, children: [
            ActionChip(avatar: const Icon(Icons.account_balance_outlined, size: 18), label: Text(l10n.accountAdd), onPressed: () => AccountEditorScreen.open(context)),
            ActionChip(
              avatar: const Icon(Icons.pie_chart_outline, size: 18),
              label: Text(l10n.addHoldingTitle),
              onPressed: () => Navigator.of(context).push(MaterialPageRoute(settings: const RouteSettings(name: 'AddInstrument'), builder: (_) => const AddInstrumentScreen(start: AddStart.holding))),
            ),
            ActionChip(avatar: const Icon(Icons.home_work_outlined, size: 18), label: Text(l10n.assetAdd), onPressed: () => AssetEditorScreen.open(context)),
          ]),
        ],
      ),
    );
  }
}

/// S.17 Edit Home: cards can be moved and hidden only. The total is always
/// first; Needs review and Coming up can move but not hide.
class EditHomeScreen extends StatelessWidget {
  const EditHomeScreen({super.key});

  static Future<void> open(BuildContext context) => Navigator.of(context).push(MaterialPageRoute(settings: const RouteSettings(name: 'EditHome'), builder: (_) => const EditHomeScreen()));

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;
    final money = context.read<MoneyCubit>();
    final settings = context.watch<MoneyCubit>().state.settings;
    // Cards whose feature is off aren't offered; turning the feature on brings them.
    final cards = [for (final c in settings.orderedCards) if (c.feature == null || settings.has(c.feature!)) c];
    final visible = settings.visibleCards;

    return ScreenBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(backgroundColor: Colors.transparent, title: Text(l10n.editHome), actions: const [HelpButton(topic: HelpTopicId.home)]),
        body: ListView(
          padding: const EdgeInsets.all(DS.spaceMD),
          children: [
            Text(l10n.editHomeIntro, style: TextStyle(color: colors.textSecondary)),
            const SizedBox(height: DS.spaceMD),
            DSCard(
              padding: EdgeInsets.zero,
              child: ListTile(leading: const Icon(Icons.lock_outline), title: Text(l10n.netWorth), subtitle: Text(l10n.editHomeTotalFixed)),
            ),
            const SizedBox(height: DS.spaceSM),
            DSCard(
              padding: EdgeInsets.zero,
              child: ReorderableListView(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                buildDefaultDragHandles: false,
                onReorder: (from, to) {
                  final card = cards[from];
                  final rest = [...cards]..removeAt(from);
                  final target = to > from ? to - 1 : to;
                  final order = [...rest]..insert(target, card);
                  money.moveCard(card, [for (final c in order) if (visible.contains(c)) c].indexOf(card));
                },
                children: [
                  for (final (i, c) in cards.indexed)
                    Semantics(
                      key: ValueKey(c),
                      customSemanticsActions: {
                        if (i > 0) CustomSemanticsAction(label: l10n.moveUp): () => _move(money, cards, visible, i, i - 1),
                        if (i < cards.length - 1) CustomSemanticsAction(label: l10n.moveDown): () => _move(money, cards, visible, i, i + 1),
                        if (i > 0) CustomSemanticsAction(label: l10n.moveToTop): () => _move(money, cards, visible, i, 0),
                      },
                      child: ListTile(
                        leading: ReorderableDragStartListener(index: i, child: const Icon(Icons.drag_handle)),
                        title: Text(l10n.homeCard(c)),
                        subtitle: c.canHide ? null : Text(l10n.editHomeCantHide),
                        trailing: c.canHide
                            ? Switch(value: !settings.hiddenCards.contains(c), onChanged: (v) => money.setCardHidden(c, !v))
                            : null,
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  static void _move(MoneyCubit money, List<HomeCard> cards, List<HomeCard> visible, int from, int to) {
    final card = cards[from];
    final order = [...cards]
      ..removeAt(from)
      ..insert(to, card);
    money.moveCard(card, [for (final c in order) if (visible.contains(c) || c == card) c].indexOf(card));
  }
}

/// O.2 and O.3 in one sheet: what changed, and which parts of Money to
/// use. Nothing turns on without a tap.
Future<void> showWhatsNew(BuildContext context) async {
  final money = context.read<MoneyCubit>();
  final hasGold = context.read<HoldingsCubit>().state.lots.isNotEmpty;
  final chosen = {...money.state.settings.features, if (hasGold) MoneyFeature.zakat};
  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    // A tall sheet stops below the status bar, drag handle in view.
    useSafeArea: true,
    showDragHandle: true,
    isDismissible: false,
    builder: (sheetContext) {
      final l10n = AppLocalizations.of(sheetContext)!;
      final colors = sheetContext.colors;
      return StatefulBuilder(
        builder: (sheetContext, setSheet) => SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(DS.spaceMD, 0, DS.spaceMD, DS.spaceMD),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(l10n.whatsNewTitle, style: Theme.of(sheetContext).textTheme.headlineSmall),
                const SizedBox(height: DS.spaceSM),
                for (final (icon, text) in [
                  (Icons.dashboard_outlined, l10n.whatsNewTabs),
                  (Icons.balance, l10n.whatsNewBalanceSheet),
                  (Icons.home_work_outlined, l10n.whatsNewAssets),
                ])
                  Padding(
                    padding: const EdgeInsets.only(bottom: DS.spaceSM),
                    child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Icon(icon, color: colors.brandText),
                      const SizedBox(width: DS.spaceSM),
                      Expanded(child: Text(text, style: TextStyle(color: colors.textPrimary))),
                    ]),
                  ),
                const SizedBox(height: DS.spaceSM),
                Text(l10n.whatsNewPick, style: TextStyle(color: colors.textSecondary, fontWeight: FontWeight.w700)),
                for (final f in MoneyFeature.values)
                  CheckboxListTile(
                    contentPadding: EdgeInsets.zero,
                    value: chosen.contains(f),
                    title: Text(l10n.feature(f)),
                    subtitle: Text(l10n.featureDetail(f)),
                    onChanged: (v) => setSheet(() => v == true ? chosen.add(f) : chosen.remove(f)),
                  ),
                Text(l10n.whatsNewLater, style: TextStyle(color: colors.textTertiary, fontSize: 12)),
                const SizedBox(height: DS.spaceMD),
                FilledButton(
                  onPressed: () async {
                    await money.setFeatures(chosen);
                    await money.markWhatsNewSeen();
                    if (sheetContext.mounted) Navigator.of(sheetContext).pop();
                  },
                  child: Text(l10n.commonDone),
                ),
              ],
            ),
          ),
        ),
      );
    },
  );
}

