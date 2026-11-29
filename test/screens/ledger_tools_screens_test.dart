import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:qima/blocs/app_blocs.dart';
import 'package:qima/blocs/money_cubit.dart';
import 'package:qima/l10n/app_localizations.dart';
import 'package:qima/models/book_account.dart';
import 'package:qima/models/book_entry.dart';
import 'package:qima/models/categorizer.dart';
import 'package:qima/models/fx_history.dart';
import 'package:qima/models/asset.dart';
import 'package:qima/models/merchant_rule.dart';
import 'package:qima/models/minor_units.dart';
import 'package:qima/models/money.dart';
import 'package:qima/models/quote.dart';
import 'package:qima/screens/money/categorize_screen.dart';
import 'package:qima/screens/money/entry_detail_screen.dart';
import 'package:qima/screens/money/reconcile_screen.dart';
import 'package:qima/screens/money/more_money_screens.dart';
import 'package:qima/screens/money/accounts_screens.dart';
import 'package:qima/models/reconciliation.dart';
import 'package:qima/screens/money/rules_screens.dart';
import 'package:qima/services/local_file_store.dart';
import 'package:qima/services/price_repository.dart';
import 'package:qima/services/quote_provider.dart';
import 'package:qima/theme/app_theme.dart';
import 'package:qima/theme/money_labels.dart';
import 'package:qima/widgets/help_button.dart';
import '../helpers/app_blocs.dart';

class _OfflineRepository extends PriceRepository {
  @override
  Future<Listing> probeListing(Instrument instrument) async => const Listing(canonicalUSD: 100);
  @override
  Future<QuoteSeries> refresh(Instrument instrument, {DateTime? now}) async => QuoteSeries.empty(instrument.id);
  @override
  Future<Map<String, QuoteSeries>> refreshAll(List<Instrument> instruments, {DateTime? now}) async => {};
  @override
  Future<FXHistory> backfillFXHistory(List<String> currencies, {bool force = false, DateTime? now}) async => FXHistory.empty;
  @override
  Future<Map<String, QuoteSeries>> backfillInstruments(List<Instrument> instruments, FXHistory fxHistory, {bool force = false, DateTime? now}) async => {};
}

int sar(num major) => MinorUnits.fromMajor(major, 'SAR');

