import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../blocs/market_cubit.dart';
import '../blocs/settings_cubit.dart';
import '../blocs/watchlist_cubit.dart';
import '../l10n/app_localizations.dart';
import '../models/asset.dart';
import '../models/instrument_aliases.dart';
import '../models/instrument_catalog.dart';
import '../models/instrument_search.dart';
import '../models/market_hours.dart';
import '../models/transaction_capture.dart';
import '../services/ai_assist_provider.dart';
import '../theme/design_system.dart';
import '../theme/help_topics.dart';
import '../theme/qima_colors.dart';
import '../theme/strings.dart';
import '../widgets/confirm_delete_dialog.dart';
import '../widgets/dictation_button.dart';
import '../widgets/receipt_scan_button.dart';
import '../widgets/help_button.dart';
import '../widgets/instrument_icon.dart';
import 'capture_review_screen.dart';
import 'card_config_screen.dart';
import 'custom_ticker_screen.dart';
import 'holdings_screen.dart';
import 'transaction_editor_screen.dart';

/// What the Add sheet opened the Add screen for.
enum AddStart {
  /// Find an asset to put on the watchlist.
  watchlist,

  /// Record something bought: typed, spoken or scanned into the field.
  holding,
}

/// Grouped-by-asset-class list of all catalog instruments, plus a "custom
/// ticker" entry in the stock section. A pinned search field filters the
/// catalog by localized name or symbol; when the query doesn't match
/// anything (or to add something genuinely missing), an "Add as custom
/// ticker" row is always offered. Mirrors `AddInstrumentView.swift`.
///
/// The same field takes a purchase described in words (v4): when the query
/// reads as a transaction — "20 g 21K gold at 4,100 EGP" — a "Record this"
/// card above the results opens it for checking. Same screen, same field;
/// nothing new to find.
///
/// The Add sheet opens it for one of [AddStart]: adding a holding shows an
/// example sentence and the receipt scanner next to the mic, and picking an
/// asset opens a new buy for it instead of a watchlist card.
class AddInstrumentScreen extends StatefulWidget {
  final AddStart start;

  const AddInstrumentScreen({super.key, this.start = AddStart.watchlist});

  @override
  State<AddInstrumentScreen> createState() => _AddInstrumentScreenState();
}

class _AddInstrumentScreenState extends State<AddInstrumentScreen> {
  final _searchController = TextEditingController();
  String _query = '';

  /// How many shares a market's card shows before "Show all".
  static const _previewCount = 6;

