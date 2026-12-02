import 'dart:async';
import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../blocs/app_cubit.dart';
import '../blocs/app_state.dart';
import '../blocs/import_cubit.dart';
import '../blocs/market_cubit.dart';
import '../blocs/money_cubit.dart';
import '../l10n/app_localizations.dart';
import '../models/import_plan.dart';
import '../models/setup_answers.dart';
import '../services/import/bank_messages.dart';
import '../theme/design_system.dart';
import '../theme/qima_colors.dart';
import '../widgets/add_sheet.dart';
import '../widgets/guided_tour.dart';
import 'money/home_screen.dart';
import 'money/import_screens.dart';
import 'money/money_screen.dart';
import 'settings_screen.dart';
import 'watchlist_screen.dart';
import '../services/analytics/usage.dart';

/// The app's home (v5): three tabs, Home, Money and Prices, kept alive in
/// one [IndexedStack] so scroll positions and filters survive switching.
/// Settings is the gear in Home's header on a phone, and the foot of the
/// rail from 600 points wide. The + opens the Add sheet.
///
/// Everything else is pushed on the ROOT navigator and covers this shell,
/// including its bar.
///
/// Owns the single price-refresh loop for the whole home experience, so
/// prices keep refreshing while Home or Money is showing and there is never
/// more than one periodic timer.
class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

/// Width at/above which the shell switches from the floating tab bar to a
/// leading-edge [NavigationRail].
const double _kRailBreakpoint = 600;

class _HomeShellState extends State<HomeShell> with WidgetsBindingObserver {
  int _index = 0;

  /// The Prices tab is in Edit order: no tab bar and no + until Done.
  bool _reordering = false;
  Timer? _timer;
  bool _whatsNewShown = false;

  /// The guided tour's stops while it is running.
  List<TourStop>? _tour;

  final _homeScroll = ScrollController();
  final _moneyScroll = ScrollController();
  final _pricesScroll = ScrollController();

