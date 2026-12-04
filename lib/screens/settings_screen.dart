import 'dart:async';

import 'package:flutter/foundation.dart' show kIsWeb, TargetPlatform, defaultTargetPlatform;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart' hide TextDirection;
import 'package:package_info_plus/package_info_plus.dart';

import '../blocs/alerts_cubit.dart';
import '../blocs/alerts_state.dart';
import '../blocs/cloud_log_sync.dart';
import '../blocs/cloud_log_sync_state.dart';
import '../blocs/holdings_cubit.dart';
import '../blocs/market_cubit.dart';
import '../blocs/money_cubit.dart';
import '../blocs/settings_cubit.dart';
import '../blocs/settings_state.dart';
import '../blocs/sync_cubit.dart';
import '../blocs/sync_state.dart';
import '../l10n/app_localizations.dart';
import '../models/chart_range.dart';
import '../models/inflation_country.dart';
import '../services/app_lock_service.dart';
import '../services/cloud_kv_store.dart';
import '../services/preferences.dart';
import '../services/ai_apps.dart';
import '../services/ai_assist_provider.dart';
import '../services/platform_ai.dart';
import '../theme/design_system.dart';
import '../theme/help_topics.dart';
import '../theme/qima_colors.dart';
import '../theme/strings.dart';
import '../widgets/help_button.dart';
import '../widgets/section_header.dart';
import 'alerts_screen.dart';
import 'money/accounts_screens.dart';
import 'money/home_screen.dart';
import 'money/more_money_screens.dart';
import 'backup_screen.dart';
import 'currency_picker.dart';
import 'inflation_country_picker.dart';
import 'inflation_screen.dart';
import 'help_index_sheet.dart';
import 'help_sheet.dart';
import '../widgets/guided_tour.dart';
import 'setup_flow_screen.dart';
import 'zakat_settings_screen.dart';

/// Single settings sheet: base currency, default chart range, widget refresh
/// interval, language, and a static data-sources footer. Mirrors
/// `SettingsView.swift`.
///
/// Used two ways (spec §v2-C): pushed on the root navigator (default — back
/// arrow like any other pushed screen) or hosted as `HomeShell`'s Settings
/// tab, which passes [asTab]: true so no back arrow is shown.
class SettingsScreen extends StatelessWidget {
  final bool asTab;
  final ScrollController? scrollController;

  const SettingsScreen({super.key, this.asTab = false, this.scrollController});

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<SettingsCubit>();
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;

