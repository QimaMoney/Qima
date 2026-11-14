import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'blocs/app_cubit.dart';
import 'blocs/app_state.dart';
import 'blocs/import_cubit.dart';
import 'blocs/money_cubit.dart';
import 'l10n/app_localizations.dart';
import 'models/watch_card.dart';
import 'screens/backup_screen.dart';
import 'screens/home_shell.dart';
import 'screens/instrument_detail_screen.dart';
import 'screens/onboarding_tour_screen.dart';
import 'screens/watch_watchlist_screen.dart';
import 'screens/zakat_screen.dart';
import 'services/ai_apps.dart';
import 'services/import/import_inbox.dart';
import 'services/import/statement_files.dart';
import 'services/backup/backup_reminder_notifier.dart';
import 'services/notification_service.dart';
import 'models/money_settings.dart';
import 'services/budget_alerts.dart';
import 'theme/money_labels.dart';
import 'services/planned_reminders.dart';
import 'screens/money/more_money_screens.dart';
import 'services/preferences.dart';
import 'services/zakat_reminder_notifier.dart';
import 'theme/app_theme.dart';
import 'widgets/lock_gate.dart';

/// Wear OS screens are typically 192-227dp square/round; a normal phone's
/// shortest side is comfortably larger than this, so a simple threshold is
/// enough to distinguish a watch form factor without any Wear-specific
/// package or platform channel.
const double _kWatchShortestSideThreshold = 250;

bool isWatchFormFactor(BuildContext context) =>
    MediaQuery.of(context).size.shortestSide < _kWatchShortestSideThreshold;

void main() {
  // `cryptography_flutter`'s plugin auto-registers with `package:cryptography`
  // (used by the Phase 6 backup encryption) as soon as it's a dependency —
  // no explicit enable call needed — routing AES-GCM/PBKDF2 through native OS
  // APIs on Android/iOS/macOS, which are dramatically faster than the
  // pure-Dart fallback. See `BackupCrypto`/`backup_crypto.dart`.
  LicenseRegistry.addLicense(_bundledFontLicenses);
  runApp(const QimaApp());
}

/// Surfaces the bundled fonts' licenses on the system licenses page, as the
/// SIL OFL requires the license to travel with the font.
Stream<LicenseEntry> _bundledFontLicenses() async* {
  yield LicenseEntryWithLineBreaks(
    const ['Almarai'],
    await rootBundle.loadString('assets/fonts/almarai/OFL.txt'),
  );
  yield LicenseEntryWithLineBreaks(
    const ['Riyal'],
    await rootBundle.loadString('assets/fonts/riyal/LICENSE'),
  );
}

class QimaApp extends StatefulWidget {
  const QimaApp({super.key});

  @override
  State<QimaApp> createState() => _QimaAppState();
}

class _QimaAppState extends State<QimaApp> {
  /// Lets notification-tap navigation reach the `Navigator` without a
  /// `BuildContext` from inside the tap-payload stream listener (spec Phase
  /// 5 "notification-tap navigation"). Pushing through this key still lands
  /// inside `MaterialApp`'s navigator, so `LockGate` — which wraps
  /// `builder`'s output ABOVE this navigator — still visually gates the
  /// pushed screen behind the lock screen/privacy cover until unlocked; nothing
  /// here bypasses it.
  final GlobalKey<NavigatorState> _navigatorKey = GlobalKey<NavigatorState>();
  late final AppCubit _cubit;
  late final MoneyCubit _money;
  late final ImportCubit _import;
  late final AiApps _aiApps;
  StreamSubscription<String>? _tapSubscription;

  @override
  void initState() {
    super.initState();
    _cubit = AppCubit();
    _money = MoneyCubit(
      store: _cubit.bookStore,
      baseCurrency: () => _cubit.state.baseCurrency,
      rates: () => _cubit.state.rates,
    );
    _import = ImportCubit(
      inbox: createImportInbox(),
      recognition: _cubit.textRecognition,
      wasImported: _money.wasImported,
      assist: () => _cubit.assist,
      shapes: () => _money.state.settings.messageShapes,
      languages: () => StatementFiles.languagesFor(
          _cubit.state.appLanguage.localeIdentifier ?? WidgetsBinding.instance.platformDispatcher.locale.languageCode),
    );
    _aiApps = AiApps(app: _cubit, money: _money);
    _cubit.onBookChanged = (key) => key == null ? _money.load() : _money.adoptCloudChanges(key);
    _tapSubscription = notificationTapPayloads.stream.listen(_handleNotificationTap);
    // The money ledger loads after init, once the cloud backend is settled
    // (see AppCubit.init), so a fresh device never seeds over synced data.
    _cubit.init().then((_) async {
      await _money.load();
      _aiApps.start();
      // Files shared to Qima while it was closed.
      unawaited(_import.checkInbox());
      await _consumeColdLaunchPayload();
    });
  }

