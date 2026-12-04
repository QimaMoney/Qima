import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:qima/blocs/app_blocs.dart';
import 'package:qima/blocs/import_cubit.dart';
import 'package:qima/blocs/money_cubit.dart';
import 'package:qima/l10n/app_localizations.dart';
import 'package:qima/models/asset.dart';
import 'package:qima/models/chart_range.dart';
import 'package:qima/models/entry_builder.dart';
import 'package:qima/models/holding.dart';
import 'package:qima/models/instrument_catalog.dart';
import 'package:qima/models/book_account.dart';
import 'package:qima/models/book_entry.dart';
import 'package:qima/models/fx_history.dart';
import 'package:qima/models/holding_cash_id.dart';
import 'package:qima/models/holding_transaction.dart';
import 'package:qima/models/minor_units.dart';
import 'package:qima/models/money.dart';
import 'package:qima/models/money_settings.dart';
import 'package:qima/models/net_worth.dart';
import 'package:qima/models/quote.dart';
import 'package:qima/screens/help_sheet.dart';
import 'package:qima/screens/money/accounts_screens.dart';
import 'package:qima/screens/money/asset_screens.dart';
import 'package:qima/screens/money/balance_sheet_screen.dart';
import 'package:qima/screens/zakat_screen.dart';
import 'package:qima/screens/transaction_editor_screen.dart';
import 'package:qima/theme/price_chart.dart';
import 'package:qima/theme/strings.dart';
import 'package:qima/screens/money/bank_messages_screen.dart';
import 'package:qima/screens/money/categorize_screen.dart';
import 'package:qima/screens/money/reconcile_screen.dart';
import 'package:qima/screens/money/rules_screens.dart';
import 'package:qima/models/reconciliation.dart';
import 'package:qima/screens/money/entry_detail_screen.dart';
import 'package:qima/screens/money/entry_editor_screen.dart';
import 'package:qima/screens/money/home_screen.dart';
import 'package:qima/screens/money/import_screens.dart';
import 'package:qima/services/dictation_service.dart';
import 'package:qima/services/import/bank_messages.dart';
import 'package:qima/services/import/import_inbox_io.dart';
import 'package:qima/services/import/pasted_files.dart';
import 'package:qima/models/statement_reader.dart';
import 'package:qima/services/text_recognition_service.dart';
import 'package:qima/screens/money/money_screen.dart';
import 'package:qima/screens/money/more_money_screens.dart';
import 'package:qima/theme/money_labels.dart';
import 'package:qima/services/local_file_store.dart';
import 'package:qima/services/price_repository.dart';
import 'package:qima/services/quote_provider.dart';
import 'package:qima/theme/app_theme.dart';
import 'package:qima/widgets/money_widgets.dart';
import 'package:qima/theme/help_topics.dart';
import 'package:qima/widgets/help_button.dart';
import 'package:qima/services/preferences.dart';
import '../helpers/app_blocs.dart';
import '../helpers/old_trade_entry.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// A recognizer the test speaks through.
class _SpokenWords implements DictationService {
  StreamController<DictationEvent>? session;

  /// The language each listen was in, in order.
  final heardIn = <String>[];

  @override
  Future<DictationAvailability> availability(String localeTag) async => DictationAvailability.available;

  @override
  Stream<DictationEvent> listen(String localeTag) {
    heardIn.add(localeTag);
    return (session = StreamController<DictationEvent>()).stream;
  }

  @override
  Future<void> stop() async {}
}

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

BookAccount acct(String id, String name, AccountType type, {AccountSide side = AccountSide.own, String ccy = 'SAR'}) =>
    BookAccount(id: id, name: name, side: side, type: type, currency: ccy);

class _PdfRecognition implements TextRecognitionService {
  @override
  Future<bool> isAvailable() async => true;
  @override
  Future<List<String>?> recognize(String imagePath, List<String> languageTags) async => null;
  @override
  Future<DocumentRead?> readDocument(String path, List<String> languageTags, {String? password}) async => DocumentRead([
        DocPage([
          const DocToken('Today', 0.05, 0.10, 0.2, 0.02),
          const DocToken('Starbucks Olaya Riyadh with a long branch name', 0.05, 0.14, 0.5, 0.025),
          const DocToken('-23.00 SAR', 0.7, 0.14, 0.25, 0.025),
          const DocToken('Amazon', 0.05, 0.18, 0.3, 0.025),
          const DocToken('USD 1,234,567.89', 0.6, 0.18, 0.35, 0.025),
        ]),
      ]);
}