    return ScreenBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          automaticallyImplyLeading: !asTab,
          titleSpacing: asTab ? 16 : null,
          title: Text(l10n.settingsTitle),
          actions: const [HelpButton(topic: HelpTopicId.settings)],
        ),
        body: BlocBuilder<SettingsCubit, SettingsState>(
          builder: (context, state) {
            final bookHealth = context.select<SyncCubit, BookHealth>((c) => c.state.bookHealth);
            return ListView(
              controller: scrollController,
              padding: const EdgeInsets.all(DS.spaceMD),
              children: [
                SectionHeader(l10n.settingsAppearance),
                DSCard(
                  child: SegmentedButton<Appearance>(
                    segments: [
                      ButtonSegment(value: Appearance.system, label: Text(l10n.settingsAppearanceSystem)),
                      ButtonSegment(value: Appearance.light, label: Text(l10n.settingsAppearanceLight)),
                      ButtonSegment(value: Appearance.dark, label: Text(l10n.settingsAppearanceDark)),
                    ],
                    selected: {state.appearance},
                    onSelectionChanged: (selection) => cubit.setAppearance(selection.first),
                    showSelectedIcon: false,
                  ),
                ),
                const SizedBox(height: DS.spaceLG),
                SectionHeader(l10n.settingsAlerts),
                const _AlertsSection(),
                const SizedBox(height: DS.spaceLG),
                SectionHeader(l10n.settingsPrivacy),
                const _PrivacySecuritySection(),
                const SizedBox(height: DS.spaceLG),
                if (platformSupportsICloud) ...[
                  SectionHeader(l10n.settingsICloudSync),
                  const _ICloudSyncSection(),
                  const SizedBox(height: DS.spaceLG),
                ],
                if (bookHealth.hasProblem) ...[
                  SectionHeader(l10n.settingsNeedsAttention),
                  _BookHealthSection(health: bookHealth),
                  const SizedBox(height: DS.spaceLG),
                ],
                SectionHeader(l10n.settingsSummaries),
                DSCard(
                  padding: const EdgeInsets.symmetric(horizontal: DS.spaceMD, vertical: DS.spaceXS),
                  child: SwitchListTile.adaptive(
                    contentPadding: EdgeInsets.zero,
                    title: Text(l10n.settingsPlainSummaries, style: TextStyle(color: colors.textPrimary)),
                    subtitle: Text(
                      l10n.settingsPlainSummariesFooter,
                      style: TextStyle(color: colors.textTertiary, fontSize: 12),
                    ),
                    value: state.plainSummaries,
                    onChanged: cubit.setPlainSummaries,
                  ),
                ),
                const SizedBox(height: DS.spaceLG),
                SectionHeader(l10n.settingsIntelligence),
                const _OnDeviceModelSection(),
                const SizedBox(height: DS.spaceLG),
                if (AiApps.supported) ...[
                  SectionHeader(l10n.settingsAiApps),
                  const _AiAppsSection(),
                  const SizedBox(height: DS.spaceLG),
                ],
                SectionHeader(l10n.settingsBackup),
                const _BackupSection(),
                const SizedBox(height: DS.spaceLG),
                SectionHeader(l10n.zakatTitle),
                DSCard(
                  padding: EdgeInsets.zero,
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: DS.spaceMD, vertical: DS.spaceXS),
                    title: Text(l10n.zakatSettingsTitle, style: TextStyle(color: colors.textPrimary)),
                    subtitle: Text(l10n.settingsZakatSubtitle, style: TextStyle(color: colors.textTertiary, fontSize: 12)),
                    trailing: Icon(Icons.chevron_right, color: colors.textTertiary),
                    onTap: () =>
                        Navigator.of(context).push(MaterialPageRoute(settings: const RouteSettings(name: 'ZakatSettings'), builder: (_) => const ZakatSettingsScreen())),
                  ),
                ),
                const SizedBox(height: DS.spaceLG),
                SectionHeader(l10n.navMoney),
                const _MoneySection(),
                const SizedBox(height: DS.spaceLG),
                SectionHeader(l10n.settingsBaseCurrency),
                DSCard(
                  child: ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(l10n.settingsPortfolioCurrency, style: TextStyle(color: colors.textPrimary)),
                    subtitle: Text(
                      l10n.settingsBaseCurrencyFooter,
                      style: TextStyle(color: colors.textTertiary),
                    ),
                    trailing: Text(state.baseCurrency, style: TextStyle(color: colors.textSecondary)),
                    onTap: () async {
                      final selected = await CurrencyPicker.show(
                        context,
                        selected: state.baseCurrency,
                        currencies: context.read<MarketCubit>().state.rates.availableCurrencies,
                      );
                      if (selected != null) await cubit.setBaseCurrency(selected);
                    },
                  ),
                ),
                const SizedBox(height: DS.spaceLG),
                SectionHeader(l10n.inflationCountryTitle),
                DSCard(
                  child: ListTile(
                    key: const ValueKey('settingsInflationCountry'),
                    contentPadding: EdgeInsets.zero,
                    title: Text(
                      _inflationCountryName(state, Localizations.localeOf(context).languageCode) ?? l10n.inflationCountryNotChosen,
                      style: TextStyle(color: colors.textPrimary),
                    ),
                    subtitle: Text(l10n.inflationCountryFooter, style: TextStyle(color: colors.textTertiary)),
                    trailing: Icon(Icons.chevron_right, color: colors.textTertiary),
                    onTap: () async {
                      final choice = await InflationCountryPicker.show(context, selected: state.inflationCountry, baseCurrency: state.baseCurrency);
                      if (choice != null) await cubit.setInflationCountry(choice.code);
                    },
                  ),
                ),
                const SizedBox(height: DS.spaceLG),
                SectionHeader(l10n.settingsDefaultRange),
                DSCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Wrap(
                        spacing: DS.spaceXS,
                        runSpacing: DS.spaceXS,
                        children: [
                          for (final range in ChartRange.defaultSelectable)
                            DSChoiceChip(
                              label: displayLabel(context, range.labelKey),
                              selected: state.preferredChartRange == range,
                              onSelected: (_) => cubit.setPreferredChartRange(range),
                            ),
                        ],
                      ),
                      const SizedBox(height: DS.spaceXS),
                      Text(l10n.settingsDefaultRangeFooter, style: TextStyle(color: colors.textTertiary, fontSize: 12)),
                    ],
                  ),
                ),
                const SizedBox(height: DS.spaceLG),
                SectionHeader(l10n.settingsWidgetRefresh),
                DSCard(
                  child: Column(
                    children: [
                      RadioGroup<WidgetRefreshInterval>(
                        groupValue: state.widgetRefreshInterval,
                        onChanged: (value) {
                          if (value != null) cubit.setWidgetRefreshInterval(value);
                        },
                        child: Column(
                          children: [
                            for (final interval in WidgetRefreshInterval.values)
                              RadioListTile<WidgetRefreshInterval>(
                                contentPadding: EdgeInsets.zero,
                                title: Text(displayLabel(context, interval.labelKey), style: TextStyle(color: colors.textPrimary)),
                                value: interval,
                                activeColor: colors.brand,
                              ),
                          ],
                        ),
                      ),
                      Divider(color: colors.hairline),
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: DS.spaceSM),
                        child: Text(
                          l10n.settingsWidgetRefreshFooter,
                          style: TextStyle(color: colors.textTertiary, fontSize: 12),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: DS.spaceLG),
                SectionHeader(l10n.settingsLanguage),
                DSCard(
                  child: RadioGroup<AppLanguage>(
                    groupValue: state.appLanguage,
                    onChanged: (value) {
                      if (value != null) cubit.setAppLanguage(value);
                    },
                    child: Column(
                      children: [
                        for (final language in AppLanguage.values)
                          RadioListTile<AppLanguage>(
                            contentPadding: EdgeInsets.zero,
                            title: Text(
                              language == AppLanguage.system ? l10n.settingsLanguageSystem : language.nativeName,
                              style: TextStyle(color: colors.textPrimary),
                            ),
                            value: language,
                            activeColor: colors.brand,
                          ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: DS.spaceLG),
                SectionHeader(l10n.settingsHelpGroup),
                const _HelpSection(),
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: DS.spaceLG),
                  child: Column(
                    children: [
                      const _AppVersionLabel(),
                      const SizedBox(height: DS.spaceXS),
                      Text(
                        l10n.settingsDataSource,
                        textAlign: TextAlign.center,
                        style: TextStyle(color: colors.textTertiary, fontSize: 12),
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

/// The name of the country whose inflation is followed, or null when there
/// is none.
String? _inflationCountryName(SettingsState state, String language) {
  final code = state.inflationCountryCode;
  return code == null ? null : InflationCountries.byCode(code)?.name(language);
}

/// "Version 3.1.0 (4)" under Help, read from the installed bundle so it
/// always matches what the stores and TestFlight show.
class _AppVersionLabel extends StatefulWidget {
  const _AppVersionLabel();

  @override
  State<_AppVersionLabel> createState() => _AppVersionLabelState();
}

class _AppVersionLabelState extends State<_AppVersionLabel> {
  late final Future<PackageInfo> _info = PackageInfo.fromPlatform();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;
    return FutureBuilder<PackageInfo>(
      future: _info,
      builder: (context, snapshot) {
        final info = snapshot.data;
        // Keeps the footer's height steady while the platform call runs,
        // and stays blank rather than wrong if it fails.
        return Text(
          info == null ? '' : l10n.settingsVersion(info.version, info.buildNumber),
          textAlign: TextAlign.center,
          style: TextStyle(color: colors.textSecondary, fontSize: 12, fontWeight: FontWeight.w600),
        );
      },
    );
  }
}

/// "Alerts" settings card (spec Phase 5): a "Price alerts" row (count
/// summary, opens [AlertsScreen]), a "Notifications" status row, and a
/// "Deliver alerts on this device" switch.
class _AlertsSection extends StatelessWidget {
  const _AlertsSection();

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<AlertsCubit>();
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;

    return BlocBuilder<AlertsCubit, AlertsState>(
      bloc: cubit,
      builder: (context, state) {
        return DSCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(l10n.settingsAlertsPriceAlerts, style: TextStyle(color: colors.textPrimary)),
                subtitle: Text(
                  l10n.settingsAlertsCount(state.alerts.length),
                  style: TextStyle(color: colors.textTertiary, fontSize: 12),
                ),
                trailing: Icon(Icons.chevron_right, color: colors.textTertiary),
                onTap: () => Navigator.of(context).push(MaterialPageRoute(settings: const RouteSettings(name: 'Alerts'), builder: (_) => const AlertsScreen())),
              ),
              Divider(color: colors.hairline, height: DS.spaceLG),
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(l10n.settingsAlertsNotifications, style: TextStyle(color: colors.textPrimary)),
                trailing: Text(
                  state.notificationsEnabled ? l10n.settingsAlertsNotificationsOn : l10n.settingsAlertsNotificationsOff,
                  style: TextStyle(color: colors.textSecondary),
                ),
              ),
              Divider(color: colors.hairline, height: DS.spaceLG),
              SwitchListTile.adaptive(
                contentPadding: EdgeInsets.zero,
                title: Text(l10n.settingsAlertsDeliverOnDevice, style: TextStyle(color: colors.textPrimary)),
                subtitle: Text(
                  l10n.settingsAlertsDeliverOnDeviceFooter,
                  style: TextStyle(color: colors.textTertiary, fontSize: 12),
                ),
                value: state.deliverAlertsOnThisDevice,
                onChanged: (value) => cubit.setDeliverAlertsOnThisDevice(value),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// "Privacy & security" settings card: a "Hide balances" switch and an "App
/// lock" switch + "Lock after" row (spec Phase 4, Figma "Settings hub ·
/// Privacy & security card"). App lock is only offered when the device
/// actually supports biometrics or a passcode — [AppLockService.isSupported]
/// is resolved once via a [FutureBuilder] and, while it's false, the tile is
/// shown disabled with an explanatory subtitle rather than hidden entirely,
/// so a user on unsupported hardware understands why it's unavailable
/// instead of wondering if the feature is missing.
class _PrivacySecuritySection extends StatefulWidget {
  const _PrivacySecuritySection();

  @override
  State<_PrivacySecuritySection> createState() => _PrivacySecuritySectionState();
}

class _PrivacySecuritySectionState extends State<_PrivacySecuritySection> {
  late final Future<bool> _supported;

  @override
  void initState() {
    super.initState();
    _supported = context.read<SettingsCubit>().appLockService.isSupported;
  }

  /// `local_auth` ships no web or Linux implementation at all — rather than
  /// showing a permanently-disabled tile on platforms that can never
  /// support it, the App lock rows are omitted entirely there (spec Phase 4:
  /// "hide the setting on web/linux"). Other platforms with no biometric
  /// enrollment/passcode instead show the tile disabled with an
  /// explanation, since that's a fixable state the user can act on.
  bool get _appLockPlatformSupported {
    if (kIsWeb) return false;
    return defaultTargetPlatform != TargetPlatform.linux;
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<SettingsCubit>();
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;

    // This widget is placed as a `const` child inside SettingsScreen's own
    // outer BlocBuilder, so Flutter's element diffing can skip rebuilding
    // this whole subtree when the parent rebuilds but the const widget
    // instance is unchanged — its own BlocBuilder subscription is what
    // actually keeps the hide-balances/app-lock switches and the "Lock
    // after" row in sync with SettingsCubit, independent of the parent.
    return BlocBuilder<SettingsCubit, SettingsState>(
      bloc: cubit,
      builder: (context, state) {
        return FutureBuilder<bool>(
          future: _supported,
          builder: (context, snapshot) {
            // Defaults to "supported" while the check is in flight, so the
            // switch doesn't flash disabled-then-enabled on every settings
            // open; it only locks into the disabled state once the check
            // resolves false.
            final lockSupported = snapshot.data ?? true;
            final checkDone = snapshot.connectionState == ConnectionState.done;

            return DSCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SwitchListTile.adaptive(
                    contentPadding: EdgeInsets.zero,
                    title: Text(l10n.settingsHideBalances, style: TextStyle(color: colors.textPrimary)),
                    subtitle:
                        Text(l10n.settingsHideBalancesFooter, style: TextStyle(color: colors.textTertiary, fontSize: 12)),
                    value: state.hideBalances,
                    onChanged: (value) => cubit.setHideBalances(value),
                  ),
                  if (_appLockPlatformSupported) ...[
                    Divider(color: colors.hairline, height: DS.spaceLG),
                    SwitchListTile.adaptive(
                      contentPadding: EdgeInsets.zero,
                      title: Text(l10n.settingsAppLock, style: TextStyle(color: colors.textPrimary)),
                      subtitle: Text(
                        checkDone && !lockSupported ? l10n.settingsAppLockUnavailable : l10n.settingsAppLockFooter,
                        style: TextStyle(color: colors.textTertiary, fontSize: 12),
                      ),
                      value: state.appLockEnabled,
                      onChanged: !checkDone || !lockSupported
                          ? null
                          : (value) async {
                              final enabled = await cubit.setAppLockEnabled(value, reason: l10n.appLockAuthReason);
                              if (!enabled && value && context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(content: Text(l10n.settingsAppLockFailed)),
                                );
                              }
                            },
                    ),
                    if (state.appLockEnabled) ...[
                      Divider(color: colors.hairline, height: DS.spaceLG),
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(l10n.settingsLockAfter, style: TextStyle(color: colors.textPrimary)),
                        trailing: Text(
                          displayLabel(context, state.lockGrace.labelKey),
                          style: TextStyle(color: colors.textSecondary),
                        ),
                        onTap: () => _showLockAfterSheet(context, cubit),
                      ),
                    ],
                  ],
                  Divider(color: colors.hairline, height: DS.spaceLG),
                  SwitchListTile.adaptive(
                    contentPadding: EdgeInsets.zero,
                    title: Text(l10n.settingsShareUsage, style: TextStyle(color: colors.textPrimary)),
                    subtitle:
                        Text(l10n.settingsShareUsageFooter, style: TextStyle(color: colors.textTertiary, fontSize: 12)),
                    value: state.shareUsage,
                    onChanged: (value) => cubit.setShareUsage(value),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Future<void> _showLockAfterSheet(BuildContext context, SettingsCubit cubit) async {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: colors.overlay,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(DS.radiusCard)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: DS.spaceMD),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: DS.spaceMD),
                  child: Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: Text(
                      l10n.settingsLockAfter,
                      style: TextStyle(color: colors.textPrimary, fontWeight: FontWeight.w700, fontSize: 16),
                    ),
                  ),
                ),
                BlocBuilder<SettingsCubit, SettingsState>(
                  bloc: cubit,
                  builder: (context, state) {
                    return RadioGroup<LockGrace>(
                      groupValue: state.lockGrace,
                      onChanged: (value) {
                        if (value == null) return;
                        cubit.setLockGrace(value);
                        Navigator.of(sheetContext).pop();
                      },
                      child: Column(
                        children: [
                          for (final grace in LockGrace.values)
                            RadioListTile<LockGrace>(
                              title: Text(displayLabel(context, grace.labelKey), style: TextStyle(color: colors.textPrimary)),
                              value: grace,
                              activeColor: colors.brand,
                            ),
                        ],
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// "iCloud sync" settings card (spec Phase 7, iOS only — [SettingsScreen]
/// only builds this section on iOS): a "Sync with iCloud" switch plus a
/// status line reflecting [SyncState.cloudSyncStatus]. Turning the switch on
/// merges — never wipes — this device's local data with whatever's already
/// in iCloud (see `SyncCubit.setICloudSyncEnabled`); turning it off just
/// stops listening for changes, it never deletes anything.
class _ICloudSyncSection extends StatelessWidget {
  const _ICloudSyncSection();

  String _statusText(BuildContext context, SyncState state, AppLocalizations l10n) {
    switch (state.cloudSyncStatus) {
      case CloudSyncStatus.disabled:
        return '';
      case CloudSyncStatus.syncing:
        return l10n.settingsICloudSyncStatusSyncing;
      case CloudSyncStatus.notSignedIn:
        return l10n.settingsICloudSyncStatusNotSignedIn;
      case CloudSyncStatus.storageFull:
        return l10n.settingsICloudSyncStatusStorageFull;
      case CloudSyncStatus.needsAttention:
        return l10n.settingsICloudSyncStatusAttention;
      case CloudSyncStatus.upToDate:
        final at = state.lastCloudSyncAt;
        if (at == null) return l10n.settingsICloudSyncStatusSyncing;
        return l10n.settingsICloudSyncStatusUpToDate(DateFormat.Hm(Localizations.localeOf(context).toString()).format(at.toLocal()));
    }
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<SyncCubit>();
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;

    return BlocBuilder<SyncCubit, SyncState>(
      bloc: cubit,
      builder: (context, state) {
        final statusText = _statusText(context, state, l10n);
        final statusColor = state.cloudSyncStatus == CloudSyncStatus.storageFull ||
                state.cloudSyncStatus == CloudSyncStatus.needsAttention ||
                state.cloudSyncStatus == CloudSyncStatus.notSignedIn
            ? colors.down
            : colors.textTertiary;

        return DSCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SwitchListTile.adaptive(
                contentPadding: EdgeInsets.zero,
                title: Text(l10n.settingsICloudSyncSwitch, style: TextStyle(color: colors.textPrimary)),
                subtitle: Text(l10n.settingsICloudSyncFooter, style: TextStyle(color: colors.textTertiary, fontSize: 12)),
                value: state.iCloudSyncEnabled,
                onChanged: (value) => cubit.setICloudSyncEnabled(value),
              ),
              if (state.iCloudSyncEnabled && statusText.isNotEmpty) ...[
                Divider(color: colors.hairline, height: DS.spaceLG),
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: DS.spaceXS),
                  child: Text(statusText, style: TextStyle(color: statusColor, fontSize: 12)),
                ),
              ],
              if (state.iCloudSyncEnabled) const _CloudLogSyncRow(),
            ],
          ),
        );
      },
    );
  }
}

/// The switch for the CloudKit change log sync, under the iCloud switch and
/// shown only where CloudKit can be used (not on web, not in a build without
/// it). It rebuilds on [CloudLogSync]'s own state, so nothing else on the
/// screen does when a round starts or ends.
class _CloudLogSyncRow extends StatelessWidget {
  const _CloudLogSyncRow();

  /// The one line under the switch: what the sync is doing, or why it is not.
  (IconData, String, bool) _status(BuildContext context, CloudLogSyncState state, AppLocalizations l10n) {
    switch (state.phase) {
      case CloudLogPhase.unavailable:
      case CloudLogPhase.off:
        return (Icons.cloud_off_outlined, '', false);
      case CloudLogPhase.syncing:
        return (Icons.sync, l10n.settingsCloudLogSyncStatusSyncing, false);
      case CloudLogPhase.upToDate:
        final at = state.at;
        if (at == null) return (Icons.sync, l10n.settingsCloudLogSyncStatusSyncing, false);
        return (Icons.check_circle_outline, l10n.settingsCloudLogSyncStatusUpToDate(DateFormat.Hm(Localizations.localeOf(context).toString()).format(at.toLocal())), false);
      case CloudLogPhase.waiting:
        return (Icons.hourglass_empty, l10n.settingsCloudLogSyncStatusWaiting, false);
      case CloudLogPhase.problem:
        return switch (state.problem) {
          CloudLogProblem.quota => (Icons.warning_amber_rounded, l10n.settingsCloudLogSyncStatusQuota, true),
          CloudLogProblem.notSignedIn => (Icons.warning_amber_rounded, l10n.settingsCloudLogSyncStatusNotSignedIn, true),
          CloudLogProblem.unavailable => (Icons.warning_amber_rounded, l10n.settingsCloudLogSyncStatusUnavailable, true),
          CloudLogProblem.zoneMissing => (Icons.warning_amber_rounded, l10n.settingsCloudLogSyncStatusZoneMissing, true),
          CloudLogProblem.newerVersion => (Icons.system_update_alt, l10n.settingsCloudLogSyncStatusNewerVersion, true),
          CloudLogProblem.offline => (Icons.cloud_off_outlined, l10n.settingsCloudLogSyncStatusOffline, false),
          CloudLogProblem.other || null => (Icons.warning_amber_rounded, l10n.settingsCloudLogSyncStatusOther, true),
        };
    }
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<CloudLogSync>();
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;

    return BlocBuilder<CloudLogSync, CloudLogSyncState>(
      bloc: cubit,
      builder: (context, state) {
        if (!state.offered) return const SizedBox.shrink();
        final (icon, text, isProblem) = _status(context, state, l10n);
        final color = isProblem ? colors.down : colors.textTertiary;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Divider(color: colors.hairline, height: DS.spaceLG),
            SwitchListTile.adaptive(
              key: const ValueKey('cloudLogSyncSwitch'),
              contentPadding: EdgeInsets.zero,
              secondary: Icon(Icons.science_outlined, color: colors.textTertiary),
              title: Text(l10n.settingsCloudLogSyncSwitch, style: TextStyle(color: colors.textPrimary)),
              subtitle: Text(l10n.settingsCloudLogSyncFooter, style: TextStyle(color: colors.textTertiary, fontSize: 12)),
              value: state.enabled,
              onChanged: (value) => cubit.setEnabled(value),
            ),
            if (text.isNotEmpty)
              Padding(
                key: const ValueKey('cloudLogSyncStatus'),
                padding: const EdgeInsets.symmetric(vertical: DS.spaceXS),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(icon, size: 16, color: color),
                    const SizedBox(width: DS.spaceSM),
                    Expanded(child: Text(text, style: TextStyle(color: color, fontSize: 12))),
                  ],
                ),
              ),
          ],
        );
      },
    );
  }
}

/// What is wrong with the book on this device, one row per kind of problem,
/// each saying what happened and what to do. Shown only while there is one.
class _BookHealthSection extends StatelessWidget {
  final BookHealth health;

  const _BookHealthSection({required this.health});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;
    final rows = [
      if (health.migrationFailed) (const ValueKey('bookHealthMigration'), l10n.bookHealthMigration),
      if (health.newerVersion) (const ValueKey('bookHealthNewerBuild'), l10n.bookHealthNewerBuild),
      if (health.legacyUnreadable) (const ValueKey('bookHealthLegacy'), l10n.bookHealthLegacy),
      if (health.loadFailed) (const ValueKey('bookHealthLoadFailed'), l10n.bookHealthLoadFailed),
    ];
    return DSCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (key, text) in rows)
            Padding(
              key: key,
              padding: const EdgeInsets.symmetric(vertical: DS.spaceXS),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.warning_amber_rounded, size: 18, color: colors.down),
                  const SizedBox(width: DS.spaceSM),
                  Expanded(child: Text(text, style: TextStyle(color: colors.textSecondary, fontSize: 13))),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

/// "Backup & restore" settings row (spec Phase 6): opens [BackupScreen],
/// subtitle shows the last backup's relative date and counts, or "Never
/// backed up".
class _BackupSection extends StatelessWidget {
  const _BackupSection();

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<SyncCubit>();
    final holdings = context.read<HoldingsCubit>();
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;

    return BlocBuilder<SyncCubit, SyncState>(
      bloc: cubit,
      builder: (context, state) {
        // The held count follows the trades and the prices.
        final transactions = context.watch<HoldingsCubit>().state.transactions;
        context.watch<MarketCubit>();
        final lastBackupAt = cubit.backupServiceOrNull?.lastBackupAt;
        final instrumentCount = holdings.heldInstruments.length;
        final subtitle = lastBackupAt == null
            ? l10n.settingsBackupSubtitleNever
            : l10n.settingsBackupSubtitle(
                MaterialLocalizations.of(context).formatMediumDate(lastBackupAt),
                instrumentCount,
                transactions.length,
              );
        return DSCard(
          padding: EdgeInsets.zero,
          child: ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: DS.spaceMD, vertical: DS.spaceXS),
            title: Text(l10n.settingsBackup, style: TextStyle(color: colors.textPrimary)),
            subtitle: Text(subtitle, style: TextStyle(color: colors.textTertiary, fontSize: 12)),
            trailing: Icon(Icons.chevron_right, color: colors.textTertiary),
            onTap: () => Navigator.of(context).push(MaterialPageRoute(settings: const RouteSettings(name: 'Backup'), builder: (_) => const BackupScreen())),
          ),
        );
      },
    );
  }
}

/// "Help" settings card (last group, spec "Settings gets a Help group"):
/// "Replay the tour", "How Qima works" (opens the topic index sheet), and,
/// iOS only, "Add a widget" (opens the Widgets topic). Rows have no leading
/// icon, matching the About/Data source card above it.
class _HelpSection extends StatelessWidget {
  const _HelpSection();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;
    final showAddWidgetRow = widgetsSupportedOnThisPlatform;

    return DSCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(l10n.settingsHelpReplayTour, style: TextStyle(color: colors.textPrimary)),
            subtitle: Text(
              l10n.settingsHelpReplayTourSubtitle,
              style: TextStyle(color: colors.textTertiary, fontSize: 12),
            ),
            trailing: Icon(Icons.chevron_right, color: colors.textTertiary),
            onTap: () => replayTour(context),
          ),
          Divider(color: colors.hairline, height: DS.spaceLG),
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(l10n.settingsHelpRunSetup, style: TextStyle(color: colors.textPrimary)),
            subtitle: Text(
              l10n.settingsHelpRunSetupSubtitle,
              style: TextStyle(color: colors.textTertiary, fontSize: 12),
            ),
            trailing: Icon(Icons.chevron_right, color: colors.textTertiary),
            onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(settings: const RouteSettings(name: 'SetupFlow'), builder: (_) => const SetupFlowScreen(rerun: true))),
          ),
          Divider(color: colors.hairline, height: DS.spaceLG),
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(l10n.settingsHelpHowQimaWorks, style: TextStyle(color: colors.textPrimary)),
            subtitle: Text(
              l10n.settingsHelpHowQimaWorksSubtitle,
              style: TextStyle(color: colors.textTertiary, fontSize: 12),
            ),
            trailing: Icon(Icons.chevron_right, color: colors.textTertiary),
            onTap: () => HelpIndexSheet.show(context),
          ),
          if (showAddWidgetRow) ...[
            Divider(color: colors.hairline, height: DS.spaceLG),
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(l10n.settingsHelpAddWidget, style: TextStyle(color: colors.textPrimary)),
              subtitle: Text(
                l10n.settingsHelpAddWidgetSubtitle,
                style: TextStyle(color: colors.textTertiary, fontSize: 12),
              ),
              trailing: Icon(Icons.chevron_right, color: colors.textTertiary),
              onTap: () => HelpSheet.show(context, topic: HelpTopicId.widgets),
            ),
          ],
        ],
      ),
    );
  }
}