  StreamSubscription<ImportState>? _imports;
  bool _autoAdding = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    // Opens on Money or Prices when setup said that is all Qima is for.
    _index = context.read<AppCubit>().state.setup?.startTab ?? 0;
    _imports = maybeImportCubit(context)?.stream.listen((_) => _autoAddMessages());
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _onForeground();
      _maybeShowWhatsNew(context.read<MoneyCubit>().state);
      _maybeStartTour(context.read<AppCubit>().state);
      // The "Bank messages to check" notification opens the review.
      unawaited(BankMessages.listenForOpen(
        () {
          if (mounted && !ImportReviewScreen.showing) unawaited(ImportReviewScreen.open(context));
        },
        onNew: () {
          if (mounted) unawaited(maybeImportCubit(context)?.checkInbox());
        },
      ));
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final l10n = AppLocalizations.of(context)!;
    unawaited(BankMessages.setNotificationText(title: l10n.bankMessagesNotifyTitle, body: l10n.bankMessagesNotifyBody));
  }

  /// With "Add the ones Qima is sure of" on, bank messages that name their
  /// account and need no checking are added as soon as they're read, with
  /// Undo; the rest wait in review.
  Future<void> _autoAddMessages() async {
    final money = context.read<MoneyCubit>();
    final importer = maybeImportCubit(context);
    if (_autoAdding || importer == null || !money.state.loaded || !money.state.settings.autoAddMessages || ImportReviewScreen.showing) return;
    final ready = [
      for (final i in importer.state.items)
        if (i.file.message && i.status == ImportStatus.read && i.settled.isEmpty && !importer.reviewOnly(i.id))
          (id: i.id, message: true, sender: i.file.sender, rows: i.rows, facts: i.facts, hash: i.hash),
    ];
    if (ready.isEmpty) return;
    _autoAdding = true;
    try {
      final settings = money.state.settings;
      final sure = ImportPlanner.sureMessages(
        files: [for (final f in ready) (id: f.id, message: f.message, sender: f.sender, rows: f.rows, facts: f.facts)],
        accounts: money.state.balanceAccounts,
        book: money.state.book,
        builder: money.builder,
        senders: settings.messageSenders,
        rules: settings.categoryRules,
        learned: settings.merchantRules,
      );
      if (sure.isEmpty) return;
      final ids = {for (final s in sure) s.fileId};
      final entries = [for (final s in sure) s.entry];
      final hashes = [for (final f in ready) if (ids.contains(f.id)) ?f.hash];
      await money.importEntries(entries, fileHashes: hashes);
      // The messages stay in the inbox until Undo can no longer bring them
      // back; Undo puts them in review instead.
      importer.hold(ids);
      if (!mounted) {
        await importer.remove(ids);
        return;
      }
      final l10n = AppLocalizations.of(context)!;
      final closed = ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(
            content: Text(l10n.bankMessagesAutoAdded(entries.length)),
            persist: false,
            duration: const Duration(seconds: 6),
            action: SnackBarAction(label: l10n.commonUndo, onPressed: () {}),
          ))
          .closed;
      unawaited(closed.then((reason) async {
        try {
          if (reason == SnackBarClosedReason.action) {
            await money.undoImport([for (final e in entries) e.id], fileHashes: hashes);
            importer.release(ids);
          } else {
            await importer.remove(ids);
          }
        } catch (e) {
          // The files stay in the inbox; the next start sorts them out.
          debugPrint('Auto-add undo: $e');
        }
      }));
    } on BookRejected catch (e) {
      debugPrint('Auto-add: ${e.issues.map((i) => i.detail).join('; ')}');
    } finally {
      _autoAdding = false;
    }
  }

  @override
  void dispose() {
    unawaited(_imports?.cancel());
    WidgetsBinding.instance.removeObserver(this);
    _timer?.cancel();
    _homeScroll.dispose();
    _moneyScroll.dispose();
    _pricesScroll.dispose();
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
    final cubit = context.read<MarketCubit>();
    cubit.refreshIfStale();
    // Anything shared to Qima while it was in the background, and on
    // Android any bank message the receiver missed.
    final importer = maybeImportCubit(context);
    unawaited(() async {
      await BankMessages.catchUp();
      await importer?.checkInbox();
    }());
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 60), (_) => cubit.refreshAll(silent: true));
  }

  /// O.3, once: after the update (or the first run), what changed and which
  /// parts of Money to use.
  void _maybeShowWhatsNew(MoneyState money) {
    if (_whatsNewShown || !money.loaded || money.settings.seenWhatsNew || !mounted) return;
    _whatsNewShown = true;
    showWhatsNew(context);
  }

  /// Starts the guided tour when one was asked for (from setup, Help or
  /// Settings). It always starts on Home, over the shell itself.
  void _maybeStartTour(AppState app) {
    if (!app.tourRequested || !mounted) return;
    context.read<AppCubit>().tourStarted();
    setState(() => _tour = (app.setup ?? const SetupAnswers()).tourStops);
  }

  void _endTour() => setState(() {
        _tour = null;
        _index = 0;
      });

  ScrollController _controllerFor(int index) => switch (index) {
        0 => _homeScroll,
        1 => _moneyScroll,
        _ => _pricesScroll,
      };

  void _selectTab(int index) {
    if (index == _index) {
      // Tapping the selected tab scrolls it to the top.
      final controller = _controllerFor(index);
      if (controller.hasClients) {
        controller.animateTo(0, duration: const Duration(milliseconds: 250), curve: Curves.easeOut);
      }
      return;
    }
    setState(() => _index = index);
    Usage.screen(const ['Home', 'Money', 'Prices'][index.clamp(0, 2)]);
  }

  void _openSettings() {
    Navigator.of(context).push(MaterialPageRoute<void>(settings: const RouteSettings(name: 'Settings'), builder: (_) => const SettingsScreen()));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final destinations = [
      NavigationDestination(icon: const Icon(Icons.home_outlined), selectedIcon: const Icon(Icons.home), label: l10n.navHome),
      NavigationDestination(icon: const Icon(Icons.account_balance_wallet_outlined), selectedIcon: const Icon(Icons.account_balance_wallet), label: l10n.navMoney),
      NavigationDestination(icon: const Icon(Icons.show_chart_outlined), selectedIcon: const Icon(Icons.show_chart), label: l10n.navPrices),
    ];

    // [phone]: Settings opens from Home's header instead of the rail.
    Widget tabs({required bool phone}) => IndexedStack(
          index: _index,
          children: [
            HomeScreen(scrollController: _homeScroll, onOpenSettings: phone ? _openSettings : null),
            MoneyScreen(scrollController: _moneyScroll),
            WatchlistScreen(
              manageRefreshLifecycle: false,
              asPrices: true,
              scrollController: _pricesScroll,
              onEditingOrderChanged: (on) => setState(() => _reordering = on),
            ),
          ],
        );

    final tour = _tour;
    return MultiBlocListener(
      listeners: [
        BlocListener<MoneyCubit, MoneyState>(
          listenWhen: (a, b) => a.loaded != b.loaded,
          listener: (context, money) => _maybeShowWhatsNew(money),
        ),
        BlocListener<AppCubit, AppState>(
          listenWhen: (a, b) => !a.tourRequested && b.tourRequested,
          listener: (context, app) => _maybeStartTour(app),
        ),
      ],
      child: PopScope(
        canPop: _index == 0 && tour == null,
        onPopInvokedWithResult: (didPop, _) {
          if (didPop) return;
          // Android back ends the tour first. From Money or Prices it goes
          // to Home; in Edit order it only closes Edit order (the Prices
          // tab handles that).
          if (tour != null) {
            _endTour();
          } else if (!_reordering) {
            setState(() => _index = 0);
          }
        },
        child: Stack(
          children: [
            LayoutBuilder(
          builder: (context, constraints) {
            final useRail = constraints.maxWidth >= _kRailBreakpoint;
            if (!useRail) {
              return Scaffold(
                extendBody: true,
                body: tabs(phone: true),
                floatingActionButton: _reordering ? null : KeyedSubtree(key: TourTargets.add, child: const AddButton()),
                floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
                bottomNavigationBar: _reordering ? null : _FloatingTabBar(destinations: destinations, selectedIndex: _index, onSelected: _selectTab),
              );
            }

            // The rail lands on the reading-direction-leading edge, so it
            // flips to the right under RTL with no extra handling.
            return Scaffold(
              body: Row(
                children: [
                  NavigationRail(
                    key: TourTargets.tabs,
                    selectedIndex: _index,
                    onDestinationSelected: _selectTab,
                    labelType: NavigationRailLabelType.all,
                    leading: Padding(padding: const EdgeInsets.only(bottom: 8), child: KeyedSubtree(key: TourTargets.add, child: const AddButton())),
                    trailing: Expanded(
                      child: Align(
                        alignment: Alignment.bottomCenter,
                        child: Padding(
                          padding: const EdgeInsets.only(bottom: 16),
                          child: IconButton(icon: const Icon(Icons.settings_outlined), tooltip: l10n.settingsTitle, onPressed: _openSettings),
                        ),
                      ),
                    ),
                    destinations: [
                      for (final d in destinations) NavigationRailDestination(icon: d.icon, selectedIcon: d.selectedIcon, label: Text(d.label)),
                    ],
                  ),
                  const VerticalDivider(width: 1, thickness: 1),
                  Expanded(child: tabs(phone: false)),
                ],
              ),
            );
          },
            ),
            if (tour != null)
              Positioned.fill(
                child: GuidedTourOverlay(stops: tour, onSelectTab: (i) => setState(() => _index = i), onDone: _endTour),
              ),
          ],
        ),
      ),
    );
  }
}