  /// The markets whose share lists have been opened in full.
  final _expanded = <_StockMarket>{};

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  /// Dictated or scanned text replaces the query, as if typed.
  void _setQuery(String text) {
    _searchController.value = TextEditingValue(text: text, selection: TextSelection.collapsed(offset: text.length));
    setState(() => _query = text);
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<WatchlistCubit>();
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;
    final query = _query.trim();
    final records = widget.start == AddStart.holding;

    return ScreenBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          title: Text(records ? l10n.addHoldingTitle : l10n.addTitle),
          actions: const [HelpButton(topic: HelpTopicId.addAsset)],
        ),
        body: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(DS.spaceMD, DS.spaceMD, DS.spaceMD, DS.spaceSM),
              child: TextField(
                controller: _searchController,
                autofocus: true,
                style: TextStyle(color: colors.textPrimary),
                decoration: InputDecoration(
                  hintText: records ? l10n.addSearchHint : l10n.addWatchSearchHint,
                  hintStyle: TextStyle(color: colors.textTertiary),
                  prefixIcon: Icon(Icons.search, color: colors.textTertiary),
                  suffixIcon: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (records) ReceiptScanButton(onText: _setQuery),
                      DictationButton(onText: _setQuery),
                    ],
                  ),
                  filled: true,
                  fillColor: colors.tileTop,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(DS.radiusTile), borderSide: BorderSide.none),
                ),
                onChanged: (v) => setState(() => _query = v),
              ),
            ),
            if (records && query.isEmpty)
              Padding(
                padding: const EdgeInsets.fromLTRB(DS.spaceMD, 0, DS.spaceMD, DS.spaceSM),
                child: Text(l10n.addTypeExample, style: TextStyle(color: colors.textTertiary, fontSize: 13)),
              ),
            Expanded(
              child: query.isEmpty
                  ? _catalogList(context, cubit)
                  : _searchResults(context, cubit, query),
            ),
          ],
        ),
      ),
    );
  }

  // -------------------------------------------------------------------
  // Empty query: the plain catalog, grouped by asset class.
  // -------------------------------------------------------------------

  Widget _catalogList(BuildContext context, WatchlistCubit cubit) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(DS.spaceMD, 0, DS.spaceMD, DS.spaceMD),
      children: [
        for (final assetClass in AssetClass.values) _section(context, cubit, assetClass),
      ],
    );
  }

  Widget _section(BuildContext context, WatchlistCubit cubit, AssetClass assetClass) {
    final instruments = InstrumentCatalog.all.where((i) => i.assetClass == assetClass).toList();
    final title = displayLabel(context, assetClass.titleKey);
    if (assetClass == AssetClass.stock) return _stockSections(context, cubit, title, instruments);
    final showsCustomTickerRow = assetClass == AssetClass.indices;
    if (instruments.isEmpty && !showsCustomTickerRow) return const SizedBox.shrink();
    return _group(context, cubit, header: title, instruments: instruments, customTickerFor: showsCustomTickerRow ? assetClass : null);
  }

  /// Shares, a card per market, each shortened to its first few until
  /// opened: the catalog lists far more shares than anything else, and in
  /// one card they would bury the indices and currencies below them. A
  /// ticker the person added themselves leads its market, so it is never
  /// behind "Show all".
  Widget _stockSections(BuildContext context, WatchlistCubit cubit, String title, List<Instrument> stocks) {
    final l10n = AppLocalizations.of(context)!;
    final byMarket = <_StockMarket, List<Instrument>>{};
    for (final custom in [true, false]) {
      for (final stock in stocks.where((i) => cubit.isCustom(i.id) == custom)) {
        byMarket.putIfAbsent(_StockMarket.of(stock), () => []).add(stock);
      }
    }
    final markets = [for (final m in _StockMarket.values) if (byMarket.containsKey(m)) m];
    if (markets.isEmpty) return _group(context, cubit, header: title, instruments: const [], customTickerFor: AssetClass.stock);
    return Column(
      children: [
        for (final market in markets)
          _group(
            context,
            cubit,
            header: '$title · ${market.label(l10n)}',
            instruments: byMarket[market]!,
            customTickerFor: market == markets.last ? AssetClass.stock : null,
            collapseKey: market,
          ),
      ],
    );
  }

  /// One headed card of instruments. With a [collapseKey] a long list shows
  /// its first [_previewCount] and a row that opens the rest.
  Widget _group(
    BuildContext context,
    WatchlistCubit cubit, {
    required String header,
    required List<Instrument> instruments,
    AssetClass? customTickerFor,
    _StockMarket? collapseKey,
  }) {
    final colors = context.colors;
    final l10n = AppLocalizations.of(context)!;
    // Collapsing has to hide at least two rows to be worth its own row.
    final collapsed = collapseKey != null && !_expanded.contains(collapseKey) && instruments.length > _previewCount + 1;
    final shown = collapsed ? instruments.take(_previewCount) : instruments;

    return Padding(
      padding: const EdgeInsets.only(bottom: DS.spaceLG),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _GroupHeader(text: header.toUpperCase()),
          DSCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                for (final instrument in shown)
                  _InstrumentTile(
                    instrument: instrument,
                    isCustom: cubit.isCustom(instrument.id),
                    onTap: () => _openConfig(context, instrument),
                    onDeleteCustom: () async {
                      await cubit.removeCustomInstrument(instrument.id);
                      setState(() {});
                    },
                  ),
                if (collapsed)
                  ListTile(
                    leading: Icon(Icons.expand_more, color: colors.textPrimary),
                    title: Text(l10n.addShowAll(instruments.length), style: TextStyle(color: colors.textPrimary)),
                    onTap: () => setState(() => _expanded.add(collapseKey)),
                  ),
                if (customTickerFor != null)
                  ListTile(
                    leading: Icon(Icons.add_circle_outline, color: colors.textPrimary),
                    title: Text(l10n.addCustomTickerTitle, style: TextStyle(color: colors.textPrimary)),
                    onTap: () => _openCustomTicker(context, initialAssetClass: customTickerFor),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // -------------------------------------------------------------------
  // Non-empty query: grouped search results, or a no-results state.
  // -------------------------------------------------------------------

  Widget _searchResults(BuildContext context, WatchlistCubit cubit, String query) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;
    final groups = InstrumentSearch.search(
      InstrumentCatalog.all,
      query,
      displayName: (i) => displayLabel(context, i.nameKey),
      aliases: (i) => [...labelsInAllLocales(i.nameKey), ...InstrumentAliases.of(i.id)],
    );
    final draft = TransactionCapture.parse(query, captureContextOf(context, baseCurrency: context.read<SettingsCubit>().state.baseCurrency, rates: context.read<MarketCubit>().state.rates));

    if (draft != null) {
      // A described purchase isn't a ticker to add, so no custom-ticker
      // offer here; matching assets still show below.
      return ListView(
        padding: const EdgeInsets.fromLTRB(DS.spaceMD, 0, DS.spaceMD, DS.spaceMD),
        children: [
          _CaptureCard(draft: draft, onTap: () => _openCapture(context, cubit, query)),
          const SizedBox(height: DS.spaceLG),
          for (final group in groups) _searchGroup(context, cubit, group),
        ],
      );
    }

    if (groups.isEmpty) {
      return ListView(
        padding: const EdgeInsets.all(DS.spaceMD),
        children: [
          const SizedBox(height: DS.spaceXL),
          Icon(Icons.search_off, color: colors.textTertiary, size: 40),
          const SizedBox(height: DS.spaceMD),
          Text(
            l10n.addSearchNoResultsTitle(query),
            textAlign: TextAlign.center,
            style: TextStyle(color: colors.textPrimary, fontSize: 18, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: DS.spaceXS),
          Text(
            l10n.addSearchNoResultsMessage,
            textAlign: TextAlign.center,
            style: TextStyle(color: colors.textTertiary),
          ),
          const SizedBox(height: DS.spaceLG),
          FilledButton(
            onPressed: () => _openCustomTicker(context, initialSymbol: query),
            child: Text(l10n.addSearchNoResultsButton(query)),
          ),
        ],
      );
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(DS.spaceMD, 0, DS.spaceMD, DS.spaceMD),
      children: [
        for (final group in groups) _searchGroup(context, cubit, group),
        _CustomTickerRow(query: query, onTap: () => _openCustomTicker(context, initialSymbol: query)),
      ],
    );
  }

  Widget _searchGroup(BuildContext context, WatchlistCubit cubit, InstrumentSearchGroup group) {
    final header = '${displayLabel(context, group.assetClass.titleKey).toUpperCase()} · ${group.matches.length}';
    return Padding(
      padding: const EdgeInsets.only(bottom: DS.spaceLG),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _GroupHeader(text: header),
          DSCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                for (final match in group.matches)
                  _InstrumentTile(
                    instrument: match.instrument,
                    isCustom: cubit.isCustom(match.instrument.id),
                    nameRanges: match.nameRanges,
                    symbolRanges: match.symbolRanges,
                    alias: match.alias,
                    aliasRanges: match.aliasRanges,
                    onTap: () => _openConfig(context, match.instrument),
                    onDeleteCustom: () async {
                      await cubit.removeCustomInstrument(match.instrument.id);
                      setState(() {});
                    },
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Parses again with the model's help when one is available — the card
  /// shows the deterministic parse, which a model can only add to.
  Future<void> _openCapture(BuildContext context, WatchlistCubit cubit, String query) async {
    final captureContext = captureContextOf(context, baseCurrency: context.read<SettingsCubit>().state.baseCurrency, rates: context.read<MarketCubit>().state.rates);
    final navigator = Navigator.of(context);
    final draft = await captureTransaction(
      query,
      captureContext,
      provider: context.read<SettingsCubit>().assist,
      localeTag: Localizations.localeOf(context).toLanguageTag(),
    );
    if (draft == null || !mounted) return;
    navigator.push(MaterialPageRoute(settings: const RouteSettings(name: 'CaptureReview'), builder: (_) => CaptureReviewScreen(text: query, draft: draft)));
  }

  /// Watchlist: set up the card. Holding: the asset's holdings, with a new
  /// buy open on top, so saving it lands on the holding.
  void _openConfig(BuildContext context, Instrument instrument) {
    final navigator = Navigator.of(context);
    if (widget.start == AddStart.watchlist) {
      navigator.push(MaterialPageRoute(settings: const RouteSettings(name: 'CardConfig'), builder: (_) => CardConfigScreen(instrument: instrument)));
      return;
    }
    final currency = context.read<SettingsCubit>().state.baseCurrency;
    navigator.pushReplacement(
      MaterialPageRoute(settings: const RouteSettings(name: 'Holdings'), builder: (_) => HoldingsScreen(instrument: instrument, displayCurrency: currency)),
    );
    navigator.push(
      MaterialPageRoute(settings: const RouteSettings(name: 'TransactionEditor'), builder: (_) => TransactionEditorScreen(instrument: instrument, defaultCurrency: currency)),
    );
  }

  void _openCustomTicker(BuildContext context, {AssetClass initialAssetClass = AssetClass.stock, String? initialSymbol}) async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        settings: const RouteSettings(name: 'CustomTicker'),
        builder: (_) => CustomTickerScreen(initialAssetClass: initialAssetClass, initialSymbol: initialSymbol),
      ),
    );
    if (mounted) setState(() {});
  }
}

/// "Record this · Buy · 20 g · 21K · Gold" — the search query, read as a
/// transaction.
class _CaptureCard extends StatelessWidget {
  final TransactionDraft draft;
  final VoidCallback onTap;

  const _CaptureCard({required this.draft, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;
    final summary = [
      transactionKindLabel(l10n, draft.kind.value),
      quantityWithUnitKaratLabel(context, draft.quantity.value, draft.unit.value, draft.karat?.value),
      displayLabel(context, draft.instrument.value.nameKey),
    ].join(' · ');
    return DSCard(
      padding: EdgeInsets.zero,
      child: ListTile(
        leading: Icon(Icons.edit_note, color: colors.brand),
        title: Text(l10n.captureRecordThis, style: TextStyle(color: colors.textPrimary, fontWeight: FontWeight.w700)),
        subtitle: Text(summary, style: TextStyle(color: colors.textSecondary)),
        trailing: Icon(Icons.chevron_right, color: colors.textTertiary),
        onTap: onTap,
      ),
    );
  }
}

/// The markets the plain catalog splits shares into.
enum _StockMarket {
  us,
  saudi,
  egypt,
  other;

  static _StockMarket of(Instrument instrument) => switch (MarketHours.marketOf(instrument)) {
        Market.us => us,
        Market.tadawul => saudi,
        Market.egx => egypt,
        _ => other,
      };

  String label(AppLocalizations l10n) => switch (this) {
        us => l10n.addMarketUs,
        saudi => l10n.addMarketSaudi,
        egypt => l10n.addMarketEgypt,
        other => l10n.addMarketOther,
      };
}

class _GroupHeader extends StatelessWidget {
  final String text;

  const _GroupHeader({required this.text});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: DS.spaceXS, left: 4),
      child: Text(
        text,
        style: DS.overline(context, color: context.colors.textTertiary, fontSize: 12, fontWeight: FontWeight.w600),
      ),
    );
  }
}

