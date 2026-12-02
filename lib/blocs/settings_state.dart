import 'package:equatable/equatable.dart';

import '../models/chart_range.dart';
import '../models/inflation_country.dart';
import '../services/preferences.dart';

/// What the person chose on this device: currency, language, look, privacy
/// and the on-device model. Everything here is read from `Preferences`.
class SettingsState extends Equatable {
  final String baseCurrency;

  /// v5.2: the inflation country the person picked (ISO 3166-1 alpha-3), or
  /// null while they follow their base currency's country; see
  /// [inflationCountryCode].
  final String? inflationCountry;
  final WidgetRefreshInterval widgetRefreshInterval;
  final AppLanguage appLanguage;
  final Appearance appearance;
  final ChartRange preferredChartRange;
  final ChartRange preferredPortfolioRange;

  /// Whether price charts draw candles rather than a line.
  final bool candleCharts;

  /// Local-only privacy settings (spec Phase 4 "Hide balances + App lock") —
  /// never synced, see `Preferences`.
  final bool hideBalances;
  final bool appLockEnabled;
  final LockGrace lockGrace;

  /// v4: whether Portfolio shows the past month as a sentence.
  final bool plainSummaries;

  /// v5: the language speech is heard in on New transaction, as a language
  /// code ("ar"). Null until the person picks one: the app's language.
  final String? speechLanguage;

  /// v4: whether the on-device model may help (Settings · On-device
  /// intelligence).
  final bool onDeviceModel;

  /// Anonymous usage figures and error reports are sent (see `Usage`).
  final bool shareUsage;

  /// The country whose inflation is shown: the person's pick, else the one
  /// the base currency belongs to. Null when the base currency has no home
  /// country and nothing was picked: nothing is guessed.
  String? get inflationCountryCode =>
      InflationCountries.effective(chosen: inflationCountry, baseCurrency: baseCurrency)?.code;

  const SettingsState({
    this.baseCurrency = 'USD',
    this.inflationCountry,
    this.widgetRefreshInterval = WidgetRefreshInterval.defaultValue,
    this.appLanguage = AppLanguage.system,
    this.appearance = Appearance.system,
    this.preferredChartRange = ChartRange.fallbackDefault,
    this.preferredPortfolioRange = ChartRange.portfolioDefault,
    this.candleCharts = false,
    this.hideBalances = false,
    this.appLockEnabled = false,
    this.lockGrace = LockGrace.defaultValue,
    this.plainSummaries = false,
    this.speechLanguage,
    this.onDeviceModel = false,
    this.shareUsage = true,
  });

  SettingsState copyWith({
    String? baseCurrency,
    // Null keeps the choice; [clearInflationCountry] goes back to the default.
    String? inflationCountry,
    bool clearInflationCountry = false,
    WidgetRefreshInterval? widgetRefreshInterval,
    AppLanguage? appLanguage,
    Appearance? appearance,
    ChartRange? preferredChartRange,
    ChartRange? preferredPortfolioRange,
    bool? candleCharts,
    bool? hideBalances,
    bool? appLockEnabled,
    LockGrace? lockGrace,
    bool? plainSummaries,
    String? speechLanguage,
    bool? onDeviceModel,
    bool? shareUsage,
  }) {
    return SettingsState(
      baseCurrency: baseCurrency ?? this.baseCurrency,
      inflationCountry: clearInflationCountry ? null : inflationCountry ?? this.inflationCountry,
      widgetRefreshInterval: widgetRefreshInterval ?? this.widgetRefreshInterval,
      appLanguage: appLanguage ?? this.appLanguage,
      appearance: appearance ?? this.appearance,
      preferredChartRange: preferredChartRange ?? this.preferredChartRange,
      preferredPortfolioRange: preferredPortfolioRange ?? this.preferredPortfolioRange,
      candleCharts: candleCharts ?? this.candleCharts,
      hideBalances: hideBalances ?? this.hideBalances,
      appLockEnabled: appLockEnabled ?? this.appLockEnabled,
      lockGrace: lockGrace ?? this.lockGrace,
      plainSummaries: plainSummaries ?? this.plainSummaries,
      speechLanguage: speechLanguage ?? this.speechLanguage,
      onDeviceModel: onDeviceModel ?? this.onDeviceModel,
      shareUsage: shareUsage ?? this.shareUsage,
    );
  }

  @override
  List<Object?> get props => [
        baseCurrency,
        inflationCountry,
        widgetRefreshInterval,
        appLanguage,
        appearance,
        preferredChartRange,
        preferredPortfolioRange,
        candleCharts,
        hideBalances,
        appLockEnabled,
        lockGrace,
        plainSummaries,
        speechLanguage,
        onDeviceModel,
        shareUsage,
      ];
}
