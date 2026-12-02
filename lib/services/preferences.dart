import 'dart:convert';

import 'package:flutter/foundation.dart' show TargetPlatform, defaultTargetPlatform, kIsWeb;
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/chart_range.dart';
import '../models/instrument_catalog.dart';
import '../models/setup_answers.dart';
import '../models/watch_card.dart';
import '../models/zakat.dart';
import 'cloud_kv_store.dart';
import 'analytics/usage.dart';

enum WidgetRefreshInterval {
  fifteenMinutes(15),
  thirtyMinutes(30),
  oneHour(60),
  threeHours(180),
  sixHours(360);

  final int rawValue;
  const WidgetRefreshInterval(this.rawValue);

  Duration get timeInterval => Duration(minutes: rawValue);

  static const WidgetRefreshInterval defaultValue = WidgetRefreshInterval.fifteenMinutes;

  String get labelKey {
    switch (this) {
      case WidgetRefreshInterval.fifteenMinutes:
        return 'refresh.15m';
      case WidgetRefreshInterval.thirtyMinutes:
        return 'refresh.30m';
      case WidgetRefreshInterval.oneHour:
        return 'refresh.1h';
      case WidgetRefreshInterval.threeHours:
        return 'refresh.3h';
      case WidgetRefreshInterval.sixHours:
        return 'refresh.6h';
    }
  }

  static WidgetRefreshInterval fromRawValue(int value) {
    return WidgetRefreshInterval.values.firstWhere((v) => v.rawValue == value, orElse: () => defaultValue);
  }
}

enum AppLanguage {
  system,
  en,
  ar,
  es,
  fr;

  String? get localeIdentifier => this == AppLanguage.system ? null : name;

  String get nativeName {
    switch (this) {
      case AppLanguage.system:
        return '';
      case AppLanguage.en:
        return 'English';
      case AppLanguage.ar:
        return 'العربية';
      case AppLanguage.es:
        return 'Español';
      case AppLanguage.fr:
        return 'Français';
    }
  }

  static AppLanguage fromRawValue(String value) {
    return AppLanguage.values.firstWhere((v) => v.name == value, orElse: () => AppLanguage.system);
  }
}

/// How long the app may sit in the background before [LockGate] re-locks it
/// on return, once app lock is enabled (spec Phase 4 "App lock · Lock
/// after"). `immediately` re-locks on every backgrounding, with no grace at
/// all.
enum LockGrace {
  immediately(0),
  oneMinute(1),
  fiveMinutes(5),
  fifteenMinutes(15);

  final int minutes;
  const LockGrace(this.minutes);

  Duration get duration => Duration(minutes: minutes);

  static const LockGrace defaultValue = LockGrace.oneMinute;

  String get labelKey {
    switch (this) {
      case LockGrace.immediately:
        return 'lockGrace.immediately';
      case LockGrace.oneMinute:
        return 'lockGrace.1m';
      case LockGrace.fiveMinutes:
        return 'lockGrace.5m';
      case LockGrace.fifteenMinutes:
        return 'lockGrace.15m';
    }
  }

  static LockGrace fromRawValue(int value) {
    return LockGrace.values.firstWhere((v) => v.minutes == value, orElse: () => defaultValue);
  }
}

/// Light/dark override, independent of [AppLanguage]. Mirrors the "Appearance"
/// setting added in Phase 1 (spec Figma "Settings · v2").
enum Appearance {
  system,
  light,
  dark;

  ThemeMode get themeMode {
    switch (this) {
      case Appearance.system:
        return ThemeMode.system;
      case Appearance.light:
        return ThemeMode.light;
      case Appearance.dark:
        return ThemeMode.dark;
    }
  }

  static Appearance fromRawValue(String value) {
    return Appearance.values.firstWhere((v) => v.name == value, orElse: () => Appearance.system);
  }
}