/// Settings · On-device intelligence (v4 phase 6): the switch, and whether
/// the OS's model is ready for the app's language. The switch works either
/// way; with no model, nothing changes.
/// "Let AI apps read Qima" (desktop only): the switch, what it shares, and
/// once it is on, the config to paste into an AI app. See [AiApps].
class _AiAppsSection extends StatefulWidget {
  const _AiAppsSection();

  @override
  State<_AiAppsSection> createState() => _AiAppsSectionState();
}

class _AiAppsSectionState extends State<_AiAppsSection> {
  bool _copied = false;
  Timer? _copiedReset;

  @override
  void dispose() {
    _copiedReset?.cancel();
    super.dispose();
  }

  Future<void> _copy(String text) async {
    await Clipboard.setData(ClipboardData(text: text));
    if (!mounted) return;
    setState(() => _copied = true);
    _copiedReset?.cancel();
    _copiedReset = Timer(const Duration(seconds: 2), () {
      if (mounted) setState(() => _copied = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    final ai = context.read<AiApps>();
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;
    final footnote = TextStyle(color: colors.textTertiary, fontSize: 12, height: 1.35);
    return DSCard(
      padding: const EdgeInsets.symmetric(horizontal: DS.spaceMD, vertical: DS.spaceXS),
      child: ValueListenableBuilder<bool>(
        valueListenable: ai.enabled,
        builder: (context, on, _) => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SwitchListTile.adaptive(
              key: const Key('aiAppsToggle'),
              contentPadding: EdgeInsets.zero,
              title: Text(l10n.aiAppsToggle, style: TextStyle(color: colors.textPrimary)),
              value: on,
              onChanged: ai.setEnabled,
            ),
            Padding(
              padding: const EdgeInsets.only(bottom: DS.spaceSM),
              child: Text(l10n.aiAppsFooter, style: footnote),
            ),
            if (on) ...[
              ValueListenableBuilder<bool>(
                valueListenable: ai.adding,
                builder: (context, adding, _) => SwitchListTile.adaptive(
                  key: const Key('aiAppsAddToggle'),
                  contentPadding: EdgeInsets.zero,
                  title: Text(l10n.aiAppsAddToggle, style: TextStyle(color: colors.textPrimary)),
                  value: adding,
                  onChanged: ai.setAdding,
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(bottom: DS.spaceSM),
                child: Text(l10n.aiAppsAddFooter, style: footnote),
              ),
              ..._setup(ai, l10n, colors, footnote),
            ],
          ],
        ),
      ),
    );
  }

  List<Widget> _setup(AiApps ai, AppLocalizations l10n, QimaColors colors, TextStyle footnote) {
    final helper = AiApps.helperPath();
    if (helper == null) {
      return [Padding(padding: const EdgeInsets.only(bottom: DS.spaceSM), child: Text(l10n.aiAppsNoHelper, style: footnote))];
    }
    return [
      const Divider(height: DS.spaceLG),
      Text(l10n.aiAppsSetupTitle, style: TextStyle(color: colors.textPrimary, fontWeight: FontWeight.w600)),
      const SizedBox(height: DS.spaceXS),
      Text(l10n.aiAppsSetupBody, style: footnote),
      const SizedBox(height: DS.spaceSM),
      FutureBuilder<String?>(
        future: ai.snapshotPath(),
        builder: (context, snap) {
          final path = snap.data;
          if (path == null) return const SizedBox.shrink();
          final config = AiApps.config(helper: helper, snapshot: path);
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Commands and paths read left to right in every language.
              Directionality(
                textDirection: TextDirection.ltr,
                child: Container(
                  padding: const EdgeInsets.all(DS.spaceSM),
                  decoration: BoxDecoration(
                    color: colors.textPrimary.withValues(alpha: 0.05),
                    borderRadius: BorderRadius.circular(DS.radiusTile),
                  ),
                  child: SelectableText(
                    config,
                    key: const Key('aiAppsConfig'),
                    style: TextStyle(fontFamily: 'Menlo', fontFamilyFallback: const ['Consolas', 'monospace'], fontSize: 12, color: colors.textSecondary),
                  ),
                ),
              ),
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: TextButton.icon(
                  onPressed: () => _copy(config),
                  icon: Icon(_copied ? Icons.check : Icons.copy_rounded, size: 16),
                  label: Text(_copied ? l10n.aiAppsCopied : l10n.aiAppsCopy),
                ),
              ),
            ],
          );
        },
      ),
      Padding(padding: const EdgeInsets.only(bottom: DS.spaceSM), child: Text(l10n.aiAppsFreshness, style: footnote)),
    ];
  }
}