BookAccount acct(String id, String name, AccountType type, {AccountSide side = AccountSide.own}) =>
    BookAccount(id: id, name: name, side: side, type: type, currency: 'SAR');

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory dir;
  late AppBlocs app;
  late MoneyCubit money;
  final rates = FXRates(base: 'SAR', rates: const {'SAR': 1, 'USD': 0.2667}, updatedAt: DateTime(2026, 11, 7));
  late AppLocalizations l10n;

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('qima_ledger_tools_screens');
    LocalFileStore.overrideDirectoryForTesting(dir);
    app = AppBlocs(repository: _OfflineRepository());
    app.seed(initialized: true, rates: rates, fxHistory: FXHistory.empty, baseCurrency: 'SAR');
    money = MoneyCubit(store: app.sync.bookStore, baseCurrency: () => 'SAR', rates: () => app.market.state.rates);
    l10n = await AppLocalizations.delegate.load(const Locale('en'));
  });

  tearDown(() async {
    await money.close();
    await app.close();
    if (await dir.exists()) await dir.delete(recursive: true);
  });

  Widget wrap(Widget screen, [Locale locale = const Locale('en')]) => MultiBlocProvider(
        providers: [
          ...app.providers,
          BlocProvider<MoneyCubit>.value(value: money),
        ],
        child: MaterialApp(
          locale: locale,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          theme: buildTheme(Brightness.light),
          home: screen,
        ),
      );

  void size(WidgetTester tester, Size s) {
    tester.view.physicalSize = s;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  }

  /// Lets saves started by a tap finish between frames.
  Future<void> settle(WidgetTester tester, bool Function() done) async {
    for (var i = 0; i < 60 && !done(); i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
      await tester.pump();
    }
    await tester.pumpAndSettle();
  }

  late BookEntry onsa1, onsa2;

  Future<void> seed() async {
    await money.load();
    await money.markWhatsNewSeen();
    final bank = acct('bank', 'Current account', AccountType.debit);
    await money.addAccount(bank, opening: sar(5000), openedOn: DateTime(2026, 10, 1));
    final other = money.state.book.accounts['category.other']!;
    onsa1 = money.builder.spend(bank, other, sar(84.5), DateTime(2026, 11, 3), merchant: 'ONSA BOUR LIMITED COMPANY').copyWith(rawMerchant: 'ONSA BOUR LIMITED COMPANY · POS 0091');
    onsa2 = money.builder.spend(bank, other, sar(40), DateTime(2026, 11, 9), merchant: 'ONSA BOUR LIMITED COMPANY').copyWith(rawMerchant: 'ONSA BOUR LIMITED COMPANY · POS 0092');
    await money.saveEntry(onsa1);
    await money.saveEntry(onsa2);
  }

  testWidgets('renaming a transaction offers Always do this, which previews and changes the others', (tester) async {
    await tester.runAsync(seed);
    size(tester, const Size(390, 1600));
    await tester.pumpWidget(wrap(EntryDetailScreen(entryId: onsa1.id)));
    await tester.pumpAndSettle();
    expect(find.byType(HelpButton), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('entryRename')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const ValueKey('entryRenameField')), 'Byzade restaurant');
    await tester.tap(find.text(l10n.holdingsSave));
    await settle(tester, () => money.state.entries.any((e) => e.merchant == 'Byzade restaurant'));

    // The bank's text stays next to the new name.
    expect(find.byKey(const ValueKey('entryOriginal')), findsOneWidget);
    expect(find.text(l10n.entryOriginal('ONSA BOUR LIMITED COMPANY · POS 0091')), findsOneWidget);
    expect(find.text(l10n.ruleOffer), findsOneWidget);

    await tester.tap(find.text(l10n.ruleAlwaysDoThis));
    await tester.pumpAndSettle();
    // Prefilled from the change: the merchant's name words and the new name.
    expect(find.widgetWithText(TextField, 'onsa bour'), findsOneWidget);
    expect(find.widgetWithText(TextField, 'Byzade restaurant'), findsOneWidget);
    expect(find.text(l10n.ruleMatchesExisting(2)), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('ruleSave')));
    await settle(tester, () => find.byType(RulePreviewScreen).evaluate().isNotEmpty);
    expect(money.state.settings.merchantRules.single.displayName, 'Byzade restaurant');
    // Only the other transaction still needs the change.
    expect(find.byKey(ValueKey('rulePreview-${onsa2.id}')), findsOneWidget);
    expect(find.text(l10n.rulePreviewApply(1)), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('rulePreviewApply')));
    await settle(tester, () => money.state.entries.where((e) => e.merchant == 'Byzade restaurant').length == 2);
    final other = money.state.entries.firstWhere((e) => e.id == onsa2.id);
    expect(other.merchant, 'Byzade restaurant');
    expect(other.rawMerchant, 'ONSA BOUR LIMITED COMPANY · POS 0092');
    expect(tester.takeException(), isNull);
  });

  testWidgets('a rule can be made from the Rules screen with a category and the business flag', (tester) async {
    await tester.runAsync(seed);
    size(tester, const Size(390, 1600));
    await tester.pumpWidget(wrap(const RulesScreen()));
    await tester.pumpAndSettle();
    expect(find.text(l10n.rulesEmpty), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('ruleAdd')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const ValueKey('rulePattern')), 'أنسة بور');
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('ruleCategory')));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.catDining).last);
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.entryBusiness));
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('ruleSave')));
    await settle(tester, () => find.byType(RuleEditorScreen).evaluate().isEmpty);
    final r = money.state.settings.merchantRules.single;
    expect(r.field, RuleField.merchant);
    expect(r.categoryId, 'category.dining');
    expect(r.business, isTrue);
    // Arabic: nothing in this book is written that way.
    expect(find.byType(RulesScreen), findsOneWidget);
    expect(find.textContaining('أنسة بور'), findsOneWidget);
    expect(Categorizer.categoryOf(money.state.entries.firstWhere((e) => e.id == onsa1.id), money.state.book)!.id, 'category.other');
  });

  testWidgets('a balance from the bank is checked, explained by a pending hold, and confirmed', (tester) async {
    await tester.runAsync(seed);
    final bank = money.state.book.accounts['bank']!;
    final hold = money.builder.spend(bank, money.state.book.accounts['category.dining']!, sar(60), DateTime.now(), merchant: 'Cafe hold', status: EntryStatus.pending);
    await tester.runAsync(() => money.saveEntry(hold));
    size(tester, const Size(390, 1600));
    await tester.pumpWidget(wrap(const ReconcileScreen(accountId: 'bank')));
    await tester.pumpAndSettle();
    expect(find.byType(HelpButton), findsOneWidget);
    expect(find.text(l10n.reconcileEmpty), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('reconcileAdd')));
    await tester.pumpAndSettle();
    // Book: 5000 − 84.50 − 40 − 60 pending = 4815.50; the bank leaves the hold out.
    await tester.enterText(find.byKey(const ValueKey('reconcileAmount')), '4875.50');
    await tester.tap(find.byKey(const ValueKey('reconcileSource-screenshot')));
    await tester.tap(find.byKey(const ValueKey('reconcileSave')));
    await settle(tester, () => money.state.snapshots.isNotEmpty);

    final s = money.state.snapshots.single;
    expect(s.amount, sar(4875.5));
    expect(s.source, SnapshotSource.screenshot);
    expect(find.byKey(ValueKey('reconcileItem-${hold.id}')), findsOneWidget);
    expect(find.text(l10n.reconcileStatusExplained), findsWidgets);

    await tester.tap(find.byKey(const ValueKey('reconcileConfirm')));
    await settle(tester, () => money.state.snapshots.single.resolution == SnapshotResolution.confirmed);
    expect(find.text(l10n.reconcileStatusResolved), findsWidgets);
    expect(find.byKey(const ValueKey('reconcileReopen')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('an open gap can be booked as a transaction', (tester) async {
    await tester.runAsync(seed);
    await tester.runAsync(() => money.saveSnapshot(BalanceSnapshot(id: 'b', accountId: 'bank', date: DateTime(2026, 11, 10), amount: sar(4800))));
    size(tester, const Size(390, 1600));
    await tester.pumpWidget(wrap(const ReconcileScreen(accountId: 'bank')));
    await tester.pumpAndSettle();
    expect(find.text(l10n.reconcileStatusOpen), findsWidgets);
    await tester.tap(find.byKey(const ValueKey('reconcileBook')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('reconcileBookDone')));
    await settle(tester, () => money.state.snapshots.single.resolution == SnapshotResolution.booked);
    expect(money.state.book.balanceOf('bank', asOf: DateTime(2026, 11, 10, 23, 59)), sar(4800));
    expect(find.byKey(const ValueKey('reconcileBooked')), findsOneWidget);
  });

  testWidgets('budget alerts can be turned off on the Budget screen', (tester) async {
    await tester.runAsync(seed);
    await tester.runAsync(() => money.setBudget('category.dining', sar(1000)));
    size(tester, const Size(390, 2400));
    await tester.pumpWidget(wrap(const BudgetScreen()));
    await tester.pumpAndSettle();
    expect(find.text(l10n.budgetAlertsTitle), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('budgetAlerts')));
    await settle(tester, () => !money.state.settings.budgetAlerts);
    expect(money.state.settings.budgetAlerts, isFalse);
    expect(find.text(l10n.budgetDigestHint), findsOneWidget);
  });

  testWidgets('a loan holding more than it financed asks, and counting it as a cost settles it', (tester) async {
    await tester.runAsync(seed);
    await tester.runAsync(() async {
      final loan = acct('loan', 'Car loan', AccountType.loan, side: AccountSide.owe).copyWith(cost: sar(100000));
      await money.addAccount(loan, opening: sar(106000), openedOn: DateTime(2026, 1, 1));
      await money.saveEntry(money.builder.loanPayment(money.state.book.accounts['bank']!, loan, principal: sar(2000), profit: sar(300), date: DateTime(2026, 2, 1)));
    });
    size(tester, const Size(390, 2400));
    await tester.pumpWidget(wrap(const AccountDetailScreen(accountId: 'loan')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('loanExcess')), findsOneWidget);
    expect(find.text(l10n.loanExcessBody(minorText(sar(6000), 'SAR', hidden: false))), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('loanCountCost')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('loanCost-category.bills')));
    await settle(tester, () => money.state.loansToReview.isEmpty);
    expect(find.byKey(const ValueKey('loanExcess')), findsNothing);
    expect(money.state.book.balanceOf('loan'), sar(104000));
  });

  for (final locale in const [Locale('en'), Locale('ar'), Locale('fr'), Locale('es')]) {
    testWidgets('the rule screens build without overflow (${locale.languageCode})', (tester) async {
      await tester.runAsync(seed);
      await tester.runAsync(() => money.saveRule(const MerchantRule(
          id: 'r', field: RuleField.accountSuffix, pattern: '7731', isIn: false, displayName: 'A long display name for a family transfer', categoryId: 'category.home', business: false)));
      final un = money.state.book.accounts[SystemAccount.uncategorized.id]!;
      final bank = money.state.book.accounts['bank']!;
      await tester.runAsync(() async {
        await money.saveEntry(money.builder.spend(bank, un, sar(250), DateTime(2026, 11, 5)).copyWith(rawMerchant: 'Transfer · to SA00 0000 0000 7731 · a long note from the bank about this transfer', doubts: {EntryDoubt.payee}));
        await money.saveEntry(money.builder.spend(bank, un, sar(12), DateTime(2026, 11, 6), merchant: 'A very long merchant name from a blurry screenshot').copyWith(doubts: {EntryDoubt.sign}));
        await money.saveEntry(money.builder.spend(bank, un, sar(9), DateTime(2026, 11, 7), merchant: 'Corner shop').copyWith(doubts: {EntryDoubt.date}));
        await money.saveEntry(money.builder.spend(bank, un, sar(3), DateTime(2026, 11, 8), merchant: 'Blur').copyWith(doubts: {EntryDoubt.reading}));
        for (var i = 0; i < 5; i++) {
          await money.saveEntry(money.builder.spend(bank, un, sar(40), DateTime(2026, 11, 1 + i), merchant: 'PayeeName Gym Club International'));
        }
      });
      await tester.runAsync(() async {
        await money.saveSnapshot(BalanceSnapshot(id: 'st', accountId: 'bank', date: DateTime(2026, 10, 31), amount: sar(5000), source: SnapshotSource.statement));
        await money.saveSnapshot(BalanceSnapshot(id: 'now', accountId: 'bank', date: DateTime(2026, 11, 8), amount: sar(4300.25)));
      });
      size(tester, const Size(320, 3000));
      for (final screen in <Widget>[
        const RulesScreen(),
        RuleEditorScreen(existing: money.state.settings.merchantRules.single),
        const RuleEditorScreen(),
        const RulePreviewScreen(rules: [MerchantRule(id: 'p', field: RuleField.merchant, pattern: 'onsa bour', displayName: 'Byzade restaurant')]),
        EntryDetailScreen(entryId: onsa1.id),
        const AskMeScreen(),
        const ReconcileScreen(accountId: 'bank'),
      ]) {
        await tester.pumpWidget(wrap(screen, locale));
        await tester.pump(const Duration(milliseconds: 400));
        final error = tester.takeException();
        if (error != null) fail('${screen.runtimeType}: ${error is FlutterError ? error.diagnostics.map((d) => d.toStringDeep()).join('\n') : error}');
        expect(find.byType(HelpButton), findsWidgets);
        await tester.pumpWidget(const SizedBox());
      }
    });
  }
}