/// A banking app's account screen: the account and its balance, no
/// transactions.
class _AccountScreen implements TextRecognitionService {
  @override
  Future<bool> isAvailable() async => true;
  @override
  Future<List<String>?> recognize(String imagePath, List<String> languageTags) async => null;
  @override
  Future<DocumentRead?> readDocument(String path, List<String> languageTags, {String? password}) async => DocumentRead([
        DocPage([
          const DocToken('Current account', 0.069, 0.109, 0.324, 0.016),
          const DocToken('Available balance', 0.066, 0.189, 0.274, 0.015),
          const DocToken('25,000.00 SAR', 0.069, 0.223, 0.695, 0.049),
        ]),
      ]);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory dir;
  late AppBlocs app;
  late MoneyCubit money;
  late ImportCubit importer;
  final rates = FXRates(base: 'SAR', rates: const {'SAR': 1, 'EGP': 13}, updatedAt: DateTime(2026, 11, 7));

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('qima_money_screens');
    LocalFileStore.overrideDirectoryForTesting(dir);
    app = AppBlocs(repository: _OfflineRepository());
    app.seed(initialized: true, rates: rates, fxHistory: FXHistory.empty, baseCurrency: 'SAR');
    money = MoneyCubit(store: app.sync.bookStore, baseCurrency: () => 'SAR', rates: () => app.market.state.rates);
    app.onBookChanged = (key) => key == null ? money.load() : money.adoptCloudChanges(key);
    final inboxDir = Directory('${dir.path}/inbox')..createSync();
    importer = ImportCubit(
      inbox: FolderInbox(folders: [inboxDir]),
      recognition: _PdfRecognition(),
      wasImported: money.wasImported,
      languages: () => const ['en-US'],
    );
  });

  tearDown(() async {
    await importer.close();
    await money.close();
    await app.close();
    if (await dir.exists()) await dir.delete(recursive: true);
  });

  /// A book with something in every part: money, a card, a loan secured on
  /// a car, land with a value history, people, a bill split, a recurring
  /// payment and a budget, and every feature on.
  Future<void> seed() async {
    await money.load();
    await money.markWhatsNewSeen();
    final today = DateTime.now();
    final rajhi = acct('rajhi', 'Al Rajhi current account', AccountType.debit);
    final wallet = acct('wallet', 'Wallet', AccountType.cash);
    final cib = acct('cib', 'CIB', AccountType.debit, ccy: 'EGP');
    final visa = acct('visa', 'Visa Signature', AccountType.credit, side: AccountSide.owe).copyWith(creditLimit: sar(20000));
    final loan = acct('loan', 'Car loan', AccountType.loan, side: AccountSide.owe).copyWith(cost: sar(60000));
    final car = acct('car', 'Toyota Camry 2023', AccountType.asset).copyWith(assetKind: AssetKind.vehicle, securedLoanId: 'loan', cost: sar(120000), boughtOn: DateTime(2023, 3, 1));
    final land = acct('land', 'Land in Al Qassim', AccountType.asset).copyWith(assetKind: AssetKind.property, heldForSale: true);
    await money.addAccount(rajhi, opening: sar(22020.35), openedOn: DateTime(today.year, today.month - 2));
    await money.addAccount(wallet, opening: sar(892.31), openedOn: DateTime(today.year, today.month - 2));
    await money.addAccount(cib, opening: MinorUnits.fromMajor(12000, 'EGP'), openedOn: DateTime(today.year, today.month - 2));
    await money.addAccount(visa, opening: sar(9100.45), openedOn: DateTime(today.year, today.month - 1));
    await money.addAccount(loan, opening: sar(81150.07), openedOn: DateTime(2023, 3, 1));
    await money.addAccount(car, opening: sar(120000), openedOn: DateTime(2023, 3, 1));
    await money.addAccount(land, opening: sar(200000), openedOn: DateTime(2020, 1, 1));
    await money.revalue(land, sar(240000), DateTime(2025, 1, 1));
    await money.revalue(car, sar(85000), DateTime(2025, 6, 1));
    final faisal = await money.personAccount('Faisal', 'SAR', owesMe: true);
    await money.personAccount('Khalid', 'SAR', owesMe: false);
    final b = money.builder;
    final cats = money.state.book.accounts;
    await money.saveEntry(b.spend(rajhi, cats['category.groceries']!, sar(642.10), today, merchant: 'Panda'));
    await money.saveEntry(b.spend(visa, cats['category.dining']!, sar(1450), today, merchant: 'Al Baik'));
    await money.saveEntry(b.income(rajhi, cats['category.salary']!, sar(18000), DateTime(today.year, today.month)));
    await money.saveEntry(b.lent(rajhi, faisal, sar(500), today));
    await money.saveEntry(b.loanPayment(rajhi, loan, principal: sar(1800), profit: sar(240), date: today));
    await money.saveRecurring(RecurringPayment(id: 'rent', name: 'Rent', amount: sar(3500), fromAccountId: 'rajhi', categoryId: 'category.home', dayOfMonth: 27));
    await money.setBudget('category.dining', sar(1200));
    await money.saveSnapshot(BalanceSnapshot(id: 'visa-st', accountId: 'visa', date: today.subtract(const Duration(days: 40)), amount: sar(2000), source: SnapshotSource.statement));
    await money.saveSnapshot(BalanceSnapshot(id: 'visa-now', accountId: 'visa', date: today, amount: sar(1975)));
    await money.setBudget('category.groceries', sar(2500));
    await money.setFeatures(MoneyFeature.values.toSet());
    await importer.addFiles([
      ('Al Rajhi statement November 2026 with a long name.csv', utf8.encode('Date,Description,Debit,Credit,Balance\n03/11/2026,PANDA RIYADH,512.40,,21508.25\n01/11/2026,SALARY NOVEMBER,,17500.00,22020.65\n')),
      ('IMG_2041.png', [1, 2, 3]),
      ('notes.docx', [1]),
    ]);
  }

  Widget wrap(Widget screen, Locale locale) => MultiBlocProvider(
        providers: [
          ...app.providers,
          BlocProvider<MoneyCubit>.value(value: money),
          BlocProvider<ImportCubit>.value(value: importer),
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

  Map<String, Widget Function()> screens() {
    final s = money.state;
    final spend = s.entriesNewestFirst.firstWhere((e) => e.merchant == 'Panda');
    return {
      'home': () => const HomeScreen(),
      'edit home': () => const EditHomeScreen(),
      'money': () => const MoneyScreen(),
      'balance sheet': () => const BalanceSheetScreen(),
      'how total': () => const HowTotalScreen(),
      'accounts': () => const AccountsScreen(),
      'add account': () => const AccountEditorScreen(),
      'bank account': () => const AccountDetailScreen(accountId: 'rajhi'),
      'card': () => const AccountDetailScreen(accountId: 'visa'),
      'loan': () => const AccountDetailScreen(accountId: 'loan'),
      'edit loan': () => AccountEditorScreen(existing: s.book.accounts['loan']),
      'features': () => const FeaturesScreen(),
      'assets': () => const AssetsScreen(),
      'add asset': () => const AssetEditorScreen(),
      'edit asset': () => AssetEditorScreen(existing: s.book.accounts['car']),
      'asset': () => const AssetDetailScreen(assetId: 'land'),
      'asset with loan': () => const AssetDetailScreen(assetId: 'car'),
      'sell asset': () => SellAssetScreen(asset: s.book.accounts['car']!),
      'entry': () => EntryDetailScreen(entryId: spend.id),
      'all transactions': () => const AllTransactionsScreen(),
      'budget': () => const BudgetScreen(),
      'recurring': () => const RecurringScreen(),
      'add recurring': () => const RecurringEditorScreen(),
      'people': () => const PeopleScreen(),
      'bill split': () => const BillSplitScreen(),
      'categories': () => const CategoriesScreen(),
      'zakat': () => const ZakatScreen(),
      'import review': () => const ImportReviewScreen(),
      for (final k in EntryKind.values) 'editor ${k.name}': () => EntryEditorScreen(kind: k),
      'edit spend': () => EntryEditorScreen(kind: EntryKind.spend, existing: spend),
      'ask me': () => const AskMeScreen(),
      'rules': () => const RulesScreen(),
      'balance checks': () => const ReconcileScreen(accountId: 'visa'),
      'no balance checks': () => const ReconcileScreen(accountId: 'rajhi'),
      'holding buy': () => TransactionEditorScreen(instrument: InstrumentCatalog.instrument('metal.XAU')!, defaultCurrency: 'SAR'),
    };
  }

  for (final locale in const [Locale('en'), Locale('ar')]) {
    for (final width in const [320.0, 390.0]) {
      testWidgets('every money screen builds without overflow (${locale.languageCode}, ${width.toInt()} wide)', (tester) async {
        await tester.runAsync(seed);
        // Tall, so lazily built lists build all their rows.
        size(tester, Size(width, 3000));
        for (final MapEntry(key: name, value: build) in screens().entries) {
          await tester.pumpWidget(wrap(build(), locale), duration: Duration.zero);
          await tester.pump(const Duration(milliseconds: 600));
          final error = tester.takeException();
          if (error != null) fail('$name: ${error is FlutterError ? error.diagnostics.map((d) => d.toStringDeep()).join('\n') : error}');
          expect(find.byType(HelpButton), findsWidgets, reason: '$name has no help');
          await tester.pumpWidget(const SizedBox());
        }
        // And every page's help reads without overflow.
        for (final id in HelpTopicId.values) {
          await tester.pumpWidget(wrap(Scaffold(body: Builder(builder: (context) => HelpSheet(topic: helpTopicFor(context, id)))), locale));
          final error = tester.takeException();
          if (error != null) fail('help ${id.name}: $error');
        }
      });
    }
  }

  testWidgets('the balance sheet lists every group with the person’s accounts', (tester) async {
    await tester.runAsync(seed);
    size(tester, const Size(390, 3000));
    await tester.pumpWidget(wrap(const BalanceSheetScreen(), const Locale('en')));
    await tester.pump(const Duration(milliseconds: 600));
    final l10n = await AppLocalizations.delegate.load(const Locale('en'));
    for (final g in SheetGroup.values) {
      expect(find.text(l10n.sheetGroup(g)), findsOneWidget, reason: g.name);
    }
    await tester.tap(find.text(l10n.sheetGroup(SheetGroup.assets)));
    await tester.pumpAndSettle();
    expect(find.text('Land in Al Qassim'), findsOneWidget);
    expect(find.text('Toyota Camry 2023'), findsOneWidget);
  });

  testWidgets('a spend saved in the editor lowers the account', (tester) async {
    await tester.runAsync(seed);
    size(tester, const Size(390, 1200));
    final before = money.state.book.balanceOf('rajhi');
    await tester.pumpWidget(wrap(const EntryEditorScreen(kind: EntryKind.spend, fromAccountId: 'rajhi'), const Locale('en')));
    await tester.pump();
    await tester.enterText(find.byType(TextField).first, '25.50');
    await tester.runAsync(() async {
      await tester.tap(find.text('Save'));
      // Lets the store write finish.
      for (var i = 0; i < 20 && money.state.book.balanceOf('rajhi') == before; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 50));
      }
    });
    await tester.pump();
    expect(money.state.book.balanceOf('rajhi'), before - sar(25.50));
  });

  testWidgets('a holdings buy paid from a bank account lowers it, and the entry points back to Holdings', (tester) async {
    await tester.runAsync(seed);
    size(tester, const Size(390, 1600));
    final l10n = await AppLocalizations.delegate.load(const Locale('en'));
    final before = money.state.book.balanceOf('rajhi');
    await tester.pumpWidget(wrap(TransactionEditorScreen(instrument: InstrumentCatalog.instrument('metal.XAU')!, defaultCurrency: 'SAR'), const Locale('en')));
    await tester.pump();
    final fields = find.byType(TextField);
    await tester.enterText(fields.at(0), '10');
    await tester.enterText(fields.at(1), '300');
    await tester.pump();
    expect(find.text(l10n.holdingNoCash), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('holdingCashAccount')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Al Rajhi current account · SAR').last);
    await tester.pumpAndSettle();
    expect(find.text(l10n.holdingCashHelp), findsOneWidget);
    await tester.runAsync(() async {
      await tester.tap(find.text(l10n.holdingsSave));
      for (var i = 0; i < 40 && money.state.book.balanceOf('rajhi') == before; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 50));
      }
    });
    await tester.pump();
    expect(money.state.book.balanceOf('rajhi'), before - sar(3000));
    // One entry: the trade, with the cash it moved.
    final trade = money.state.entries.singleWhere((e) => e.template.isHoldingEntry);
    expect(money.state.entries.where((e) => e.template == EntryTemplate.holdingTrade), isEmpty);
    expect(app.holdings.state.transactions.single.id, trade.id);
    await tester.pumpWidget(wrap(EntryDetailScreen(entryId: holdingCashId(trade.id)), const Locale('en')));
    await tester.pump();
    expect(find.byKey(const ValueKey('entryFromHoldings')), findsOneWidget);
    expect(find.byTooltip(l10n.commonDelete), findsNothing);
    expect(find.byTooltip(l10n.entryEditTitle), findsNothing);
  });

  /// Every text on screen, in order.
  List<String> texts(WidgetTester tester) => [for (final t in tester.widgetList<Text>(find.byType(Text))) t.data ?? t.textSpan?.toPlainText() ?? ''];

  HoldingTransaction gold(String id, TransactionKind kind, double qty, double price, {double fee = 0}) => HoldingTransaction(
      id: id, instrumentID: 'metal.XAU', kind: kind, quantity: qty, unit: PriceUnit.gram, unitPrice: price, fee: fee, currency: 'SAR', date: DateTime.now());

  Future<void> saveTrade(WidgetTester tester, HoldingTransaction t, String? accountId) async {
    await tester.runAsync(() async {
      expect(await app.holdings.saveTransaction(t, cash: money.cashLegFor(t, accountId), label: accountId == null ? '' : 'Gold'), isNull);
    });
  }

  testWidgets('a trade reads in its detail as the cash entry of an earlier build did', (tester) async {
    await tester.runAsync(seed);
    size(tester, const Size(390, 1600));
    final l10n = await AppLocalizations.delegate.load(const Locale('en'));
    await saveTrade(tester, gold('b1', TransactionKind.buy, 10, 300), 'rajhi');
    // The same cash, as an earlier build stored it.
    final rajhi = money.state.book.accounts['rajhi']!;
    final old = oldHoldingTrade(money.builder, rajhi, sar(3000), DateTime.now(), incoming: false, id: 'old-cash', merchant: 'Gold');
    await tester.runAsync(() => app.sync.bookStore.entries.upsert(old).then((_) => money.load()));

    await tester.pumpWidget(wrap(EntryDetailScreen(entryId: 'old-cash'), const Locale('en')));
    await tester.pump();
    final before = texts(tester);
    await tester.pumpWidget(wrap(EntryDetailScreen(entryId: holdingCashId('b1')), const Locale('en')));
    await tester.pump();
    final after = texts(tester);
    expect([for (final t in after) if (t != l10n.entryFromHoldings) t], before);
    // In words: the bank down, Holdings up, one sentence on what it did to worth.
    expect(after.where((t) => t.startsWith('Al Rajhi current account down by')), hasLength(1));
    expect(after.where((t) => t.startsWith('Holdings up by') || t.startsWith('Holdings down by')), hasLength(1));
    expect(after.where((t) => t.startsWith('Gold up') || t.startsWith('Gold down')), isEmpty);
    expect(after, isNot(contains(l10n.hiuMove)));
    expect(after, contains(l10n.hiuWorth));
  });

  testWidgets('trades are one filter chip in All transactions, and are found by the instrument name', (tester) async {
    await tester.runAsync(seed);
    // Wide, so every chip of the horizontal list is built.
    size(tester, const Size(2400, 2400));
    final l10n = await AppLocalizations.delegate.load(const Locale('en'));
    await saveTrade(tester, gold('b1', TransactionKind.buy, 10, 300), 'rajhi');
    await saveTrade(tester, gold('s1', TransactionKind.sell, 4, 320), 'rajhi');
    // Held, not bought with money: for Holdings only.
    await saveTrade(tester, gold('h1', TransactionKind.buy, 1, 300), null);
    await tester.pumpWidget(wrap(const AllTransactionsScreen(), const Locale('en')));
    await tester.pump();
    expect(find.widgetWithText(ChoiceChip, l10n.tplHoldingTrade), findsOneWidget);
    expect(find.byType(EntryRow).evaluate().where((e) => (e.widget as EntryRow).entry.template == EntryTemplate.holdingTrade), hasLength(2));
    await tester.tap(find.widgetWithText(ChoiceChip, l10n.tplHoldingTrade));
    await tester.pump();
    expect(find.byType(EntryRow), findsNWidgets(2));
    await tester.tap(find.widgetWithText(ChoiceChip, l10n.watchlistFilterAll));
    await tester.pump();
    await tester.enterText(find.byType(TextField), 'gold');
    await tester.pump();
    expect(find.byType(EntryRow), findsNWidgets(2));
    await tester.enterText(find.byType(TextField), 'panda');
    await tester.pump();
    expect(find.byType(EntryRow), findsOneWidget);
  });

  group('a trade that cannot be saved', () {
    Future<void> openFee(WidgetTester tester, {HoldingTransaction? existing}) async {
      size(tester, const Size(390, 2400));
      await tester.pumpWidget(wrap(TransactionEditorScreen(instrument: InstrumentCatalog.instrument('metal.XAU')!, defaultCurrency: 'SAR', existing: existing), const Locale('en')));
      await tester.pump();
    }

    testWidgets('a fee that rounds to nothing is refused in words, and the screen stays open with nothing saved', (tester) async {
      await tester.runAsync(seed);
      final l10n = await AppLocalizations.delegate.load(const Locale('en'));
      await openFee(tester);
      await tester.tap(find.text(l10n.transactionKindFee));
      await tester.pump();
      await tester.enterText(find.byType(TextField).first, '0.001');
      await tester.pump();
      final entriesBefore = money.state.entries.length;
      await tester.runAsync(() async {
        await tester.tap(find.text(l10n.holdingsSave));
        await Future<void>.delayed(const Duration(milliseconds: 300));
      });
      await tester.pump();
      expect(find.text(l10n.tradeRejectedNothing), findsOneWidget);
      expect(find.textContaining('holding.metal'), findsNothing, reason: 'no developer text');
      expect(find.byType(TransactionEditorScreen), findsOneWidget);
      expect(app.holdings.state.transactions, isEmpty);
      expect((await tester.runAsync(() => app.sync.bookStore.entries.load()))!.length, entriesBefore);
    });

    testWidgets('any other failure is one general sentence, and nothing is changed', (tester) async {
      await tester.runAsync(seed);
      final l10n = await AppLocalizations.delegate.load(const Locale('en'));
      // The id of a trade that is the id of an entry of another kind.
      final spend = money.state.entries.firstWhere((e) => e.merchant == 'Panda');
      final taken = gold(spend.id, TransactionKind.buy, 1, 300);
      await openFee(tester, existing: taken);
      final before = (await tester.runAsync(() => app.sync.bookStore.entries.load()))!;
      await tester.runAsync(() async {
        await tester.tap(find.text(l10n.holdingsSave));
        await Future<void>.delayed(const Duration(milliseconds: 300));
      });
      await tester.pump();
      expect(find.text(l10n.tradeSaveFailed), findsOneWidget);
      expect(find.byType(TransactionEditorScreen), findsOneWidget);
      expect(app.holdings.state.transactions, isEmpty);
      expect((await tester.runAsync(() => app.sync.bookStore.entries.load()))!, before);
    });
  });

  testWidgets('a cash entry an earlier build left without its trade can be deleted from Money', (tester) async {
    await tester.runAsync(seed);
    size(tester, const Size(390, 1200));
    final l10n = await AppLocalizations.delegate.load(const Locale('en'));
    final rajhi = money.state.book.accounts['rajhi']!;
    final orphan = oldHoldingTrade(money.builder, rajhi, sar(500), DateTime.now(), incoming: false, id: 'old-cash', merchant: 'Gold');
    await tester.runAsync(() => app.sync.bookStore.entries.upsert(orphan).then((_) => money.load()));
    await tester.pumpWidget(wrap(const EntryDetailScreen(entryId: 'old-cash'), const Locale('en')));
    await tester.pump();
    expect(find.byKey(const ValueKey('entryFromHoldings')), findsNothing);
    expect(find.byTooltip(l10n.commonDelete), findsOneWidget);
  });

  testWidgets('spend, income and transfer are tabs of one page that keep the amount', (tester) async {
    await tester.runAsync(seed);
    size(tester, const Size(390, 1200));
    final l10n = await AppLocalizations.delegate.load(const Locale('en'));
    final before = money.state.book.balanceOf('rajhi');
    await tester.pumpWidget(wrap(const EntryEditorScreen(kind: EntryKind.spend, fromAccountId: 'rajhi'), const Locale('en')));
    await tester.pump();
    expect(find.text(l10n.entryNewTitle), findsOneWidget);
    expect(find.text(l10n.entryPaidFrom), findsOneWidget);
    await tester.enterText(find.byType(TextField).first, '40');

    await tester.tap(find.text(l10n.tplTransfer));
    await tester.pump();
    expect(find.text(l10n.entryTo), findsOneWidget);
    expect(find.text(l10n.entryCategory), findsNothing);

    await tester.tap(find.text(l10n.tplIncome));
    await tester.pump();
    expect(find.text(l10n.entryPaidFrom), findsNothing);
    expect(find.text('40'), findsOneWidget);
    await tester.runAsync(() async {
      await tester.tap(find.text('Save'));
      for (var i = 0; i < 20 && money.state.book.balanceOf('rajhi') == before; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 50));
      }
    });
    await tester.pump();
    // The account chosen on the Spend tab is where the income went.
    expect(money.state.book.balanceOf('rajhi'), before + sar(40));
  });

  testWidgets('editing shows no tabs', (tester) async {
    await tester.runAsync(seed);
    size(tester, const Size(390, 1200));
    final spend = money.state.book.entries.firstWhere((e) => e.template == EntryTemplate.spend);
    await tester.pumpWidget(wrap(EntryEditorScreen(kind: EntryKind.spend, existing: spend), const Locale('en')));
    await tester.pump();
    expect(find.byKey(const ValueKey('entryKindTabs')), findsNothing);
  });

  testWidgets('a bank fee an import read opens in the editor with its category and amount', (tester) async {
    await tester.runAsync(seed);
    size(tester, const Size(390, 1200));
    final book = money.state.book;
    final bankAccount = book.accounts.values.firstWhere((a) => a.onMoneySheet && a.currency == 'SAR');
    final fee = money.builder.spend(bankAccount, SystemAccount.interestAndFees.account, MinorUnits.fromMajor(9.38, 'SAR'), DateTime(2026, 11, 23), merchant: 'International transaction fee');
    await tester.runAsync(() => money.saveEntry(fee));
    await tester.pumpWidget(wrap(EntryEditorScreen(kind: EntryKind.spend, existing: fee), const Locale('en')));
    await tester.pump();
    final l10n = await AppLocalizations.delegate.load(const Locale('en'));
    expect(find.text('9.38'), findsOneWidget);
    expect(find.text(l10n.catInterestFees), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  testWidgets('the import review: rows ticked where sure, flags, and adding them', (tester) async {
    await tester.runAsync(seed);
    size(tester, const Size(390, 2400));
    final l10n = await AppLocalizations.delegate.load(const Locale('en'));
    final before = money.state.book.balanceOf('rajhi');
    await tester.pumpWidget(wrap(const ImportReviewScreen(), const Locale('en')));
    await tester.pump(const Duration(milliseconds: 300));
    // The CSV, the screenshot (read as positioned text) and the unknown file.
    expect(find.text('PANDA RIYADH'), findsOneWidget);
    expect(find.text('SALARY NOVEMBER'), findsOneWidget);
    expect(find.text('Starbucks Olaya Riyadh with a long branch name'), findsOneWidget);
    expect(find.text(l10n.importFlagCurrency('USD')), findsOneWidget);
    expect(find.text(l10n.importStatusUnsupported), findsOneWidget);
    // Three ticked: Panda, salary, Starbucks; Amazon in USD is not.
    expect(find.text(l10n.importAddCount(3)), findsOneWidget);
    // The four rows, and above them the offer to bring the account to the
    // statement's running balance: unticked, as the account has history.
    expect(find.byType(Checkbox), findsNWidgets(5));
    final offer = tester.widget<CheckboxListTile>(_balanceOffer);
    expect(offer.value, isFalse);

    // With no row ticked, the balance alone can still be applied.
    for (final i in [0, 1, 2, 3]) {
      await tester.tap(find.byType(Checkbox).at(i));
      await tester.pump();
    }
    expect(find.text(l10n.importApplyBalance), findsOneWidget);

    // Panda and the salary back, the coffee and the balance left out, then add.
    for (final i in [0, 1, 2]) {
      await tester.tap(find.byType(Checkbox).at(i));
      await tester.pump();
    }
    expect(find.text(l10n.importAddCount(2)), findsOneWidget);
    await tester.runAsync(() async {
      await tester.tap(find.byKey(const ValueKey('importAdd')));
      for (var i = 0; i < 40 && importer.state.items.isNotEmpty; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 50));
      }
    });
    await tester.pump();
    expect(money.state.book.balanceOf('rajhi'), before - sar(512.40) + sar(17500));
    expect(importer.state.isEmpty, isTrue);
    // Only the CSV added something; the screenshot, left out whole, can be
    // shared again.
    expect(money.state.settings.importedHashes, hasLength(1));
    expect(tester.takeException(), isNull);
  });

  testWidgets('the import review: one row is added or skipped on its own, and the rest wait', (tester) async {
    await tester.runAsync(seed);
    size(tester, const Size(390, 2400));
    final l10n = await AppLocalizations.delegate.load(const Locale('en'));
    final before = money.state.book.balanceOf('rajhi');
    final files = importer.state.items.length;
    await tester.pumpWidget(wrap(const ImportReviewScreen(), const Locale('en')));
    await tester.pump(const Duration(milliseconds: 300));
    Finder action(String row, String tooltip) =>
        find.descendant(of: find.ancestor(of: find.text(row), matching: find.byType(InkWell)).first, matching: find.byTooltip(tooltip));
    Future<void> tapAndSettle(Finder button, int open) async {
      await tester.tap(button);
      await _untilSaved(tester, l10n, () => importer.state.rowCount == open);
    }

    // Panda alone goes into the book; its file and the other rows stay.
    await tapAndSettle(action('PANDA RIYADH', l10n.importAddRow), 3);
    expect(money.state.book.balanceOf('rajhi'), before - sar(512.40));
    expect(find.text('PANDA RIYADH'), findsNothing);
    expect(find.text('SALARY NOVEMBER'), findsOneWidget);
    expect(importer.state.items, hasLength(files));
    expect(money.state.settings.importedHashes, isEmpty);
    expect(find.text(l10n.importAddCount(2)), findsOneWidget);

    // The salary is skipped: gone from the review, nothing added.
    await tapAndSettle(action('SALARY NOVEMBER', l10n.importSkipRow), 2);
    expect(money.state.book.balanceOf('rajhi'), before - sar(512.40));
    expect(find.text('SALARY NOVEMBER'), findsNothing);
    expect(find.text(l10n.importAddCount(1)), findsOneWidget);

    // Add takes what is left ticked (the coffee) and finishes the files.
    final coffee = money.state.entries.length;
    await tester.runAsync(() async {
      await tester.tap(find.byKey(const ValueKey('importAdd')));
      for (var i = 0; i < 40 && importer.state.items.isNotEmpty; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 50));
      }
    });
    await tester.pump();
    expect(money.state.entries, hasLength(coffee + 1));
    expect(importer.state.isEmpty, isTrue);
    expect(money.state.settings.importedHashes, hasLength(2));
    expect(tester.takeException(), isNull);
  });

  testWidgets('an imported row can be corrected and made a transfer before it is added', (tester) async {
    await tester.runAsync(seed);
    size(tester, const Size(390, 2400));
    final l10n = await AppLocalizations.delegate.load(const Locale('en'));
    final rajhi = money.state.book.balanceOf('rajhi'), wallet = money.state.book.balanceOf('wallet');
    await tester.pumpWidget(wrap(const ImportReviewScreen(), const Locale('en')));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.text('SALARY NOVEMBER'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const ValueKey('importRowName')), 'Cash deposit');
    await tester.enterText(find.byKey(const ValueKey('importRowAmount')), '1700');
    // What it is sits behind one row: categories, the other accounts, people.
    await tester.tap(find.byKey(const ValueKey('importRowCategory')));
    await tester.pumpAndSettle();
    expect(find.text(l10n.importBetweenAccounts), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('importPick-wallet')));
    await tester.pumpAndSettle();
    expect(find.descendant(of: find.byKey(const ValueKey('importRowCategory')), matching: find.text(l10n.importTransferWith('Wallet'))), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('importRowDone')));
    await tester.pumpAndSettle();
    expect(find.text('Cash deposit'), findsOneWidget);
    expect(find.textContaining(l10n.importTransferWith('Wallet')), findsOneWidget);
    // Only the corrected row goes in.
    for (final text in ['PANDA RIYADH', 'Starbucks Olaya Riyadh with a long branch name']) {
      final row = find.ancestor(of: find.text(text), matching: find.byType(InkWell)).first;
      await tester.tap(find.descendant(of: row, matching: find.byType(Checkbox)));
      await tester.pump();
    }
    expect(find.text(l10n.importAddCount(1)), findsOneWidget);
    await tester.runAsync(() async {
      await tester.tap(find.byKey(const ValueKey('importAdd')));
      for (var i = 0; i < 40 && importer.state.items.isNotEmpty; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 50));
      }
    });
    await tester.pump();
    expect(money.state.book.balanceOf('rajhi'), rajhi + sar(1700));
    expect(money.state.book.balanceOf('wallet'), wallet - sar(1700));
    expect(money.state.entries.last.template, EntryTemplate.transfer);
  });

  testWidgets('an imported row: a move between accounts can be taken back, and the row put on another card', (tester) async {
    await tester.runAsync(seed);
    size(tester, const Size(390, 2400));
    final l10n = await AppLocalizations.delegate.load(const Locale('en'));
    await tester.pumpWidget(wrap(const ImportReviewScreen(), const Locale('en')));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.text('SALARY NOVEMBER'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('importRowCategory')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('importPick-wallet')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('importRowDone')));
    await tester.pumpAndSettle();
    expect(find.textContaining(l10n.importTransferWith('Wallet')), findsOneWidget);

    // Tapping the ticked account again takes the move back, and the row
    // is an ordinary one again.
    await tester.tap(find.text('SALARY NOVEMBER'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('importRowCategory')));
    await tester.pumpAndSettle();
    final wallet = find.byKey(const ValueKey('importPick-wallet'));
    expect(find.descendant(of: wallet, matching: find.byIcon(Icons.check)), findsOneWidget);
    await tester.tap(wallet);
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('importRowDone')), findsOneWidget);
    expect(find.descendant(of: find.byKey(const ValueKey('importRowCategory')), matching: find.text(l10n.importTransferWith('Wallet'))), findsNothing);
    await tester.tap(find.byKey(const ValueKey('importRowDone')));
    await tester.pumpAndSettle();
    expect(find.textContaining(l10n.importTransferWith('Wallet')), findsNothing);

    // The card or account it was on can be changed from the same sheet.
    await tester.tap(find.text('SALARY NOVEMBER'));
    await tester.pumpAndSettle();
    final account = find.byKey(const ValueKey('importRowAccount'));
    expect(find.descendant(of: account, matching: find.text('Al Rajhi current account')), findsOneWidget);
    // The file holds more rows, and they go with it.
    expect(find.text(l10n.importRowAccountWholeFile), findsOneWidget);
    await tester.tap(account);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('importMoveTo-visa')));
    await tester.pumpAndSettle();
    expect(find.descendant(of: account, matching: find.text('Visa Signature')), findsOneWidget);
    // The account it is now on is no longer offered as the other side.
    await tester.tap(find.byKey(const ValueKey('importRowCategory')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('importPick-visa')), findsNothing);
    expect(find.byKey(const ValueKey('importPick-rajhi')), findsOneWidget);
    await tester.tapAt(const Offset(195, 20));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('importRowDone')));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    // The rows now sit under the card.
    await tester.tap(find.text('SALARY NOVEMBER'));
    await tester.pumpAndSettle();
    expect(find.descendant(of: find.byKey(const ValueKey('importRowAccount')), matching: find.text('Visa Signature')), findsOneWidget);
  });

  testWidgets('an imported row can be set as lent to someone new or as a repayment, and taken back', (tester) async {
    await tester.runAsync(seed);
    size(tester, const Size(390, 2800));
    final l10n = await AppLocalizations.delegate.load(const Locale('en'));
    await tester.pumpWidget(wrap(const ImportReviewScreen(), const Locale('en')));
    await tester.pump(const Duration(milliseconds: 300));

    // Money out: lent to someone who is not in the book yet.
    await tester.tap(find.text('PANDA RIYADH'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('importRowCategory')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('importPerson-lent')), findsOneWidget);
    expect(find.byKey(const ValueKey('importPerson-borrowed')), findsNothing);
    await tester.tap(find.byKey(const ValueKey('importPerson-lent')));
    await tester.pumpAndSettle();
    await tester.enterText(find.descendant(of: find.byKey(const ValueKey('importPersonName')), matching: find.byType(TextField)), 'Omar');
    await tester.tap(find.byKey(const ValueKey('importPersonSave')));
    await tester.pump();
    // Saving the new person is real work on the book.
    for (var i = 0; i < 40 && !money.state.accounts.any((a) => a.name == 'Omar'); i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
      await tester.pump();
    }
    await tester.pumpAndSettle();
    expect(money.state.accounts.where((a) => a.name == 'Omar').single.type, AccountType.receivable);
    expect(find.descendant(of: find.byKey(const ValueKey('importRowCategory')), matching: find.text('${l10n.tplLent} · Omar')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('importRowDone')));
    await tester.pumpAndSettle();
    expect(find.textContaining('${l10n.tplLent} · Omar'), findsOneWidget);

    // It is ticked with the name under it, and tapping it again takes it back.
    await tester.tap(find.text('PANDA RIYADH'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('importRowCategory')));
    await tester.pumpAndSettle();
    final lent = find.byKey(const ValueKey('importPerson-lent'));
    expect(find.descendant(of: lent, matching: find.text('Omar')), findsOneWidget);
    expect(find.descendant(of: lent, matching: find.byIcon(Icons.check)), findsOneWidget);
    await tester.tap(lent);
    await tester.pumpAndSettle();
    expect(find.descendant(of: find.byKey(const ValueKey('importRowCategory')), matching: find.textContaining('Omar')), findsNothing);
    await tester.tap(find.byKey(const ValueKey('importRowDone')));
    await tester.pumpAndSettle();
    expect(find.textContaining('${l10n.tplLent} · Omar'), findsNothing);

    // Money in: a repayment from someone who owes.
    await tester.tap(find.text('SALARY NOVEMBER'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('importRowCategory')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('importPerson-lent')), findsNothing);
    await tester.tap(find.byKey(const ValueKey('importPerson-repaymentIn')));
    await tester.pumpAndSettle();
    final faisal = money.state.accounts.firstWhere((a) => a.name == 'Faisal' && a.type == AccountType.receivable);
    await tester.tap(find.byKey(ValueKey('importPersonPick-${faisal.id}')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('importRowDone')));
    await tester.pumpAndSettle();
    expect(find.textContaining('${l10n.tplRepaymentIn} · Faisal'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('the import review in Arabic on a narrow phone: the balance offer fits', (tester) async {
    await tester.runAsync(seed);
    size(tester, const Size(320, 2400));
    await tester.pumpWidget(wrap(const ImportReviewScreen(), const Locale('ar')));
    await tester.pump(const Duration(milliseconds: 300));
    expect(_balanceOffer, findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a screenshot of only a balance offers the correction ticked, and applies it', (tester) async {
    await tester.runAsync(seed);
    size(tester, const Size(390, 1200));
    final l10n = await AppLocalizations.delegate.load(const Locale('en'));
    await tester.runAsync(() async {
      await importer.close();
      importer = ImportCubit(
        inbox: FolderInbox(folders: [Directory('${dir.path}/screen')..createSync()]),
        recognition: _AccountScreen(),
        wasImported: money.wasImported,
        languages: () => const ['en-US'],
      );
      await importer.addFiles([('IMG_3001.png', [4, 5, 6])]);
      for (var i = 0; i < 40 && importer.state.reading; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 50));
      }
    });
    expect(importer.state.items.single.rows, isEmpty);
    // Home says there is a balance to check, not that nothing was found.
    await tester.pumpWidget(wrap(const Scaffold(body: ImportBanner()), const Locale('en')));
    await tester.pump();
    expect(find.text(l10n.importReadyBalance), findsOneWidget);
    await tester.pumpWidget(wrap(const ImportReviewScreen(), const Locale('en')));
    await tester.pump(const Duration(milliseconds: 300));
    // No account number on the screen: the account with the most
    // statements is offered.
    expect(find.byKey(const ValueKey('importAccount-rajhi')), findsOneWidget);
    final offer = tester.widget<CheckboxListTile>(_balanceOffer);
    expect(offer.value, isTrue);
    expect(find.text(l10n.importApplyBalance), findsOneWidget);
    // The account has history, so the difference can go either way; the
    // opening balance is offered first.
    expect(tester.widget<RadioGroup<BalanceWay>>(find.byType(RadioGroup<BalanceWay>)).groupValue, BalanceWay.opening);
    final entriesBefore = money.state.book.entries.length;
    await tester.runAsync(() async {
      await tester.tap(find.byKey(const ValueKey('importAdd')));
      for (var i = 0; i < 40 && importer.state.items.isNotEmpty; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 50));
      }
    });
    await tester.pump();
    expect(money.state.book.balanceOf('rajhi'), sar(25000));
    expect(money.state.book.entries, hasLength(entriesBefore), reason: 'the opening balance changed; nothing was added');
    expect(tester.takeException(), isNull);
  });

  for (final way in BalanceWay.values) {
    testWidgets('checking a balance by ${way.name}', (tester) async {
      await tester.runAsync(seed);
      size(tester, const Size(390, 1600));
      final l10n = await AppLocalizations.delegate.load(const Locale('en'));
      await tester.pumpWidget(wrap(const AccountDetailScreen(accountId: 'wallet'), const Locale('en')));
      await tester.pump(const Duration(milliseconds: 300));
      final entriesBefore = money.state.book.entries.length;
      final spentBefore = money.state.book.balanceOf('category.other');
      await tester.tap(find.text(l10n.accountCountCash));
      await tester.pumpAndSettle();
      expect(tester.widget<RadioGroup<BalanceWay>>(find.byType(RadioGroup<BalanceWay>)).groupValue, BalanceWay.transaction);
      await tester.enterText(find.byType(TextField).last, '800');
      if (way == BalanceWay.opening) await tester.tap(find.byKey(const ValueKey('balanceWay-opening')));
      await tester.pump();
      await tester.tap(find.text(l10n.commonDone));
      await tester.pump();
      for (var i = 0; i < 40 && money.state.book.balanceOf('wallet') != sar(800); i++) {
        await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
        await tester.pump();
      }
      expect(money.state.book.balanceOf('wallet'), sar(800));
      if (way == BalanceWay.opening) {
        expect(money.state.book.entries, hasLength(entriesBefore));
        expect(money.state.book.balanceOf('category.other'), spentBefore);
      } else {
        expect(money.state.book.entries, hasLength(entriesBefore + 1));
        expect(money.state.book.balanceOf('category.other'), spentBefore + sar(92.31));
      }
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  }

  group('pasting a screenshot', () {
    final messenger = TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    tearDown(() => messenger.setMockMethodCallHandler(PastedFiles.channel, null));

    Widget opener() => Builder(builder: (context) => Scaffold(body: TextButton(onPressed: () => showImportSheet(context), child: const Text('open'))));

    testWidgets('is offered when the clipboard has a file or screenshot, and imports them', (tester) async {
      await tester.runAsync(seed);
      size(tester, const Size(390, 1200));
      final l10n = await AppLocalizations.delegate.load(const Locale('en'));
      messenger.setMockMethodCallHandler(PastedFiles.channel, (call) async => call.method == 'hasPastedFile');
      final before = importer.state.items.length;
      await tester.pumpWidget(wrap(opener(), const Locale('en')));
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      expect(find.text(l10n.importFromClipboard), findsOneWidget);
      expect(find.byKey(const ValueKey('importPaste')), findsOneWidget);
      // The system Paste button sends the image; the sheet closes and the
      // file is added.
      await messenger.handlePlatformMessage(
        PastedFiles.pastes.name,
        PastedFiles.pastes.codec.encodeMethodCall(MethodCall('pasted', [
          {'ext': 'png', 'bytes': Uint8List.fromList([9, 9, 9])},
          {'name': 'November statement', 'ext': 'pdf', 'bytes': Uint8List.fromList([7, 7])},
        ])),
        (_) {},
      );
      for (var i = 0; i < 100 && importer.state.items.length < before + 2; i++) {
        await tester.pump(const Duration(milliseconds: 100));
        await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
      }
      await tester.pump(const Duration(milliseconds: 300));
      // A screenshot without a name is named for when it was pasted; a
      // copied file keeps its own name.
      final pasted = importer.state.items.where((i) => i.file.name.startsWith(l10n.importPastedName)).single.file;
      expect(pasted.extension, 'png');
      expect(importer.state.items.where((i) => i.file.name == 'November statement.pdf'), hasLength(1));
      expect(find.byType(ImportReviewScreen), findsOneWidget);
    });

    testWidgets('is not offered when the clipboard has nothing to import', (tester) async {
      await tester.runAsync(seed);
      size(tester, const Size(390, 1200));
      final l10n = await AppLocalizations.delegate.load(const Locale('en'));
      messenger.setMockMethodCallHandler(PastedFiles.channel, (call) async => call.method == 'hasPastedFile' ? false : null);
      await tester.pumpWidget(wrap(opener(), const Locale('en')));
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      expect(find.text(l10n.importFromPhotos), findsOneWidget);
      expect(find.text(l10n.importFromClipboard), findsNothing);
    });
  });

  group('bank messages', () {
    final messenger = TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    tearDown(() {
      debugDefaultTargetPlatformOverride = null;
      messenger.setMockMethodCallHandler(BankMessages.sms, null);
      messenger.setMockMethodCallHandler(PastedFiles.channel, null);
    });

    testWidgets('Android: turning it on asks for the permission, then recent messages can be brought in', (tester) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.android;
      await tester.runAsync(seed);
      size(tester, const Size(320, 900));
      final l10n = await AppLocalizations.delegate.load(const Locale('ar'));
      final calls = <String>[];
      var on = false;
      messenger.setMockMethodCallHandler(BankMessages.sms, (call) async {
        calls.add(call.method);
        if (call.method == 'enable') on = true;
        if (call.method == 'disable') on = false;
        if (call.method == 'importRecent') return 0;
        return {'granted': on, 'enabled': on};
      });
      await tester.pumpWidget(wrap(const BankMessagesScreen(), const Locale('ar')));
      await tester.pump(const Duration(milliseconds: 300));
      expect(tester.takeException(), isNull);
      expect(tester.widget<ListTile>(find.byKey(const ValueKey('bankMessagesRecent'))).enabled, isFalse);

      await tester.tap(find.byKey(const ValueKey('bankMessagesSwitch')));
      await tester.pump(const Duration(milliseconds: 300));
      expect(calls, ['status', 'enable']);
      expect(tester.widget<SwitchListTile>(find.byKey(const ValueKey('bankMessagesSwitch'))).value, isTrue);

      await tester.tap(find.byKey(const ValueKey('bankMessagesRecent')));
      for (var i = 0; i < 50 && find.text(l10n.bankMessagesFound(0)).evaluate().isEmpty; i++) {
        await tester.pump(const Duration(milliseconds: 100));
        await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
      }
      expect(calls.last, 'importRecent');
      expect(find.text(l10n.bankMessagesFound(0)), findsOneWidget);
      debugDefaultTargetPlatformOverride = null;
    });

    /// A bank message in the inbox, as the SMS receiver or the Shortcuts
    /// action writes it.
    Future<void> message(String id, String text, {String? sender}) async {
      final folder = Directory('${dir.path}/inbox/$id')..createSync(recursive: true);
      File('${folder.path}/Bank message.txt').writeAsStringSync(text);
      File('${folder.path}/meta.json').writeAsStringSync(jsonEncode({
        'name': 'Bank message.txt',
        'receivedAt': DateTime.now().toUtc().toIso8601String(),
        'kind': 'message',
        'sender': ?sender,
      }));
    }

    Future<void> readInbox() async {
      await importer.checkInbox();
      for (var i = 0; i < 40 && importer.state.reading; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 50));
      }
    }

    testWidgets('messages from two banks wait in two accounts, and each sender is remembered', (tester) async {
      await tester.runAsync(() async {
        await seed();
        await importer.remove(importer.state.items.map((i) => i.id));
        await money.giveStatementRefs(money.state.book.accounts['visa']!, ['card:7712']);
        await message('m1', 'POS Purchase\nCard: XX7712\nAmount: SAR 88.00\nAt: Jarir Bookstore', sender: 'CardBank');
        await message('m2', 'Purchase of SAR 30.00 at KUDU OLAYA', sender: 'HomeBank');
        await readInbox();
      });
      size(tester, const Size(390, 2000));
      final l10n = await AppLocalizations.delegate.load(const Locale('en'));
      final rajhi = money.state.book.balanceOf('rajhi'), visa = money.state.book.balanceOf('visa');
      await tester.pumpWidget(wrap(const ImportReviewScreen(), const Locale('en')));
      await tester.pump(const Duration(milliseconds: 300));
      // The card's message goes to the card; the other to the bank account.
      expect(find.byKey(const ValueKey('importAccount-visa')), findsOneWidget);
      expect(find.byKey(const ValueKey('importAccount-rajhi')), findsOneWidget);
      expect(find.text(l10n.importMessageFrom('CardBank')), findsOneWidget);
      // Both came with their sender: no Shortcuts tip.
      expect(find.byKey(const ValueKey('importNoSender')), findsNothing);
      expect(find.text(l10n.importAddCount(2)), findsOneWidget);
      await tester.runAsync(() async {
        await tester.tap(find.byKey(const ValueKey('importAdd')));
        for (var i = 0; i < 40 && importer.state.items.isNotEmpty; i++) {
          await Future<void>.delayed(const Duration(milliseconds: 50));
        }
      });
      await tester.pump();
      expect(money.state.book.balanceOf('visa'), visa + sar(88));
      expect(money.state.book.balanceOf('rajhi'), rajhi - sar(30));
      expect(money.state.settings.messageSenders, {'cardbank': 'visa', 'homebank': 'rajhi'});
      expect(tester.takeException(), isNull);
    });

    testWidgets('one message is added and another skipped, each on its own', (tester) async {
      await tester.runAsync(() async {
        await seed();
        await importer.remove(importer.state.items.map((i) => i.id));
        await money.giveStatementRefs(money.state.book.accounts['visa']!, ['card:7712']);
        await message('m1', 'POS Purchase\nCard: XX7712\nAmount: SAR 88.00\nAt: Jarir Bookstore', sender: 'CardBank');
        await message('m2', 'Purchase of SAR 30.00 at KUDU OLAYA', sender: 'HomeBank');
        await readInbox();
      });
      size(tester, const Size(390, 2000));
      final l10n = await AppLocalizations.delegate.load(const Locale('en'));
      final rajhi = money.state.book.balanceOf('rajhi'), visa = money.state.book.balanceOf('visa');
      await tester.pumpWidget(wrap(const ImportReviewScreen(), const Locale('en')));
      await tester.pump(const Duration(milliseconds: 300));
      Future<void> tapUntil(Finder button, int left) async {
        await tester.tap(button);
        await _untilSaved(tester, l10n, () => importer.state.items.length == left);
      }

      // The card's message is added: it leaves the inbox, remembered, and
      // its sender is learned. The other still waits.
      await tapUntil(find.byTooltip(l10n.importAddRow).first, 1);
      expect(money.state.book.balanceOf('visa'), visa + sar(88));
      expect(money.state.settings.importedHashes, hasLength(1));
      expect(money.state.settings.messageSenders, {'cardbank': 'visa'});
      expect(find.text(l10n.importMessageFrom('HomeBank')), findsOneWidget);
      expect(find.text(l10n.importAddCount(1)), findsOneWidget);

      // The other is skipped: gone, with nothing added or remembered.
      await tapUntil(find.byTooltip(l10n.importSkipRow).first, 0);
      expect(money.state.book.balanceOf('rajhi'), rajhi);
      expect(money.state.settings.importedHashes, hasLength(1));
      expect(importer.state.isEmpty, isTrue);
      expect(tester.takeException(), isNull);
    });

    testWidgets('one message moves to another account on its own', (tester) async {
      await tester.runAsync(() async {
        await seed();
        await importer.remove(importer.state.items.map((i) => i.id));
        await message('m1', 'Purchase of SAR 12.00 at CORNER CAFE');
        await message('m2', 'Purchase of SAR 30.00 at KUDU OLAYA');
        await readInbox();
      });
      size(tester, const Size(390, 2000));
      final wallet = money.state.book.balanceOf('wallet');
      await tester.pumpWidget(wrap(const ImportReviewScreen(), const Locale('en')));
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.byKey(const ValueKey('importAccount-rajhi')), findsOneWidget);
      // Without a sender, the tip says how to pass it.
      expect(find.byKey(const ValueKey('importNoSender')), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('importMove-m1')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('importMoveTo-wallet')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('importAccount-wallet')), findsOneWidget);
      await tester.runAsync(() async {
        await tester.tap(find.byKey(const ValueKey('importAdd')));
        for (var i = 0; i < 40 && importer.state.items.isNotEmpty; i++) {
          await Future<void>.delayed(const Duration(milliseconds: 50));
        }
      });
      await tester.pump();
      expect(money.state.book.balanceOf('wallet'), wallet - sar(12));
      // No sender, nothing to remember.
      expect(money.state.settings.messageSenders, isEmpty);
    });

    testWidgets('a message row opens on the bank\'s own words, with what was read marked', (tester) async {
      const text = 'POS Purchase\nCard: XX7712\nAmount: SAR 1,980.00\nAt: Jarir Bookstore';
      await tester.runAsync(() async {
        await seed();
        await importer.remove(importer.state.items.map((i) => i.id));
        await message('m1', text, sender: 'CardBank');
        await readInbox();
      });
      size(tester, const Size(390, 2000));
      final l10n = await AppLocalizations.delegate.load(const Locale('en'));
      await tester.pumpWidget(wrap(const ImportReviewScreen(), const Locale('en')));
      await tester.pump(const Duration(milliseconds: 300));
      final row = importer.state.items.single.rows.single;
      await tester.tap(find.text(row.description.isEmpty ? row.detail : row.description));
      await tester.pumpAndSettle();
      // The message is read from the inbox.
      final original = find.byKey(const ValueKey('importRowOriginal'));
      for (var i = 0; i < 40 && original.evaluate().isEmpty; i++) {
        await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
        await tester.pump();
      }
      expect(find.descendant(of: original, matching: find.text(l10n.importMessageFrom('CardBank'))), findsOneWidget);
      final shown = tester.widget<SelectableText>(find.descendant(of: original, matching: find.byType(SelectableText))).textSpan!;
      expect(shown.toPlainText(), text);
      final marked = [for (final span in shown.children!) if (span.style != null) span.toPlainText()];
      expect(marked, contains('1,980.00'));
      expect(find.text(l10n.importRowRead), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('a corrected message teaches its sender\'s shape', (tester) async {
      await tester.runAsync(() async {
        await seed();
        await importer.remove(importer.state.items.map((i) => i.id));
        await message('m1', 'Card 9921 used\nSAR 75.00\nMAX SPORTS JEDDAH\nBal SAR 1,200.00', sender: 'ACME');
        await readInbox();
      });
      size(tester, const Size(390, 2000));
      await tester.pumpWidget(wrap(const ImportReviewScreen(), const Locale('en')));
      await tester.pump(const Duration(milliseconds: 300));
      final row = importer.state.items.single.rows.single;
      await tester.tap(find.text(row.description.isEmpty ? row.detail : row.description));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const ValueKey('importRowName')), 'MAX SPORTS JEDDAH');
      await tester.enterText(find.byKey(const ValueKey('importRowAmount')), '75');
      await tester.tap(find.byKey(const ValueKey('importRowDone')));
      await tester.pumpAndSettle();
      await tester.runAsync(() async {
        await tester.tap(find.byKey(const ValueKey('importAdd')));
        for (var i = 0; i < 40 && importer.state.items.isNotEmpty; i++) {
          await Future<void>.delayed(const Duration(milliseconds: 50));
        }
      });
      await tester.pump();
      expect(money.state.settings.messageShapes, hasLength(1));

      // The next message from ACME is read the way the person showed.
      await tester.runAsync(() async {
        await importer.close();
        importer = ImportCubit(
          inbox: FolderInbox(folders: [Directory('${dir.path}/inbox')]),
          recognition: _PdfRecognition(),
          wasImported: money.wasImported,
          languages: () => const ['en-US'],
          shapes: () => money.state.settings.messageShapes,
        );
        await message('m2', 'Card 9921 used\nSAR 12.50\nBLUE CAFE\nBal SAR 1,187.50', sender: 'ACME');
        await readInbox();
      });
      final next = importer.state.items.single.rows.single;
      expect(next.amount, -12.5);
      expect(next.description, 'BLUE CAFE');
      expect(next.signGuessed, isFalse);
    });

    testWidgets('Android: the offer on Home asks once', (tester) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.android;
      await tester.runAsync(seed);
      size(tester, const Size(390, 900));
      final calls = <String>[];
      messenger.setMockMethodCallHandler(BankMessages.sms, (call) async {
        calls.add(call.method);
        return {'granted': call.method == 'enable', 'enabled': call.method == 'enable'};
      });
      await tester.pumpWidget(wrap(const Scaffold(body: BankMessagesOffer()), const Locale('en')));
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.byKey(const ValueKey('bankMessagesOffer')), findsOneWidget);
      await tester.runAsync(() async {
        await tester.tap(find.byKey(const ValueKey('bankMessagesOfferAllow')));
        await Future<void>.delayed(const Duration(milliseconds: 200));
      });
      await tester.pump();
      expect(calls, ['status', 'enable']);
      expect(money.state.settings.askedBankMessages, isTrue);
      expect(find.byKey(const ValueKey('bankMessagesOffer')), findsNothing);
      debugDefaultTargetPlatformOverride = null;
    });

    testWidgets('iOS: the Shortcuts steps, and the sheet leads there', (tester) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
      await tester.runAsync(seed);
      size(tester, const Size(390, 1200));
      final l10n = await AppLocalizations.delegate.load(const Locale('en'));
      final opened = <String>[];
      messenger.setMockMethodCallHandler(PastedFiles.channel, (call) async {
        opened.add(call.method);
        return call.method == 'hasPastedFile' ? false : null;
      });
      await tester.pumpWidget(wrap(Builder(builder: (context) => Scaffold(body: TextButton(onPressed: () => showImportSheet(context), child: const Text('open')))), const Locale('en')));
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('importBankMessages')));
      await tester.pumpAndSettle();
      expect(find.byType(BankMessagesScreen), findsOneWidget);
      expect(find.text(l10n.bankMessagesStep4), findsOneWidget);
      expect(find.byKey(const ValueKey('bankMessagesSwitch')), findsNothing);
      // Wallet's automation for Apple Pay, below the messages one.
      expect(find.text(l10n.applePayStep3), findsOneWidget);
      await tester.scrollUntilVisible(find.byKey(const ValueKey('bankMessagesShortcuts')), 200, scrollable: find.byType(Scrollable).last);
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('bankMessagesShortcuts')));
      await tester.pump();
      expect(opened, contains('openShortcuts'));
      debugDefaultTargetPlatformOverride = null;
    });
  });

  group('speaking a transaction', () {
    late _SpokenWords voice;

    /// The app cubit with a mic that hears what the test says.
    Future<void> withVoice() async {
      voice = _SpokenWords();
      final old = app;
      app = AppBlocs(repository: _OfflineRepository(), bookStore: old.sync.bookStore, dictation: voice);
      app.seed(
        initialized: old.app.state.initialized,
        rates: old.market.state.rates,
        fxHistory: old.market.state.fxHistory,
        baseCurrency: old.settings.state.baseCurrency,
      );
      // Only the cubit: the new blocs share the book store, which a full close would pull the cloud store from under.
      await old.app.close();
    }

    Future<void> say(WidgetTester tester, String words, AppLocalizations l10n) async {
      await tester.tap(find.byTooltip(l10n.dictationStart));
      await tester.pump();
      voice.session!.add(DictationPartial(words.split(' ').first));
      await tester.pump();
      expect(find.byKey(const ValueKey('entryHeard')), findsOneWidget);
      voice.session!
        ..add(DictationFinal(words))
        ..close();
      await tester.pump();
      await tester.pump();
    }

    testWidgets('speech can be heard in Arabic while the app is in English, and the pick is remembered', (tester) async {
      await tester.runAsync(seed);
      await withVoice();
      SharedPreferences.setMockInitialValues({});
      app.settings.preferences = await Preferences.create();
      size(tester, const Size(390, 1400));
      final l10n = await AppLocalizations.delegate.load(const Locale('en'));
      await tester.pumpWidget(wrap(const EntryEditorScreen(kind: EntryKind.spend), const Locale('en')));
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.descendant(of: find.byKey(const ValueKey('speechLanguage')), matching: find.text('EN')), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('speechLanguage')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('speechLanguage-ar')));
      await tester.pumpAndSettle();
      expect(app.settings.state.speechLanguage, 'ar');
      expect(app.settings.preferences.speechLanguage, 'ar');
      expect(find.descendant(of: find.byKey(const ValueKey('speechLanguage')), matching: find.text('AR')), findsOneWidget);

      await say(tester, 'صرفت ٤٥ في بنده', l10n);
      expect(voice.heardIn.single, startsWith('ar-'));
      expect(find.widgetWithText(TextField, '45'), findsOneWidget);
      expect(find.widgetWithText(TextField, 'بنده'), findsOneWidget);
    });

    testWidgets('a spend fills in as said, with the category it usually has, and saves only on Save', (tester) async {
      await tester.runAsync(seed);
      await withVoice();
      size(tester, const Size(390, 1400));
      final l10n = await AppLocalizations.delegate.load(const Locale('en'));
      final before = money.state.book.entries.length;
      await tester.pumpWidget(wrap(const EntryEditorScreen(kind: EntryKind.spend), const Locale('en')));
      await tester.pump(const Duration(milliseconds: 300));
      await say(tester, 'Spent 45.50 at Panda with Visa yesterday', l10n);
      expect(find.text('\u201cSpent 45.50 at Panda with Visa yesterday\u201d'), findsOneWidget);
      expect(find.widgetWithText(TextField, '45.50'), findsOneWidget);
      expect(find.widgetWithText(TextField, 'Panda'), findsOneWidget);
      expect(money.state.book.entries, hasLength(before));

      await tester.tap(find.text(l10n.holdingsSave));
      for (var i = 0; i < 50 && money.state.book.entries.length == before; i++) {
        await tester.pump(const Duration(milliseconds: 100));
        await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
      }
      final saved = money.state.entriesNewestFirst.firstWhere((e) => e.merchant == 'Panda' && e.lines.any((l) => l.accountId == 'visa'));
      final now = DateTime.now();
      expect(saved.date, DateTime(now.year, now.month, now.day - 1));
      expect(saved.lines.firstWhere((l) => l.accountId == 'visa').amount, -sar(45.50));
      expect(saved.lines.any((l) => l.accountId == 'category.groceries'), isTrue);
    });

    testWidgets('a transfer moves to its tab with both accounts; nothing understood says so', (tester) async {
      await tester.runAsync(seed);
      await withVoice();
      size(tester, const Size(390, 1400));
      final l10n = await AppLocalizations.delegate.load(const Locale('en'));
      await tester.pumpWidget(wrap(const EntryEditorScreen(kind: EntryKind.spend), const Locale('en')));
      await tester.pump(const Duration(milliseconds: 300));
      await say(tester, 'transferred 500 from Al Rajhi to my wallet', l10n);
      expect(tester.widget<SegmentedButton<EntryKind>>(find.byKey(const ValueKey('entryKindTabs'))).selected, {EntryKind.transfer});
      expect(find.widgetWithText(TextField, '500'), findsOneWidget);
      expect(find.textContaining('Al Rajhi current account'), findsOneWidget);
      expect(find.textContaining('Wallet'), findsOneWidget);

      await say(tester, 'hello there', l10n);
      expect(find.text(l10n.entryVoiceNothing), findsOneWidget);
      expect(find.widgetWithText(TextField, '500'), findsOneWidget);
    });
  });

  testWidgets('ask me: one answer sorts a merchant\'s entries and, when asked to, is kept as a rule', (tester) async {
    await tester.runAsync(seed);
    size(tester, const Size(390, 2400));
    final l10n = await AppLocalizations.delegate.load(const Locale('en'));
    final rajhi = money.state.book.accounts['rajhi']!;
    final un = money.state.book.accounts[SystemAccount.uncategorized.id]!;
    await tester.runAsync(() async {
      await money.saveEntry(money.builder.spend(rajhi, un, sar(40), DateTime(2026, 11, 1), merchant: 'FT26AA01 - PayeeName Gym Club'));
      await money.saveEntry(money.builder.spend(rajhi, un, sar(40), DateTime(2026, 11, 8), merchant: 'FT26AA02 - PayeeName Gym Club'));
    });

    await tester.pumpWidget(wrap(const MoneyScreen(), const Locale('en')));
    await tester.pump(const Duration(milliseconds: 300));
    // Both entries from the gym are one question.
    expect(find.text(l10n.askMeCount(1)), findsOneWidget);

    await tester.pumpWidget(wrap(const AskMeScreen(), const Locale('en')));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text(l10n.askMerchant('FT26AA02 - PayeeName Gym Club')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('askMeRemember')));
    await tester.pump();
    for (var i = 0; i < 40 && !money.state.settings.askMeRemembers; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
      await tester.pump();
    }
    await tester.tap(find.byKey(const ValueKey('ask-merchant:out:gym club-more')));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.catHealth));
    await tester.pumpAndSettle();
    // The save started from the tap: let its storage finish between frames.
    for (var i = 0; i < 40 && (money.state.uncategorized.isNotEmpty || money.state.settings.merchantRules.isEmpty); i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
      await tester.pump();
    }
    await tester.pumpAndSettle();
    expect(money.state.uncategorized, isEmpty);
    final rule = money.state.settings.merchantRules.single;
    expect(rule.pattern, 'gym club');
    expect(rule.categoryId, 'category.health');
    expect(find.text(l10n.askMeEmpty), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Home shows the import banner while files wait', (tester) async {
    await tester.runAsync(seed);
    size(tester, const Size(390, 3000));
    final l10n = await AppLocalizations.delegate.load(const Locale('en'));
    await tester.pumpWidget(wrap(const HomeScreen(), const Locale('en')));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text(l10n.importBannerTitle), findsOneWidget);
    expect(find.text(l10n.importReadyRows(4)), findsOneWidget);
  });

  testWidgets('Home shows net worth once there is an account, and hides a card from Edit Home', (tester) async {
    await tester.runAsync(seed);
    size(tester, const Size(390, 3000));
    await tester.pumpWidget(wrap(const HomeScreen(), const Locale('en')));
    await tester.pump(const Duration(milliseconds: 600));
    final l10n = await AppLocalizations.delegate.load(const Locale('en'));
    expect(find.text(l10n.sheetAssets), findsWidgets);
    await tester.runAsync(() => money.setCardHidden(HomeCard.assets, true));
    await tester.pump(const Duration(milliseconds: 300));
    expect(money.state.settings.visibleCards, isNot(contains(HomeCard.assets)));
    expect(tester.takeException(), isNull);
  });

  testWidgets('Home draws net worth over time with the ranges, and holdings with their split', (tester) async {
    await tester.runAsync(seed);
    SharedPreferences.setMockInitialValues({});
    app.settings.preferences = (await tester.runAsync(Preferences.create))!;
    final gold = InstrumentCatalog.instrument('metal.XAU')!;
    final silver = InstrumentCatalog.instrument('metal.XAG')!;
    final now = DateTime.now();
    app.seed(
      rates: FXRates(base: 'SAR', rates: const {'SAR': 1, 'EGP': 13, 'USD': 0.2667}, updatedAt: now),
      lots: [
        HoldingLot(id: 'l1', instrumentID: gold.id, quantity: 2, unit: PriceUnit.troyOunce, unitCost: 1900, costCurrency: 'USD', date: DateTime(now.year, now.month - 1)),
        HoldingLot(id: 'l2', instrumentID: silver.id, quantity: 10, unit: PriceUnit.troyOunce, unitCost: 22, costCurrency: 'USD', date: DateTime(now.year, now.month - 1)),
      ],
      seriesByID: {
        gold.id: QuoteSeries(instrumentID: gold.id, quotes: [Quote(instrumentID: gold.id, timestamp: now, canonicalUSD: 2000)]),
        silver.id: QuoteSeries(instrumentID: silver.id, quotes: [Quote(instrumentID: silver.id, timestamp: now, canonicalUSD: 25)]),
      },
      lastRefresh: DateTime(now.year, now.month, now.day, 9, 38),
    );
    size(tester, const Size(390, 3000));
    final l10n = await AppLocalizations.delegate.load(const Locale('en'));
    await tester.pumpWidget(wrap(const HomeScreen(), const Locale('en')));
    await tester.pump(const Duration(milliseconds: 600));

    // The net worth chart, and the ranges switch it without leaving Home.
    expect(find.descendant(of: find.byKey(const ValueKey('netWorthChart')), matching: find.byType(PriceChartView)), findsOneWidget);
    await tester.tap(find.text(displayLabelFor(l10n, ChartRange.year1.labelKey)).first);
    await tester.pump(const Duration(milliseconds: 300));
    expect(app.settings.state.preferredPortfolioRange, ChartRange.year1);
    expect(find.byType(BalanceSheetScreen), findsNothing);

    // Holdings: count and price time, then each holding's share.
    final card = find.byKey(const ValueKey('holdingsCard'));
    expect(card, findsOneWidget);
    expect(find.descendant(of: card, matching: find.textContaining('${l10n.holdingsCount(2)} · ${l10n.pricesAt('09:38')}')), findsOneWidget);
    expect(find.byKey(const ValueKey('holdingsSplit')), findsOneWidget);
    expect(find.descendant(of: card, matching: find.text('94%')), findsOneWidget);
    expect(find.descendant(of: card, matching: find.text('6%')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('an account and a card chart their balance, with their own ranges', (tester) async {
    await tester.runAsync(seed);
    size(tester, const Size(390, 1600));
    final l10n = await AppLocalizations.delegate.load(const Locale('en'));
    for (final id in ['rajhi', 'visa']) {
      await tester.pumpWidget(wrap(AccountDetailScreen(key: ValueKey(id), accountId: id), const Locale('en')));
      await tester.pump(const Duration(milliseconds: 300));
      final chart = find.byKey(const ValueKey('accountBalanceChart'));
      expect(find.descendant(of: chart, matching: find.byType(PriceChartView)), findsOneWidget, reason: id);
      await tester.tap(find.descendant(of: chart, matching: find.text(displayLabelFor(l10n, ChartRange.all.labelKey))));
      await tester.pump();
      expect(find.descendant(of: chart, matching: find.byType(PriceChartView)), findsOneWidget);
    }
    expect(tester.takeException(), isNull);
  });

  testWidgets('lent and borrowed, and own and owe, each show a donut with the net', (tester) async {
    await tester.runAsync(seed);
    size(tester, const Size(390, 3000));
    final l10n = await AppLocalizations.delegate.load(const Locale('en'));
    await tester.pumpWidget(wrap(const HomeScreen(), const Locale('en')));
    await tester.pump(const Duration(milliseconds: 600));
    // Faisal owes 500; nothing is owed to Khalid.
    final people = find.byKey(const ValueKey('peopleDonut'));
    expect(people, findsOneWidget);
    expect(find.descendant(of: people, matching: find.text(l10n.netLabel)), findsOneWidget);
    expect(find.descendant(of: people, matching: find.text(moneyText(500, 'SAR', hidden: false))), findsNWidgets(2));

    await tester.pumpWidget(wrap(const BalanceSheetScreen(), const Locale('en')));
    await tester.pump(const Duration(milliseconds: 300));
    final sheet = find.byKey(const ValueKey('ownOweDonut'));
    expect(find.descendant(of: sheet, matching: find.text(l10n.youOwn)), findsOneWidget);
    expect(find.descendant(of: sheet, matching: find.text(l10n.youOweSide)), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  group('planned payments, categories and budgets', () {
    /// Lets file writes started by a tap finish.
    Future<void> settle(WidgetTester tester, bool Function() done) async {
      for (var i = 0; i < 50 && !done(); i++) {
        await tester.pump(const Duration(milliseconds: 100));
        await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
      }
      await tester.pumpAndSettle();
    }

    testWidgets('planned income: coming in, into an account, under an income category, every month for 12 payments', (tester) async {
      await tester.runAsync(seed);
      size(tester, const Size(390, 1400));
      final l10n = await AppLocalizations.delegate.load(const Locale('en'));
      await tester.pumpWidget(wrap(const RecurringEditorScreen(), const Locale('en')));
      await tester.pumpAndSettle();
      await tester.tap(find.text(l10n.planIn));
      await tester.pumpAndSettle();
      expect(find.text(l10n.planPaidInto), findsOneWidget);
      await tester.enterText(find.widgetWithText(TextField, l10n.accountNameLabel), 'Bonus');
      await tester.enterText(find.widgetWithText(TextField, l10n.entryAmount), '6000');
      await tester.enterText(find.byKey(const ValueKey('planTimes')), '12');
      await tester.tap(find.text(l10n.holdingsSave));
      await settle(tester, () => money.state.recurring.any((r) => r.name == 'Bonus'));
      final bonus = money.state.recurring.firstWhere((r) => r.name == 'Bonus');
      expect(bonus.incoming, isTrue);
      expect(bonus.times, 12);
      expect(bonus.amount, sar(6000));
      expect(money.state.book.accounts[bonus.categoryId]!.side, AccountSide.income);
    });

    testWidgets('an EGP loan paid back in SAR clears the debt by the EGP figure typed, and edits back the same', (tester) async {
      await tester.runAsync(seed);
      late BookAccount omar;
      await tester.runAsync(() async {
        omar = await money.personAccount('Omar', 'EGP', owesMe: true);
        await money.saveEntry(money.builder.lent(money.state.book.accounts['cib']!, omar, MinorUnits.fromMajor(4000, 'EGP'), DateTime.now()));
      });
      size(tester, const Size(390, 1400));
      final l10n = await AppLocalizations.delegate.load(const Locale('en'));
      await tester.pumpWidget(wrap(EntryEditorScreen(kind: EntryKind.repaymentIn, fromAccountId: omar.id, toAccountId: 'rajhi'), const Locale('en')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('entryClears')), findsOneWidget);
      expect(find.text(l10n.entryClearsTheirs), findsOneWidget);
      await tester.enterText(find.widgetWithText(TextField, l10n.entryAmount), '300');
      await tester.enterText(find.descendant(of: find.byKey(const ValueKey('entryClears')), matching: find.byType(TextField)), '4000');
      await tester.tap(find.text(l10n.holdingsSave));
      await settle(tester, () => money.state.book.balanceOf(omar.id) == 0);
      expect(money.state.book.issues, isEmpty);
      final repaid = money.state.book.entries.lastWhere((e) => e.template == EntryTemplate.repaymentIn);
      await tester.pumpWidget(const SizedBox()); // Save closed the only page.
      await tester.pumpWidget(wrap(EntryEditorScreen(kind: EntryKind.repaymentIn, existing: repaid), const Locale('en')));
      await tester.pumpAndSettle();
      expect(find.text('300.00'), findsOneWidget);
      expect(find.text('4,000.00'), findsOneWidget);
    });

    testWidgets('a repayment in the debt\'s own currency has no cleared field', (tester) async {
      await tester.runAsync(seed);
      size(tester, const Size(390, 1400));
      await tester.pumpWidget(wrap(const EntryEditorScreen(kind: EntryKind.repaymentIn, toAccountId: 'rajhi'), const Locale('en')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('entryClears')), findsNothing);
      expect(find.byKey(const ValueKey('entryVoice')), findsNothing, reason: 'voice reads spending, income and transfers only');
    });

    testWidgets('a bank account takes its account number, IBAN and card; a card number moves off the card that had it', (tester) async {
      await tester.runAsync(seed);
      await tester.runAsync(() => money.updateAccount(money.state.book.accounts['visa']!.copyWith(statementRefs: const ['card:4821'])));
      size(tester, const Size(390, 1400));
      final l10n = await AppLocalizations.delegate.load(const Locale('en'));
      await tester.pumpWidget(wrap(AccountEditorScreen(existing: money.state.book.accounts['visa']), const Locale('en')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('accountNumber-card')), findsOneWidget);
      expect(find.byKey(const ValueKey('accountNumber-iban')), findsNothing);
      expect(find.widgetWithText(TextField, '4821'), findsOneWidget, reason: 'the card number it was matched by');

      await tester.pumpWidget(const SizedBox());
      await tester.pumpWidget(wrap(AccountEditorScreen(existing: money.state.book.accounts['rajhi']), const Locale('en')));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const ValueKey('accountNumber-account')), '12');
      await tester.tap(find.text(l10n.holdingsSave));
      await tester.pumpAndSettle();
      expect(find.text(l10n.accountNumberShort), findsOneWidget);

      await tester.enterText(find.byKey(const ValueKey('accountNumber-account')), '');
      await tester.enterText(find.byKey(const ValueKey('accountNumber-iban')), 'SA03 8000 0000 6080 1016 7519');
      await tester.enterText(find.byKey(const ValueKey('accountNumber-card')), '4821');
      await tester.tap(find.text(l10n.holdingsSave));
      await settle(tester, () => money.state.book.accounts['rajhi']!.statementRefs.isNotEmpty);
      expect(money.state.book.accounts['rajhi']!.statementRefs, ['iban:7519/22', 'card:4821']);
      expect(money.state.book.accounts['visa']!.statementRefs, isEmpty);
    });

    testWidgets('a spend marked as lent stays the same transaction, and adds to what that person already owes', (tester) async {
      await tester.runAsync(seed);
      size(tester, const Size(390, 1400));
      final l10n = await AppLocalizations.delegate.load(const Locale('en'));
      final panda = money.state.entries.firstWhere((e) => e.merchant == 'Panda');
      final faisal = money.state.accounts.firstWhere((a) => a.name == 'Faisal');
      final owed = money.state.book.balanceOf(faisal.id);
      final bank = money.state.book.balanceOf('rajhi');
      await tester.pumpWidget(wrap(EntryDetailScreen(entryId: panda.id), const Locale('en')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('markAs-repaymentOut')), findsOneWidget, reason: 'someone is owed, so paying them back is offered');
      await tester.tap(find.byKey(const ValueKey('markAs-lent')));
      await tester.pumpAndSettle();
      expect(find.widgetWithText(TextField, '642.10'), findsOneWidget);
      expect(find.widgetWithText(TextField, 'Panda'), findsOneWidget, reason: 'whom it was paid to is the first guess');
      await tester.enterText(find.descendant(of: find.byKey(const ValueKey('entryPerson')), matching: find.byType(TextField)), ' faisal');
      await tester.tap(find.text(l10n.holdingsSave));
      await settle(tester, () => money.state.entries.any((e) => e.id == panda.id && e.template == EntryTemplate.lent));
      expect(money.state.entries.where((e) => e.id == panda.id), hasLength(1));
      expect(money.state.book.balanceOf(faisal.id), owed + sar(642.10));
      expect(money.state.book.balanceOf('rajhi'), bank, reason: 'the money that left is the same');
      expect(money.state.accounts.where((a) => a.type == AccountType.receivable && a.name.toLowerCase() == 'faisal'), hasLength(1));
    });

    testWidgets('a bill split by shares: the payer\'s shares count, and each share is owed', (tester) async {
      await tester.runAsync(seed);
      size(tester, const Size(390, 1600));
      final l10n = await AppLocalizations.delegate.load(const Locale('en'));
      await tester.pumpWidget(wrap(const BillSplitScreen(), const Locale('en')));
      await tester.pumpAndSettle();
      await tester.enterText(find.widgetWithText(TextField, l10n.splitTotal), '400');
      await tester.tap(find.text(l10n.splitByShares));
      await tester.pumpAndSettle();
      await tester.enterText(find.descendant(of: find.byKey(const ValueKey('splitMyShares')), matching: find.byType(TextField)), '2');
      await tester.enterText(find.descendant(of: find.byKey(const ValueKey('splitPerson0')), matching: find.byType(TextField)), 'Faisal');
      FocusManager.instance.primaryFocus?.unfocus();
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text(l10n.splitAddPerson));
      await tester.tap(find.text(l10n.splitAddPerson));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.byKey(const ValueKey('splitPerson1')));
      await tester.enterText(find.descendant(of: find.byKey(const ValueKey('splitPerson1')), matching: find.byType(TextField)), 'Omar');
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.byKey(const ValueKey('splitMine')));
      expect(find.descendant(of: find.byKey(const ValueKey('splitMine')), matching: find.textContaining('200.00')), findsOneWidget);
      final faisal = money.state.accounts.firstWhere((a) => a.name == 'Faisal');
      final owed = money.state.book.balanceOf(faisal.id);
      await tester.tap(find.text(l10n.holdingsSave));
      await settle(tester, () => money.state.entries.any((e) => e.template == EntryTemplate.billSplit));
      final split = money.state.entries.firstWhere((e) => e.template == EntryTemplate.billSplit);
      final omar = money.state.accounts.firstWhere((a) => a.name == 'Omar');
      expect(money.state.book.balanceOf(faisal.id), owed + sar(100));
      expect(split.lines.firstWhere((l) => l.accountId == omar.id).amount, sar(100));
    });

    testWidgets('someone lent to and borrowed from is one row, netted', (tester) async {
      await tester.runAsync(seed);
      final faisal = money.state.accounts.firstWhere((a) => a.name == 'Faisal');
      final owed = money.state.book.balanceOf(faisal.id);
      await tester.runAsync(() async {
        final them = await money.personAccount('faisal', 'SAR', owesMe: false);
        await money.saveEntry(money.builder.borrowed(money.state.book.accounts['rajhi']!, them, sar(200), DateTime.now()));
      });
      size(tester, const Size(390, 1400));
      await tester.pumpWidget(wrap(const PeopleScreen(), const Locale('en')));
      await tester.pumpAndSettle();
      final row = find.byKey(const ValueKey('person-Faisal-SAR'));
      expect(row, findsOneWidget);
      expect(find.descendant(of: row, matching: find.textContaining(minorText(owed - sar(200), 'SAR', hidden: false))), findsOneWidget);
      await tester.tap(row);
      await tester.pumpAndSettle();
      expect(find.byType(BottomSheet), findsOneWidget, reason: 'which of the two to open');
    });

    testWidgets('changing only the name of an installment keeps how many are left of how many', (tester) async {
      await tester.runAsync(seed);
      final plan = RecurringPayment(id: 'tabby', name: 'Tabby', amount: sar(250), fromAccountId: 'rajhi', categoryId: 'category.shopping', start: DateTime(2026, 9, 20), times: 4, paid: 2);
      await tester.runAsync(() => money.saveRecurring(plan));
      size(tester, const Size(390, 1400));
      final l10n = await AppLocalizations.delegate.load(const Locale('en'));
      await tester.pumpWidget(wrap(RecurringEditorScreen(existing: plan), const Locale('en')));
      await tester.pumpAndSettle();
      await tester.enterText(find.widgetWithText(TextField, l10n.accountNameLabel), 'Tabby phone');
      await tester.tap(find.text(l10n.holdingsSave));
      await settle(tester, () => money.state.recurring.any((r) => r.name == 'Tabby phone'));
      final saved = money.state.recurring.firstWhere((r) => r.id == 'tabby');
      expect((saved.paid, saved.times, saved.next), (2, 4, DateTime(2026, 11, 20)));
    });

    testWidgets('a planned payment is recorded or skipped from its row', (tester) async {
      await tester.runAsync(seed);
      size(tester, const Size(390, 1400));
      await tester.pumpWidget(wrap(const RecurringScreen(), const Locale('en')));
      await tester.pumpAndSettle();
      final rent = money.state.recurring.single;
      final balance = money.state.book.balanceOf('rajhi');
      await tester.tap(find.byKey(ValueKey('plan-${rent.id}')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('planRecord')));
      await settle(tester, () => money.state.recurring.single.paid == rent.paid + 1);
      expect(money.state.book.balanceOf('rajhi'), balance - sar(3500));
      await tester.tap(find.byKey(ValueKey('plan-${rent.id}')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('planSkip')));
      await settle(tester, () => money.state.recurring.single.paid == rent.paid + 2);
      expect(money.state.book.balanceOf('rajhi'), balance - sar(3500), reason: 'skipping records nothing');
    });

    testWidgets('a new category is made from the Category field and picked', (tester) async {
      await tester.runAsync(seed);
      size(tester, const Size(390, 1400));
      final l10n = await AppLocalizations.delegate.load(const Locale('en'));
      await tester.pumpWidget(wrap(const EntryEditorScreen(kind: EntryKind.spend), const Locale('en')));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(DropdownButtonFormField<String>, l10n.entryCategory));
      await tester.pumpAndSettle();
      await tester.tap(find.text(l10n.categoryNew).last);
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const ValueKey('categoryName')), 'Pets');
      await tester.tap(find.text(l10n.holdingsSave).last);
      await settle(tester, () => money.state.categories(AccountSide.spending).any((c) => c.name == 'Pets'));
      expect(find.text('Pets'), findsOneWidget, reason: 'the new category is the one picked');
    });

    testWidgets('Budget has a New budget row first: it makes the category, then asks for its amount', (tester) async {
      await tester.runAsync(seed);
      final l10n = await AppLocalizations.delegate.load(const Locale('en'));
      await tester.pumpWidget(wrap(const BudgetScreen(), const Locale('en')));
      await tester.pumpAndSettle();
      // Seen without scrolling.
      expect(tester.getTopLeft(find.byKey(const ValueKey('budgetAdd'))).dy, lessThan(tester.getTopLeft(find.text('Groceries')).dy));
      await tester.tap(find.byKey(const ValueKey('budgetAdd')));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const ValueKey('categoryName')), 'Pets');
      await tester.tap(find.text(l10n.holdingsSave).last);
      for (var i = 0; i < 40 && !money.state.accounts.any((a) => a.name == 'Pets'); i++) {
        await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
        await tester.pump();
      }
      await tester.pumpAndSettle();
      final pets = money.state.accounts.firstWhere((a) => a.name == 'Pets');
      expect(pets.side, AccountSide.spending);
      // The amount is asked for straight away.
      expect(find.text(l10n.budgetFor('Pets')), findsOneWidget);
      await tester.enterText(find.widgetWithText(TextField, l10n.budgetMonthly), '300');
      await tester.tap(find.text(l10n.holdingsSave).last);
      for (var i = 0; i < 40 && money.state.settings.budgets[pets.id] == null; i++) {
        await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
        await tester.pump();
      }
      await tester.pumpAndSettle();
      expect(money.state.settings.budgets[pets.id], sar(300));
      expect(tester.takeException(), isNull);
    });

    testWidgets('Categories has a clear add row for each side', (tester) async {
      await tester.runAsync(seed);
      size(tester, const Size(390, 2000));
      final l10n = await AppLocalizations.delegate.load(const Locale('en'));
      await tester.pumpWidget(wrap(const CategoriesScreen(), const Locale('en')));
      await tester.pumpAndSettle();
      expect(find.text(l10n.categoryAddSpending), findsOneWidget);
      expect(find.text(l10n.categoryAddIncome), findsOneWidget);
    });

    testWidgets('Left to spend leaves room for planned payments in budgeted categories', (tester) async {
      await tester.runAsync(seed);
      await tester.runAsync(() => money.setBudget('category.home', sar(4000)));
      size(tester, const Size(390, 3000));
      final l10n = await AppLocalizations.delegate.load(const Locale('en'));
      await tester.pumpWidget(wrap(const HomeScreen(), const Locale('en')));
      await tester.pump(const Duration(milliseconds: 600));
      final row = find.byKey(const ValueKey('leftToSpend'));
      expect(find.descendant(of: row, matching: find.textContaining(l10n.plannedThisMonth('').trim())), findsOneWidget);
    });

    testWidgets('Budget and Planned payments are on Money even before they are turned on', (tester) async {
      await tester.runAsync(seed);
      await tester.runAsync(() => money.setFeatures({}));
      size(tester, const Size(390, 3000));
      final l10n = await AppLocalizations.delegate.load(const Locale('en'));
      await tester.pumpWidget(wrap(const MoneyScreen(), const Locale('en')));
      await tester.pump(const Duration(milliseconds: 600));
      expect(find.text(l10n.featBudget), findsWidgets);
      expect(find.text(l10n.featRecurring), findsWidgets);
    });
  });
}

/// The review's balance offer, one per account (`importBalance-<id>`).
final _balanceOffer = find.byWidgetPredicate((w) => w.key is ValueKey<String> && (w.key! as ValueKey<String>).value.startsWith('importBalance-'));

/// Waits for a row's own Add or Skip on the import review to finish: until
/// [done] holds and the rows that are left can be acted on again.
Future<void> _untilSaved(WidgetTester tester, AppLocalizations l10n, bool Function() done) async {
  for (var i = 0; i < 60; i++) {
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
    await tester.pump();
    final left = find.byTooltip(l10n.importAddRow);
    final saving = left.evaluate().isNotEmpty && tester.widget<IconButton>(find.ancestor(of: left.first, matching: find.byType(IconButton)).first).onPressed == null;
    if (done() && !saving) return;
  }
}
