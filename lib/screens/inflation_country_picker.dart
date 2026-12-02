import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';
import '../models/inflation_country.dart';
import '../theme/design_system.dart';
import '../theme/help_topics.dart';
import '../theme/qima_colors.dart';
import '../widgets/help_button.dart';

/// What the inflation country picker answers: a country, or the base
/// currency's own (null [code]).
class InflationCountryChoice {
  final String? code;

  const InflationCountryChoice(this.code);
}

/// Searchable list of the countries the inflation screen can serve. The
/// first row follows the base currency, so the choice can be undone.
class InflationCountryPicker extends StatefulWidget {
  /// The country picked now, or null while the base currency's is followed.
  final String? selected;
  final String baseCurrency;

  const InflationCountryPicker({super.key, required this.selected, required this.baseCurrency});

  static Future<InflationCountryChoice?> show(BuildContext context, {required String? selected, required String baseCurrency}) {
    return Navigator.of(context).push<InflationCountryChoice>(
      MaterialPageRoute(settings: const RouteSettings(name: 'InflationCountryPicker'), builder: (_) => InflationCountryPicker(selected: selected, baseCurrency: baseCurrency)),
    );
  }

  @override
  State<InflationCountryPicker> createState() => _InflationCountryPickerState();
}

class _InflationCountryPickerState extends State<InflationCountryPicker> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;
    final language = Localizations.localeOf(context).languageCode;
    final query = _query.trim().toLowerCase();
    final countries = [
      for (final c in InflationCountries.all)
        if (query.isEmpty || c.name(language).toLowerCase().contains(query) || c.name('en').toLowerCase().contains(query) || c.code.toLowerCase().contains(query)) c,
    ];
    final home = InflationCountries.forCurrency(widget.baseCurrency);

    return ScreenBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          title: Text(l10n.inflationCountryTitle),
          actions: const [HelpButton(topic: HelpTopicId.inflation)],
        ),
        body: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(DS.spaceMD),
              child: TextField(
                style: TextStyle(color: colors.textPrimary),
                decoration: InputDecoration(
                  hintText: l10n.inflationCountrySearchHint,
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
              child: ListView(
                padding: EdgeInsets.only(bottom: MediaQuery.paddingOf(context).bottom),
                children: [
                  if (query.isEmpty)
                    ListTile(
                      key: const ValueKey('inflationCountry.followBase'),
                      title: Text(l10n.inflationCountryFollowBase, style: TextStyle(color: colors.textPrimary)),
                      subtitle: Text(
                        home == null ? l10n.inflationCountryNoneForBase : l10n.inflationCountryFollowBaseDetail(home.name(language)),
                        style: TextStyle(color: colors.textTertiary),
                      ),
                      trailing: widget.selected == null ? Icon(Icons.check, color: colors.up) : null,
                      onTap: () => Navigator.of(context).pop(const InflationCountryChoice(null)),
                    ),
                  for (final c in countries)
                    ListTile(
                      key: ValueKey('inflationCountry.${c.code}'),
                      title: Text(c.name(language), style: TextStyle(color: colors.textPrimary)),
                      subtitle: Text(c.code, style: TextStyle(color: colors.textTertiary)),
                      trailing: c.code == widget.selected ? Icon(Icons.check, color: colors.up) : null,
                      onTap: () => Navigator.of(context).pop(InflationCountryChoice(c.code)),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