/// The phone tab bar: a rounded bar inset 16 points from the sides and
/// lifted above the home indicator, translucent with a blur, the current
/// tab marked by a tinted pill. Lists scroll under it.
class _FloatingTabBar extends StatelessWidget {
  final List<NavigationDestination> destinations;
  final int selectedIndex;
  final ValueChanged<int> onSelected;

  const _FloatingTabBar({required this.destinations, required this.selectedIndex, required this.onSelected});

  @override
  Widget build(BuildContext context) {
    final theme = NavigationBarTheme.of(context);
    final colors = context.colors;
    return SafeArea(
      minimum: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(DS.radiusPill),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
          child: Container(
            // What the guided tour lights: the bar itself, not its margins.
            key: TourTargets.tabs,
            height: 64,
            decoration: BoxDecoration(
              color: (theme.backgroundColor ?? colors.surfaceTop).withValues(alpha: 0.82),
              borderRadius: BorderRadius.circular(DS.radiusPill),
              border: Border.all(color: colors.hairline),
            ),
            padding: const EdgeInsets.all(6),
            child: Row(
              children: [
                for (final (i, d) in destinations.indexed)
                  Expanded(
                    child: Semantics(
                      button: true,
                      selected: i == selectedIndex,
                      label: d.label,
                      excludeSemantics: true,
                      child: InkWell(
                        borderRadius: BorderRadius.circular(DS.radiusPill),
                        onTap: () => onSelected(i),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 180),
                          decoration: BoxDecoration(
                            color: i == selectedIndex ? colors.brand.withValues(alpha: 0.16) : Colors.transparent,
                            borderRadius: BorderRadius.circular(DS.radiusPill),
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              IconTheme(
                                data: theme.iconTheme?.resolve({if (i == selectedIndex) WidgetState.selected}) ?? const IconThemeData(),
                                child: i == selectedIndex ? (d.selectedIcon ?? d.icon) : d.icon,
                              ),
                              const SizedBox(height: 2),
                              Text(d.label, maxLines: 1, overflow: TextOverflow.ellipsis, style: theme.labelTextStyle?.resolve({if (i == selectedIndex) WidgetState.selected})),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