class _OnDeviceModelSection extends StatefulWidget {
  const _OnDeviceModelSection();

  @override
  State<_OnDeviceModelSection> createState() => _OnDeviceModelSectionState();
}

class _OnDeviceModelSectionState extends State<_OnDeviceModelSection> {
  Future<ModelStatus>? _status;
  String? _asked;

  /// While the model is getting ready (downloading), it's asked again
  /// every few seconds so the screen shows when it's done.
  Timer? _recheck;
  static const _recheckEvery = Duration(seconds: 5);

  /// On Android the model is Google's ML Kit, which reports its use to
  /// Google, so it isn't touched (not even to ask if it's there) until the
  /// person turns it on.
  static bool get _android => !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  /// On Windows and Linux asking starts the model's download, so it waits
  /// for the switch too.
  static bool get _waitsForSwitch => _android || usesDownloadedModel;

  Future<ModelStatus>? _statusFor(SettingsCubit cubit, String tag) {
    if (_waitsForSwitch && !cubit.state.onDeviceModel) return null;
    if (tag != _asked) {
      _asked = tag;
      _recheck?.cancel();
      final status = _status = cubit.aiAssist.status(tag);
      status.then((value) {
        if (value != ModelStatus.notReady || !mounted || !identical(status, _status)) return;
        _recheck = Timer(_recheckEvery, () {
          if (mounted) setState(() => _asked = null);
        });
      }, onError: (Object _) {});
    }
    return _status;
  }