/// User settings, mirrored between a (pluggable) cloud KV store — source of
/// truth for cross-device sync — and local `SharedPreferences` as a fast
/// local cache. Mirrors `Preferences.swift` (spec §2.14).
class Preferences {
  static const String _baseCurrencyKey = 'baseCurrency';
  static const String _inflationCountryKey = 'inflationCountry';
  static const String _widgetRefreshIntervalKey = 'widgetRefreshInterval';
  static const String _appLanguageKey = 'appLanguage';
  static const String _appearanceKey = 'appearance';
  static const String _preferredChartRangeKey = 'preferredChartRange';
  static const String _candleChartsKey = 'candleCharts';
  static const String _hideBalancesKey = 'hideBalances';
  static const String _plainSummariesKey = 'plainSummaries';
  static const String _speechLanguageKey = 'speechLanguage';
  static const String _plannedReminderIdsKey = 'plannedReminderIds';
  static const String _budgetAlertsSentKey = 'budgetAlertsSent';
  static const String _onDeviceModelKey = 'onDeviceModel';
  static const String _appLockEnabledKey = 'appLockEnabled';
  static const String _lockGraceKey = 'lockGrace';
  static const String _deliverAlertsOnThisDeviceKey = 'deliverAlertsOnThisDevice';
  static const String _lastAlertEvaluationAtKey = 'lastAlertEvaluationAt';
  static const String _iCloudSyncEnabledKey = 'iCloudSyncEnabled';
  static const String _cloudLogSyncEnabledKey = 'cloudLogSyncEnabled';
  static const String _cloudLogCompactedAtKey = 'cloudLogCompactedAt';
  static const String _onboardingCompletedKey = 'onboardingCompleted';
  static const String _setupAnswersKey = 'setupAnswers';
  static const String _getStartedDismissedKey = 'getStartedDismissed';
  static const String _zakatSettingsKey = 'zakatSettings';
  static const String _handledSplitsKey = 'handledSplits';
  static const String _zakatReminderNotifiedForKey = 'zakatReminderNotifiedFor';
  static const String _legacyWatchcardsKey = 'pref.watchcards';
  static const String _legacyWatchlistKey = 'pref.watchlist';

  final CloudKVStore cloud;
  final SharedPreferences local;

  Preferences({required this.cloud, required this.local});

  static Future<Preferences> create({CloudKVStore? cloud}) async {
    final prefs = await SharedPreferences.getInstance();
    return Preferences(cloud: cloud ?? LocalOnlyCloudKVStore(), local: prefs);
  }

  Future<String> get baseCurrency async {
    final cloudValue = await cloud.getString(_baseCurrencyKey);
    if (cloudValue != null) {
      await local.setString(_baseCurrencyKey, cloudValue);
      return cloudValue;
    }
    return local.getString(_baseCurrencyKey) ?? 'USD';
  }

  Future<void> setBaseCurrency(String value) async {
    await local.setString(_baseCurrencyKey, value);
    await cloud.setString(_baseCurrencyKey, value);
    await cloud.synchronize();
  }

  /// v5.2: the country whose inflation the person follows, as an ISO 3166-1
  /// alpha-3 code ("EGY"). Null while they follow their base currency's
  /// country, which is the default. Synced like the base currency, so a
  /// second device shows the same figures.
  Future<String?> get inflationCountry async {
    final cloudValue = await cloud.getString(_inflationCountryKey);
    if (cloudValue != null) {
      await local.setString(_inflationCountryKey, cloudValue);
      return cloudValue.isEmpty ? null : cloudValue;
    }
    final localValue = local.getString(_inflationCountryKey);
    return localValue == null || localValue.isEmpty ? null : localValue;
  }

  /// [code] null goes back to following the base currency. Stored as an
  /// empty string, because the cloud store can set a key but not remove it.
  Future<void> setInflationCountry(String? code) async {
    await local.setString(_inflationCountryKey, code ?? '');
    await cloud.setString(_inflationCountryKey, code ?? '');
    await cloud.synchronize();
  }