/// The `Add "<query>" as a custom ticker` row shown after search results —
/// ALWAYS last, whether or not the catalog matched anything, since the
/// catalog can never cover every stock/ETF/index ticker that exists.
class _CustomTickerRow extends StatelessWidget {
  final String query;
  final VoidCallback onTap;

  const _CustomTickerRow({required this.query, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;
    return DSCard(
      padding: EdgeInsets.zero,
      child: ListTile(
        leading: Icon(Icons.add_circle_outline, color: colors.textPrimary),
        title: Text(l10n.addSearchCustomTickerTitle(query), style: TextStyle(color: colors.textPrimary)),
        subtitle: Text(l10n.addSearchCustomTickerSubtitle, style: TextStyle(color: colors.textTertiary, fontSize: 12)),
        onTap: onTap,
      ),
    );
  }
}

class _InstrumentTile extends StatelessWidget {
  final Instrument instrument;
  final bool isCustom;
  final VoidCallback onTap;
  final VoidCallback onDeleteCustom;
  final List<MatchRange> nameRanges;
  final List<MatchRange> symbolRanges;
  final String? alias;
  final List<MatchRange> aliasRanges;

  const _InstrumentTile({
    required this.instrument,
    required this.isCustom,
    required this.onTap,
    required this.onDeleteCustom,
    this.nameRanges = const [],
    this.symbolRanges = const [],
    this.alias,
    this.aliasRanges = const [],
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final name = displayLabel(context, instrument.nameKey);
    final tile = ListTile(
      leading: InstrumentIcon(instrument: instrument, size: 32),
      title: _HighlightedText(
        text: name,
        ranges: nameRanges,
        style: TextStyle(color: colors.textPrimary),
        highlightColor: colors.brandText,
      ),
      subtitle: alias == null
          ? _HighlightedText(
              text: instrument.symbol,
              ranges: symbolRanges,
              style: TextStyle(color: colors.textTertiary, fontSize: 12),
              highlightColor: colors.brandText,
            )
          : _AliasNote(symbol: instrument.symbol, alias: alias!, ranges: aliasRanges),
      trailing: Icon(Icons.chevron_right, color: colors.textTertiary),
      onTap: onTap,
    );

    if (!isCustom) return tile;

    final l10n = AppLocalizations.of(context)!;
    return Dismissible(
      key: ValueKey(instrument.id),
      direction: DismissDirection.endToStart,
      confirmDismiss: (_) => confirmDelete(
        context,
        title: l10n.confirmRemoveTickerTitle(instrument.symbol),
        message: l10n.confirmRemoveTickerMessage,
        confirmLabel: l10n.commonRemove,
      ),
      onDismissed: (_) => onDeleteCustom(),
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: DS.spaceMD),
        child: Icon(Icons.delete, color: colors.down),
      ),
      child: tile,
    );
  }
}