  @override
  void dispose() {
    _tapSubscription?.cancel();
    unawaited(_cubit.disposeCloudSync());
    unawaited(_money.close());
    unawaited(_import.close());
    unawaited(_aiApps.dispose());
    super.dispose();
  }

  Future<void> _consumeColdLaunchPayload() async {
    final payload = await _cubit.notificationService.consumeLaunchPayload();
    if (payload != null) _handleNotificationTap(payload);
  }

  /// Posts the budget alerts the month now calls for and reschedules the
  /// daily summary, when the budget feature is on.
  Future<void> _budgetAlerts(MoneyState money, AppLocalizations l10n) async {
    final settings = money.settings;
    final app = _cubit.state;
    final alerts = BudgetAlerts(notifications: _cubit.notificationService, preferences: _cubit.preferences);
    final on = settings.has(MoneyFeature.budget) && settings.budgets.isNotEmpty;
    final ccy = app.baseCurrency;
    String amount(double v) => moneyText(v, ccy, hidden: false);
    final now = DateTime.now();
    if (on && settings.budgetAlerts) {
      await alerts.check(
        _money.monthAnalysis(now, currency: ccy, rates: app.rates),
        today: now,
        categoryName: (id) {
          final c = money.book.accounts[id];
          return c == null ? id : l10n.accountName(c);
        },
        money: amount,
        l10n: l10n,
        hideAmounts: app.hideBalances,
      );
    }
    await alerts.scheduleDigest(
      on ? settings.budgetDigestAt : null,
      now: now,
      analysisFor: (day) => _money.monthAnalysis(day, currency: ccy, rates: app.rates),
      money: amount,
      l10n: l10n,
      hideAmounts: app.hideBalances,
    );
  }