  @override
  void dispose() {
    _recheck?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<SettingsCubit>();
    final status = _statusFor(cubit, Localizations.localeOf(context).toLanguageTag());
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;
    return DSCard(
      padding: const EdgeInsets.symmetric(horizontal: DS.spaceMD, vertical: DS.spaceXS),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SwitchListTile.adaptive(
            contentPadding: EdgeInsets.zero,
            title: Text(l10n.settingsUseModel, style: TextStyle(color: colors.textPrimary)),
            subtitle: FutureBuilder<ModelStatus>(
              future: status,
              builder: (context, snapshot) {
                final status = snapshot.data;
                if (status == null) return const SizedBox.shrink();
                final text = switch (status) {
                  ModelStatus.ready => l10n.modelReady,
                  ModelStatus.unsupported => l10n.modelUnsupported,
                  ModelStatus.turnedOff => l10n.modelTurnedOff,
                  ModelStatus.notReady => l10n.modelNotReady,
                  ModelStatus.unsupportedLanguage => l10n.modelUnsupportedLanguage,
                };
                return Text(
                  text,
                  style: TextStyle(color: status == ModelStatus.ready ? colors.up : colors.textSecondary, fontSize: 12),
                );
              },
            ),
            value: cubit.state.onDeviceModel,
            onChanged: (on) async {
              await cubit.setOnDeviceModel(on);
              // Asked afresh, not the answer from before it was turned off.
              if (mounted) setState(() => _asked = null);
            },
          ),
          // What the model did for imports since the app opened: a model
          // that only says nothing is off in practice.
          ValueListenableBuilder(
            valueListenable: ModelUsage.counts,
            builder: (context, counts, _) => !cubit.state.onDeviceModel || counts.answered + counts.silent == 0
                ? const SizedBox.shrink()
                : Padding(
                    key: const ValueKey('modelUsage'),
                    padding: const EdgeInsets.only(bottom: DS.spaceXS),
                    child: Text(l10n.modelUsage(counts.answered, counts.silent),
                        style: TextStyle(color: counts.answered == 0 ? colors.down : colors.textSecondary, fontSize: 12)),
                  ),
          ),
          Padding(
            padding: const EdgeInsets.only(bottom: DS.spaceSM),
            child: Text(
              _android
                  ? '${l10n.settingsUseModelFooter} ${l10n.settingsUseModelAndroid}'
                  : usesDownloadedModel
                      ? '${l10n.settingsUseModelFooter} ${l10n.settingsUseModelDownload}'
                      : l10n.settingsUseModelFooter,
              style: TextStyle(color: colors.textTertiary, fontSize: 12, height: 1.35),
            ),
          ),
        ],
      ),
    );
  }
}