  /// Whether the user (or a previous device's sync) has ever actually set a
  /// base currency, as opposed to [baseCurrency] simply falling back to
  /// `'USD'`. Used only to decide whether the onboarding tour's step 5 may
  /// prefill from the device region (spec "prefilled from the device region
  /// ... otherwise the current base currency") — a fresh install with
  /// nothing stored yet is fair game; a currency the user (or a synced
  /// device) already chose is never silently overridden.
  bool get baseCurrencyExplicitlySet => local.containsKey(_baseCurrencyKey);

  Future<WidgetRefreshInterval> get widgetRefreshInterval async {
    final cloudValue = await cloud.getString(_widgetRefreshIntervalKey);
    if (cloudValue != null) {
      await local.setInt(_widgetRefreshIntervalKey, int.parse(cloudValue));
      return WidgetRefreshInterval.fromRawValue(int.parse(cloudValue));
    }
    final localValue = local.getInt(_widgetRefreshIntervalKey);
    return localValue == null ? WidgetRefreshInterval.defaultValue : WidgetRefreshInterval.fromRawValue(localValue);
  }

  Future<void> setWidgetRefreshInterval(WidgetRefreshInterval value) async {
    await local.setInt(_widgetRefreshIntervalKey, value.rawValue);
    await cloud.setString(_widgetRefreshIntervalKey, value.rawValue.toString());
    await cloud.synchronize();
  }

  /// Synced like [baseCurrency]: zakat choices (nisab basis, classes, hawl
  /// date) belong to the person, not the device. Stored as one JSON string
  /// so the whole object moves together and a newer version's extra fields
  /// survive a round-trip through an older reader's tolerant parse.
  Future<ZakatSettings> get zakatSettings async {
    final cloudValue = await cloud.getString(_zakatSettingsKey);
    if (cloudValue != null) {
      await local.setString(_zakatSettingsKey, cloudValue);
      return _decodeZakat(cloudValue);
    }
    final localValue = local.getString(_zakatSettingsKey);
    return localValue == null ? const ZakatSettings() : _decodeZakat(localValue);
  }

  Future<void> setZakatSettings(ZakatSettings value) async {
    final encoded = jsonEncode(value.toJson());
    await local.setString(_zakatSettingsKey, encoded);
    await cloud.setString(_zakatSettingsKey, encoded);
    await cloud.synchronize();
  }

