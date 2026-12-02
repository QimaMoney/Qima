import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../blocs/app_cubit.dart';
import '../blocs/holdings_cubit.dart';
import '../blocs/market_cubit.dart';
import '../blocs/market_state.dart';
import '../blocs/settings_cubit.dart';
import '../blocs/watchlist_cubit.dart';
import '../blocs/watchlist_state.dart';
import '../l10n/app_localizations.dart';
import '../models/asset.dart';
import '../models/watch_card.dart';
import '../models/watchlist_sort.dart';
import '../theme/design_system.dart';
import '../theme/help_topics.dart';
import '../theme/qima_colors.dart';
import '../theme/strings.dart';
import '../widgets/asset_class_filter.dart';
import '../widgets/confirm_delete_dialog.dart';
import '../widgets/guided_tour.dart';
import '../widgets/help_button.dart';
import '../widgets/instrument_row.dart';
import '../widgets/portfolio_hero.dart';
import 'add_instrument_screen.dart';
import 'instrument_detail_screen.dart';
import 'portfolio_detail_screen.dart';

/// Root watchlist screen. Mirrors `ContentView.swift`: auto-refresh loop
/// keyed to app lifecycle, empty state, portfolio hero chart, an
/// asset-class filter, and a reorderable/dismissible instrument list (v2-A
/// "Chart-first" layout).
///
/// Used two ways (spec §v2-C): standalone as a pushed/root route (its own
/// price-refresh loop, tapping the hero pushes [PortfolioDetailScreen]), or
/// hosted as the Watchlist tab of `HomeShell`, which owns the refresh loop
/// itself (so the two never race with duplicate timers) and passes
/// [manageRefreshLifecycle]: false plus [onOpenPortfolio] to switch tabs
/// instead of pushing.
class WatchlistScreen extends StatefulWidget {
  final bool manageRefreshLifecycle;
  final VoidCallback? onOpenPortfolio;

  /// Shows a Settings button in the title bar (phones, where Settings is not
  /// in the bottom bar).
  final VoidCallback? onOpenSettings;
  final ScrollController? scrollController;

  /// The Prices tab (v5): titled Prices, with no portfolio total, which now
  /// lives on Home.
  final bool asPrices;

  /// Told when Edit order opens and closes, so the shell can hide its tab
  /// bar and + button while the person reorders.
  final ValueChanged<bool>? onEditingOrderChanged;

  const WatchlistScreen({
    super.key,
    this.manageRefreshLifecycle = true,
    this.onOpenPortfolio,
    this.onOpenSettings,
    this.scrollController,
    this.asPrices = false,
    this.onEditingOrderChanged,
  });

  @override
  State<WatchlistScreen> createState() => _WatchlistScreenState();
}

class _WatchlistScreenState extends State<WatchlistScreen> with WidgetsBindingObserver {
  Timer? _timer;
  AssetClass? _filter;

  /// Edit order mode: every card shown with a drag handle and the one-tap
  /// sorts, and rows stop opening the detail screen or swiping to delete,
  /// so a drag never turns into either by accident.
  bool _editingOrder = false;

  void _setEditingOrder(bool on) {
    if (_editingOrder == on) return;
    setState(() {
      _editingOrder = on;
      if (on) _filter = null;
    });
    widget.onEditingOrderChanged?.call(on);
  }

  @override
  void initState() {
    super.initState();
    if (widget.manageRefreshLifecycle) {
      WidgetsBinding.instance.addObserver(this);
      WidgetsBinding.instance.addPostFrameCallback((_) => _onForeground());
    }
  }