  /// [payload] is either a `WatchCard.id` (a price alert notification, set
  /// in `RefreshPipeline._notify`), [backupReminderNotificationPayload]
  /// (the Phase 6 backup-reminder notification, set in
  /// `BackupReminderNotifier`) or [zakatReminderNotificationPayload] (the
  /// hawl reminder, set in `ZakatReminderNotifier`). Waits for the cubit to
  /// finish initializing (a cold start's tap can arrive before `init()` has
  /// loaded the watchlist) and silently does nothing if a referenced card
  /// was since removed.
  void _handleNotificationTap(String payload) {
    unawaited(() async {
      while (!_cubit.state.initialized) {
        await Future<void>.delayed(const Duration(milliseconds: 50));
      }
      final navigator = _navigatorKey.currentState;
      if (navigator == null) return;

      if (payload == backupReminderNotificationPayload) {
        navigator.push(MaterialPageRoute(builder: (_) => const BackupScreen()));
        return;
      }
      if (payload == plannedReminderPayload) {
        navigator.push(MaterialPageRoute(builder: (_) => const RecurringScreen()));
        return;
      }
      if (payload == budgetAlertPayload) {
        navigator.push(MaterialPageRoute(builder: (_) => const BudgetScreen()));
        return;
      }
      if (payload == zakatReminderNotificationPayload) {
        navigator.push(MaterialPageRoute(builder: (_) => const ZakatScreen()));
        return;
      }

      WatchCard? card;
      for (final c in _cubit.state.cards) {
        if (c.id == payload) {
          card = c;
          break;
        }
      }
      if (card == null) return;
      navigator.push(MaterialPageRoute(builder: (_) => InstrumentDetailScreen(card: card!)));
    }());
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        RepositoryProvider<AiApps>.value(value: _aiApps),
        BlocProvider<AppCubit>.value(value: _cubit),
        BlocProvider<MoneyCubit>.value(value: _money),
        BlocProvider<ImportCubit>.value(value: _import),
      ],
      child: BlocBuilder<AppCubit, AppState>(
        buildWhen: (previous, current) =>
            previous.appLanguage != current.appLanguage || previous.appearance != current.appearance,
        builder: (context, state) {
          return MaterialApp(
            navigatorKey: _navigatorKey,
            onGenerateTitle: (context) => AppLocalizations.of(context)?.appTitle ?? 'Qima',
            debugShowCheckedModeBanner: false,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            locale: state.appLanguage == AppLanguage.system
                ? null
                : Locale(state.appLanguage.localeIdentifier!),
            theme: buildTheme(Brightness.light),
            darkTheme: buildTheme(Brightness.dark),
            themeMode: state.appearance.themeMode,
            // The theme depends on the resolved locale for its font (see
            // `buildTheme`), which is only known here.
            builder: (context, child) {
              final brightness = Theme.of(context).brightness;
              // Screens without an app bar (onboarding, the lock screen)
              // still get status-bar icons that suit the palette.
              final content = AnnotatedRegion<SystemUiOverlayStyle>(
                value: overlayStyleFor(brightness),
                child: Theme(
                  data: buildTheme(brightness, locale: Localizations.localeOf(context)),
                  child: child!,
                ),
              );
              // LockGate sits above the app's screens but below the root
              // ScaffoldMessenger/Navigator that `MaterialApp` itself
              // supplies around `builder`'s output, so in-app snackbars
              // triggered right after unlocking still surface normally.
              // Planned payment reminders follow the plans, in the language
              // the app shows.
              return MultiBlocListener(
                listeners: [
                  BlocListener<MoneyCubit, MoneyState>(
                    listenWhen: (previous, current) => previous.recurring != current.recurring,
                    listener: (context, money) {
                      final l10n = AppLocalizations.of(context);
                      if (l10n == null || !_cubit.state.initialized) return;
                      unawaited(PlannedReminders(notifications: _cubit.notificationService, preferences: _cubit.preferences).sync(money.recurring, l10n));
                    },
                  ),
                  // Budget alerts and the daily summary follow the book.
                  BlocListener<MoneyCubit, MoneyState>(
                    listenWhen: (previous, current) => current.loaded && (previous.entries != current.entries || previous.settings != current.settings),
                    listener: (context, money) {
                      final l10n = AppLocalizations.of(context);
                      if (l10n == null || !_cubit.state.initialized) return;
                      unawaited(_budgetAlerts(money, l10n));
                    },
                  ),
                  // Summaries already scheduled drop their amounts when
                  // balances are hidden.
                  BlocListener<AppCubit, AppState>(
                    listenWhen: (previous, current) => previous.hideBalances != current.hideBalances,
                    listener: (context, app) {
                      final l10n = AppLocalizations.of(context);
                      if (l10n == null || !app.initialized || !_money.state.loaded) return;
                      unawaited(_budgetAlerts(_money.state, l10n));
                    },
                  ),
                ],
                child: LockGate(child: content),
              );
            },
            home: const _AppHome(),
          );
        },
      ),
    );
  }
}

/// Decides what the app's first screen is once [AppCubit.init] resolves
/// (spec "Onboarding tour": "Shown once, on first launch, before the home
/// shell"): the onboarding tour when [AppState.shouldShowOnboarding] is
/// true, the home shell otherwise. Stays on a blank loading surface (same
/// as every screen's own `!state.initialized` guard) until init resolves,
/// so this never flashes the shell before deciding.
class _AppHome extends StatelessWidget {
  const _AppHome();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AppCubit, AppState>(
      buildWhen: (previous, current) =>
          previous.initialized != current.initialized || previous.shouldShowOnboarding != current.shouldShowOnboarding,
      builder: (context, state) {
        if (!state.initialized) {
          return const Scaffold(body: Center(child: CircularProgressIndicator()));
        }
        if (state.shouldShowOnboarding) {
          return OnboardingTourScreen(
            onFinished: () {
              Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => const _Home()));
            },
          );
        }
        return const _Home();
      },
    );
  }
}

/// The actual home destination once onboarding is out of the way — watch
/// form factors get their own minimal screen, everything else gets
/// [HomeShell].
class _Home extends StatelessWidget {
  const _Home();

  @override
  Widget build(BuildContext context) {
    return isWatchFormFactor(context) ? const WatchWatchlistScreen() : const HomeShell();
  }
}