/// "XAU · also “دهب”": why a row matched when its name and symbol didn't.
class _AliasNote extends StatelessWidget {
  final String symbol;
  final String alias;
  final List<MatchRange> ranges;

  const _AliasNote({required this.symbol, required this.alias, required this.ranges});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final note = AppLocalizations.of(context)!.addSearchMatchedAlias(alias);
    final text = '$symbol · $note';
    // The alias's ranges, moved to where the alias sits in the full line.
    final at = text.indexOf(alias, symbol.length);
    final offset = at < 0 ? -1 : text.substring(0, at).runes.length;
    return _HighlightedText(
      text: text,
      ranges: [
        if (offset >= 0)
          for (final r in ranges) MatchRange(r.start + offset, r.end + offset),
      ],
      style: TextStyle(color: colors.textTertiary, fontSize: 12),
      highlightColor: colors.brandText,
    );
  }
}

/// Renders [text] with [ranges] shown bold + [highlightColor], everything
/// else in [style] — the search-match highlighting used by result rows.
class _HighlightedText extends StatelessWidget {
  final String text;
  final List<MatchRange> ranges;
  final TextStyle style;
  final Color highlightColor;

  const _HighlightedText({
    required this.text,
    required this.ranges,
    required this.style,
    required this.highlightColor,
  });

  @override
  Widget build(BuildContext context) {
    if (ranges.isEmpty) return Text(text, style: style);

    final runes = text.runes.toList();
    final spans = <TextSpan>[];
    var cursor = 0;
    final sorted = [...ranges]..sort((a, b) => a.start.compareTo(b.start));
    for (final range in sorted) {
      final start = range.start.clamp(0, runes.length);
      final end = range.end.clamp(start, runes.length);
      if (start > cursor) {
        spans.add(TextSpan(text: String.fromCharCodes(runes.sublist(cursor, start))));
      }
      spans.add(TextSpan(
        text: String.fromCharCodes(runes.sublist(start, end)),
        style: TextStyle(color: highlightColor, fontWeight: FontWeight.w800),
      ));
      cursor = end;
    }
    if (cursor < runes.length) {
      spans.add(TextSpan(text: String.fromCharCodes(runes.sublist(cursor))));
    }
    return Text.rich(TextSpan(style: style, children: spans));
  }
}