  static ZakatSettings _decodeZakat(String raw) {
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) return ZakatSettings.fromJson(decoded);
    } on FormatException {
      // Corrupt value: fall through to defaults rather than failing init.
    }
    return const ZakatSettings();
  }

  /// Synced: the splits the person has answered (adjusted their trades, or
  /// said they were already in today's shares), by `StockSplit.keyFor`, so the
  /// notice never comes back on another device.
  Future<Set<String>> get handledSplits async {
    final cloudValue = await cloud.getString(_handledSplitsKey);
    if (cloudValue != null) await local.setString(_handledSplitsKey, cloudValue);
    final raw = cloudValue ?? local.getString(_handledSplitsKey);
    if (raw == null) return const {};
    try {
      final decoded = jsonDecode(raw);
      if (decoded is List) return {for (final k in decoded) if (k is String) k};
    } on FormatException {
      // Corrupt value: the notices come back, nothing is lost.
    }
    return const {};
  }

  Future<void> setHandledSplits(Set<String> value) async {
    final encoded = jsonEncode(value.toList()..sort());
    await local.setString(_handledSplitsKey, encoded);
    await cloud.setString(_handledSplitsKey, encoded);
    await cloud.synchronize();
  }

  /// Local-only: the hawl completion day this device last posted the zakat
  /// reminder for, so each completion notifies once per device.
  DateTime? get zakatReminderNotifiedFor {
    final raw = local.getString(_zakatReminderNotifiedForKey);
    return raw == null ? null : DateTime.tryParse(raw);
  }

  Future<void> setZakatReminderNotifiedFor(DateTime day) async {
    await local.setString(
      _zakatReminderNotifiedForKey,
      '${day.year.toString().padLeft(4, '0')}-${day.month.toString().padLeft(2, '0')}-${day.day.toString().padLeft(2, '0')}',
    );
  }

  Future<AppLanguage> get appLanguage async {
    final cloudValue = await cloud.getString(_appLanguageKey);
    if (cloudValue != null) {
      await local.setString(_appLanguageKey, cloudValue);
      return AppLanguage.fromRawValue(cloudValue);
    }
    final localValue = local.getString(_appLanguageKey);
    return localValue == null ? AppLanguage.system : AppLanguage.fromRawValue(localValue);
  }

  Future<void> setAppLanguage(AppLanguage value) async {
    await local.setString(_appLanguageKey, value.name);
    await cloud.setString(_appLanguageKey, value.name);
    await cloud.synchronize();
  }

  Future<Appearance> get appearance async {
    final cloudValue = await cloud.getString(_appearanceKey);
    if (cloudValue != null) {
      await local.setString(_appearanceKey, cloudValue);
      return Appearance.fromRawValue(cloudValue);
    }
    final localValue = local.getString(_appearanceKey);
    return localValue == null ? Appearance.system : Appearance.fromRawValue(localValue);
  }

  Future<void> setAppearance(Appearance value) async {
    await local.setString(_appearanceKey, value.name);
    await cloud.setString(_appearanceKey, value.name);
    await cloud.synchronize();
  }

  /// Local-only, NOT synced to iCloud. Extended ranges (5Y/all) are
  /// coerced back to [ChartRange.fallbackDefault] on read — extended
  /// windows are viewing-only, never persisted as default.
  ChartRange get preferredChartRange {
    final raw = local.getString(_preferredChartRangeKey);
    if (raw == null) return ChartRange.fallbackDefault;
    final range = ChartRange.values.firstWhere((r) => r.name == raw, orElse: () => ChartRange.fallbackDefault);
    return range.isExtended ? ChartRange.fallbackDefault : range;
  }

  Future<void> setPreferredChartRange(ChartRange value) async {
    final coerced = value.isExtended ? ChartRange.fallbackDefault : value;
    await local.setString(_preferredChartRangeKey, coerced.name);
  }

  /// Local-only: whether price charts draw candles rather than a line.
  bool get candleCharts => local.getBool(_candleChartsKey) ?? false;

  Future<void> setCandleCharts(bool value) => local.setBool(_candleChartsKey, value);

  /// Local-only, NOT synced — hiding balances is a per-device, in-the-moment
  /// privacy choice (e.g. "don't show this over someone's shoulder right
  /// now"), not something that should silently reveal or hide amounts on a
  /// second device.
  bool get hideBalances => local.getBool(_hideBalancesKey) ?? false;

  Future<void> setHideBalances(bool value) async {
    await local.setBool(_hideBalancesKey, value);
  }

  /// Anonymous usage figures and error reports (see [Usage]). On until
  /// switched off, and per device like [hideBalances].
  bool get shareUsage => local.getBool(Usage.preferenceKey) ?? true;

  Future<void> setShareUsage(bool value) async {
    await local.setBool(Usage.preferenceKey, value);
  }

  /// v4: the month-in-a-sentence card on Portfolio. Off until asked for,
  /// and per device like [hideBalances].
  bool get plainSummaries => local.getBool(_plainSummariesKey) ?? false;

  Future<void> setPlainSummaries(bool value) async {
    await local.setBool(_plainSummariesKey, value);
  }

  /// v5: the language New transaction listens in, picked by the person
  /// (Arabic speech while the app is in English). Per device.
  String? get speechLanguage => local.getString(_speechLanguageKey);

  Future<void> setSpeechLanguage(String languageCode) async {
    await local.setString(_speechLanguageKey, languageCode);
  }

  /// v5: the planned-payment reminders scheduled on this device, so they
  /// can be withdrawn when the plans change.
  List<int> get plannedReminderIds => [for (final s in local.getStringList(_plannedReminderIdsKey) ?? const <String>[]) ?int.tryParse(s)];

  Future<void> setPlannedReminderIds(List<int> ids) async {
    await local.setStringList(_plannedReminderIdsKey, [for (final id in ids) '$id']);
  }

  /// v5: the budget alerts this device already posted, as
  /// `<year-month>:<category id>:<threshold>`, so each goes out once.
  Set<String> get budgetAlertsSent => {...?local.getStringList(_budgetAlertsSentKey)};

  Future<void> setBudgetAlertsSent(Set<String> keys) async {
    await local.setStringList(_budgetAlertsSentKey, keys.toList()..sort());
  }

  /// v4: whether the OS's on-device model may help read typed purchases
  /// and word summaries. Off until asked for, per device.
  bool get onDeviceModel => local.getBool(_onDeviceModelKey) ?? false;

  Future<void> setOnDeviceModel(bool value) async {
    await local.setBool(_onDeviceModelKey, value);
  }

  /// Local-only, like [hideBalances] — app lock is tied to this device's own
  /// biometric/passcode enrollment, so it can never be meaningfully synced.
  bool get appLockEnabled => local.getBool(_appLockEnabledKey) ?? false;

  Future<void> setAppLockEnabled(bool value) async {
    await local.setBool(_appLockEnabledKey, value);
  }

  LockGrace get lockGrace {
    final raw = local.getInt(_lockGraceKey);
    return raw == null ? LockGrace.defaultValue : LockGrace.fromRawValue(raw);
  }

  Future<void> setLockGrace(LockGrace value) async {
    await local.setInt(_lockGraceKey, value.minutes);
  }

  /// Local-only, NOT synced — like [hideBalances]/[appLockEnabled], whether
  /// THIS device should show alert notifications is a per-device choice (a
  /// tablet or a rarely-carried device may not need to buzz), not something
  /// that should silently enable/disable itself when another device changes
  /// it (spec Phase 5). Defaults to on for phones, off for macOS/desktop,
  /// where a background-refreshed notification is far less likely to be
  /// seen promptly and is more likely to be treated as noise.
  bool get deliverAlertsOnThisDeviceDefault {
    if (kIsWeb) return false;
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
      case TargetPlatform.iOS:
        return true;
      case TargetPlatform.macOS:
      case TargetPlatform.windows:
      case TargetPlatform.linux:
      case TargetPlatform.fuchsia:
        return false;
    }
  }

  bool get deliverAlertsOnThisDevice =>
      local.getBool(_deliverAlertsOnThisDeviceKey) ?? deliverAlertsOnThisDeviceDefault;

  Future<void> setDeliverAlertsOnThisDevice(bool value) async {
    await local.setBool(_deliverAlertsOnThisDeviceKey, value);
  }

  /// Local-only, NOT synced — the last time [RefreshPipeline] evaluated
  /// alerts on THIS device, from any caller (foreground or the background
  /// task). Backed by `SharedPreferences` (a real file the OS shares between
  /// the running app process and a background isolate's separate process, on
  /// every platform that has a background isolate at all), rather than an
  /// in-memory field, specifically so `RefreshPipeline`'s overlap guard
  /// actually works ACROSS that process boundary — an in-memory-only guard
  /// would never see the foreground app's timestamp from inside a background
  /// isolate, since they never share a Dart VM (spec Phase 5 "Guard against
  /// double evaluation").
  DateTime? get lastAlertEvaluationAt {
    final raw = local.getString(_lastAlertEvaluationAtKey);
    if (raw == null) return null;
    return DateTime.tryParse(raw);
  }

  Future<void> setLastAlertEvaluationAt(DateTime value) async {
    await local.setString(_lastAlertEvaluationAtKey, value.toUtc().toIso8601String());
  }

  /// Local-only, NOT synced through the cloud store itself — this is the
  /// on/off switch FOR cloud sync, so it can never be read from the thing it
  /// controls (spec Phase 7). Whether this device even offers the setting is
  /// a separate concern (`SyncCubit`/`SettingsScreen` gate on platform +
  /// account availability); this getter just answers "did the user turn it
  /// on", defaulting to on so a first launch on a device with an iCloud
  /// account already signed in starts syncing without an extra step.
  bool get iCloudSyncEnabledDefault => platformSupportsICloud;

  bool get iCloudSyncEnabled => local.getBool(_iCloudSyncEnabledKey) ?? iCloudSyncEnabledDefault;

  Future<void> setICloudSyncEnabled(bool value) async {
    await local.setBool(_iCloudSyncEnabledKey, value);
  }

  /// Local-only, NOT synced: whether this device also syncs the book through
  /// CloudKit (the change log), beside the iCloud key-value sync above. Off
  /// until the person turns it on, on each device on its own.
  bool get cloudLogSyncEnabled => local.getBool(_cloudLogSyncEnabledKey) ?? false;

  Future<void> setCloudLogSyncEnabled(bool value) async {
    await local.setBool(_cloudLogSyncEnabledKey, value);
  }

  /// Local-only: when this device last compacted its CloudKit change log, so
  /// that it does so at most once a day.
  DateTime? get cloudLogCompactedAt {
    final raw = local.getString(_cloudLogCompactedAtKey);
    return raw == null ? null : DateTime.tryParse(raw);
  }

  Future<void> setCloudLogCompactedAt(DateTime value) async {
    await local.setString(_cloudLogCompactedAtKey, value.toUtc().toIso8601String());
  }

  /// Local-only, NOT synced — whether the first-launch onboarding tour has
  /// been shown (finished or skipped) on THIS device. Like
  /// [hideBalances]/[appLockEnabled], there's no reason a second device
  /// should silently skip its own first-run tour just because another
  /// device already saw it.
  bool get onboardingCompleted => local.getBool(_onboardingCompletedKey) ?? false;

  Future<void> setOnboardingCompleted(bool value) async {
    await local.setBool(_onboardingCompletedKey, value);
  }

  /// Local-only, NOT synced, like [onboardingCompleted]: what the person
  /// answered in setup on THIS device, or null when they skipped it (or set
  /// the app up before setup existed). What the answers switch on (features,
  /// the watchlist, the base currency) is stored and synced where it always
  /// was; this only steers the tour, the Get started card and the tab the
  /// app opens on.
  SetupAnswers? get setupAnswers {
    final raw = local.getString(_setupAnswersKey);
    if (raw == null) return null;
    try {
      return SetupAnswers.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }

  Future<void> setSetupAnswers(SetupAnswers value) async {
    await local.setString(_setupAnswersKey, jsonEncode(value.toJson()));
  }

  /// Local-only: the person closed Home's Get started card.
  bool get getStartedDismissed => local.getBool(_getStartedDismissedKey) ?? false;

  Future<void> setGetStartedDismissed(bool value) async {
    await local.setBool(_getStartedDismissedKey, value);
  }

  /// Migration chain, simplified for a from-scratch app: (1) pre-sync
  /// `[WatchCard]` JSON, else (2) legacy ids-only watchlist mapped to
  /// seeded cards, else (3) `InstrumentCatalog.defaultWatchlist`.
  Future<List<WatchCard>> seedWatchcards() async {
    final legacyCards = local.getString(_legacyWatchcardsKey);
    if (legacyCards != null) {
      // Left as an extension point: a from-scratch Flutter install never
      // writes this legacy key, so there's nothing to decode here yet.
    }

    final legacyIds = local.getStringList(_legacyWatchlistKey);
    final base = await baseCurrency;
    if (legacyIds != null && legacyIds.isNotEmpty) {
      return _seedFromIds(legacyIds, base);
    }

    return _seedFromIds(InstrumentCatalog.defaultWatchlist, base);
  }

  List<WatchCard> _seedFromIds(List<String> ids, String baseCurrency) {
    final cards = <WatchCard>[];
    for (final id in ids) {
      final instrument = InstrumentCatalog.instrument(id);
      if (instrument == null) continue;
      final unit = instrument.quotation.defaultUnit;
      cards.add(WatchCard(
        id: WatchCard.seed(instrumentID: id, currency: baseCurrency, unit: unit),
        instrumentID: id,
        currency: baseCurrency,
        unit: unit,
      ));
    }
    return cards;
  }
}
