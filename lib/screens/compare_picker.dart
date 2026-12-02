import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../blocs/holdings_cubit.dart';
import '../blocs/watchlist_cubit.dart';
import '../l10n/app_localizations.dart';
import '../models/asset.dart';
import '../models/instrument_aliases.dart';
import '../models/instrument_catalog.dart';
import '../models/instrument_search.dart';
import '../theme/design_system.dart';
import '../theme/qima_colors.dart';
import '../theme/strings.dart';
import '../widgets/instrument_icon.dart';
import '../widgets/section_header.dart';

/// Picks the asset a price chart is compared with: the usual yardsticks
/// first, then what the person watches and holds, then the rest of the
/// catalog. The search field finds any of them by name, symbol or alias, as
/// the Add screen does.
class ComparePicker extends StatefulWidget {
  /// Offered first: what a price is most often measured against.
  final List<Instrument> suggested;

  /// Never offered: the asset the chart is of and what it is already
  /// compared with.
  final Set<String> excludedIDs;

  const ComparePicker({super.key, required this.suggested, required this.excludedIDs});

  static Future<Instrument?> show(
    BuildContext context, {
    required List<Instrument> suggested,
    required Set<String> excludedIDs,
  }) {
    return Navigator.of(context).push<Instrument>(
      MaterialPageRoute(settings: const RouteSettings(name: 'ComparePicker'), builder: (_) => ComparePicker(suggested: suggested, excludedIDs: excludedIDs)),
    );
  }

  @override
  State<ComparePicker> createState() => _ComparePickerState();
}

class _ComparePickerState extends State<ComparePicker> {
  String _query = '';

  /// The whole list as rows: a `String` is a section header, an
  /// [Instrument] a choice under it.
  List<Object> _rows(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final offered = [for (final i in InstrumentCatalog.all) if (!widget.excludedIDs.contains(i.id)) i];
    String classTitle(AssetClass assetClass) => displayLabel(context, assetClass.titleKey);

    final query = _query.trim();
    if (query.isNotEmpty) {
      final groups = InstrumentSearch.search(
        offered,
        query,
        displayName: (i) => displayLabel(context, i.nameKey),
        aliases: (i) => [...labelsInAllLocales(i.nameKey), ...InstrumentAliases.of(i.id)],
      );
      return [
        for (final group in groups) ...[
          classTitle(group.assetClass),
          for (final match in group.matches) match.instrument,
        ],
      ];
    }

    final offeredIDs = {for (final i in offered) i.id};
    final listed = <String>{};
    List<Instrument> take(Iterable<Instrument?> instruments) => [
          for (final i in instruments)
            if (i != null && offeredIDs.contains(i.id) && listed.add(i.id)) i,
        ];
    final suggested = take(widget.suggested);
    final yours = take([
      for (final card in context.read<WatchlistCubit>().state.cards) card.instrument,
      for (final held in context.read<HoldingsCubit>().heldInstruments) held.instrument,
    ]);
    return [
      if (suggested.isNotEmpty) ...[l10n.comparePickerSuggested, ...suggested],
      if (yours.isNotEmpty) ...[l10n.comparePickerYours, ...yours],
      for (final assetClass in AssetClass.values)
        if (take(offered.where((i) => i.assetClass == assetClass)) case final rest when rest.isNotEmpty) ...[
          classTitle(assetClass),
          ...rest,
        ],
    ];
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;
    final rows = _rows(context);

    return ScreenBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(backgroundColor: Colors.transparent, title: Text(l10n.comparePickerTitle)),
        body: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(DS.spaceMD, DS.spaceMD, DS.spaceMD, DS.spaceSM),
              child: TextField(
                style: TextStyle(color: colors.textPrimary),
                decoration: InputDecoration(
                  hintText: l10n.addWatchSearchHint,
                  hintStyle: TextStyle(color: colors.textTertiary),
                  prefixIcon: Icon(Icons.search, color: colors.textTertiary),
                  filled: true,
                  fillColor: colors.tileTop,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(DS.radiusTile), borderSide: BorderSide.none),
                ),
                onChanged: (v) => setState(() => _query = v),
              ),
            ),
            Expanded(
              child: rows.isEmpty
                  ? Padding(
                      padding: const EdgeInsets.all(DS.spaceXL),
                      child: Text(
                        l10n.addSearchNoResultsTitle(_query.trim()),
                        textAlign: TextAlign.center,
                        style: TextStyle(color: colors.textSecondary),
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.only(bottom: DS.spaceMD),
                      itemCount: rows.length,
                      itemBuilder: (context, index) => switch (rows[index]) {
                        final Instrument instrument => ListTile(
                            leading: InstrumentIcon(instrument: instrument, size: 32),
                            title: Text(
                              displayLabel(context, instrument.nameKey),
                              style: TextStyle(color: colors.textPrimary),
                            ),
                            subtitle: Text(instrument.symbol, style: TextStyle(color: colors.textTertiary, fontSize: 12)),
                            onTap: () => Navigator.of(context).pop(instrument),
                          ),
                        final header => Padding(
                            padding: const EdgeInsetsDirectional.fromSTEB(DS.spaceMD, DS.spaceMD, DS.spaceMD, 0),
                            child: SectionHeader('$header'),
                          ),
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