/// Money (v5): which features are on, how Home is arranged, categories, and
/// how often to review the values of assets valued by hand.
class _MoneySection extends StatelessWidget {
  const _MoneySection();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;
    final money = context.read<MoneyCubit>();
    final months = context.select<MoneyCubit, int>((c) => c.state.settings.valueReviewMonths);
    Widget tile(String title, String? subtitle, Widget screen) => ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: DS.spaceMD, vertical: DS.space2XS),
          title: Text(title, style: TextStyle(color: colors.textPrimary)),
          subtitle: subtitle == null ? null : Text(subtitle, style: TextStyle(color: colors.textTertiary, fontSize: 12)),
          trailing: Icon(Icons.chevron_right, color: colors.textTertiary),
          onTap: () => Navigator.of(context).push(MaterialPageRoute(settings: RouteSettings(name: '${screen.runtimeType}'), builder: (_) => screen)),
        );
    return DSCard(
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          tile(l10n.featuresTitle, l10n.featuresSubtitle, const FeaturesScreen()),
          tile(l10n.editHome, null, const EditHomeScreen()),
          tile(l10n.categoriesTitle, null, const CategoriesScreen()),
          tile(l10n.inflationTitle, null, const InflationScreen()),
          ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: DS.spaceMD, vertical: DS.space2XS),
            title: Text(l10n.valueReview, style: TextStyle(color: colors.textPrimary)),
            subtitle: Text(l10n.valueReviewHelp, style: TextStyle(color: colors.textTertiary, fontSize: 12)),
            trailing: DropdownButton<int>(
              value: months,
              underline: const SizedBox.shrink(),
              items: [
                DropdownMenuItem(value: 0, child: Text(l10n.valueReviewOff)),
                for (final m in const [3, 6, 12]) DropdownMenuItem(value: m, child: Text(l10n.valueReviewMonths(m))),
              ],
              onChanged: (v) => money.setValueReviewMonths(v ?? months),
            ),
          ),
        ],
      ),
    );
  }
}