  @override
  void dispose() {
    if (widget.manageRefreshLifecycle) {
      WidgetsBinding.instance.removeObserver(this);
    }
    _timer?.cancel();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _onForeground();
    } else {
      _timer?.cancel();
      _timer = null;
    }
  }

  void _onForeground() {
    final market = context.read<MarketCubit>();
    market.refreshIfStale();
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 60), (_) => market.refreshAll(silent: true));
  }

  @override
  Widget build(BuildContext context) {
    final watchlist = context.read<WatchlistCubit>();
    final market = context.read<MarketCubit>();
    final holdings = context.read<HoldingsCubit>();
    final settings = context.read<SettingsCubit>();
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;

    // On Android, back leaves Edit order instead of the app.
    return PopScope(
      canPop: !_editingOrder,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _setEditingOrder(false);
      },
      child: ScreenBackground(
        child: Scaffold(
          backgroundColor: Colors.transparent,
          appBar: _editingOrder
              ? AppBar(
                  backgroundColor: Colors.transparent,
                  automaticallyImplyLeading: false,
                  title: Text(l10n.watchlistEditOrder),
                  actions: [
                    TextButton(
                      onPressed: () => _setEditingOrder(false),
                      child: Text(l10n.commonDone, style: const TextStyle(fontWeight: FontWeight.w700)),
                    ),
                  ],
                )
              : AppBar(
                  backgroundColor: Colors.transparent,
                  automaticallyImplyLeading: !widget.asPrices,
                  titleSpacing: widget.asPrices ? 16 : null,
                  title: Text(widget.asPrices ? l10n.navPrices : l10n.appTitle),
                  actions: [
                    const HelpButton(topic: HelpTopicId.watchlist),
                    BlocBuilder<WatchlistCubit, WatchlistState>(
                      buildWhen: (previous, current) => (previous.cards.length > 1) != (current.cards.length > 1),
                      builder: (context, state) {
                        if (state.cards.length < 2) return const SizedBox.shrink();
                        return IconButton(
                          icon: const Icon(Icons.swap_vert),
                          tooltip: l10n.watchlistEditOrder,
                          onPressed: () => _setEditingOrder(true),
                        );
                      },
                    ),
                    BlocBuilder<MarketCubit, MarketState>(
                      builder: (context, state) {
                        return IconButton(
                          icon: state.phase == RefreshPhase.refreshing
                              ? const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(strokeWidth: 2),
                                )
                              : const Icon(Icons.refresh),
                          onPressed: () => market.refreshAll(),
                        );
                      },
                    ),
                    if (widget.onOpenSettings != null)
                      IconButton(
                        icon: const Icon(Icons.settings_outlined),
                        tooltip: l10n.settingsTitle,
                        onPressed: widget.onOpenSettings,
                      ),
                  ],
                ),
          // Reads the watchlist, the prices, the holdings and the settings
          // together, so it listens to each of them.
          body: Builder(
            builder: (context) {
              final initialized = context.select<AppCubit, bool>((c) => c.state.initialized);
              final cards = context.watch<WatchlistCubit>().state.cards;
              context.watch<MarketCubit>();
              context.watch<HoldingsCubit>();
              final prefs = context.watch<SettingsCubit>().state;
              if (!initialized) {
                return const Center(child: CircularProgressIndicator());
              }
              if (cards.isEmpty) {
                if (_editingOrder) {
                  WidgetsBinding.instance.addPostFrameCallback((_) {
                    if (mounted) _setEditingOrder(false);
                  });
                }
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.all(DS.spaceLG),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.star_border, color: colors.textTertiary, size: 48),
                        const SizedBox(height: DS.spaceMD),
                        Text(
                          l10n.watchlistEmptyTitle,
                          style: TextStyle(color: colors.textPrimary, fontSize: 18, fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(height: DS.spaceXS),
                        Text(
                          l10n.watchlistEmptyMessage,
                          textAlign: TextAlign.center,
                          style: TextStyle(color: colors.textTertiary),
                        ),
                        const SizedBox(height: DS.spaceLG),
                        FilledButton(
                          // Sized to its label in a centred column, so it
                          // needs the side padding the theme leaves out.
                          style: FilledButton.styleFrom(
                            padding: const EdgeInsets.symmetric(horizontal: DS.spaceXL, vertical: 14),
                          ),
                          onPressed: () => Navigator.of(context).push(
                            MaterialPageRoute(settings: const RouteSettings(name: 'AddInstrument'), builder: (_) => const AddInstrumentScreen()),
                          ),
                          child: Text(l10n.watchlistAdd),
                        ),
                      ],
                    ),
                  ),
                );
              }
  
              if (_editingOrder) return _editOrderList(context, watchlist, market, l10n, colors, cards);
  
              final valuation = widget.asPrices ? null : holdings.portfolioValuation;
  
              // Only classes actually present in the watchlist get a filter
              // chip; a class with zero cards never shows an empty chip.
              final availableClasses = <AssetClass>{
                for (final card in cards)
                  if (card.instrument != null) card.instrument!.assetClass,
              };
              if (_filter != null && !availableClasses.contains(_filter)) {
                // The only tracked instrument of the selected class was
                // removed from underneath the filter (e.g. via swipe-delete):
                // fall back to "All" next frame rather than showing an empty
                // list with no way to tell why (can't call setState mid-build).
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  if (mounted) setState(() => _filter = null);
                });
              }
  
              final filteredCards = _filter == null
                  ? cards
                  : cards.where((c) => c.instrument?.assetClass == _filter).toList();
  
              // Reordering only makes sense (and only mutates the real
              // underlying order) when every card is visible, i.e. filter is
              // "All" — otherwise a drag would silently reorder within a
              // filtered subset while writing indices back into the full list.
              final canReorder = _filter == null;
  
              return ListView(
                controller: widget.scrollController,
                // Extra room at the end so the docked + never covers the last row.
                padding: EdgeInsets.fromLTRB(DS.spaceMD, DS.spaceMD, DS.spaceMD, widget.asPrices ? DS.tabListEnd(context) : DS.spaceXL * 2),
                children: [
                  if (valuation != null) ...[
                    PortfolioHero(
                      valuation: valuation,
                      history: holdings.portfolioHistory(prefs.preferredPortfolioRange),
                      change: holdings.portfolioChange(prefs.preferredPortfolioRange),
                      selectedRange: prefs.preferredPortfolioRange,
                      onSelectRange: settings.setPreferredPortfolioRange,
                      onTap: widget.onOpenPortfolio ??
                          () => Navigator.of(context).push(
                                MaterialPageRoute(settings: const RouteSettings(name: 'PortfolioDetail'), builder: (_) => const PortfolioDetailScreen()),
                              ),
                      hideBalances: prefs.hideBalances,
                      onToggleHideBalances: settings.toggleHideBalances,
                    ),
                    const SizedBox(height: DS.spaceMD),
                  ],
                  if (availableClasses.length > 1) ...[
                    AssetClassFilter(
                      availableClasses: availableClasses,
                      selected: _filter,
                      onSelected: (value) => setState(() => _filter = value),
                    ),
                    const SizedBox(height: DS.spaceMD),
                  ],
                  if (filteredCards.isEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: DS.spaceLG),
                      child: Center(
                        child: Text(l10n.watchlistEmptyMessage, style: TextStyle(color: colors.textTertiary)),
                      ),
                    )
                  else
                    DSCard(
                      padding: const EdgeInsets.symmetric(horizontal: DS.spaceXS, vertical: DS.spaceXS),
                      child: canReorder
                          ? ReorderableListView.builder(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              // See buildDefaultDragHandles note on the
                              // instrument-detail-screen sibling usage above:
                              // the default drag-handle icon overlaps trailing
                              // row content on desktop, so it's disabled in
                              // favor of the long-press-anywhere gesture.
                              buildDefaultDragHandles: false,
                              itemCount: filteredCards.length,
                              onReorder: watchlist.move,
                              itemBuilder: (context, index) => ReorderableDelayedDragStartListener(
                                key: ValueKey(filteredCards[index].id),
                                index: index,
                                child: _row(context, watchlist, market, l10n, colors, filteredCards[index], first: index == 0),
                              ),
                            )
                          : Column(
                              children: [
                                for (final (i, card) in filteredCards.indexed)
                                  KeyedSubtree(
                                    key: ValueKey(card.id),
                                    child: _row(context, watchlist, market, l10n, colors, card, first: i == 0),
                                  ),
                              ],
                            ),
                    ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  /// The Edit order body: a hint, the one-tap sorts, then every card with a
  /// drag handle that starts a drag straight away (no long press).
  Widget _editOrderList(
    BuildContext context,
    WatchlistCubit watchlist,
    MarketCubit market,
    AppLocalizations l10n,
    QimaColors colors,
    List<WatchCard> cards,
  ) {
    String nameOf(WatchCard card) => displayLabel(context, market.presentation(card).instrument.nameKey);
    final sorts = {
      WatchlistSort.name: l10n.watchlistSortName,
      WatchlistSort.change: l10n.watchlistSortChange,
      WatchlistSort.assetClass: l10n.watchlistSortAssetClass,
    };

    return ListView(
      controller: widget.scrollController,
      // The shell hides its tab bar and + here, so only the home indicator
      // is left to clear.
      padding: EdgeInsets.fromLTRB(DS.spaceMD, DS.spaceMD, DS.spaceMD, MediaQuery.paddingOf(context).bottom + DS.spaceMD),
      children: [
        Text(
          l10n.watchlistEditOrderHint,
          key: const ValueKey('editOrderHint'),
          style: TextStyle(color: colors.textTertiary, fontSize: 13),
        ),
        const SizedBox(height: DS.spaceMD),
        Text(l10n.watchlistSortBy, style: TextStyle(color: colors.textTertiary, fontSize: 13)),
        const SizedBox(height: DS.spaceXS),
        Wrap(
          spacing: DS.spaceSM,
          runSpacing: DS.spaceSM,
          children: [
            for (final entry in sorts.entries)
              ActionChip(
                label: Text(entry.value),
                onPressed: () => watchlist.sortWatchlist(entry.key, nameOf: nameOf, range: context.read<SettingsCubit>().state.preferredChartRange),
              ),
          ],
        ),
        const SizedBox(height: DS.spaceMD),
        DSCard(
          padding: const EdgeInsets.symmetric(horizontal: DS.spaceXS, vertical: DS.spaceXS),
          child: ReorderableListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            buildDefaultDragHandles: false,
            itemCount: cards.length,
            onReorder: watchlist.move,
            itemBuilder: (context, index) {
              final card = cards[index];
              return Row(
                key: ValueKey(card.id),
                children: [
                  Expanded(
                    child: InstrumentRow(
                      presentation: market.presentation(card),
                      lastTraded: market.state.factsByID[card.instrumentID]?.lastTraded,
                    ),
                  ),
                  ReorderableDragStartListener(
                    index: index,
                    child: Semantics(
                      label: l10n.watchlistDragHandle(nameOf(card)),
                      child: Padding(
                        padding: const EdgeInsets.all(DS.spaceSM),
                        child: Icon(Icons.drag_handle, color: colors.textTertiary),
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ],
    );
  }

  /// [first]: the top row of the Prices tab, which the guided tour's Prices
  /// stop points at.
  Widget _row(BuildContext context, WatchlistCubit watchlist, MarketCubit market, AppLocalizations l10n, QimaColors colors, WatchCard card, {bool first = false}) {
    final presentation = market.presentation(card);
    final row = Dismissible(
      key: ValueKey('dismissible-${card.id}'),
      direction: DismissDirection.endToStart,
      confirmDismiss: (_) => confirmDelete(
        context,
        title: l10n.confirmRemoveCardTitle(displayLabel(context, presentation.instrument.nameKey)),
        message: l10n.confirmRemoveCardMessage,
        confirmLabel: l10n.commonRemove,
      ),
      onDismissed: (_) => watchlist.removeCard(card.id),
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: DS.spaceMD),
        child: Icon(Icons.delete, color: colors.down),
      ),
      child: InstrumentRow(
        presentation: presentation,
        lastTraded: market.state.factsByID[presentation.instrument.id]?.lastTraded,
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute(settings: const RouteSettings(name: 'InstrumentDetail'), builder: (_) => InstrumentDetailScreen(card: card)),
        ),
      ),
    );
    return first && widget.asPrices ? KeyedSubtree(key: TourTargets.prices, child: row) : row;
  }
}
