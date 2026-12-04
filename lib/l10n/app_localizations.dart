import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';
import 'app_localizations_es.dart';
import 'app_localizations_fr.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('en'),
    Locale('es'),
    Locale('fr'),
  ];

  /// App name shown in the OS and the root navigation bar.
  ///
  /// In en, this message translates to:
  /// **'Qima'**
  String get appTitle;

  /// Bottom navigation / navigation rail label for the watchlist tab.
  ///
  /// In en, this message translates to:
  /// **'Watchlist'**
  String get navWatchlist;

  /// No description provided for @watchlistAdd.
  ///
  /// In en, this message translates to:
  /// **'Add to watchlist'**
  String get watchlistAdd;

  /// No description provided for @watchlistEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Your watchlist is empty'**
  String get watchlistEmptyTitle;

  /// No description provided for @watchlistEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'Add metals, crypto, stocks, or currencies to start tracking prices.'**
  String get watchlistEmptyMessage;

  /// No description provided for @watchlistFilterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get watchlistFilterAll;

  /// No description provided for @addTitle.
  ///
  /// In en, this message translates to:
  /// **'Add to watchlist'**
  String get addTitle;

  /// No description provided for @addSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search, or describe a purchase'**
  String get addSearchHint;

  /// No description provided for @addWatchSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search gold, Bitcoin, AAPL…'**
  String get addWatchSearchHint;

  /// No description provided for @addSearchCustomTickerTitle.
  ///
  /// In en, this message translates to:
  /// **'Add “{query}” as a custom ticker'**
  String addSearchCustomTickerTitle(String query);

  /// Under a search result that matched by another name, e.g. Spanish "Oro" for Gold
  ///
  /// In en, this message translates to:
  /// **'Also “{alias}”'**
  String addSearchMatchedAlias(String alias);

  /// No description provided for @addSearchCustomTickerSubtitle.
  ///
  /// In en, this message translates to:
  /// **'For stocks, ETFs or indices not listed here'**
  String get addSearchCustomTickerSubtitle;

  /// No description provided for @addSearchNoResultsTitle.
  ///
  /// In en, this message translates to:
  /// **'No matches for “{query}”'**
  String addSearchNoResultsTitle(String query);

  /// No description provided for @addSearchNoResultsMessage.
  ///
  /// In en, this message translates to:
  /// **'Nothing in the catalog matches that. You can still add it as a custom ticker.'**
  String get addSearchNoResultsMessage;

  /// No description provided for @addSearchNoResultsButton.
  ///
  /// In en, this message translates to:
  /// **'Add {query} as custom ticker'**
  String addSearchNoResultsButton(String query);

  /// No description provided for @addedToWatchlist.
  ///
  /// In en, this message translates to:
  /// **'{name} added to watchlist'**
  String addedToWatchlist(String name);

  /// No description provided for @alreadyInWatchlist.
  ///
  /// In en, this message translates to:
  /// **'{name} is already in your watchlist'**
  String alreadyInWatchlist(String name);

  /// No description provided for @addCustomTickerTitle.
  ///
  /// In en, this message translates to:
  /// **'Add custom ticker'**
  String get addCustomTickerTitle;

  /// No description provided for @addMarketUs.
  ///
  /// In en, this message translates to:
  /// **'United States'**
  String get addMarketUs;

  /// No description provided for @addMarketSaudi.
  ///
  /// In en, this message translates to:
  /// **'Saudi Arabia'**
  String get addMarketSaudi;

  /// No description provided for @addMarketEgypt.
  ///
  /// In en, this message translates to:
  /// **'Egypt'**
  String get addMarketEgypt;

  /// No description provided for @addMarketOther.
  ///
  /// In en, this message translates to:
  /// **'Other markets'**
  String get addMarketOther;

  /// Row under a shortened list of shares that opens the rest; count is how many the full list holds.
  ///
  /// In en, this message translates to:
  /// **'Show all {count}'**
  String addShowAll(int count);

  /// No description provided for @addCustomTickerSymbol.
  ///
  /// In en, this message translates to:
  /// **'Ticker symbol'**
  String get addCustomTickerSymbol;

  /// No description provided for @addCustomTickerName.
  ///
  /// In en, this message translates to:
  /// **'Display name (optional)'**
  String get addCustomTickerName;

  /// No description provided for @addCustomTickerHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. AAPL, TSLA, VOO'**
  String get addCustomTickerHint;

  /// No description provided for @addCustomTickerSymbolRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter a ticker symbol.'**
  String get addCustomTickerSymbolRequired;

  /// No description provided for @addCustomTickerError.
  ///
  /// In en, this message translates to:
  /// **'Could not verify this ticker. Check the symbol and try again.'**
  String get addCustomTickerError;

  /// No description provided for @addCustomTickerSubmit.
  ///
  /// In en, this message translates to:
  /// **'Add ticker'**
  String get addCustomTickerSubmit;

  /// No description provided for @addCustomTickerConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'This is what the price feed has under this symbol. Add it only if it is the one you mean.'**
  String get addCustomTickerConfirmBody;

  /// No description provided for @addCustomTickerConfirmNo.
  ///
  /// In en, this message translates to:
  /// **'Not this one'**
  String get addCustomTickerConfirmNo;

  /// No description provided for @cardConfigAddToWatchlist.
  ///
  /// In en, this message translates to:
  /// **'Add to watchlist'**
  String get cardConfigAddToWatchlist;

  /// No description provided for @commonCurrency.
  ///
  /// In en, this message translates to:
  /// **'Currency'**
  String get commonCurrency;

  /// No description provided for @currencyPickerSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search currency'**
  String get currencyPickerSearchHint;

  /// No description provided for @detailHoldings.
  ///
  /// In en, this message translates to:
  /// **'Holdings'**
  String get detailHoldings;

  /// No description provided for @detailHistory.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get detailHistory;

  /// No description provided for @detailLoadHistory.
  ///
  /// In en, this message translates to:
  /// **'Load history'**
  String get detailLoadHistory;

  /// No description provided for @detailNoHistoryTitle.
  ///
  /// In en, this message translates to:
  /// **'No history yet'**
  String get detailNoHistoryTitle;

  /// No description provided for @detailNoHistoryMessage.
  ///
  /// In en, this message translates to:
  /// **'Load history to see the full price chart.'**
  String get detailNoHistoryMessage;

  /// No description provided for @detailKeyStats.
  ///
  /// In en, this message translates to:
  /// **'Key stats'**
  String get detailKeyStats;

  /// No description provided for @detailPricePerUnit.
  ///
  /// In en, this message translates to:
  /// **'Price per unit'**
  String get detailPricePerUnit;

  /// No description provided for @detailUpdatedAt.
  ///
  /// In en, this message translates to:
  /// **'Updated {time}'**
  String detailUpdatedAt(String time);

  /// No description provided for @errorRefreshFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t refresh prices. Check your connection and try again.'**
  String get errorRefreshFailed;

  /// No description provided for @detailChangeCurrency.
  ///
  /// In en, this message translates to:
  /// **'Change currency'**
  String get detailChangeCurrency;

  /// No description provided for @detailShowPerUnit.
  ///
  /// In en, this message translates to:
  /// **'Show per {unit}'**
  String detailShowPerUnit(String unit);

  /// No description provided for @holdingsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No transactions yet. Add a buy to start tracking this holding.'**
  String get holdingsEmpty;

  /// No description provided for @holdingsValue.
  ///
  /// In en, this message translates to:
  /// **'Value'**
  String get holdingsValue;

  /// No description provided for @holdingsCost.
  ///
  /// In en, this message translates to:
  /// **'Cost'**
  String get holdingsCost;

  /// No description provided for @holdingsGain.
  ///
  /// In en, this message translates to:
  /// **'Gain'**
  String get holdingsGain;

  /// No description provided for @holdingsGainPercent.
  ///
  /// In en, this message translates to:
  /// **'Gain %'**
  String get holdingsGainPercent;

  /// No description provided for @holdingsQuantity.
  ///
  /// In en, this message translates to:
  /// **'Quantity'**
  String get holdingsQuantity;

  /// No description provided for @holdingsCostModePerUnit.
  ///
  /// In en, this message translates to:
  /// **'Per unit'**
  String get holdingsCostModePerUnit;

  /// No description provided for @holdingsCostModeTotal.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get holdingsCostModeTotal;

  /// No description provided for @holdingsTotalCost.
  ///
  /// In en, this message translates to:
  /// **'Total cost'**
  String get holdingsTotalCost;

  /// No description provided for @holdingsDate.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get holdingsDate;

  /// No description provided for @holdingsSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get holdingsSave;

  /// No description provided for @holdingsTotalHeld.
  ///
  /// In en, this message translates to:
  /// **'Total held'**
  String get holdingsTotalHeld;

  /// No description provided for @holdingsAverageCost.
  ///
  /// In en, this message translates to:
  /// **'Average cost'**
  String get holdingsAverageCost;

  /// No description provided for @holdingsMixedNote.
  ///
  /// In en, this message translates to:
  /// **'Mixed karats counted by gold content, shown as {karat}.'**
  String holdingsMixedNote(String karat);

  /// No description provided for @holdingsMixedUnitsNote.
  ///
  /// In en, this message translates to:
  /// **'Mixed units counted by gold content.'**
  String get holdingsMixedUnitsNote;

  /// No description provided for @holdingsHeldLine.
  ///
  /// In en, this message translates to:
  /// **'Held {quantity} · avg {average}'**
  String holdingsHeldLine(String quantity, String average);

  /// No description provided for @portfolioTitle.
  ///
  /// In en, this message translates to:
  /// **'Portfolio'**
  String get portfolioTitle;

  /// No description provided for @portfolioValue.
  ///
  /// In en, this message translates to:
  /// **'Total value'**
  String get portfolioValue;

  /// No description provided for @portfolioEmpty.
  ///
  /// In en, this message translates to:
  /// **'No portfolio value yet — add a buy to any asset to get started.'**
  String get portfolioEmpty;

  /// No description provided for @portfolioNoChange.
  ///
  /// In en, this message translates to:
  /// **'Not enough history for this range yet'**
  String get portfolioNoChange;

  /// No description provided for @portfolioNoHistory.
  ///
  /// In en, this message translates to:
  /// **'Add a buy to see your portfolio chart'**
  String get portfolioNoHistory;

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @settingsAppearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get settingsAppearance;

  /// No description provided for @settingsAppearanceSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get settingsAppearanceSystem;

  /// No description provided for @settingsAppearanceLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get settingsAppearanceLight;

  /// No description provided for @settingsAppearanceDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get settingsAppearanceDark;

  /// No description provided for @settingsBaseCurrency.
  ///
  /// In en, this message translates to:
  /// **'Base currency'**
  String get settingsBaseCurrency;

  /// No description provided for @settingsPortfolioCurrency.
  ///
  /// In en, this message translates to:
  /// **'Portfolio currency'**
  String get settingsPortfolioCurrency;

  /// No description provided for @settingsUnit.
  ///
  /// In en, this message translates to:
  /// **'Unit'**
  String get settingsUnit;

  /// No description provided for @settingsKarat.
  ///
  /// In en, this message translates to:
  /// **'Karat'**
  String get settingsKarat;

  /// No description provided for @settingsBaseCurrencyFooter.
  ///
  /// In en, this message translates to:
  /// **'Used to total your portfolio value.'**
  String get settingsBaseCurrencyFooter;

  /// No description provided for @settingsDefaultRange.
  ///
  /// In en, this message translates to:
  /// **'Default chart range'**
  String get settingsDefaultRange;

  /// No description provided for @settingsDefaultRangeFooter.
  ///
  /// In en, this message translates to:
  /// **'Charts on Home and on an asset open on this range. Choosing a range on an asset\'s chart updates it.'**
  String get settingsDefaultRangeFooter;

  /// No description provided for @settingsWidgetRefresh.
  ///
  /// In en, this message translates to:
  /// **'Widget refresh interval'**
  String get settingsWidgetRefresh;

  /// No description provided for @settingsWidgetRefreshFooter.
  ///
  /// In en, this message translates to:
  /// **'How often background widgets fetch new prices.'**
  String get settingsWidgetRefreshFooter;

  /// No description provided for @settingsLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get settingsLanguage;

  /// No description provided for @settingsLanguageSystem.
  ///
  /// In en, this message translates to:
  /// **'Follow system'**
  String get settingsLanguageSystem;

  /// No description provided for @settingsDataSource.
  ///
  /// In en, this message translates to:
  /// **'finance.yahoo.com · gold-api.com · er-api.com · imf.org · worldbank.org'**
  String get settingsDataSource;

  /// No description provided for @settingsPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Privacy & security'**
  String get settingsPrivacy;

  /// No description provided for @settingsHideBalances.
  ///
  /// In en, this message translates to:
  /// **'Hide balances'**
  String get settingsHideBalances;

  /// No description provided for @settingsHideBalancesFooter.
  ///
  /// In en, this message translates to:
  /// **'Mask portfolio, holdings and transaction amounts throughout the app.'**
  String get settingsHideBalancesFooter;

  /// No description provided for @settingsShareUsage.
  ///
  /// In en, this message translates to:
  /// **'Share usage figures'**
  String get settingsShareUsage;

  /// No description provided for @settingsShareUsageFooter.
  ///
  /// In en, this message translates to:
  /// **'Sends which screens and features are used and where Qima breaks, with no name attached. Never your amounts, records, messages or files.'**
  String get settingsShareUsageFooter;

  /// No description provided for @settingsAppLock.
  ///
  /// In en, this message translates to:
  /// **'App lock'**
  String get settingsAppLock;

  /// No description provided for @settingsAppLockFooter.
  ///
  /// In en, this message translates to:
  /// **'Require Face ID, Touch ID or your device passcode to open Qima.'**
  String get settingsAppLockFooter;

  /// No description provided for @settingsAppLockUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Set up Face ID, Touch ID or a device passcode first.'**
  String get settingsAppLockUnavailable;

  /// No description provided for @settingsAppLockFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t verify it\'s you — app lock stays off.'**
  String get settingsAppLockFailed;

  /// No description provided for @settingsLockAfter.
  ///
  /// In en, this message translates to:
  /// **'Lock after'**
  String get settingsLockAfter;

  /// No description provided for @lockGraceImmediately.
  ///
  /// In en, this message translates to:
  /// **'Immediately'**
  String get lockGraceImmediately;

  /// No description provided for @lockGrace1m.
  ///
  /// In en, this message translates to:
  /// **'1 minute'**
  String get lockGrace1m;

  /// No description provided for @lockGrace5m.
  ///
  /// In en, this message translates to:
  /// **'5 minutes'**
  String get lockGrace5m;

  /// No description provided for @lockGrace15m.
  ///
  /// In en, this message translates to:
  /// **'15 minutes'**
  String get lockGrace15m;

  /// No description provided for @privacyHideBalances.
  ///
  /// In en, this message translates to:
  /// **'Hide balances'**
  String get privacyHideBalances;

  /// No description provided for @privacyShowBalances.
  ///
  /// In en, this message translates to:
  /// **'Show balances'**
  String get privacyShowBalances;

  /// No description provided for @appLockAuthReason.
  ///
  /// In en, this message translates to:
  /// **'Unlock Qima to see your portfolio'**
  String get appLockAuthReason;

  /// No description provided for @appLockLockedTitle.
  ///
  /// In en, this message translates to:
  /// **'Qima is locked'**
  String get appLockLockedTitle;

  /// No description provided for @appLockLockedMessage.
  ///
  /// In en, this message translates to:
  /// **'Unlock to see your portfolio and holdings.'**
  String get appLockLockedMessage;

  /// No description provided for @appLockUnlockFaceID.
  ///
  /// In en, this message translates to:
  /// **'Unlock with Face ID'**
  String get appLockUnlockFaceID;

  /// No description provided for @appLockUnlockTouchID.
  ///
  /// In en, this message translates to:
  /// **'Unlock with Touch ID'**
  String get appLockUnlockTouchID;

  /// No description provided for @appLockUnlockGeneric.
  ///
  /// In en, this message translates to:
  /// **'Unlock'**
  String get appLockUnlockGeneric;

  /// No description provided for @appLockUseDevicePasscode.
  ///
  /// In en, this message translates to:
  /// **'Use device passcode'**
  String get appLockUseDevicePasscode;

  /// No description provided for @statChange.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get statChange;

  /// No description provided for @statHigh.
  ///
  /// In en, this message translates to:
  /// **'High'**
  String get statHigh;

  /// No description provided for @statLow.
  ///
  /// In en, this message translates to:
  /// **'Low'**
  String get statLow;

  /// No description provided for @statPoints.
  ///
  /// In en, this message translates to:
  /// **'Points'**
  String get statPoints;

  /// No description provided for @pricePullToRefresh.
  ///
  /// In en, this message translates to:
  /// **'Pull to refresh'**
  String get pricePullToRefresh;

  /// No description provided for @assetClassMetal.
  ///
  /// In en, this message translates to:
  /// **'Metals'**
  String get assetClassMetal;

  /// No description provided for @assetClassCrypto.
  ///
  /// In en, this message translates to:
  /// **'Crypto'**
  String get assetClassCrypto;

  /// No description provided for @assetClassStock.
  ///
  /// In en, this message translates to:
  /// **'Stocks'**
  String get assetClassStock;

  /// No description provided for @assetClassIndex.
  ///
  /// In en, this message translates to:
  /// **'Indices'**
  String get assetClassIndex;

  /// No description provided for @assetClassFiat.
  ///
  /// In en, this message translates to:
  /// **'Currencies'**
  String get assetClassFiat;

  /// No description provided for @assetGold.
  ///
  /// In en, this message translates to:
  /// **'Gold'**
  String get assetGold;

  /// No description provided for @assetSilver.
  ///
  /// In en, this message translates to:
  /// **'Silver'**
  String get assetSilver;

  /// No description provided for @assetPlatinum.
  ///
  /// In en, this message translates to:
  /// **'Platinum'**
  String get assetPlatinum;

  /// No description provided for @assetPalladium.
  ///
  /// In en, this message translates to:
  /// **'Palladium'**
  String get assetPalladium;

  /// No description provided for @assetBitcoin.
  ///
  /// In en, this message translates to:
  /// **'Bitcoin'**
  String get assetBitcoin;

  /// No description provided for @assetEthereum.
  ///
  /// In en, this message translates to:
  /// **'Ethereum'**
  String get assetEthereum;

  /// No description provided for @assetApple.
  ///
  /// In en, this message translates to:
  /// **'Apple'**
  String get assetApple;

  /// No description provided for @assetMicrosoft.
  ///
  /// In en, this message translates to:
  /// **'Microsoft'**
  String get assetMicrosoft;

  /// No description provided for @assetNvidia.
  ///
  /// In en, this message translates to:
  /// **'Nvidia'**
  String get assetNvidia;

  /// No description provided for @assetAmazon.
  ///
  /// In en, this message translates to:
  /// **'Amazon'**
  String get assetAmazon;

  /// No description provided for @assetTesla.
  ///
  /// In en, this message translates to:
  /// **'Tesla'**
  String get assetTesla;

  /// No description provided for @assetAlphabet.
  ///
  /// In en, this message translates to:
  /// **'Alphabet'**
  String get assetAlphabet;

  /// No description provided for @assetSp500.
  ///
  /// In en, this message translates to:
  /// **'S&P 500'**
  String get assetSp500;

  /// No description provided for @assetDowJones.
  ///
  /// In en, this message translates to:
  /// **'Dow Jones'**
  String get assetDowJones;

  /// No description provided for @assetNasdaq.
  ///
  /// In en, this message translates to:
  /// **'Nasdaq'**
  String get assetNasdaq;

  /// No description provided for @assetRussell2000.
  ///
  /// In en, this message translates to:
  /// **'Russell 2000'**
  String get assetRussell2000;

  /// No description provided for @assetFtse100.
  ///
  /// In en, this message translates to:
  /// **'FTSE 100'**
  String get assetFtse100;

  /// No description provided for @assetNikkei225.
  ///
  /// In en, this message translates to:
  /// **'Nikkei 225'**
  String get assetNikkei225;

  /// No description provided for @assetDax.
  ///
  /// In en, this message translates to:
  /// **'DAX'**
  String get assetDax;

  /// No description provided for @assetUsDollar.
  ///
  /// In en, this message translates to:
  /// **'US Dollar'**
  String get assetUsDollar;

  /// No description provided for @assetEuro.
  ///
  /// In en, this message translates to:
  /// **'Euro'**
  String get assetEuro;

  /// No description provided for @assetBritishPound.
  ///
  /// In en, this message translates to:
  /// **'British Pound'**
  String get assetBritishPound;

  /// No description provided for @assetEgyptianPound.
  ///
  /// In en, this message translates to:
  /// **'Egyptian Pound'**
  String get assetEgyptianPound;

  /// No description provided for @assetSaudiRiyal.
  ///
  /// In en, this message translates to:
  /// **'Saudi Riyal'**
  String get assetSaudiRiyal;

  /// No description provided for @assetEmiratiDirham.
  ///
  /// In en, this message translates to:
  /// **'Emirati Dirham'**
  String get assetEmiratiDirham;

  /// No description provided for @assetQatariRiyal.
  ///
  /// In en, this message translates to:
  /// **'Qatari Riyal'**
  String get assetQatariRiyal;

  /// No description provided for @assetKuwaitiDinar.
  ///
  /// In en, this message translates to:
  /// **'Kuwaiti Dinar'**
  String get assetKuwaitiDinar;

  /// No description provided for @assetOmaniRial.
  ///
  /// In en, this message translates to:
  /// **'Omani Rial'**
  String get assetOmaniRial;

  /// No description provided for @assetBahrainiDinar.
  ///
  /// In en, this message translates to:
  /// **'Bahraini Dinar'**
  String get assetBahrainiDinar;

  /// No description provided for @assetJordanianDinar.
  ///
  /// In en, this message translates to:
  /// **'Jordanian Dinar'**
  String get assetJordanianDinar;

  /// No description provided for @unitTroyOunce.
  ///
  /// In en, this message translates to:
  /// **'Troy ounce'**
  String get unitTroyOunce;

  /// No description provided for @unitGram.
  ///
  /// In en, this message translates to:
  /// **'Gram'**
  String get unitGram;

  /// No description provided for @unitKilogram.
  ///
  /// In en, this message translates to:
  /// **'Kilogram'**
  String get unitKilogram;

  /// No description provided for @unitEach.
  ///
  /// In en, this message translates to:
  /// **'Each'**
  String get unitEach;

  /// No description provided for @unitAbbrTroyOunce.
  ///
  /// In en, this message translates to:
  /// **'oz t'**
  String get unitAbbrTroyOunce;

  /// No description provided for @unitAbbrGram.
  ///
  /// In en, this message translates to:
  /// **'g'**
  String get unitAbbrGram;

  /// No description provided for @unitAbbrKilogram.
  ///
  /// In en, this message translates to:
  /// **'kg'**
  String get unitAbbrKilogram;

  /// No description provided for @karatShort24.
  ///
  /// In en, this message translates to:
  /// **'24K'**
  String get karatShort24;

  /// No description provided for @karatShort22.
  ///
  /// In en, this message translates to:
  /// **'22K'**
  String get karatShort22;

  /// No description provided for @karatShort21.
  ///
  /// In en, this message translates to:
  /// **'21K'**
  String get karatShort21;

  /// No description provided for @karatShort18.
  ///
  /// In en, this message translates to:
  /// **'18K'**
  String get karatShort18;

  /// No description provided for @range1D.
  ///
  /// In en, this message translates to:
  /// **'1D'**
  String get range1D;

  /// No description provided for @range3D.
  ///
  /// In en, this message translates to:
  /// **'3D'**
  String get range3D;

  /// No description provided for @range7D.
  ///
  /// In en, this message translates to:
  /// **'7D'**
  String get range7D;

  /// No description provided for @range1W.
  ///
  /// In en, this message translates to:
  /// **'1W'**
  String get range1W;

  /// No description provided for @range1M.
  ///
  /// In en, this message translates to:
  /// **'1M'**
  String get range1M;

  /// No description provided for @range3M.
  ///
  /// In en, this message translates to:
  /// **'3M'**
  String get range3M;

  /// No description provided for @range6M.
  ///
  /// In en, this message translates to:
  /// **'6M'**
  String get range6M;

  /// No description provided for @rangeYtd.
  ///
  /// In en, this message translates to:
  /// **'YTD'**
  String get rangeYtd;

  /// No description provided for @range1Y.
  ///
  /// In en, this message translates to:
  /// **'1Y'**
  String get range1Y;

  /// No description provided for @range5Y.
  ///
  /// In en, this message translates to:
  /// **'5Y'**
  String get range5Y;

  /// No description provided for @rangeAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get rangeAll;

  /// No description provided for @refresh15m.
  ///
  /// In en, this message translates to:
  /// **'15 minutes'**
  String get refresh15m;

  /// No description provided for @refresh30m.
  ///
  /// In en, this message translates to:
  /// **'30 minutes'**
  String get refresh30m;

  /// No description provided for @refresh1h.
  ///
  /// In en, this message translates to:
  /// **'1 hour'**
  String get refresh1h;

  /// No description provided for @refresh3h.
  ///
  /// In en, this message translates to:
  /// **'3 hours'**
  String get refresh3h;

  /// No description provided for @refresh6h.
  ///
  /// In en, this message translates to:
  /// **'6 hours'**
  String get refresh6h;

  /// No description provided for @commonCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get commonCancel;

  /// No description provided for @commonRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get commonRemove;

  /// No description provided for @commonDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get commonDelete;

  /// No description provided for @commonUndo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get commonUndo;

  /// No description provided for @confirmRemoveCardTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove {name} from your watchlist?'**
  String confirmRemoveCardTitle(String name);

  /// No description provided for @confirmRemoveCardMessage.
  ///
  /// In en, this message translates to:
  /// **'Your holdings for this asset are kept.'**
  String get confirmRemoveCardMessage;

  /// No description provided for @confirmRemoveTickerTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove custom ticker {symbol}?'**
  String confirmRemoveTickerTitle(String symbol);

  /// No description provided for @confirmRemoveTickerMessage.
  ///
  /// In en, this message translates to:
  /// **'Any watchlist cards for it are removed too.'**
  String get confirmRemoveTickerMessage;

  /// No description provided for @alertKindAbove.
  ///
  /// In en, this message translates to:
  /// **'Goes above'**
  String get alertKindAbove;

  /// No description provided for @alertKindBelow.
  ///
  /// In en, this message translates to:
  /// **'Goes below'**
  String get alertKindBelow;

  /// No description provided for @alertKindPercentMove.
  ///
  /// In en, this message translates to:
  /// **'% move'**
  String get alertKindPercentMove;

  /// No description provided for @alertDirectionUp.
  ///
  /// In en, this message translates to:
  /// **'Up'**
  String get alertDirectionUp;

  /// No description provided for @alertDirectionDown.
  ///
  /// In en, this message translates to:
  /// **'Down'**
  String get alertDirectionDown;

  /// No description provided for @alertDirectionEither.
  ///
  /// In en, this message translates to:
  /// **'Either'**
  String get alertDirectionEither;

  /// No description provided for @alertWindowWithin24h.
  ///
  /// In en, this message translates to:
  /// **'Within 24 hours'**
  String get alertWindowWithin24h;

  /// No description provided for @alertWindowWithin7d.
  ///
  /// In en, this message translates to:
  /// **'Within 7 days'**
  String get alertWindowWithin7d;

  /// No description provided for @alertWindow24h.
  ///
  /// In en, this message translates to:
  /// **'24 hours'**
  String get alertWindow24h;

  /// No description provided for @alertWindow7d.
  ///
  /// In en, this message translates to:
  /// **'7 days'**
  String get alertWindow7d;

  /// No description provided for @alertBellTooltip.
  ///
  /// In en, this message translates to:
  /// **'Price alerts'**
  String get alertBellTooltip;

  /// No description provided for @alertsCardTitle.
  ///
  /// In en, this message translates to:
  /// **'Alerts'**
  String get alertsCardTitle;

  /// No description provided for @alertsCardEmpty.
  ///
  /// In en, this message translates to:
  /// **'No alerts yet for this asset.'**
  String get alertsCardEmpty;

  /// No description provided for @alertsCardAdd.
  ///
  /// In en, this message translates to:
  /// **'Add alert'**
  String get alertsCardAdd;

  /// No description provided for @alertEditorNewTitle.
  ///
  /// In en, this message translates to:
  /// **'New alert'**
  String get alertEditorNewTitle;

  /// No description provided for @alertEditorEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit alert'**
  String get alertEditorEditTitle;

  /// No description provided for @alertEditorTypePrice.
  ///
  /// In en, this message translates to:
  /// **'Price'**
  String get alertEditorTypePrice;

  /// No description provided for @alertEditorTypePercent.
  ///
  /// In en, this message translates to:
  /// **'% move'**
  String get alertEditorTypePercent;

  /// No description provided for @alertEditorGoesAbove.
  ///
  /// In en, this message translates to:
  /// **'Goes above'**
  String get alertEditorGoesAbove;

  /// No description provided for @alertEditorGoesBelow.
  ///
  /// In en, this message translates to:
  /// **'Goes below'**
  String get alertEditorGoesBelow;

  /// No description provided for @alertEditorTargetLabel.
  ///
  /// In en, this message translates to:
  /// **'Target price'**
  String get alertEditorTargetLabel;

  /// No description provided for @alertEditorTargetRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter a target price above zero.'**
  String get alertEditorTargetRequired;

  /// No description provided for @alertEditorHelperAbove.
  ///
  /// In en, this message translates to:
  /// **'+{delta} · {percent}% above the current price'**
  String alertEditorHelperAbove(String delta, String percent);

  /// No description provided for @alertEditorHelperBelow.
  ///
  /// In en, this message translates to:
  /// **'−{delta} · {percent}% below the current price'**
  String alertEditorHelperBelow(String delta, String percent);

  /// No description provided for @alertEditorDirection.
  ///
  /// In en, this message translates to:
  /// **'Direction'**
  String get alertEditorDirection;

  /// No description provided for @alertEditorWindow.
  ///
  /// In en, this message translates to:
  /// **'Window'**
  String get alertEditorWindow;

  /// No description provided for @alertEditorPercentSummary.
  ///
  /// In en, this message translates to:
  /// **'Fires below {low} or above {high}'**
  String alertEditorPercentSummary(String low, String high);

  /// No description provided for @alertEditorPercentSummaryUp.
  ///
  /// In en, this message translates to:
  /// **'Fires above {high}'**
  String alertEditorPercentSummaryUp(String high);

  /// No description provided for @alertEditorPercentSummaryDown.
  ///
  /// In en, this message translates to:
  /// **'Fires below {low}'**
  String alertEditorPercentSummaryDown(String low);

  /// No description provided for @alertEditorRepeat.
  ///
  /// In en, this message translates to:
  /// **'Repeat'**
  String get alertEditorRepeat;

  /// No description provided for @alertEditorRepeatFooter.
  ///
  /// In en, this message translates to:
  /// **'Keep watching after it fires, instead of turning off.'**
  String get alertEditorRepeatFooter;

  /// No description provided for @alertEditorCreate.
  ///
  /// In en, this message translates to:
  /// **'Create alert'**
  String get alertEditorCreate;

  /// No description provided for @alertEditorSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get alertEditorSave;

  /// No description provided for @alertEditorDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get alertEditorDelete;

  /// No description provided for @alertsScreenTitle.
  ///
  /// In en, this message translates to:
  /// **'Alerts'**
  String get alertsScreenTitle;

  /// No description provided for @alertsScreenEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No alerts yet'**
  String get alertsScreenEmptyTitle;

  /// No description provided for @alertsScreenEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'Open an asset and tap the bell to set a price alert.'**
  String get alertsScreenEmptyMessage;

  /// No description provided for @alertsScreenFiredToday.
  ///
  /// In en, this message translates to:
  /// **'Fired today {time} · switched off'**
  String alertsScreenFiredToday(String time);

  /// No description provided for @alertsScreenNotificationsOff.
  ///
  /// In en, this message translates to:
  /// **'Notifications are off'**
  String get alertsScreenNotificationsOff;

  /// No description provided for @alertsScreenNotificationsOffMessage.
  ///
  /// In en, this message translates to:
  /// **'Turn on notifications for Qima to be alerted when a price target is hit.'**
  String get alertsScreenNotificationsOffMessage;

  /// No description provided for @alertsScreenOpenSettings.
  ///
  /// In en, this message translates to:
  /// **'Open settings'**
  String get alertsScreenOpenSettings;

  /// No description provided for @confirmDeleteAlertTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this alert?'**
  String get confirmDeleteAlertTitle;

  /// No description provided for @confirmDeleteAlertMessage.
  ///
  /// In en, this message translates to:
  /// **'You won\'t be notified for it again.'**
  String get confirmDeleteAlertMessage;

  /// No description provided for @settingsAlerts.
  ///
  /// In en, this message translates to:
  /// **'Alerts'**
  String get settingsAlerts;

  /// No description provided for @settingsAlertsPriceAlerts.
  ///
  /// In en, this message translates to:
  /// **'Price alerts'**
  String get settingsAlertsPriceAlerts;

  /// No description provided for @settingsAlertsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No alerts} =1{1 alert} other{{count} alerts}}'**
  String settingsAlertsCount(int count);

  /// No description provided for @settingsAlertsNotifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get settingsAlertsNotifications;

  /// No description provided for @settingsAlertsNotificationsOn.
  ///
  /// In en, this message translates to:
  /// **'On'**
  String get settingsAlertsNotificationsOn;

  /// No description provided for @settingsAlertsNotificationsOff.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get settingsAlertsNotificationsOff;

  /// No description provided for @settingsAlertsDeliverOnDevice.
  ///
  /// In en, this message translates to:
  /// **'Deliver alerts on this device'**
  String get settingsAlertsDeliverOnDevice;

  /// No description provided for @settingsAlertsDeliverOnDeviceFooter.
  ///
  /// In en, this message translates to:
  /// **'Turn off if you don\'t want this device to notify you when an alert fires.'**
  String get settingsAlertsDeliverOnDeviceFooter;

  /// No description provided for @alertNotificationTitleAbove.
  ///
  /// In en, this message translates to:
  /// **'{name} is above {target}'**
  String alertNotificationTitleAbove(String name, String target);

  /// No description provided for @alertNotificationTitleBelow.
  ///
  /// In en, this message translates to:
  /// **'{name} is below {target}'**
  String alertNotificationTitleBelow(String name, String target);

  /// No description provided for @alertNotificationTitlePercent.
  ///
  /// In en, this message translates to:
  /// **'{name} moved {percent}% in {window}'**
  String alertNotificationTitlePercent(
    String name,
    String percent,
    String window,
  );

  /// No description provided for @alertNotificationBodyOneOff.
  ///
  /// In en, this message translates to:
  /// **'Now {price} per {unit}. This alert is now off.'**
  String alertNotificationBodyOneOff(String price, String unit);

  /// No description provided for @alertNotificationBodyRepeat.
  ///
  /// In en, this message translates to:
  /// **'Now {price} per {unit}. You\'ll be told again the next time this happens.'**
  String alertNotificationBodyRepeat(String price, String unit);

  /// No description provided for @settingsBackup.
  ///
  /// In en, this message translates to:
  /// **'Backup & restore'**
  String get settingsBackup;

  /// No description provided for @settingsBackupSubtitleNever.
  ///
  /// In en, this message translates to:
  /// **'Never backed up'**
  String get settingsBackupSubtitleNever;

  /// No description provided for @settingsBackupSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Last backup {date} · {instruments} assets, {transactions, plural, =1{1 transaction} other{{transactions} transactions}}'**
  String settingsBackupSubtitle(String date, int instruments, int transactions);

  /// No description provided for @settingsICloudSync.
  ///
  /// In en, this message translates to:
  /// **'iCloud sync'**
  String get settingsICloudSync;

  /// No description provided for @settingsICloudSyncSwitch.
  ///
  /// In en, this message translates to:
  /// **'Sync with iCloud'**
  String get settingsICloudSyncSwitch;

  /// No description provided for @settingsICloudSyncFooter.
  ///
  /// In en, this message translates to:
  /// **'Keeps your watchlist, holdings, custom tickers and price alerts up to date across your devices.'**
  String get settingsICloudSyncFooter;

  /// No description provided for @settingsICloudSyncStatusUpToDate.
  ///
  /// In en, this message translates to:
  /// **'Up to date · {time}'**
  String settingsICloudSyncStatusUpToDate(String time);

  /// No description provided for @settingsICloudSyncStatusSyncing.
  ///
  /// In en, this message translates to:
  /// **'Syncing…'**
  String get settingsICloudSyncStatusSyncing;

  /// No description provided for @settingsICloudSyncStatusNotSignedIn.
  ///
  /// In en, this message translates to:
  /// **'Not signed in to iCloud'**
  String get settingsICloudSyncStatusNotSignedIn;

  /// No description provided for @settingsICloudSyncStatusStorageFull.
  ///
  /// In en, this message translates to:
  /// **'iCloud storage for Qima is full'**
  String get settingsICloudSyncStatusStorageFull;

  /// No description provided for @settingsCloudLogSyncSwitch.
  ///
  /// In en, this message translates to:
  /// **'Faster sync (early version)'**
  String get settingsCloudLogSyncSwitch;

  /// No description provided for @settingsCloudLogSyncFooter.
  ///
  /// In en, this message translates to:
  /// **'A new way to sync your book through iCloud, still being tested. It runs beside the sync above and deletes nothing when you turn it off.'**
  String get settingsCloudLogSyncFooter;

  /// No description provided for @settingsCloudLogSyncStatusUpToDate.
  ///
  /// In en, this message translates to:
  /// **'Up to date · {time}'**
  String settingsCloudLogSyncStatusUpToDate(String time);

  /// No description provided for @settingsCloudLogSyncStatusSyncing.
  ///
  /// In en, this message translates to:
  /// **'Syncing…'**
  String get settingsCloudLogSyncStatusSyncing;

  /// No description provided for @settingsCloudLogSyncStatusWaiting.
  ///
  /// In en, this message translates to:
  /// **'Waiting for another device to finish sending'**
  String get settingsCloudLogSyncStatusWaiting;

  /// No description provided for @settingsCloudLogSyncStatusOffline.
  ///
  /// In en, this message translates to:
  /// **'Can\'t reach iCloud. Trying again soon.'**
  String get settingsCloudLogSyncStatusOffline;

  /// No description provided for @settingsCloudLogSyncStatusQuota.
  ///
  /// In en, this message translates to:
  /// **'iCloud storage is full'**
  String get settingsCloudLogSyncStatusQuota;

  /// No description provided for @settingsCloudLogSyncStatusNotSignedIn.
  ///
  /// In en, this message translates to:
  /// **'Not signed in to iCloud'**
  String get settingsCloudLogSyncStatusNotSignedIn;

  /// No description provided for @settingsCloudLogSyncStatusUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Not available in this build'**
  String get settingsCloudLogSyncStatusUnavailable;

  /// No description provided for @settingsCloudLogSyncStatusZoneMissing.
  ///
  /// In en, this message translates to:
  /// **'The synced data is missing in iCloud and could not be made again'**
  String get settingsCloudLogSyncStatusZoneMissing;

  /// No description provided for @settingsCloudLogSyncStatusNewerVersion.
  ///
  /// In en, this message translates to:
  /// **'Another device uses a newer version. Update Qima.'**
  String get settingsCloudLogSyncStatusNewerVersion;

  /// No description provided for @settingsCloudLogSyncStatusOther.
  ///
  /// In en, this message translates to:
  /// **'Sync stopped. Trying again soon.'**
  String get settingsCloudLogSyncStatusOther;

  /// No description provided for @backupTitle.
  ///
  /// In en, this message translates to:
  /// **'Backup & restore'**
  String get backupTitle;

  /// No description provided for @backupStatusTitle.
  ///
  /// In en, this message translates to:
  /// **'Stored only on this phone'**
  String get backupStatusTitle;

  /// No description provided for @backupStatusMessage.
  ///
  /// In en, this message translates to:
  /// **'Your data lives on this device only. Back it up so you can restore it here or on another device.'**
  String get backupStatusMessage;

  /// No description provided for @backupLastBackup.
  ///
  /// In en, this message translates to:
  /// **'Last backup {date}'**
  String backupLastBackup(String date);

  /// No description provided for @backupLastBackupNever.
  ///
  /// In en, this message translates to:
  /// **'Never backed up'**
  String get backupLastBackupNever;

  /// No description provided for @backupReminderCardTitle.
  ///
  /// In en, this message translates to:
  /// **'Time for a backup'**
  String get backupReminderCardTitle;

  /// No description provided for @backupReminderCardMessage.
  ///
  /// In en, this message translates to:
  /// **'It\'s been over 30 days since your last backup and your data has changed.'**
  String get backupReminderCardMessage;

  /// No description provided for @backupReminderCardAction.
  ///
  /// In en, this message translates to:
  /// **'Back up now'**
  String get backupReminderCardAction;

  /// No description provided for @backupReminderNotificationTitle.
  ///
  /// In en, this message translates to:
  /// **'Time for a backup'**
  String get backupReminderNotificationTitle;

  /// No description provided for @backupReminderNotificationBody.
  ///
  /// In en, this message translates to:
  /// **'It\'s been a while since your last Qima backup and your data has changed. Tap to back up now.'**
  String get backupReminderNotificationBody;

  /// No description provided for @backupExportSection.
  ///
  /// In en, this message translates to:
  /// **'Export'**
  String get backupExportSection;

  /// No description provided for @backupExportFullTitle.
  ///
  /// In en, this message translates to:
  /// **'Full backup'**
  String get backupExportFullTitle;

  /// No description provided for @backupExportFullSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Watchlist, holdings, custom tickers, alerts and settings (.json)'**
  String get backupExportFullSubtitle;

  /// No description provided for @backupExportCsvTitle.
  ///
  /// In en, this message translates to:
  /// **'Holdings spreadsheet'**
  String get backupExportCsvTitle;

  /// No description provided for @backupExportCsvSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Every transaction as a spreadsheet (.csv) — it imports back too'**
  String get backupExportCsvSubtitle;

  /// No description provided for @backupRestoreSection.
  ///
  /// In en, this message translates to:
  /// **'Restore'**
  String get backupRestoreSection;

  /// No description provided for @backupRestoreTitle.
  ///
  /// In en, this message translates to:
  /// **'Import a backup'**
  String get backupRestoreTitle;

  /// No description provided for @backupRestoreSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Restore from a full backup file (.json)'**
  String get backupRestoreSubtitle;

  /// No description provided for @backupReminderSection.
  ///
  /// In en, this message translates to:
  /// **'Reminder'**
  String get backupReminderSection;

  /// No description provided for @backupReminderToggleTitle.
  ///
  /// In en, this message translates to:
  /// **'Remind me to back up'**
  String get backupReminderToggleTitle;

  /// No description provided for @backupReminderToggleSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Get a monthly reminder if you haven\'t backed up recently and your data has changed.'**
  String get backupReminderToggleSubtitle;

  /// No description provided for @backupExportSheetTitle.
  ///
  /// In en, this message translates to:
  /// **'Export backup'**
  String get backupExportSheetTitle;

  /// No description provided for @backupExportSheetFileName.
  ///
  /// In en, this message translates to:
  /// **'File name'**
  String get backupExportSheetFileName;

  /// No description provided for @backupExportSheetFileSize.
  ///
  /// In en, this message translates to:
  /// **'Size'**
  String get backupExportSheetFileSize;

  /// No description provided for @backupExportSheetFileContents.
  ///
  /// In en, this message translates to:
  /// **'Contents'**
  String get backupExportSheetFileContents;

  /// No description provided for @backupExportSheetContentsSummary.
  ///
  /// In en, this message translates to:
  /// **'{cards} watchlist cards · {transactions, plural, =1{1 transaction} other{{transactions} transactions}} · {customTickers} custom tickers'**
  String backupExportSheetContentsSummary(
    int cards,
    int transactions,
    int customTickers,
  );

  /// No description provided for @backupExportSheetProtectTitle.
  ///
  /// In en, this message translates to:
  /// **'Protect with a password'**
  String get backupExportSheetProtectTitle;

  /// No description provided for @backupExportSheetProtectSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Encrypts the file with AES-256. If you forget this password, the backup can\'t be recovered.'**
  String get backupExportSheetProtectSubtitle;

  /// No description provided for @backupExportSheetPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get backupExportSheetPasswordLabel;

  /// No description provided for @backupExportSheetPasswordConfirmLabel.
  ///
  /// In en, this message translates to:
  /// **'Confirm password'**
  String get backupExportSheetPasswordConfirmLabel;

  /// No description provided for @backupExportSheetPasswordTooShort.
  ///
  /// In en, this message translates to:
  /// **'Use at least 8 characters.'**
  String get backupExportSheetPasswordTooShort;

  /// No description provided for @backupExportSheetPasswordMismatch.
  ///
  /// In en, this message translates to:
  /// **'Passwords don\'t match.'**
  String get backupExportSheetPasswordMismatch;

  /// No description provided for @backupExportSheetUnprotectedWarning.
  ///
  /// In en, this message translates to:
  /// **'Anyone with this file can read your data. Protect it with a password if you plan to store or send it somewhere less private.'**
  String get backupExportSheetUnprotectedWarning;

  /// No description provided for @backupExportSheetAction.
  ///
  /// In en, this message translates to:
  /// **'Save or share…'**
  String get backupExportSheetAction;

  /// No description provided for @backupExportSheetWorking.
  ///
  /// In en, this message translates to:
  /// **'Preparing your backup…'**
  String get backupExportSheetWorking;

  /// No description provided for @backupExportSheetFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t create the backup. Try again.'**
  String get backupExportSheetFailed;

  /// No description provided for @backupImportPreviewTitle.
  ///
  /// In en, this message translates to:
  /// **'Restore backup'**
  String get backupImportPreviewTitle;

  /// No description provided for @backupImportFileCreated.
  ///
  /// In en, this message translates to:
  /// **'Created {date}'**
  String backupImportFileCreated(String date);

  /// No description provided for @backupImportFileAppVersion.
  ///
  /// In en, this message translates to:
  /// **'Made with Qima {version}'**
  String backupImportFileAppVersion(String version);

  /// No description provided for @backupImportCountCards.
  ///
  /// In en, this message translates to:
  /// **'Watchlist cards'**
  String get backupImportCountCards;

  /// No description provided for @backupImportCountCustomTickers.
  ///
  /// In en, this message translates to:
  /// **'Custom tickers'**
  String get backupImportCountCustomTickers;

  /// No description provided for @backupImportCountSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings included'**
  String get backupImportCountSettings;

  /// No description provided for @backupImportPasswordPrompt.
  ///
  /// In en, this message translates to:
  /// **'This backup is protected. Enter the password to continue.'**
  String get backupImportPasswordPrompt;

  /// No description provided for @backupImportPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get backupImportPasswordLabel;

  /// No description provided for @backupImportPasswordIncorrect.
  ///
  /// In en, this message translates to:
  /// **'That password didn\'t work. Try again.'**
  String get backupImportPasswordIncorrect;

  /// No description provided for @backupImportUnlock.
  ///
  /// In en, this message translates to:
  /// **'Unlock'**
  String get backupImportUnlock;

  /// No description provided for @backupImportModeMerge.
  ///
  /// In en, this message translates to:
  /// **'Merge'**
  String get backupImportModeMerge;

  /// No description provided for @backupImportModeReplace.
  ///
  /// In en, this message translates to:
  /// **'Replace'**
  String get backupImportModeReplace;

  /// No description provided for @backupImportModeMergeFooter.
  ///
  /// In en, this message translates to:
  /// **'Keeps what\'s on this phone and adds anything new or newer from the backup.'**
  String get backupImportModeMergeFooter;

  /// No description provided for @backupImportModeReplaceFooter.
  ///
  /// In en, this message translates to:
  /// **'Replaces everything on this phone with the backup\'s contents.'**
  String get backupImportModeReplaceFooter;

  /// No description provided for @backupImportDiff.
  ///
  /// In en, this message translates to:
  /// **'{added, plural, =0{} =1{+1 added} other{+{added} added}} · {updated} updated · {removed} removed'**
  String backupImportDiff(int added, int updated, int removed);

  /// No description provided for @backupImportRestoreButton.
  ///
  /// In en, this message translates to:
  /// **'Restore'**
  String get backupImportRestoreButton;

  /// No description provided for @backupImportReplaceConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Replace everything on this phone?'**
  String get backupImportReplaceConfirmTitle;

  /// No description provided for @backupImportReplaceConfirmMessage.
  ///
  /// In en, this message translates to:
  /// **'Your current watchlist, holdings, custom tickers and alerts will be replaced with the backup\'s contents. This can\'t be undone.'**
  String get backupImportReplaceConfirmMessage;

  /// No description provided for @backupImportReplaceConfirmAction.
  ///
  /// In en, this message translates to:
  /// **'Replace'**
  String get backupImportReplaceConfirmAction;

  /// No description provided for @backupImportSuccessSnackbar.
  ///
  /// In en, this message translates to:
  /// **'Backup restored'**
  String get backupImportSuccessSnackbar;

  /// No description provided for @backupImportFailedTitle.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t restore this backup'**
  String get backupImportFailedTitle;

  /// No description provided for @backupImportCsvErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'This is a spreadsheet, not a backup'**
  String get backupImportCsvErrorTitle;

  /// No description provided for @backupImportCsvErrorMessage.
  ///
  /// In en, this message translates to:
  /// **'This is a spreadsheet, not a Qima backup. You can import its rows as transactions instead.'**
  String get backupImportCsvErrorMessage;

  /// No description provided for @backupErrorNotQimaFile.
  ///
  /// In en, this message translates to:
  /// **'This doesn\'t look like a Qima backup file.'**
  String get backupErrorNotQimaFile;

  /// No description provided for @backupErrorNewerVersion.
  ///
  /// In en, this message translates to:
  /// **'This backup was made with a newer version of Qima. Update the app to restore it.'**
  String get backupErrorNewerVersion;

  /// No description provided for @backupErrorWrongPassword.
  ///
  /// In en, this message translates to:
  /// **'That password didn\'t work.'**
  String get backupErrorWrongPassword;

  /// No description provided for @backupErrorCorrupted.
  ///
  /// In en, this message translates to:
  /// **'This backup file is damaged and can\'t be restored.'**
  String get backupErrorCorrupted;

  /// No description provided for @backupCsvHeaderInstrument.
  ///
  /// In en, this message translates to:
  /// **'Asset'**
  String get backupCsvHeaderInstrument;

  /// No description provided for @backupCsvHeaderSymbol.
  ///
  /// In en, this message translates to:
  /// **'Symbol'**
  String get backupCsvHeaderSymbol;

  /// No description provided for @backupCsvHeaderQuantity.
  ///
  /// In en, this message translates to:
  /// **'Quantity'**
  String get backupCsvHeaderQuantity;

  /// No description provided for @backupCsvHeaderUnit.
  ///
  /// In en, this message translates to:
  /// **'Unit'**
  String get backupCsvHeaderUnit;

  /// No description provided for @backupCsvHeaderKarat.
  ///
  /// In en, this message translates to:
  /// **'Karat'**
  String get backupCsvHeaderKarat;

  /// No description provided for @backupCsvHeaderUnitCost.
  ///
  /// In en, this message translates to:
  /// **'Price per unit'**
  String get backupCsvHeaderUnitCost;

  /// No description provided for @backupCsvHeaderCostCurrency.
  ///
  /// In en, this message translates to:
  /// **'Currency'**
  String get backupCsvHeaderCostCurrency;

  /// No description provided for @backupCsvHeaderTotalCost.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get backupCsvHeaderTotalCost;

  /// No description provided for @backupCsvHeaderDate.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get backupCsvHeaderDate;

  /// No description provided for @commonContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get commonContinue;

  /// Onboarding tour text button under Next, steps 1-4.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get onboardingSkip;

  /// Onboarding tour primary button, step 5 (final step).
  ///
  /// In en, this message translates to:
  /// **'Get started'**
  String get onboardingGetStarted;

  /// Accessibility label for the onboarding page dots / progress.
  ///
  /// In en, this message translates to:
  /// **'Step {step} of {total}'**
  String onboardingSemanticStepOf(int step, int total);

  /// Footer link on every help sheet, and a Settings row, that reopens the onboarding tour.
  ///
  /// In en, this message translates to:
  /// **'Replay the tour'**
  String get onboardingReplayTour;

  /// Tooltip/semantic label for the help (question mark) button in every app bar.
  ///
  /// In en, this message translates to:
  /// **'Help'**
  String get helpButtonTooltip;

  /// No description provided for @helpHomeSummary.
  ///
  /// In en, this message translates to:
  /// **'Your net worth: everything you own minus everything you owe, with the cards you use most.'**
  String get helpHomeSummary;

  /// No description provided for @helpHomeStep1Title.
  ///
  /// In en, this message translates to:
  /// **'Net worth'**
  String get helpHomeStep1Title;

  /// No description provided for @helpHomeStep1Body.
  ///
  /// In en, this message translates to:
  /// **'Tap it to open the balance sheet: what you own and what you owe, item by item.'**
  String get helpHomeStep1Body;

  /// No description provided for @helpHomeStep2Title.
  ///
  /// In en, this message translates to:
  /// **'Your cards'**
  String get helpHomeStep2Title;

  /// No description provided for @helpHomeStep2Body.
  ///
  /// In en, this message translates to:
  /// **'Accounts, Left to spend, Coming up and others appear as you use them. Tap a card to open it.'**
  String get helpHomeStep2Body;

  /// No description provided for @helpHomeStep3Title.
  ///
  /// In en, this message translates to:
  /// **'Edit Home'**
  String get helpHomeStep3Title;

  /// No description provided for @helpHomeStep3Body.
  ///
  /// In en, this message translates to:
  /// **'Move cards or hide the ones you don’t need. Qima never adds back a card you hid.'**
  String get helpHomeStep3Body;

  /// No description provided for @helpHomeStep4Title.
  ///
  /// In en, this message translates to:
  /// **'Hide balances'**
  String get helpHomeStep4Title;

  /// No description provided for @helpHomeStep4Body.
  ///
  /// In en, this message translates to:
  /// **'Tap the eye to mask every amount, for when someone is looking.'**
  String get helpHomeStep4Body;

  /// No description provided for @helpHomeStep5Title.
  ///
  /// In en, this message translates to:
  /// **'Add anything'**
  String get helpHomeStep5Title;

  /// No description provided for @helpHomeStep5Body.
  ///
  /// In en, this message translates to:
  /// **'Tap + for a transaction, a statement, a holding, or anything under More.'**
  String get helpHomeStep5Body;

  /// No description provided for @helpMoneySummary.
  ///
  /// In en, this message translates to:
  /// **'Where this month’s money went, and what came in and went out.'**
  String get helpMoneySummary;

  /// No description provided for @helpMoneyStep1Title.
  ///
  /// In en, this message translates to:
  /// **'Pick a month'**
  String get helpMoneyStep1Title;

  /// No description provided for @helpMoneyStep1Body.
  ///
  /// In en, this message translates to:
  /// **'Use the arrows at the top to see another month.'**
  String get helpMoneyStep1Body;

  /// No description provided for @helpMoneyStep2Title.
  ///
  /// In en, this message translates to:
  /// **'Spent and pace'**
  String get helpMoneyStep2Title;

  /// No description provided for @helpMoneyStep2Body.
  ///
  /// In en, this message translates to:
  /// **'What you’ve spent so far, and where you’ll be by the month’s end at this pace.'**
  String get helpMoneyStep2Body;

  /// No description provided for @helpMoneyStep3Title.
  ///
  /// In en, this message translates to:
  /// **'Where it went'**
  String get helpMoneyStep3Title;

  /// No description provided for @helpMoneyStep3Body.
  ///
  /// In en, this message translates to:
  /// **'Spending by category, biggest first.'**
  String get helpMoneyStep3Body;

  /// No description provided for @helpMoneyStep4Title.
  ///
  /// In en, this message translates to:
  /// **'Cash flow'**
  String get helpMoneyStep4Title;

  /// No description provided for @helpMoneyStep4Body.
  ///
  /// In en, this message translates to:
  /// **'Money in, money out and what’s left over. Moves between your own accounts don’t count.'**
  String get helpMoneyStep4Body;

  /// No description provided for @helpMoneyStep5Title.
  ///
  /// In en, this message translates to:
  /// **'Worth a look'**
  String get helpMoneyStep5Title;

  /// No description provided for @helpMoneyStep5Body.
  ///
  /// In en, this message translates to:
  /// **'Notes on budgets and entries to categorize, when there’s something to see.'**
  String get helpMoneyStep5Body;

  /// No description provided for @helpNewTransactionSummary.
  ///
  /// In en, this message translates to:
  /// **'Record money spent, earned or moved between your accounts.'**
  String get helpNewTransactionSummary;

  /// No description provided for @helpNewTransactionStep1Title.
  ///
  /// In en, this message translates to:
  /// **'Pick the kind'**
  String get helpNewTransactionStep1Title;

  /// No description provided for @helpNewTransactionStep1Body.
  ///
  /// In en, this message translates to:
  /// **'Spend, Income or Transfer. The amount and date stay when you switch.'**
  String get helpNewTransactionStep1Body;

  /// No description provided for @helpNewTransactionStep2Title.
  ///
  /// In en, this message translates to:
  /// **'Say it'**
  String get helpNewTransactionStep2Title;

  /// No description provided for @helpNewTransactionStep2Body.
  ///
  /// In en, this message translates to:
  /// **'Tap the mic and say, for example, “Spent 45 at Panda with Visa yesterday”. Qima fills in the form on this device; check it and tap Save.'**
  String get helpNewTransactionStep2Body;

  /// No description provided for @helpNewTransactionStep3Title.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get helpNewTransactionStep3Title;

  /// No description provided for @helpNewTransactionStep3Body.
  ///
  /// In en, this message translates to:
  /// **'Spending and income go in a category. A move between your own accounts is never spending.'**
  String get helpNewTransactionStep3Body;

  /// No description provided for @helpNewTransactionStep4Title.
  ///
  /// In en, this message translates to:
  /// **'Declined'**
  String get helpNewTransactionStep4Title;

  /// No description provided for @helpNewTransactionStep4Body.
  ///
  /// In en, this message translates to:
  /// **'Turn on Declined for a payment that didn’t go through: it’s shown struck through and never counts.'**
  String get helpNewTransactionStep4Body;

  /// No description provided for @helpTransactionsSummary.
  ///
  /// In en, this message translates to:
  /// **'Every transaction, newest first, and what each one did to your accounts.'**
  String get helpTransactionsSummary;

  /// No description provided for @helpTransactionsStep1Title.
  ///
  /// In en, this message translates to:
  /// **'Open one'**
  String get helpTransactionsStep1Title;

  /// No description provided for @helpTransactionsStep1Body.
  ///
  /// In en, this message translates to:
  /// **'Tap a transaction to see each account it touched, and by how much.'**
  String get helpTransactionsStep1Body;

  /// No description provided for @helpTransactionsStep2Title.
  ///
  /// In en, this message translates to:
  /// **'How it counts'**
  String get helpTransactionsStep2Title;

  /// No description provided for @helpTransactionsStep2Body.
  ///
  /// In en, this message translates to:
  /// **'Each one says whether it’s spending, income, a move between your accounts or a change in value.'**
  String get helpTransactionsStep2Body;

  /// No description provided for @helpTransactionsStep3Title.
  ///
  /// In en, this message translates to:
  /// **'Edit or delete'**
  String get helpTransactionsStep3Title;

  /// No description provided for @helpTransactionsStep3Body.
  ///
  /// In en, this message translates to:
  /// **'Open it, then edit or delete it. Deleting puts every account back as it was.'**
  String get helpTransactionsStep3Body;

  /// No description provided for @helpAccountsSummary.
  ///
  /// In en, this message translates to:
  /// **'Bank accounts, cash, cards and loans, with what’s in each one today.'**
  String get helpAccountsSummary;

  /// No description provided for @helpAccountsStep1Title.
  ///
  /// In en, this message translates to:
  /// **'Add an account'**
  String get helpAccountsStep1Title;

  /// No description provided for @helpAccountsStep1Body.
  ///
  /// In en, this message translates to:
  /// **'Give it a name, a type and its balance today. Qima starts from that figure.'**
  String get helpAccountsStep1Body;

  /// No description provided for @helpAccountsStep2Title.
  ///
  /// In en, this message translates to:
  /// **'Check the balance'**
  String get helpAccountsStep2Title;

  /// No description provided for @helpAccountsStep2Body.
  ///
  /// In en, this message translates to:
  /// **'Open an account and enter what your bank shows. For a difference, choose: add a transaction for it, or change the opening balance so nothing counts as spending.'**
  String get helpAccountsStep2Body;

  /// No description provided for @helpAccountsStep3Title.
  ///
  /// In en, this message translates to:
  /// **'Count cash'**
  String get helpAccountsStep3Title;

  /// No description provided for @helpAccountsStep3Body.
  ///
  /// In en, this message translates to:
  /// **'For cash, count what’s in your wallet and Qima sets the balance to it.'**
  String get helpAccountsStep3Body;

  /// No description provided for @helpAccountsStep4Title.
  ///
  /// In en, this message translates to:
  /// **'Pay a card or loan'**
  String get helpAccountsStep4Title;

  /// No description provided for @helpAccountsStep4Body.
  ///
  /// In en, this message translates to:
  /// **'Open the card or loan and tap Pay to record a payment from another account.'**
  String get helpAccountsStep4Body;

  /// No description provided for @helpAccountsStep5Title.
  ///
  /// In en, this message translates to:
  /// **'Remove one'**
  String get helpAccountsStep5Title;

  /// No description provided for @helpAccountsStep5Body.
  ///
  /// In en, this message translates to:
  /// **'An account with transactions is archived so its history still adds up. One never used is deleted.'**
  String get helpAccountsStep5Body;

  /// No description provided for @helpBalanceSheetSummary.
  ///
  /// In en, this message translates to:
  /// **'Everything you own and everything you owe, adding up to your net worth.'**
  String get helpBalanceSheetSummary;

  /// No description provided for @helpBalanceSheetStep1Title.
  ///
  /// In en, this message translates to:
  /// **'What you own'**
  String get helpBalanceSheetStep1Title;

  /// No description provided for @helpBalanceSheetStep1Body.
  ///
  /// In en, this message translates to:
  /// **'Accounts, holdings at live prices, and assets at the value you set.'**
  String get helpBalanceSheetStep1Body;

  /// No description provided for @helpBalanceSheetStep2Title.
  ///
  /// In en, this message translates to:
  /// **'What you owe'**
  String get helpBalanceSheetStep2Title;

  /// No description provided for @helpBalanceSheetStep2Body.
  ///
  /// In en, this message translates to:
  /// **'Cards, loans (principal only) and money you owe people.'**
  String get helpBalanceSheetStep2Body;

  /// No description provided for @helpBalanceSheetStep3Title.
  ///
  /// In en, this message translates to:
  /// **'How the total is worked out'**
  String get helpBalanceSheetStep3Title;

  /// No description provided for @helpBalanceSheetStep3Body.
  ///
  /// In en, this message translates to:
  /// **'Open it to see each rule, such as the live rate used for other currencies.'**
  String get helpBalanceSheetStep3Body;

  /// No description provided for @helpBalanceSheetStep4Title.
  ///
  /// In en, this message translates to:
  /// **'Leave one out'**
  String get helpBalanceSheetStep4Title;

  /// No description provided for @helpBalanceSheetStep4Body.
  ///
  /// In en, this message translates to:
  /// **'Turn off Count in net worth on an account or asset; its history still adds up.'**
  String get helpBalanceSheetStep4Body;

  /// No description provided for @helpAssetsSummary.
  ///
  /// In en, this message translates to:
  /// **'A home, land, a car or a share in a business, at the value you set.'**
  String get helpAssetsSummary;

  /// No description provided for @helpAssetsStep1Title.
  ///
  /// In en, this message translates to:
  /// **'Add an asset'**
  String get helpAssetsStep1Title;

  /// No description provided for @helpAssetsStep1Body.
  ///
  /// In en, this message translates to:
  /// **'Pick a kind, then give it a value and a date. Gold and silver by weight are holdings instead.'**
  String get helpAssetsStep1Body;

  /// No description provided for @helpAssetsStep2Title.
  ///
  /// In en, this message translates to:
  /// **'Update the value'**
  String get helpAssetsStep2Title;

  /// No description provided for @helpAssetsStep2Body.
  ///
  /// In en, this message translates to:
  /// **'Every update is dated. The latest counts; older values stay as history.'**
  String get helpAssetsStep2Body;

  /// No description provided for @helpAssetsStep3Title.
  ///
  /// In en, this message translates to:
  /// **'A loan on it'**
  String get helpAssetsStep3Title;

  /// No description provided for @helpAssetsStep3Body.
  ///
  /// In en, this message translates to:
  /// **'Link the loan secured on it to see what’s still owed next to its value.'**
  String get helpAssetsStep3Body;

  /// No description provided for @helpAssetsStep4Title.
  ///
  /// In en, this message translates to:
  /// **'Sold it'**
  String get helpAssetsStep4Title;

  /// No description provided for @helpAssetsStep4Body.
  ///
  /// In en, this message translates to:
  /// **'Record the sale: the money goes into an account and the asset leaves your balance sheet.'**
  String get helpAssetsStep4Body;

  /// No description provided for @helpImportStatementSummary.
  ///
  /// In en, this message translates to:
  /// **'Bring in transactions from your bank’s PDF, Excel or CSV, screenshots, or a copied file.'**
  String get helpImportStatementSummary;

  /// No description provided for @helpImportStatementStep1Title.
  ///
  /// In en, this message translates to:
  /// **'Pick the files'**
  String get helpImportStatementStep1Title;

  /// No description provided for @helpImportStatementStep1Body.
  ///
  /// In en, this message translates to:
  /// **'From Files, Photos, the clipboard, or Share › Qima from any app, on iPhone and on Android. A bank message shared as text works too. They’re read on this device.'**
  String get helpImportStatementStep1Body;

  /// No description provided for @helpImportStatementStep2Title.
  ///
  /// In en, this message translates to:
  /// **'Check every row'**
  String get helpImportStatementStep2Title;

  /// No description provided for @helpImportStatementStep2Body.
  ///
  /// In en, this message translates to:
  /// **'Pick the account, untick what you don’t want and fix any category. Rows already in Qima start unticked.'**
  String get helpImportStatementStep2Body;

  /// No description provided for @helpImportStatementStep3Title.
  ///
  /// In en, this message translates to:
  /// **'Match the balance'**
  String get helpImportStatementStep3Title;

  /// No description provided for @helpImportStatementStep3Body.
  ///
  /// In en, this message translates to:
  /// **'When the statement shows a balance, tick Bring the balance to it. Then choose how: change the opening balance, or add a transaction for the difference.'**
  String get helpImportStatementStep3Body;

  /// No description provided for @helpImportStatementStep4Title.
  ///
  /// In en, this message translates to:
  /// **'Add them'**
  String get helpImportStatementStep4Title;

  /// No description provided for @helpImportStatementStep4Body.
  ///
  /// In en, this message translates to:
  /// **'Tap Add. The files are deleted once imported.'**
  String get helpImportStatementStep4Body;

  /// No description provided for @helpBankMessagesSummary.
  ///
  /// In en, this message translates to:
  /// **'Add purchases from the messages your bank sends you, after you check each one.'**
  String get helpBankMessagesSummary;

  /// No description provided for @helpBankMessagesStep1Title.
  ///
  /// In en, this message translates to:
  /// **'On Android'**
  String get helpBankMessagesStep1Title;

  /// No description provided for @helpBankMessagesStep1Body.
  ///
  /// In en, this message translates to:
  /// **'Turn on Read new bank messages and allow access. Bring in the last 60 days the first time.'**
  String get helpBankMessagesStep1Body;

  /// No description provided for @helpBankMessagesStep2Title.
  ///
  /// In en, this message translates to:
  /// **'On iPhone'**
  String get helpBankMessagesStep2Title;

  /// No description provided for @helpBankMessagesStep2Body.
  ///
  /// In en, this message translates to:
  /// **'Set up a Shortcuts automation once, so each bank message goes to Qima’s Add a bank message action.'**
  String get helpBankMessagesStep2Body;

  /// No description provided for @helpBankMessagesStep3Title.
  ///
  /// In en, this message translates to:
  /// **'Check before adding'**
  String get helpBankMessagesStep3Title;

  /// No description provided for @helpBankMessagesStep3Body.
  ///
  /// In en, this message translates to:
  /// **'Messages wait in the import review, each under the account it names; move one if it’s wrong and Qima remembers the sender. Fix a message once and the next like it is read your way. Codes, offers and repeats are skipped.'**
  String get helpBankMessagesStep3Body;

  /// No description provided for @helpBankMessagesStep4Title.
  ///
  /// In en, this message translates to:
  /// **'Private'**
  String get helpBankMessagesStep4Title;

  /// No description provided for @helpBankMessagesStep4Body.
  ///
  /// In en, this message translates to:
  /// **'Messages are read on this device and never leave it.'**
  String get helpBankMessagesStep4Body;

  /// No description provided for @helpCategoriesSummary.
  ///
  /// In en, this message translates to:
  /// **'Sort spending into categories, and teach Qima where each name goes.'**
  String get helpCategoriesSummary;

  /// No description provided for @helpCategoriesStep1Title.
  ///
  /// In en, this message translates to:
  /// **'To categorize'**
  String get helpCategoriesStep1Title;

  /// No description provided for @helpCategoriesStep1Body.
  ///
  /// In en, this message translates to:
  /// **'Pick a category once for each name. Imports from that name use it from now on.'**
  String get helpCategoriesStep1Body;

  /// No description provided for @helpCategoriesStep2Title.
  ///
  /// In en, this message translates to:
  /// **'Earlier entries'**
  String get helpCategoriesStep2Title;

  /// No description provided for @helpCategoriesStep2Body.
  ///
  /// In en, this message translates to:
  /// **'Qima offers to move earlier entries from the same name too.'**
  String get helpCategoriesStep2Body;

  /// No description provided for @helpCategoriesStep3Title.
  ///
  /// In en, this message translates to:
  /// **'Your categories'**
  String get helpCategoriesStep3Title;

  /// No description provided for @helpCategoriesStep3Body.
  ///
  /// In en, this message translates to:
  /// **'Add, rename or remove categories. Transactions in a removed one keep it in their history.'**
  String get helpCategoriesStep3Body;

  /// No description provided for @helpCategoriesStep4Title.
  ///
  /// In en, this message translates to:
  /// **'Forget a name'**
  String get helpCategoriesStep4Title;

  /// No description provided for @helpCategoriesStep4Body.
  ///
  /// In en, this message translates to:
  /// **'Forget what Qima learned for a name, and its imports are sorted by hand again.'**
  String get helpCategoriesStep4Body;

  /// No description provided for @helpBudgetSummary.
  ///
  /// In en, this message translates to:
  /// **'A monthly amount for each category you want to watch.'**
  String get helpBudgetSummary;

  /// No description provided for @helpBudgetStep1Title.
  ///
  /// In en, this message translates to:
  /// **'Set an amount'**
  String get helpBudgetStep1Title;

  /// No description provided for @helpBudgetStep1Body.
  ///
  /// In en, this message translates to:
  /// **'Tap a category and enter its amount per month. Zero removes it.'**
  String get helpBudgetStep1Body;

  /// No description provided for @helpBudgetStep2Title.
  ///
  /// In en, this message translates to:
  /// **'Left to spend'**
  String get helpBudgetStep2Title;

  /// No description provided for @helpBudgetStep2Body.
  ///
  /// In en, this message translates to:
  /// **'Home shows what’s left this month, and Money notes a category that’s ahead of its pace.'**
  String get helpBudgetStep2Body;

  /// No description provided for @helpBudgetStep3Title.
  ///
  /// In en, this message translates to:
  /// **'What counts'**
  String get helpBudgetStep3Title;

  /// No description provided for @helpBudgetStep3Body.
  ///
  /// In en, this message translates to:
  /// **'Card payments, transfers and loan principal never count.'**
  String get helpBudgetStep3Body;

  /// No description provided for @helpRecurringSummary.
  ///
  /// In en, this message translates to:
  /// **'Rent, bills, installments and income, shown in Coming up before they’re due.'**
  String get helpRecurringSummary;

  /// No description provided for @helpRecurringStep1Title.
  ///
  /// In en, this message translates to:
  /// **'Add one'**
  String get helpRecurringStep1Title;

  /// No description provided for @helpRecurringStep1Body.
  ///
  /// In en, this message translates to:
  /// **'Give it a name, an amount, the account and when it’s due: once, or every week, month, 3 months or year. An installment plan can end after a number of payments.'**
  String get helpRecurringStep1Body;

  /// No description provided for @helpRecurringStep2Title.
  ///
  /// In en, this message translates to:
  /// **'Coming up'**
  String get helpRecurringStep2Title;

  /// No description provided for @helpRecurringStep2Body.
  ///
  /// In en, this message translates to:
  /// **'Home lists the next ones due, money in and out, and a reminder can come the day before.'**
  String get helpRecurringStep2Body;

  /// No description provided for @helpRecurringStep3Title.
  ///
  /// In en, this message translates to:
  /// **'Change or remove'**
  String get helpRecurringStep3Title;

  /// No description provided for @helpRecurringStep3Body.
  ///
  /// In en, this message translates to:
  /// **'Tap one to record it, skip it, change it or remove it.'**
  String get helpRecurringStep3Body;

  /// No description provided for @helpPeopleSummary.
  ///
  /// In en, this message translates to:
  /// **'Who owes you, whom you owe, and the repayments.'**
  String get helpPeopleSummary;

  /// No description provided for @helpPeopleStep1Title.
  ///
  /// In en, this message translates to:
  /// **'Lent or borrowed'**
  String get helpPeopleStep1Title;

  /// No description provided for @helpPeopleStep1Body.
  ///
  /// In en, this message translates to:
  /// **'Tap + › More › Lent or Borrowed, and type the person’s name.'**
  String get helpPeopleStep1Body;

  /// No description provided for @helpPeopleStep2Title.
  ///
  /// In en, this message translates to:
  /// **'Repayments'**
  String get helpPeopleStep2Title;

  /// No description provided for @helpPeopleStep2Body.
  ///
  /// In en, this message translates to:
  /// **'Record Repayment received or Repayment made, and what’s owed goes down.'**
  String get helpPeopleStep2Body;

  /// No description provided for @helpPeopleStep3Title.
  ///
  /// In en, this message translates to:
  /// **'Bill split'**
  String get helpPeopleStep3Title;

  /// No description provided for @helpPeopleStep3Body.
  ///
  /// In en, this message translates to:
  /// **'Pay a whole bill and split it: only your share is spending, the rest is owed to you.'**
  String get helpPeopleStep3Body;

  /// No description provided for @helpFeaturesSummary.
  ///
  /// In en, this message translates to:
  /// **'Turn parts of Qima on or off. Features also turn on by themselves the first time you use them.'**
  String get helpFeaturesSummary;

  /// No description provided for @helpFeaturesStep1Title.
  ///
  /// In en, this message translates to:
  /// **'Turn one off'**
  String get helpFeaturesStep1Title;

  /// No description provided for @helpFeaturesStep1Body.
  ///
  /// In en, this message translates to:
  /// **'Its screens hide, never your money: its amounts still count on the balance sheet.'**
  String get helpFeaturesStep1Body;

  /// No description provided for @helpFeaturesStep2Title.
  ///
  /// In en, this message translates to:
  /// **'On when used'**
  String get helpFeaturesStep2Title;

  /// No description provided for @helpFeaturesStep2Body.
  ///
  /// In en, this message translates to:
  /// **'Record your first loan payment and Loans turns on, with an Undo if you didn’t want it.'**
  String get helpFeaturesStep2Body;

  /// Small-caps header above the page name in the help sheet.
  ///
  /// In en, this message translates to:
  /// **'ABOUT THIS PAGE'**
  String get helpSheetAboutHeader;

  /// Small-caps header above the numbered steps in the help sheet.
  ///
  /// In en, this message translates to:
  /// **'HOW TO USE IT'**
  String get helpSheetHowToHeader;

  /// Small-caps header for the "How Qima works" index sheet.
  ///
  /// In en, this message translates to:
  /// **'HELP'**
  String get helpSheetIndexHeader;

  /// Small-caps header for the Widgets help topic (opened from Settings).
  ///
  /// In en, this message translates to:
  /// **'HELP · SETTINGS'**
  String get helpSheetWidgetsHeader;

  /// Close button semantic label in the help sheet header.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get helpSheetCloseTooltip;

  /// "How Qima works" index sheet intro line.
  ///
  /// In en, this message translates to:
  /// **'Pick a page to see what it does and how to use it.'**
  String get helpIndexIntro;

  /// Watchlist help topic title (matches the page name).
  ///
  /// In en, this message translates to:
  /// **'Prices'**
  String get helpWatchlistTitle;

  /// Watchlist help topic summary line.
  ///
  /// In en, this message translates to:
  /// **'Live prices for everything you follow.'**
  String get helpWatchlistSummary;

  /// Watchlist help step 1 title.
  ///
  /// In en, this message translates to:
  /// **'Open a card'**
  String get helpWatchlistStep1Title;

  /// Watchlist help step 1 body.
  ///
  /// In en, this message translates to:
  /// **'Tap any card for its chart, key stats and your holdings.'**
  String get helpWatchlistStep1Body;

  /// Watchlist help step 2 title.
  ///
  /// In en, this message translates to:
  /// **'Add an asset'**
  String get helpWatchlistStep2Title;

  /// Watchlist help step 2 body.
  ///
  /// In en, this message translates to:
  /// **'Tap + at the bottom, then Add to watchlist.'**
  String get helpWatchlistStep2Body;

  /// Watchlist help step 3 title.
  ///
  /// In en, this message translates to:
  /// **'Filter the list'**
  String get helpWatchlistStep3Title;

  /// Watchlist help step 3 body.
  ///
  /// In en, this message translates to:
  /// **'Show only Metals, Crypto, Stocks, Indices or Currencies.'**
  String get helpWatchlistStep3Body;

  /// Watchlist help step 4 title.
  ///
  /// In en, this message translates to:
  /// **'Change the chart range'**
  String get helpWatchlistStep4Title;

  /// Watchlist help step 4 body.
  ///
  /// In en, this message translates to:
  /// **'Pick 1W to All under the portfolio chart.'**
  String get helpWatchlistStep4Body;

  /// Watchlist help step 5 title.
  ///
  /// In en, this message translates to:
  /// **'Refresh prices'**
  String get helpWatchlistStep5Title;

  /// Watchlist help step 5 body.
  ///
  /// In en, this message translates to:
  /// **'Tap refresh to fetch the latest prices now.'**
  String get helpWatchlistStep5Body;

  /// Asset detail help topic title.
  ///
  /// In en, this message translates to:
  /// **'Asset detail'**
  String get helpAssetDetailTitle;

  /// Asset detail help topic summary line.
  ///
  /// In en, this message translates to:
  /// **'One asset\'s price, chart and stats, plus what you hold of it.'**
  String get helpAssetDetailSummary;

  /// Asset detail help step 1 title.
  ///
  /// In en, this message translates to:
  /// **'Pick a range'**
  String get helpAssetDetailStep1Title;

  /// Asset detail help step 1 body.
  ///
  /// In en, this message translates to:
  /// **'Switch between 1D and All under the chart.'**
  String get helpAssetDetailStep1Body;

  /// Asset detail help step 2 title.
  ///
  /// In en, this message translates to:
  /// **'Change unit, karat or currency'**
  String get helpAssetDetailStep2Title;

  /// Asset detail help step 2 body.
  ///
  /// In en, this message translates to:
  /// **'Tap the sliders at the top of the page.'**
  String get helpAssetDetailStep2Body;

  /// Asset detail help step 3 title.
  ///
  /// In en, this message translates to:
  /// **'Compare units'**
  String get helpAssetDetailStep3Title;

  /// Asset detail help step 3 body.
  ///
  /// In en, this message translates to:
  /// **'Price per unit shows ounce, kilogram and each karat side by side.'**
  String get helpAssetDetailStep3Body;

  /// Asset detail help step 4 title.
  ///
  /// In en, this message translates to:
  /// **'Set an alert'**
  String get helpAssetDetailStep4Title;

  /// Asset detail help step 4 body.
  ///
  /// In en, this message translates to:
  /// **'Tap + on the Alerts card to hear when the price crosses a level or moves by a percent.'**
  String get helpAssetDetailStep4Body;

  /// Asset detail help step 5 title.
  ///
  /// In en, this message translates to:
  /// **'Track what you own'**
  String get helpAssetDetailStep5Title;

  /// Asset detail help step 5 body.
  ///
  /// In en, this message translates to:
  /// **'Tap Holdings to see your transactions or add a buy or sale.'**
  String get helpAssetDetailStep5Body;

  /// Portfolio help topic title.
  ///
  /// In en, this message translates to:
  /// **'Portfolio'**
  String get helpPortfolioTitle;

  /// Portfolio help topic summary line.
  ///
  /// In en, this message translates to:
  /// **'Everything you hold, added up in your base currency, with each asset\'s share and gain.'**
  String get helpPortfolioSummary;

  /// Portfolio help step 1 title.
  ///
  /// In en, this message translates to:
  /// **'Read the donut'**
  String get helpPortfolioStep1Title;

  /// Portfolio help step 1 body.
  ///
  /// In en, this message translates to:
  /// **'Each slice is one asset\'s share of your total value.'**
  String get helpPortfolioStep1Body;

  /// Portfolio help step 2 title.
  ///
  /// In en, this message translates to:
  /// **'Open an asset'**
  String get helpPortfolioStep2Title;

  /// Portfolio help step 2 body.
  ///
  /// In en, this message translates to:
  /// **'Tap a row to see its transactions, average cost and gain.'**
  String get helpPortfolioStep2Body;

  /// Portfolio help step 3 title.
  ///
  /// In en, this message translates to:
  /// **'Add a purchase'**
  String get helpPortfolioStep3Title;

  /// Portfolio help step 3 body.
  ///
  /// In en, this message translates to:
  /// **'Tap + at the bottom, then Add holding. Or open an asset and tap Holdings.'**
  String get helpPortfolioStep3Body;

  /// Portfolio help step 4 title.
  ///
  /// In en, this message translates to:
  /// **'Change the currency'**
  String get helpPortfolioStep4Title;

  /// Portfolio help step 4 body.
  ///
  /// In en, this message translates to:
  /// **'Totals use your base currency, set in Settings.'**
  String get helpPortfolioStep4Body;

  /// Portfolio help step 5 title.
  ///
  /// In en, this message translates to:
  /// **'Hide amounts'**
  String get helpPortfolioStep5Title;

  /// Portfolio help step 5 body.
  ///
  /// In en, this message translates to:
  /// **'Turn on Hide balances in Settings to mask every value.'**
  String get helpPortfolioStep5Body;

  /// No description provided for @helpPortfolioStep6Title.
  ///
  /// In en, this message translates to:
  /// **'Past month'**
  String get helpPortfolioStep6Title;

  /// No description provided for @helpPortfolioStep6Body.
  ///
  /// In en, this message translates to:
  /// **'A short summary of how your holdings moved, worked out from your own records. Turn it off in Settings.'**
  String get helpPortfolioStep6Body;

  /// No description provided for @helpPortfolioStep7Title.
  ///
  /// In en, this message translates to:
  /// **'Ask Siri'**
  String get helpPortfolioStep7Title;

  /// No description provided for @helpPortfolioStep7Body.
  ///
  /// In en, this message translates to:
  /// **'Ask Siri or use Shortcuts to hear what your portfolio is worth or check a price, without opening Qima.'**
  String get helpPortfolioStep7Body;

  /// Lot editor help topic title.
  ///
  /// In en, this message translates to:
  /// **'Transaction'**
  String get helpLotEditorTitle;

  /// Lot editor help topic summary line.
  ///
  /// In en, this message translates to:
  /// **'Record one buy, sell, transfer or fee. Your holding, average cost and gains are worked out from these.'**
  String get helpLotEditorSummary;

  /// Lot editor help step 1 title.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get helpLotEditorStep1Title;

  /// Lot editor help step 1 body.
  ///
  /// In en, this message translates to:
  /// **'Buy adds at a cost. Sell removes and realises a gain or loss. Transfer moves quantity in or out. Fee records a charge.'**
  String get helpLotEditorStep1Body;

  /// Lot editor help step 2 title.
  ///
  /// In en, this message translates to:
  /// **'Karat'**
  String get helpLotEditorStep2Title;

  /// Lot editor help step 2 body.
  ///
  /// In en, this message translates to:
  /// **'For gold by gram or kilogram, pick 24K, 22K, 21K or 18K. Everything is counted by gold content, so karats mix correctly.'**
  String get helpLotEditorStep2Body;

  /// Lot editor help step 3 title.
  ///
  /// In en, this message translates to:
  /// **'Price and fee'**
  String get helpLotEditorStep3Title;

  /// Lot editor help step 3 body.
  ///
  /// In en, this message translates to:
  /// **'Enter the price per unit or the total, and any commission. A sell shows what it realises before you save.'**
  String get helpLotEditorStep3Body;

  /// Lot editor help step 4 title.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get helpLotEditorStep4Title;

  /// Lot editor help step 4 body.
  ///
  /// In en, this message translates to:
  /// **'The day it happened. A sale can’t be dated before you held enough.'**
  String get helpLotEditorStep4Body;

  /// Lot editor help step 5 title.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get helpLotEditorStep5Title;

  /// Lot editor help step 5 body.
  ///
  /// In en, this message translates to:
  /// **'Edit or delete a transaction any time from the holding’s ledger.'**
  String get helpLotEditorStep5Body;

  /// Add asset help topic title.
  ///
  /// In en, this message translates to:
  /// **'Add to watchlist or holding'**
  String get helpAddAssetTitle;

  /// Add asset help topic summary line.
  ///
  /// In en, this message translates to:
  /// **'Follow a price on your watchlist, or record something you bought.'**
  String get helpAddAssetSummary;

  /// Add asset help step 1 title.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get helpAddAssetStep1Title;

  /// Add asset help step 1 body.
  ///
  /// In en, this message translates to:
  /// **'Tap +, then Add to watchlist. Search by name or symbol in any app language, like gold, ذهب or BTC.'**
  String get helpAddAssetStep1Body;

  /// Add asset help step 2 title.
  ///
  /// In en, this message translates to:
  /// **'Pick a result'**
  String get helpAddAssetStep2Title;

  /// Add asset help step 2 body.
  ///
  /// In en, this message translates to:
  /// **'Choose the currency and unit its price shows in, then add it to your watchlist.'**
  String get helpAddAssetStep2Body;

  /// Add asset help step 3 title.
  ///
  /// In en, this message translates to:
  /// **'Not in the list?'**
  String get helpAddAssetStep3Title;

  /// Add asset help step 3 body.
  ///
  /// In en, this message translates to:
  /// **'Add the symbol as a custom ticker. Qima checks it with the price provider first.'**
  String get helpAddAssetStep3Body;

  /// Add asset help step 4 title.
  ///
  /// In en, this message translates to:
  /// **'Changed your mind?'**
  String get helpAddAssetStep4Title;

  /// Add asset help step 4 body.
  ///
  /// In en, this message translates to:
  /// **'Tap Undo on the confirmation at the bottom.'**
  String get helpAddAssetStep4Body;

  /// Price alerts help topic title.
  ///
  /// In en, this message translates to:
  /// **'Price alerts'**
  String get helpPriceAlertsTitle;

  /// Price alerts help topic summary line.
  ///
  /// In en, this message translates to:
  /// **'Every alert you\'ve set, grouped by asset.'**
  String get helpPriceAlertsSummary;

  /// Price alerts help step 1 title.
  ///
  /// In en, this message translates to:
  /// **'New alert'**
  String get helpPriceAlertsStep1Title;

  /// Price alerts help step 1 body.
  ///
  /// In en, this message translates to:
  /// **'Tap +, or open an asset and tap the bell.'**
  String get helpPriceAlertsStep1Body;

  /// Price alerts help step 2 title.
  ///
  /// In en, this message translates to:
  /// **'Pause or resume'**
  String get helpPriceAlertsStep2Title;

  /// Price alerts help step 2 body.
  ///
  /// In en, this message translates to:
  /// **'Use the switch. One-off alerts switch themselves off after they fire.'**
  String get helpPriceAlertsStep2Body;

  /// Price alerts help step 3 title.
  ///
  /// In en, this message translates to:
  /// **'Change or delete'**
  String get helpPriceAlertsStep3Title;

  /// Price alerts help step 3 body.
  ///
  /// In en, this message translates to:
  /// **'Tap an alert to edit or remove it.'**
  String get helpPriceAlertsStep3Body;

  /// Price alerts help step 4 title.
  ///
  /// In en, this message translates to:
  /// **'When alerts arrive'**
  String get helpPriceAlertsStep4Title;

  /// Price alerts help step 4 body.
  ///
  /// In en, this message translates to:
  /// **'Prices are checked about every 15 minutes in the background, so an alert can arrive a few minutes late.'**
  String get helpPriceAlertsStep4Body;

  /// Price alerts help step 5 title.
  ///
  /// In en, this message translates to:
  /// **'No notifications?'**
  String get helpPriceAlertsStep5Title;

  /// Price alerts help step 5 body.
  ///
  /// In en, this message translates to:
  /// **'Allow notifications for Qima in system settings, or alerts can\'t reach you.'**
  String get helpPriceAlertsStep5Body;

  /// Alert editor help topic title.
  ///
  /// In en, this message translates to:
  /// **'Alert editor'**
  String get helpAlertEditorTitle;

  /// Alert editor help topic summary line.
  ///
  /// In en, this message translates to:
  /// **'Choose when Qima should notify you about this asset.'**
  String get helpAlertEditorSummary;

  /// Alert editor help step 1 title.
  ///
  /// In en, this message translates to:
  /// **'Price'**
  String get helpAlertEditorStep1Title;

  /// Alert editor help step 1 body.
  ///
  /// In en, this message translates to:
  /// **'Notify when the price goes above or below your target.'**
  String get helpAlertEditorStep1Body;

  /// Alert editor help step 2 title.
  ///
  /// In en, this message translates to:
  /// **'% move'**
  String get helpAlertEditorStep2Title;

  /// Alert editor help step 2 body.
  ///
  /// In en, this message translates to:
  /// **'Notify when it moves up, down or either way by 1-10% within 24 hours or 7 days.'**
  String get helpAlertEditorStep2Body;

  /// Alert editor help step 3 title.
  ///
  /// In en, this message translates to:
  /// **'Check the trigger'**
  String get helpAlertEditorStep3Title;

  /// Alert editor help step 3 body.
  ///
  /// In en, this message translates to:
  /// **'The line under your choice shows exactly which prices will fire it.'**
  String get helpAlertEditorStep3Body;

  /// Alert editor help step 4 title.
  ///
  /// In en, this message translates to:
  /// **'Repeat'**
  String get helpAlertEditorStep4Title;

  /// Alert editor help step 4 body.
  ///
  /// In en, this message translates to:
  /// **'Off: the alert fires once, then switches off. On: it fires every time.'**
  String get helpAlertEditorStep4Body;

  /// Settings help topic title.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get helpSettingsTitle;

  /// Settings help topic summary line.
  ///
  /// In en, this message translates to:
  /// **'Choices that apply across the whole app.'**
  String get helpSettingsSummary;

  /// Settings help step 1 title.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get helpSettingsStep1Title;

  /// Settings help step 1 body.
  ///
  /// In en, this message translates to:
  /// **'System, Light or Dark.'**
  String get helpSettingsStep1Body;

  /// Settings help step 2 title.
  ///
  /// In en, this message translates to:
  /// **'Privacy & security'**
  String get helpSettingsStep2Title;

  /// Settings help step 2 body.
  ///
  /// In en, this message translates to:
  /// **'Hide balances, and lock Qima with Face ID or fingerprint.'**
  String get helpSettingsStep2Body;

  /// Settings help step 3 title.
  ///
  /// In en, this message translates to:
  /// **'Alerts'**
  String get helpSettingsStep3Title;

  /// Settings help step 3 body.
  ///
  /// In en, this message translates to:
  /// **'See every price alert and check that notifications are allowed.'**
  String get helpSettingsStep3Body;

  /// Settings help step 4 title.
  ///
  /// In en, this message translates to:
  /// **'Backup'**
  String get helpSettingsStep4Title;

  /// Settings help step 4 body.
  ///
  /// In en, this message translates to:
  /// **'Save everything to a file and restore it later.'**
  String get helpSettingsStep4Body;

  /// Settings help step 5 title.
  ///
  /// In en, this message translates to:
  /// **'Defaults'**
  String get helpSettingsStep5Title;

  /// Settings help step 5 body.
  ///
  /// In en, this message translates to:
  /// **'Base currency, chart range, widget refresh and language.'**
  String get helpSettingsStep5Body;

  /// No description provided for @helpSettingsStep6Title.
  ///
  /// In en, this message translates to:
  /// **'On-device intelligence'**
  String get helpSettingsStep6Title;

  /// No description provided for @helpSettingsStep6Body.
  ///
  /// In en, this message translates to:
  /// **'Optionally let this device\'s own language model help read purchases and word the summary. It runs only here, never gives advice and never supplies a number.'**
  String get helpSettingsStep6Body;

  /// Backup & restore help topic title.
  ///
  /// In en, this message translates to:
  /// **'Backup & restore'**
  String get helpBackupTitle;

  /// Backup & restore help topic summary line.
  ///
  /// In en, this message translates to:
  /// **'Qima has no account, so a backup file is how you keep your data if this phone is lost or reset.'**
  String get helpBackupSummary;

  /// Backup & restore help step 1 title.
  ///
  /// In en, this message translates to:
  /// **'Full backup'**
  String get helpBackupStep1Title;

  /// Backup & restore help step 1 body.
  ///
  /// In en, this message translates to:
  /// **'Saves your accounts, transactions, assets, watchlist, holdings and settings as a .json file.'**
  String get helpBackupStep1Body;

  /// Backup & restore help step 2 title.
  ///
  /// In en, this message translates to:
  /// **'Add a password'**
  String get helpBackupStep2Title;

  /// Backup & restore help step 2 body.
  ///
  /// In en, this message translates to:
  /// **'Optional. You\'ll need it to restore, and it can\'t be recovered.'**
  String get helpBackupStep2Body;

  /// Backup & restore help step 3 title.
  ///
  /// In en, this message translates to:
  /// **'Save or share'**
  String get helpBackupStep3Title;

  /// Backup & restore help step 3 body.
  ///
  /// In en, this message translates to:
  /// **'Keep the file in Files or iCloud Drive, or send it to yourself.'**
  String get helpBackupStep3Body;

  /// Backup & restore help step 4 title.
  ///
  /// In en, this message translates to:
  /// **'Restore'**
  String get helpBackupStep4Title;

  /// Backup & restore help step 4 body.
  ///
  /// In en, this message translates to:
  /// **'Import a .json backup. Merge adds what\'s missing and deletes nothing; Replace swaps everything for the file.'**
  String get helpBackupStep4Body;

  /// Backup & restore help step 5 title.
  ///
  /// In en, this message translates to:
  /// **'Spreadsheets'**
  String get helpBackupStep5Title;

  /// Backup & restore help step 5 body.
  ///
  /// In en, this message translates to:
  /// **'Export every transaction as a .csv, or import one — from Qima, a spreadsheet or a broker. It adds transactions; it doesn’t restore settings.'**
  String get helpBackupStep5Body;

  /// Widgets help topic title (iOS only).
  ///
  /// In en, this message translates to:
  /// **'Widgets'**
  String get helpWidgetsTitle;

  /// Widgets help topic summary line.
  ///
  /// In en, this message translates to:
  /// **'Put live prices and your portfolio on the Home Screen and Lock Screen.'**
  String get helpWidgetsSummary;

  /// Widgets help step 1 title.
  ///
  /// In en, this message translates to:
  /// **'Touch and hold the Home Screen'**
  String get helpWidgetsStep1Title;

  /// Widgets help step 1 body.
  ///
  /// In en, this message translates to:
  /// **'When the apps jiggle, tap Edit, then Add Widget.'**
  String get helpWidgetsStep1Body;

  /// Widgets help step 2 title.
  ///
  /// In en, this message translates to:
  /// **'Find Qima'**
  String get helpWidgetsStep2Title;

  /// Widgets help step 2 body.
  ///
  /// In en, this message translates to:
  /// **'Search for Qima, choose Price or Portfolio, pick a size and tap Add Widget.'**
  String get helpWidgetsStep2Body;

  /// Widgets help step 3 title.
  ///
  /// In en, this message translates to:
  /// **'Choose what it shows'**
  String get helpWidgetsStep3Title;

  /// Widgets help step 3 body.
  ///
  /// In en, this message translates to:
  /// **'Touch and hold the widget, tap Edit Widget, then pick asset, unit, karat, currency and chart range.'**
  String get helpWidgetsStep3Body;

  /// Widgets help step 4 title.
  ///
  /// In en, this message translates to:
  /// **'Lock Screen'**
  String get helpWidgetsStep4Title;

  /// Widgets help step 4 body.
  ///
  /// In en, this message translates to:
  /// **'Touch and hold the Lock Screen, tap Customize, then add a Qima widget.'**
  String get helpWidgetsStep4Body;

  /// Widgets help topic footnote.
  ///
  /// In en, this message translates to:
  /// **'Widgets refresh every 15 minutes by default. Change it in Settings under Widget refresh interval.'**
  String get helpWidgetsNote;

  /// Holdings list help topic title.
  ///
  /// In en, this message translates to:
  /// **'Holdings'**
  String get helpHoldingsTitle;

  /// Holdings list help topic summary line.
  ///
  /// In en, this message translates to:
  /// **'Every transaction for this asset — buys, sells, transfers and fees — and what they add up to.'**
  String get helpHoldingsSummary;

  /// Holdings list help step 1 title.
  ///
  /// In en, this message translates to:
  /// **'Read the totals'**
  String get helpHoldingsStep1Title;

  /// Holdings list help step 1 body.
  ///
  /// In en, this message translates to:
  /// **'What you hold, your average cost, its value and gain, plus what sales have realised.'**
  String get helpHoldingsStep1Body;

  /// Holdings list help step 2 title.
  ///
  /// In en, this message translates to:
  /// **'Add a transaction'**
  String get helpHoldingsStep2Title;

  /// Holdings list help step 2 body.
  ///
  /// In en, this message translates to:
  /// **'Tap Add to record a buy, a sell, a transfer or a fee.'**
  String get helpHoldingsStep2Body;

  /// Holdings list help step 3 title.
  ///
  /// In en, this message translates to:
  /// **'Edit or delete one'**
  String get helpHoldingsStep3Title;

  /// Holdings list help step 3 body.
  ///
  /// In en, this message translates to:
  /// **'Tap a row to change it, or swipe to delete. Qima won’t let a change leave a sale selling more than you held.'**
  String get helpHoldingsStep3Body;

  /// Card config help topic title.
  ///
  /// In en, this message translates to:
  /// **'Asset settings'**
  String get helpCardConfigTitle;

  /// Card config help topic summary line.
  ///
  /// In en, this message translates to:
  /// **'Choose the currency, unit and karat this card shows before adding it.'**
  String get helpCardConfigSummary;

  /// Card config help step 1 title.
  ///
  /// In en, this message translates to:
  /// **'Currency'**
  String get helpCardConfigStep1Title;

  /// Card config help step 1 body.
  ///
  /// In en, this message translates to:
  /// **'Prices show in this currency on the card and its chart.'**
  String get helpCardConfigStep1Body;

  /// Card config help step 2 title.
  ///
  /// In en, this message translates to:
  /// **'Unit'**
  String get helpCardConfigStep2Title;

  /// Card config help step 2 body.
  ///
  /// In en, this message translates to:
  /// **'For metals, pick troy ounce, gram or kilogram.'**
  String get helpCardConfigStep2Body;

  /// Card config help step 3 title.
  ///
  /// In en, this message translates to:
  /// **'Karat'**
  String get helpCardConfigStep3Title;

  /// Card config help step 3 body.
  ///
  /// In en, this message translates to:
  /// **'For gold by weight, pick the purity you want priced.'**
  String get helpCardConfigStep3Body;

  /// Card config help step 4 title.
  ///
  /// In en, this message translates to:
  /// **'Add it'**
  String get helpCardConfigStep4Title;

  /// Card config help step 4 body.
  ///
  /// In en, this message translates to:
  /// **'You can change any of these later from the asset detail screen.'**
  String get helpCardConfigStep4Body;

  /// Custom ticker help topic title.
  ///
  /// In en, this message translates to:
  /// **'Custom ticker'**
  String get helpCustomTickerTitle;

  /// Custom ticker help topic summary line.
  ///
  /// In en, this message translates to:
  /// **'Track a stock, ETF or index that isn\'t in Qima\'s catalog by its symbol.'**
  String get helpCustomTickerSummary;

  /// Custom ticker help step 1 title.
  ///
  /// In en, this message translates to:
  /// **'Enter the symbol'**
  String get helpCustomTickerStep1Title;

  /// Custom ticker help step 1 body.
  ///
  /// In en, this message translates to:
  /// **'Type the exact ticker symbol, like TSLA or VOO.'**
  String get helpCustomTickerStep1Body;

  /// Custom ticker help step 2 title.
  ///
  /// In en, this message translates to:
  /// **'Qima checks it'**
  String get helpCustomTickerStep2Title;

  /// Custom ticker help step 2 body.
  ///
  /// In en, this message translates to:
  /// **'It\'s looked up with the price provider first, so a typo is caught before it\'s added.'**
  String get helpCustomTickerStep2Body;

  /// Custom ticker help step 3 title.
  ///
  /// In en, this message translates to:
  /// **'Add it'**
  String get helpCustomTickerStep3Title;

  /// Custom ticker help step 3 body.
  ///
  /// In en, this message translates to:
  /// **'It\'s added to your watchlist with its real name and price.'**
  String get helpCustomTickerStep3Body;

  /// Currency picker help topic title.
  ///
  /// In en, this message translates to:
  /// **'Currency picker'**
  String get helpCurrencyPickerTitle;

  /// Currency picker help topic summary line.
  ///
  /// In en, this message translates to:
  /// **'Pick the currency prices and totals should show in.'**
  String get helpCurrencyPickerSummary;

  /// Currency picker help step 1 title.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get helpCurrencyPickerStep1Title;

  /// Currency picker help step 1 body.
  ///
  /// In en, this message translates to:
  /// **'Type an ISO code or a currency name, like EUR or dirham.'**
  String get helpCurrencyPickerStep1Body;

  /// Currency picker help step 2 title.
  ///
  /// In en, this message translates to:
  /// **'Pick one'**
  String get helpCurrencyPickerStep2Title;

  /// Currency picker help step 2 body.
  ///
  /// In en, this message translates to:
  /// **'Tap a currency to use it immediately.'**
  String get helpCurrencyPickerStep2Body;

  /// Import preview help topic title.
  ///
  /// In en, this message translates to:
  /// **'Restore preview'**
  String get helpImportPreviewTitle;

  /// Import preview help topic summary line.
  ///
  /// In en, this message translates to:
  /// **'See what\'s in a backup file before it changes anything on this phone.'**
  String get helpImportPreviewSummary;

  /// Import preview help step 1 title.
  ///
  /// In en, this message translates to:
  /// **'Check the contents'**
  String get helpImportPreviewStep1Title;

  /// Import preview help step 1 body.
  ///
  /// In en, this message translates to:
  /// **'See how many cards, transactions and alerts the file contains before restoring.'**
  String get helpImportPreviewStep1Body;

  /// Import preview help step 2 title.
  ///
  /// In en, this message translates to:
  /// **'Merge or Replace'**
  String get helpImportPreviewStep2Title;

  /// Import preview help step 2 body.
  ///
  /// In en, this message translates to:
  /// **'Merge adds what\'s missing and deletes nothing. Replace swaps everything for the file.'**
  String get helpImportPreviewStep2Body;

  /// Import preview help step 3 title.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get helpImportPreviewStep3Title;

  /// Import preview help step 3 body.
  ///
  /// In en, this message translates to:
  /// **'A password-protected file asks for its password first.'**
  String get helpImportPreviewStep3Body;

  /// Settings "Help" group section header (last group).
  ///
  /// In en, this message translates to:
  /// **'Help'**
  String get settingsHelpGroup;

  /// Settings Help group row title.
  ///
  /// In en, this message translates to:
  /// **'Replay the tour'**
  String get settingsHelpReplayTour;

  /// Settings Help group row subtitle.
  ///
  /// In en, this message translates to:
  /// **'A short tour of Home, Money and Prices'**
  String get settingsHelpReplayTourSubtitle;

  /// Settings Help group row title.
  ///
  /// In en, this message translates to:
  /// **'How Qima works'**
  String get settingsHelpHowQimaWorks;

  /// Settings Help group row subtitle.
  ///
  /// In en, this message translates to:
  /// **'A short guide to every page'**
  String get settingsHelpHowQimaWorksSubtitle;

  /// Settings Help group row title (iOS only).
  ///
  /// In en, this message translates to:
  /// **'Add a widget'**
  String get settingsHelpAddWidget;

  /// Settings Help group row subtitle (iOS only).
  ///
  /// In en, this message translates to:
  /// **'Home Screen and Lock Screen'**
  String get settingsHelpAddWidgetSubtitle;

  /// No description provided for @commonDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get commonDone;

  /// Zakat screen title, portfolio entry row and settings section header.
  ///
  /// In en, this message translates to:
  /// **'Zakat'**
  String get zakatTitle;

  /// No description provided for @zakatSettingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Zakat settings'**
  String get zakatSettingsTitle;

  /// No description provided for @settingsZakatSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Nisab basis, what counts, hawl date and reminder'**
  String get settingsZakatSubtitle;

  /// No description provided for @zakatEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Nothing to assess yet'**
  String get zakatEmptyTitle;

  /// No description provided for @zakatEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'Zakat is worked out from your holdings. Add a buy to any asset and it appears here, with what counts toward nisab.'**
  String get zakatEmptyMessage;

  /// No description provided for @zakatNisabSection.
  ///
  /// In en, this message translates to:
  /// **'Nisab'**
  String get zakatNisabSection;

  /// No description provided for @zakatWhatCountsSection.
  ///
  /// In en, this message translates to:
  /// **'What counts'**
  String get zakatWhatCountsSection;

  /// No description provided for @zakatStatusAbove.
  ///
  /// In en, this message translates to:
  /// **'Above nisab'**
  String get zakatStatusAbove;

  /// No description provided for @zakatStatusBelow.
  ///
  /// In en, this message translates to:
  /// **'Below nisab'**
  String get zakatStatusBelow;

  /// No description provided for @zakatStatusUnknown.
  ///
  /// In en, this message translates to:
  /// **'Nisab not priced yet'**
  String get zakatStatusUnknown;

  /// No description provided for @zakatDueLabel.
  ///
  /// In en, this message translates to:
  /// **'Zakat due · {rate}'**
  String zakatDueLabel(String rate);

  /// No description provided for @zakatExplainAboveNoHawl.
  ///
  /// In en, this message translates to:
  /// **'On a zakatable base of {base}. Set your hawl date to know when it falls due.'**
  String zakatExplainAboveNoHawl(String base);

  /// No description provided for @zakatExplainAboveToday.
  ///
  /// In en, this message translates to:
  /// **'On a zakatable base of {base}. Your hawl completes today.'**
  String zakatExplainAboveToday(String base);

  /// No description provided for @zakatExplainAboveUpcoming.
  ///
  /// In en, this message translates to:
  /// **'On a zakatable base of {base}. Due when your hawl completes on {date} ({days, plural, =1{in 1 day} other{in {days} days}}), if your wealth is still above nisab then.'**
  String zakatExplainAboveUpcoming(String base, String date, int days);

  /// No description provided for @zakatExplainBelow.
  ///
  /// In en, this message translates to:
  /// **'Your zakatable base of {base} is below today’s nisab of {threshold}, so no zakat is due.'**
  String zakatExplainBelow(String base, String threshold);

  /// No description provided for @zakatExplainUnknown.
  ///
  /// In en, this message translates to:
  /// **'Today’s {metal} price hasn’t loaded, so the nisab threshold can’t be checked yet.'**
  String zakatExplainUnknown(String metal);

  /// No description provided for @zakatRetry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get zakatRetry;

  /// No description provided for @zakatUnpricedNote.
  ///
  /// In en, this message translates to:
  /// **'Some assets have no price yet and aren’t counted. They count as soon as their price loads.'**
  String get zakatUnpricedNote;

  /// No description provided for @zakatBasisRow.
  ///
  /// In en, this message translates to:
  /// **'Basis'**
  String get zakatBasisRow;

  /// No description provided for @zakatBasisValue.
  ///
  /// In en, this message translates to:
  /// **'{metal} · {grams} g'**
  String zakatBasisValue(String metal, String grams);

  /// No description provided for @zakatOtherBasisLine.
  ///
  /// In en, this message translates to:
  /// **'{metal} basis would be {amount}'**
  String zakatOtherBasisLine(String metal, String amount);

  /// No description provided for @zakatThresholdToday.
  ///
  /// In en, this message translates to:
  /// **'Threshold today'**
  String get zakatThresholdToday;

  /// No description provided for @zakatYourBase.
  ///
  /// In en, this message translates to:
  /// **'Your zakatable base'**
  String get zakatYourBase;

  /// No description provided for @zakatHawlStart.
  ///
  /// In en, this message translates to:
  /// **'Hawl start'**
  String get zakatHawlStart;

  /// No description provided for @zakatHawlSet.
  ///
  /// In en, this message translates to:
  /// **'Set date'**
  String get zakatHawlSet;

  /// No description provided for @zakatHawlNotSetSubtitle.
  ///
  /// In en, this message translates to:
  /// **'The day your wealth first reached nisab'**
  String get zakatHawlNotSetSubtitle;

  /// No description provided for @zakatHawlCompletesToday.
  ///
  /// In en, this message translates to:
  /// **'completes today'**
  String get zakatHawlCompletesToday;

  /// No description provided for @zakatHawlNext.
  ///
  /// In en, this message translates to:
  /// **'next completes {date}'**
  String zakatHawlNext(String date);

  /// No description provided for @zakatWhatCountsFooter.
  ///
  /// In en, this message translates to:
  /// **'Switch an asset off to leave it out — for example jewelry worn every day, if you follow the view that it is exempt.'**
  String get zakatWhatCountsFooter;

  /// No description provided for @zakatExcludedClass.
  ///
  /// In en, this message translates to:
  /// **'{cls} switched off'**
  String zakatExcludedClass(String cls);

  /// No description provided for @zakatExcludedHolding.
  ///
  /// In en, this message translates to:
  /// **'left out'**
  String get zakatExcludedHolding;

  /// No description provided for @zakatExcludedNoPrice.
  ///
  /// In en, this message translates to:
  /// **'no price yet'**
  String get zakatExcludedNoPrice;

  /// No description provided for @zakatLineTitle.
  ///
  /// In en, this message translates to:
  /// **'{name} · {quantity}'**
  String zakatLineTitle(String name, String quantity);

  /// No description provided for @zakatDisclaimer.
  ///
  /// In en, this message translates to:
  /// **'Qima computes; it does not rule. The basis and what counts are yours to set — ask a scholar you trust when unsure.'**
  String get zakatDisclaimer;

  /// No description provided for @assetGroupMetals.
  ///
  /// In en, this message translates to:
  /// **'Metals'**
  String get assetGroupMetals;

  /// No description provided for @assetGroupCrypto.
  ///
  /// In en, this message translates to:
  /// **'Crypto'**
  String get assetGroupCrypto;

  /// No description provided for @assetGroupEquities.
  ///
  /// In en, this message translates to:
  /// **'Equities'**
  String get assetGroupEquities;

  /// No description provided for @assetGroupCash.
  ///
  /// In en, this message translates to:
  /// **'Cash & currencies'**
  String get assetGroupCash;

  /// No description provided for @zakatClassMetalsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Gold, silver, platinum, palladium'**
  String get zakatClassMetalsSubtitle;

  /// No description provided for @zakatClassCryptoSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Treated as a tradeable asset'**
  String get zakatClassCryptoSubtitle;

  /// No description provided for @zakatClassEquitiesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Off by default — views on long-term shareholdings differ'**
  String get zakatClassEquitiesSubtitle;

  /// No description provided for @zakatClassCashSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Currencies you hold'**
  String get zakatClassCashSubtitle;

  /// No description provided for @zakatOverridesCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 asset set individually} other{{count} assets set individually}}'**
  String zakatOverridesCount(int count);

  /// No description provided for @zakatOverridesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Chosen on the zakat screen, overriding their class'**
  String get zakatOverridesSubtitle;

  /// No description provided for @zakatOverridesReset.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get zakatOverridesReset;

  /// No description provided for @zakatNisabBasisSection.
  ///
  /// In en, this message translates to:
  /// **'Nisab basis'**
  String get zakatNisabBasisSection;

  /// No description provided for @zakatClassesSection.
  ///
  /// In en, this message translates to:
  /// **'Zakatable classes'**
  String get zakatClassesSection;

  /// No description provided for @zakatHawlSection.
  ///
  /// In en, this message translates to:
  /// **'Hawl'**
  String get zakatHawlSection;

  /// No description provided for @zakatBasisPriceMissing.
  ///
  /// In en, this message translates to:
  /// **'Price not loaded yet'**
  String get zakatBasisPriceMissing;

  /// No description provided for @zakatBasisToday.
  ///
  /// In en, this message translates to:
  /// **'{amount} today'**
  String zakatBasisToday(String amount);

  /// No description provided for @zakatBasisHigher.
  ///
  /// In en, this message translates to:
  /// **'Higher threshold · {amount} today'**
  String zakatBasisHigher(String amount);

  /// No description provided for @zakatBasisLower.
  ///
  /// In en, this message translates to:
  /// **'Lower threshold · {amount} today · more people owe'**
  String zakatBasisLower(String amount);

  /// No description provided for @zakatCalendar.
  ///
  /// In en, this message translates to:
  /// **'Calendar'**
  String get zakatCalendar;

  /// No description provided for @zakatCalendarHijri.
  ///
  /// In en, this message translates to:
  /// **'Hijri'**
  String get zakatCalendarHijri;

  /// No description provided for @zakatCalendarGregorian.
  ///
  /// In en, this message translates to:
  /// **'Gregorian'**
  String get zakatCalendarGregorian;

  /// No description provided for @zakatGregorianNote.
  ///
  /// In en, this message translates to:
  /// **'Dates show in the Gregorian calendar. The hawl is still a lunar year, so it completes about 11 days earlier each Gregorian year.'**
  String get zakatGregorianNote;

  /// No description provided for @zakatHawlClear.
  ///
  /// In en, this message translates to:
  /// **'Clear hawl date'**
  String get zakatHawlClear;

  /// No description provided for @zakatRemind.
  ///
  /// In en, this message translates to:
  /// **'Remind me'**
  String get zakatRemind;

  /// No description provided for @zakatRemindSubtitle.
  ///
  /// In en, this message translates to:
  /// **'A notification on the day your hawl completes'**
  String get zakatRemindSubtitle;

  /// No description provided for @zakatRemindNeedsStart.
  ///
  /// In en, this message translates to:
  /// **'Set a hawl start date first'**
  String get zakatRemindNeedsStart;

  /// No description provided for @zakatRemindNotificationsOff.
  ///
  /// In en, this message translates to:
  /// **'Notifications are off for Qima — turn them on in system settings to get this reminder'**
  String get zakatRemindNotificationsOff;

  /// No description provided for @zakatHawlPickerTitle.
  ///
  /// In en, this message translates to:
  /// **'Hawl start'**
  String get zakatHawlPickerTitle;

  /// No description provided for @zakatHawlPickerDay.
  ///
  /// In en, this message translates to:
  /// **'Day'**
  String get zakatHawlPickerDay;

  /// No description provided for @zakatHawlPickerMonth.
  ///
  /// In en, this message translates to:
  /// **'Month'**
  String get zakatHawlPickerMonth;

  /// No description provided for @zakatHawlPickerYear.
  ///
  /// In en, this message translates to:
  /// **'Year'**
  String get zakatHawlPickerYear;

  /// No description provided for @zakatHawlPickerFuture.
  ///
  /// In en, this message translates to:
  /// **'A hawl can’t start in the future'**
  String get zakatHawlPickerFuture;

  /// No description provided for @zakatHawlPickerGregorian.
  ///
  /// In en, this message translates to:
  /// **'Gregorian: {date}'**
  String zakatHawlPickerGregorian(String date);

  /// No description provided for @zakatEntryDue.
  ///
  /// In en, this message translates to:
  /// **'{amount} due · above nisab'**
  String zakatEntryDue(String amount);

  /// No description provided for @zakatEntryCalculate.
  ///
  /// In en, this message translates to:
  /// **'See what’s due'**
  String get zakatEntryCalculate;

  /// No description provided for @zakatReminderNotificationTitle.
  ///
  /// In en, this message translates to:
  /// **'Your hawl is complete'**
  String get zakatReminderNotificationTitle;

  /// No description provided for @zakatReminderNotificationBody.
  ///
  /// In en, this message translates to:
  /// **'Your zakat year completed today. Open Qima to see what’s due.'**
  String get zakatReminderNotificationBody;

  /// No description provided for @hijriMonth1.
  ///
  /// In en, this message translates to:
  /// **'Muharram'**
  String get hijriMonth1;

  /// No description provided for @hijriMonth2.
  ///
  /// In en, this message translates to:
  /// **'Safar'**
  String get hijriMonth2;

  /// No description provided for @hijriMonth3.
  ///
  /// In en, this message translates to:
  /// **'Rabi al-Awwal'**
  String get hijriMonth3;

  /// No description provided for @hijriMonth4.
  ///
  /// In en, this message translates to:
  /// **'Rabi al-Thani'**
  String get hijriMonth4;

  /// No description provided for @hijriMonth5.
  ///
  /// In en, this message translates to:
  /// **'Jumada al-Ula'**
  String get hijriMonth5;

  /// No description provided for @hijriMonth6.
  ///
  /// In en, this message translates to:
  /// **'Jumada al-Akhirah'**
  String get hijriMonth6;

  /// No description provided for @hijriMonth7.
  ///
  /// In en, this message translates to:
  /// **'Rajab'**
  String get hijriMonth7;

  /// No description provided for @hijriMonth8.
  ///
  /// In en, this message translates to:
  /// **'Shaban'**
  String get hijriMonth8;

  /// No description provided for @hijriMonth9.
  ///
  /// In en, this message translates to:
  /// **'Ramadan'**
  String get hijriMonth9;

  /// No description provided for @hijriMonth10.
  ///
  /// In en, this message translates to:
  /// **'Shawwal'**
  String get hijriMonth10;

  /// No description provided for @hijriMonth11.
  ///
  /// In en, this message translates to:
  /// **'Dhu al-Qadah'**
  String get hijriMonth11;

  /// No description provided for @hijriMonth12.
  ///
  /// In en, this message translates to:
  /// **'Dhu al-Hijjah'**
  String get hijriMonth12;

  /// No description provided for @hijriDate.
  ///
  /// In en, this message translates to:
  /// **'{day} {month} {year} AH'**
  String hijriDate(int day, String month, int year);

  /// No description provided for @helpZakatTitle.
  ///
  /// In en, this message translates to:
  /// **'Zakat'**
  String get helpZakatTitle;

  /// No description provided for @helpZakatSummary.
  ///
  /// In en, this message translates to:
  /// **'Qima works out zakat from what you own at today’s prices. It calculates; the choices behind the calculation are yours.'**
  String get helpZakatSummary;

  /// No description provided for @helpZakatStep1Title.
  ///
  /// In en, this message translates to:
  /// **'Nisab'**
  String get helpZakatStep1Title;

  /// No description provided for @helpZakatStep1Body.
  ///
  /// In en, this message translates to:
  /// **'The threshold is 85 g of fine gold or 595 g of silver, priced live. Pick the basis in Zakat settings; silver is lower, so more people owe.'**
  String get helpZakatStep1Body;

  /// No description provided for @helpZakatStep2Title.
  ///
  /// In en, this message translates to:
  /// **'What counts'**
  String get helpZakatStep2Title;

  /// No description provided for @helpZakatStep2Body.
  ///
  /// In en, this message translates to:
  /// **'Cash, metals and crypto count by default, and assets held for sale at their value; equities don’t. Card balances and money you owe people are deducted. Switch any single item off.'**
  String get helpZakatStep2Body;

  /// No description provided for @helpZakatStep3Title.
  ///
  /// In en, this message translates to:
  /// **'Hawl'**
  String get helpZakatStep3Title;

  /// No description provided for @helpZakatStep3Body.
  ///
  /// In en, this message translates to:
  /// **'Set the day your wealth first reached nisab. Zakat falls due each lunar year after it, and Qima can remind you on the day.'**
  String get helpZakatStep3Body;

  /// No description provided for @helpZakatStep4Title.
  ///
  /// In en, this message translates to:
  /// **'A calculator, not a fatwa'**
  String get helpZakatStep4Title;

  /// No description provided for @helpZakatStep4Body.
  ///
  /// In en, this message translates to:
  /// **'Scholars differ on the basis, on equities and on jewelry. Every default here can be changed — when unsure, ask a scholar you trust.'**
  String get helpZakatStep4Body;

  /// No description provided for @allocationTitle.
  ///
  /// In en, this message translates to:
  /// **'Allocation'**
  String get allocationTitle;

  /// No description provided for @allocationDetails.
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get allocationDetails;

  /// No description provided for @allocationByGroup.
  ///
  /// In en, this message translates to:
  /// **'By group'**
  String get allocationByGroup;

  /// No description provided for @allocationMetalsByForm.
  ///
  /// In en, this message translates to:
  /// **'Metals · by karat and form'**
  String get allocationMetalsByForm;

  /// No description provided for @allocationMetalForm.
  ///
  /// In en, this message translates to:
  /// **'{metal} {karat}'**
  String allocationMetalForm(String metal, String karat);

  /// No description provided for @allocationDriftTitle.
  ///
  /// In en, this message translates to:
  /// **'Drift'**
  String get allocationDriftTitle;

  /// No description provided for @allocationDriftSince.
  ///
  /// In en, this message translates to:
  /// **'Drift · since {date}'**
  String allocationDriftSince(String date);

  /// No description provided for @allocationDriftChange.
  ///
  /// In en, this message translates to:
  /// **'{from} → {to}'**
  String allocationDriftChange(String from, String to);

  /// No description provided for @allocationDriftPendingTitle.
  ///
  /// In en, this message translates to:
  /// **'Before there is history'**
  String get allocationDriftPendingTitle;

  /// No description provided for @allocationDriftPending.
  ///
  /// In en, this message translates to:
  /// **'How your split moves over time appears once your holdings are 14 days old, on {date}. Until then, this is today’s allocation — no trend is invented.'**
  String allocationDriftPending(String date);

  /// No description provided for @allocationDriftNoHistory.
  ///
  /// In en, this message translates to:
  /// **'There aren’t enough stored prices yet to know how your allocation looked back then. It fills in as price history loads.'**
  String get allocationDriftNoHistory;

  /// No description provided for @allocationSingleGroup.
  ///
  /// In en, this message translates to:
  /// **'All in {group}'**
  String allocationSingleGroup(String group);

  /// No description provided for @backupImportCountTransactions.
  ///
  /// In en, this message translates to:
  /// **'Transactions'**
  String get backupImportCountTransactions;

  /// No description provided for @portfolioTransactionCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 transaction} other{{count} transactions}}'**
  String portfolioTransactionCount(int count);

  /// No description provided for @portfolioClosedPositions.
  ///
  /// In en, this message translates to:
  /// **'Closed positions'**
  String get portfolioClosedPositions;

  /// No description provided for @ledgerTitleWithKarat.
  ///
  /// In en, this message translates to:
  /// **'{name} · {karat}'**
  String ledgerTitleWithKarat(String name, String karat);

  /// No description provided for @ledgerAdd.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get ledgerAdd;

  /// No description provided for @ledgerAddFirst.
  ///
  /// In en, this message translates to:
  /// **'Add a transaction'**
  String get ledgerAddFirst;

  /// No description provided for @ledgerHolding.
  ///
  /// In en, this message translates to:
  /// **'Holding'**
  String get ledgerHolding;

  /// No description provided for @ledgerNothingHeld.
  ///
  /// In en, this message translates to:
  /// **'Nothing held now'**
  String get ledgerNothingHeld;

  /// No description provided for @ledgerPerUnit.
  ///
  /// In en, this message translates to:
  /// **'{amount} / {unit}'**
  String ledgerPerUnit(String amount, String unit);

  /// No description provided for @ledgerMarketValue.
  ///
  /// In en, this message translates to:
  /// **'Market value'**
  String get ledgerMarketValue;

  /// No description provided for @ledgerUnrealised.
  ///
  /// In en, this message translates to:
  /// **'Unrealised'**
  String get ledgerUnrealised;

  /// No description provided for @ledgerRealised.
  ///
  /// In en, this message translates to:
  /// **'Realised'**
  String get ledgerRealised;

  /// No description provided for @ledgerGainWithPercent.
  ///
  /// In en, this message translates to:
  /// **'{amount} ({percent})'**
  String ledgerGainWithPercent(String amount, String percent);

  /// No description provided for @ledgerDetail.
  ///
  /// In en, this message translates to:
  /// **'{date} · {detail}'**
  String ledgerDetail(String date, String detail);

  /// No description provided for @ledgerDetailWithFee.
  ///
  /// In en, this message translates to:
  /// **'{date} · {price} · fee {fee}'**
  String ledgerDetailWithFee(String date, String price, String fee);

  /// No description provided for @ledgerNoCostBasis.
  ///
  /// In en, this message translates to:
  /// **'no cost basis'**
  String get ledgerNoCostBasis;

  /// No description provided for @ledgerCostCarried.
  ///
  /// In en, this message translates to:
  /// **'cost carried over'**
  String get ledgerCostCarried;

  /// No description provided for @ledgerFootnote.
  ///
  /// In en, this message translates to:
  /// **'Cost basis is worked out from this ledger, not stored. Editing any row re-derives the holding.'**
  String get ledgerFootnote;

  /// No description provided for @ledgerOverdrawnBanner.
  ///
  /// In en, this message translates to:
  /// **'A sale here sells more than was held on its date — usually from editing on two devices at once. It counts as selling what was left; edit or delete it to fix the totals.'**
  String get ledgerOverdrawnBanner;

  /// No description provided for @ledgerClosedLine.
  ///
  /// In en, this message translates to:
  /// **'Nothing held now · realised {amount}'**
  String ledgerClosedLine(String amount);

  /// No description provided for @ledgerConflictSaveTitle.
  ///
  /// In en, this message translates to:
  /// **'That would oversell'**
  String get ledgerConflictSaveTitle;

  /// No description provided for @ledgerConflictDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Can’t delete this yet'**
  String get ledgerConflictDeleteTitle;

  /// No description provided for @ledgerConflictMessage.
  ///
  /// In en, this message translates to:
  /// **'The {kind} on {date} would then sell more than was held. Edit or delete that one first.'**
  String ledgerConflictMessage(String kind, String date);

  /// No description provided for @confirmDeleteTransactionTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this transaction?'**
  String get confirmDeleteTransactionTitle;

  /// No description provided for @confirmDeleteTransactionMessage.
  ///
  /// In en, this message translates to:
  /// **'{details}. The holding is worked out again without it. This can’t be undone.'**
  String confirmDeleteTransactionMessage(String details);

  /// No description provided for @transactionNewTitle.
  ///
  /// In en, this message translates to:
  /// **'New transaction'**
  String get transactionNewTitle;

  /// No description provided for @transactionEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit transaction'**
  String get transactionEditTitle;

  /// No description provided for @transactionKindBuy.
  ///
  /// In en, this message translates to:
  /// **'Buy'**
  String get transactionKindBuy;

  /// No description provided for @transactionKindSell.
  ///
  /// In en, this message translates to:
  /// **'Sell'**
  String get transactionKindSell;

  /// No description provided for @transactionKindTransfer.
  ///
  /// In en, this message translates to:
  /// **'Transfer'**
  String get transactionKindTransfer;

  /// No description provided for @transactionKindTransferIn.
  ///
  /// In en, this message translates to:
  /// **'Transfer in'**
  String get transactionKindTransferIn;

  /// No description provided for @transactionKindTransferOut.
  ///
  /// In en, this message translates to:
  /// **'Transfer out'**
  String get transactionKindTransferOut;

  /// No description provided for @transactionKindFee.
  ///
  /// In en, this message translates to:
  /// **'Fee'**
  String get transactionKindFee;

  /// No description provided for @transactionTransferInLabel.
  ///
  /// In en, this message translates to:
  /// **'In'**
  String get transactionTransferInLabel;

  /// No description provided for @transactionTransferOutLabel.
  ///
  /// In en, this message translates to:
  /// **'Out'**
  String get transactionTransferOutLabel;

  /// No description provided for @transactionFineHint.
  ///
  /// In en, this message translates to:
  /// **'= {quantity} of fine gold'**
  String transactionFineHint(String quantity);

  /// No description provided for @transactionPerUnitKarat.
  ///
  /// In en, this message translates to:
  /// **'{unit} · {karat}'**
  String transactionPerUnitKarat(String unit, String karat);

  /// No description provided for @transactionBuyPrice.
  ///
  /// In en, this message translates to:
  /// **'Price paid (per {unit})'**
  String transactionBuyPrice(String unit);

  /// No description provided for @transactionSalePrice.
  ///
  /// In en, this message translates to:
  /// **'Sale price (per {unit})'**
  String transactionSalePrice(String unit);

  /// No description provided for @transactionCarriedCost.
  ///
  /// In en, this message translates to:
  /// **'Original cost (per {unit}, optional)'**
  String transactionCarriedCost(String unit);

  /// No description provided for @transactionTotalProceeds.
  ///
  /// In en, this message translates to:
  /// **'Total sale amount'**
  String get transactionTotalProceeds;

  /// No description provided for @transactionTotalCarriedCost.
  ///
  /// In en, this message translates to:
  /// **'Original total cost (optional)'**
  String get transactionTotalCarriedCost;

  /// No description provided for @transactionTransferCostHelper.
  ///
  /// In en, this message translates to:
  /// **'What it originally cost, if you know it. Left empty, it joins with no cost basis.'**
  String get transactionTransferCostHelper;

  /// No description provided for @transactionFee.
  ///
  /// In en, this message translates to:
  /// **'Fee (optional)'**
  String get transactionFee;

  /// No description provided for @transactionFeeAmount.
  ///
  /// In en, this message translates to:
  /// **'Fee amount'**
  String get transactionFeeAmount;

  /// No description provided for @transactionFeeLabel.
  ///
  /// In en, this message translates to:
  /// **'What it was for (optional)'**
  String get transactionFeeLabel;

  /// No description provided for @transactionNote.
  ///
  /// In en, this message translates to:
  /// **'Note (optional)'**
  String get transactionNote;

  /// No description provided for @transactionNeedsQuantity.
  ///
  /// In en, this message translates to:
  /// **'Enter a quantity.'**
  String get transactionNeedsQuantity;

  /// No description provided for @transactionNeedsPrice.
  ///
  /// In en, this message translates to:
  /// **'Enter a price.'**
  String get transactionNeedsPrice;

  /// No description provided for @transactionNeedsFee.
  ///
  /// In en, this message translates to:
  /// **'Enter the fee amount.'**
  String get transactionNeedsFee;

  /// No description provided for @transactionMoreThanHeld.
  ///
  /// In en, this message translates to:
  /// **'That’s more than you held on that date ({held}).'**
  String transactionMoreThanHeld(String held);

  /// No description provided for @transactionPreviewTitle.
  ///
  /// In en, this message translates to:
  /// **'Realised gain preview'**
  String get transactionPreviewTitle;

  /// No description provided for @transactionProceeds.
  ///
  /// In en, this message translates to:
  /// **'Proceeds'**
  String get transactionProceeds;

  /// No description provided for @transactionBasisReleased.
  ///
  /// In en, this message translates to:
  /// **'Cost basis released'**
  String get transactionBasisReleased;

  /// No description provided for @transactionRealisedGain.
  ///
  /// In en, this message translates to:
  /// **'Realised gain'**
  String get transactionRealisedGain;

  /// No description provided for @transactionPreviewRemaining.
  ///
  /// In en, this message translates to:
  /// **'Weighted average basis. Still held after this: {quantity} at {average}.'**
  String transactionPreviewRemaining(String quantity, String average);

  /// No description provided for @transactionPreviewClosesPosition.
  ///
  /// In en, this message translates to:
  /// **'Weighted average basis. This sells everything you hold.'**
  String get transactionPreviewClosesPosition;

  /// No description provided for @backupCsvHeaderType.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get backupCsvHeaderType;

  /// No description provided for @backupCsvHeaderFee.
  ///
  /// In en, this message translates to:
  /// **'Fee'**
  String get backupCsvHeaderFee;

  /// No description provided for @backupCsvHeaderNote.
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get backupCsvHeaderNote;

  /// No description provided for @csvImportTitle.
  ///
  /// In en, this message translates to:
  /// **'Import from a spreadsheet'**
  String get csvImportTitle;

  /// No description provided for @csvImportEntryTitle.
  ///
  /// In en, this message translates to:
  /// **'Import transactions from CSV'**
  String get csvImportEntryTitle;

  /// No description provided for @csvImportEntrySubtitle.
  ///
  /// In en, this message translates to:
  /// **'From a spreadsheet, a broker export or another app'**
  String get csvImportEntrySubtitle;

  /// No description provided for @csvImportFromBackupError.
  ///
  /// In en, this message translates to:
  /// **'Import these as transactions'**
  String get csvImportFromBackupError;

  /// No description provided for @csvImportRowCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 row} other{{count} rows}}'**
  String csvImportRowCount(int count);

  /// No description provided for @csvImportEmptyFile.
  ///
  /// In en, this message translates to:
  /// **'This file has a header row but no data under it.'**
  String get csvImportEmptyFile;

  /// No description provided for @csvImportColumnsSection.
  ///
  /// In en, this message translates to:
  /// **'Columns'**
  String get csvImportColumnsSection;

  /// No description provided for @csvImportColumnsFooter.
  ///
  /// In en, this message translates to:
  /// **'Matched from the header row where Qima could. A price or a total will do; the asset can be a symbol or a name. * needed.'**
  String get csvImportColumnsFooter;

  /// No description provided for @csvImportNotInFile.
  ///
  /// In en, this message translates to:
  /// **'Not in file'**
  String get csvImportNotInFile;

  /// No description provided for @csvImportOptionsSection.
  ///
  /// In en, this message translates to:
  /// **'Reading the file'**
  String get csvImportOptionsSection;

  /// No description provided for @csvImportFallbackCurrency.
  ///
  /// In en, this message translates to:
  /// **'Currency'**
  String get csvImportFallbackCurrency;

  /// No description provided for @csvImportFallbackCurrencySubtitle.
  ///
  /// In en, this message translates to:
  /// **'For rows that don’t name one'**
  String get csvImportFallbackCurrencySubtitle;

  /// No description provided for @csvImportDateOrder.
  ///
  /// In en, this message translates to:
  /// **'Dates like 03/04/2026 mean'**
  String get csvImportDateOrder;

  /// No description provided for @csvImportDayFirst.
  ///
  /// In en, this message translates to:
  /// **'3 April'**
  String get csvImportDayFirst;

  /// No description provided for @csvImportMonthFirst.
  ///
  /// In en, this message translates to:
  /// **'March 4'**
  String get csvImportMonthFirst;

  /// No description provided for @csvImportDecimalComma.
  ///
  /// In en, this message translates to:
  /// **'Comma is the decimal mark'**
  String get csvImportDecimalComma;

  /// No description provided for @csvImportDecimalCommaSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Read 1.234,56 as one thousand two hundred…'**
  String get csvImportDecimalCommaSubtitle;

  /// No description provided for @csvImportNeedsColumns.
  ///
  /// In en, this message translates to:
  /// **'Choose at least the asset, the date and the quantity.'**
  String get csvImportNeedsColumns;

  /// No description provided for @csvImportReview.
  ///
  /// In en, this message translates to:
  /// **'Review rows'**
  String get csvImportReview;

  /// No description provided for @csvImportReadyCount.
  ///
  /// In en, this message translates to:
  /// **'Ready'**
  String get csvImportReadyCount;

  /// No description provided for @csvImportDuplicateCount.
  ///
  /// In en, this message translates to:
  /// **'Already in Qima'**
  String get csvImportDuplicateCount;

  /// No description provided for @csvImportProblemCount.
  ///
  /// In en, this message translates to:
  /// **'Can’t import'**
  String get csvImportProblemCount;

  /// No description provided for @csvImportSkipNote.
  ///
  /// In en, this message translates to:
  /// **'Rows that can’t be read, or are already in Qima, are skipped. Nothing is guessed.'**
  String get csvImportSkipNote;

  /// No description provided for @csvImportShowAll.
  ///
  /// In en, this message translates to:
  /// **'All rows'**
  String get csvImportShowAll;

  /// No description provided for @csvImportShowProblems.
  ///
  /// In en, this message translates to:
  /// **'Skipped only'**
  String get csvImportShowProblems;

  /// No description provided for @csvImportSkipped.
  ///
  /// In en, this message translates to:
  /// **'Skipped'**
  String get csvImportSkipped;

  /// No description provided for @csvImportDuplicate.
  ///
  /// In en, this message translates to:
  /// **'Duplicate'**
  String get csvImportDuplicate;

  /// No description provided for @csvImportBackToColumns.
  ///
  /// In en, this message translates to:
  /// **'Columns'**
  String get csvImportBackToColumns;

  /// No description provided for @csvImportConfirm.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Nothing to import} =1{Import 1 transaction} other{Import {count} transactions}}'**
  String csvImportConfirm(int count);

  /// No description provided for @csvImportDoneTitle.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 transaction imported} other{{count} transactions imported}}'**
  String csvImportDoneTitle(int count);

  /// No description provided for @csvImportDoneMessage.
  ///
  /// In en, this message translates to:
  /// **'They’re in each asset’s ledger now. If something looks off, undo removes exactly what this import added.'**
  String get csvImportDoneMessage;

  /// No description provided for @csvImportUndo.
  ///
  /// In en, this message translates to:
  /// **'Undo this import'**
  String get csvImportUndo;

  /// No description provided for @csvImportUndone.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Removed 1 imported transaction} other{Removed {count} imported transactions}}'**
  String csvImportUndone(int count);

  /// No description provided for @csvFieldType.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get csvFieldType;

  /// No description provided for @csvFieldAsset.
  ///
  /// In en, this message translates to:
  /// **'Asset name'**
  String get csvFieldAsset;

  /// No description provided for @csvFieldSymbol.
  ///
  /// In en, this message translates to:
  /// **'Symbol'**
  String get csvFieldSymbol;

  /// No description provided for @csvFieldQuantity.
  ///
  /// In en, this message translates to:
  /// **'Quantity'**
  String get csvFieldQuantity;

  /// No description provided for @csvFieldUnit.
  ///
  /// In en, this message translates to:
  /// **'Unit'**
  String get csvFieldUnit;

  /// No description provided for @csvFieldKarat.
  ///
  /// In en, this message translates to:
  /// **'Karat'**
  String get csvFieldKarat;

  /// No description provided for @csvFieldUnitPrice.
  ///
  /// In en, this message translates to:
  /// **'Price per unit'**
  String get csvFieldUnitPrice;

  /// No description provided for @csvFieldTotal.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get csvFieldTotal;

  /// No description provided for @csvFieldFee.
  ///
  /// In en, this message translates to:
  /// **'Fee'**
  String get csvFieldFee;

  /// No description provided for @csvFieldCurrency.
  ///
  /// In en, this message translates to:
  /// **'Currency'**
  String get csvFieldCurrency;

  /// No description provided for @csvFieldDate.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get csvFieldDate;

  /// No description provided for @csvFieldNote.
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get csvFieldNote;

  /// No description provided for @csvProblemUnknownAsset.
  ///
  /// In en, this message translates to:
  /// **'unknown asset'**
  String get csvProblemUnknownAsset;

  /// No description provided for @csvProblemMissingQuantity.
  ///
  /// In en, this message translates to:
  /// **'no quantity'**
  String get csvProblemMissingQuantity;

  /// No description provided for @csvProblemBadNumber.
  ///
  /// In en, this message translates to:
  /// **'a number can’t be read'**
  String get csvProblemBadNumber;

  /// No description provided for @csvProblemMissingPrice.
  ///
  /// In en, this message translates to:
  /// **'no price'**
  String get csvProblemMissingPrice;

  /// No description provided for @csvProblemMissingDate.
  ///
  /// In en, this message translates to:
  /// **'no date'**
  String get csvProblemMissingDate;

  /// No description provided for @csvProblemBadDate.
  ///
  /// In en, this message translates to:
  /// **'date can’t be read'**
  String get csvProblemBadDate;

  /// No description provided for @csvProblemFutureDate.
  ///
  /// In en, this message translates to:
  /// **'date in the future'**
  String get csvProblemFutureDate;

  /// No description provided for @csvProblemUnknownType.
  ///
  /// In en, this message translates to:
  /// **'unknown type'**
  String get csvProblemUnknownType;

  /// No description provided for @csvProblemUnknownCurrency.
  ///
  /// In en, this message translates to:
  /// **'unknown currency'**
  String get csvProblemUnknownCurrency;

  /// No description provided for @csvProblemUnsupportedUnit.
  ///
  /// In en, this message translates to:
  /// **'unit doesn’t fit this asset'**
  String get csvProblemUnsupportedUnit;

  /// No description provided for @csvProblemUnsupportedKarat.
  ///
  /// In en, this message translates to:
  /// **'karat doesn’t fit this asset'**
  String get csvProblemUnsupportedKarat;

  /// No description provided for @csvProblemOversell.
  ///
  /// In en, this message translates to:
  /// **'sells more than was held'**
  String get csvProblemOversell;

  /// No description provided for @csvProblemDuplicate.
  ///
  /// In en, this message translates to:
  /// **'already in Qima'**
  String get csvProblemDuplicate;

  /// No description provided for @transactionBuyPricePlain.
  ///
  /// In en, this message translates to:
  /// **'Price paid'**
  String get transactionBuyPricePlain;

  /// No description provided for @transactionSalePricePlain.
  ///
  /// In en, this message translates to:
  /// **'Sale price'**
  String get transactionSalePricePlain;

  /// No description provided for @transactionCarriedCostPlain.
  ///
  /// In en, this message translates to:
  /// **'Original cost (optional)'**
  String get transactionCarriedCostPlain;

  /// App version and build number, at the bottom of Settings.
  ///
  /// In en, this message translates to:
  /// **'Version {version} ({build})'**
  String settingsVersion(String version, String build);

  /// No description provided for @watchlistEditOrder.
  ///
  /// In en, this message translates to:
  /// **'Edit order'**
  String get watchlistEditOrder;

  /// No description provided for @watchlistSortBy.
  ///
  /// In en, this message translates to:
  /// **'Sort by'**
  String get watchlistSortBy;

  /// No description provided for @watchlistSortName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get watchlistSortName;

  /// Sort that puts the biggest gain over the row's 3-month change first.
  ///
  /// In en, this message translates to:
  /// **'Top performers'**
  String get watchlistSortChange;

  /// No description provided for @watchlistSortAssetClass.
  ///
  /// In en, this message translates to:
  /// **'Asset class'**
  String get watchlistSortAssetClass;

  /// Screen-reader label for a row's drag handle in Edit order.
  ///
  /// In en, this message translates to:
  /// **'Move {name}'**
  String watchlistDragHandle(String name);

  /// No description provided for @watchlistEditOrderHint.
  ///
  /// In en, this message translates to:
  /// **'Drag the handles to reorder. A sort sets a new order you can keep adjusting.'**
  String get watchlistEditOrderHint;

  /// No description provided for @shareAction.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get shareAction;

  /// Share sheet title; name is the asset.
  ///
  /// In en, this message translates to:
  /// **'Share {name}'**
  String shareTitle(String name);

  /// No description provided for @shareToWhatsappMessage.
  ///
  /// In en, this message translates to:
  /// **'WhatsApp message'**
  String get shareToWhatsappMessage;

  /// No description provided for @shareToWhatsappStatus.
  ///
  /// In en, this message translates to:
  /// **'WhatsApp status'**
  String get shareToWhatsappStatus;

  /// No description provided for @shareToInstagramPost.
  ///
  /// In en, this message translates to:
  /// **'Instagram post'**
  String get shareToInstagramPost;

  /// No description provided for @shareToInstagramStory.
  ///
  /// In en, this message translates to:
  /// **'Instagram story'**
  String get shareToInstagramStory;

  /// No description provided for @shareToFacebookPost.
  ///
  /// In en, this message translates to:
  /// **'Facebook post'**
  String get shareToFacebookPost;

  /// No description provided for @shareToFacebookStory.
  ///
  /// In en, this message translates to:
  /// **'Facebook story'**
  String get shareToFacebookStory;

  /// No description provided for @shareToLinkedinPost.
  ///
  /// In en, this message translates to:
  /// **'LinkedIn post'**
  String get shareToLinkedinPost;

  /// No description provided for @shareToXPost.
  ///
  /// In en, this message translates to:
  /// **'X post'**
  String get shareToXPost;

  /// Shared-post text when there's no change yet.
  ///
  /// In en, this message translates to:
  /// **'{name} is at {price}.'**
  String shareCaption(String name, String price);

  /// Shared-post text; change is like +5.26%, range a short label like 3M.
  ///
  /// In en, this message translates to:
  /// **'{name} is at {price} ({change}, {range}).'**
  String shareCaptionWithChange(
    String name,
    String price,
    String change,
    String range,
  );

  /// Last line of shared-post text.
  ///
  /// In en, this message translates to:
  /// **'Tracked with Qima: {url}'**
  String shareCaptionFooter(String url);

  /// No description provided for @shareCaptionCopied.
  ///
  /// In en, this message translates to:
  /// **'Caption copied. Paste it if the app leaves it out.'**
  String get shareCaptionCopied;

  /// No description provided for @shareFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t create the image. Try again.'**
  String get shareFailed;

  /// No description provided for @helpWatchlistStep6Title.
  ///
  /// In en, this message translates to:
  /// **'Change the order'**
  String get helpWatchlistStep6Title;

  /// No description provided for @helpWatchlistStep6Body.
  ///
  /// In en, this message translates to:
  /// **'Tap the arrows at the top to drag cards by their handles, or sort by name, performance or asset class. You can also press and hold a card to drag it.'**
  String get helpWatchlistStep6Body;

  /// No description provided for @helpAssetDetailStep6Title.
  ///
  /// In en, this message translates to:
  /// **'Share it'**
  String get helpAssetDetailStep6Title;

  /// No description provided for @helpAssetDetailStep6Body.
  ///
  /// In en, this message translates to:
  /// **'Tap share to post the price and chart as an image sized for WhatsApp, Instagram, Facebook, LinkedIn or X, with a ready caption.'**
  String get helpAssetDetailStep6Body;

  /// No description provided for @captureRecordThis.
  ///
  /// In en, this message translates to:
  /// **'Record this'**
  String get captureRecordThis;

  /// No description provided for @captureCheckTitle.
  ///
  /// In en, this message translates to:
  /// **'Check this'**
  String get captureCheckTitle;

  /// No description provided for @captureYouWrote.
  ///
  /// In en, this message translates to:
  /// **'You wrote'**
  String get captureYouWrote;

  /// No description provided for @captureRead.
  ///
  /// In en, this message translates to:
  /// **'Read as'**
  String get captureRead;

  /// No description provided for @captureFieldType.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get captureFieldType;

  /// No description provided for @captureFieldAsset.
  ///
  /// In en, this message translates to:
  /// **'Asset'**
  String get captureFieldAsset;

  /// No description provided for @captureFieldQuantity.
  ///
  /// In en, this message translates to:
  /// **'Quantity'**
  String get captureFieldQuantity;

  /// No description provided for @captureFieldPrice.
  ///
  /// In en, this message translates to:
  /// **'Price'**
  String get captureFieldPrice;

  /// No description provided for @captureFieldFee.
  ///
  /// In en, this message translates to:
  /// **'Fee'**
  String get captureFieldFee;

  /// No description provided for @captureFieldDate.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get captureFieldDate;

  /// No description provided for @captureFrom.
  ///
  /// In en, this message translates to:
  /// **'from “{words}”'**
  String captureFrom(String words);

  /// No description provided for @captureBaseCurrency.
  ///
  /// In en, this message translates to:
  /// **'your base currency'**
  String get captureBaseCurrency;

  /// No description provided for @captureTotalDivided.
  ///
  /// In en, this message translates to:
  /// **'total ÷ quantity'**
  String get captureTotalDivided;

  /// No description provided for @captureAssumed.
  ///
  /// In en, this message translates to:
  /// **'assumed'**
  String get captureAssumed;

  /// No description provided for @captureToday.
  ///
  /// In en, this message translates to:
  /// **'today'**
  String get captureToday;

  /// No description provided for @captureCheck.
  ///
  /// In en, this message translates to:
  /// **'check'**
  String get captureCheck;

  /// No description provided for @captureConfirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get captureConfirm;

  /// No description provided for @captureEditFields.
  ///
  /// In en, this message translates to:
  /// **'Edit fields'**
  String get captureEditFields;

  /// No description provided for @captureFootnote.
  ///
  /// In en, this message translates to:
  /// **'Every field says where it came from, and nothing is saved until you confirm.'**
  String get captureFootnote;

  /// No description provided for @captureOnDevice.
  ///
  /// In en, this message translates to:
  /// **'On device'**
  String get captureOnDevice;

  /// No description provided for @captureNothingSent.
  ///
  /// In en, this message translates to:
  /// **'Read on this device. Nothing is sent anywhere.'**
  String get captureNothingSent;

  /// No description provided for @captureNeedsPrice.
  ///
  /// In en, this message translates to:
  /// **'No price found. Edit the fields to add one.'**
  String get captureNeedsPrice;

  /// No description provided for @captureRecorded.
  ///
  /// In en, this message translates to:
  /// **'Recorded: {summary}'**
  String captureRecorded(String summary);

  /// No description provided for @settingsSummaries.
  ///
  /// In en, this message translates to:
  /// **'Summaries'**
  String get settingsSummaries;

  /// No description provided for @settingsPlainSummaries.
  ///
  /// In en, this message translates to:
  /// **'Month in a sentence'**
  String get settingsPlainSummaries;

  /// No description provided for @settingsPlainSummariesFooter.
  ///
  /// In en, this message translates to:
  /// **'Shows what moved your holdings over the past month as one sentence on Portfolio. Written on this device from your own numbers.'**
  String get settingsPlainSummariesFooter;

  /// No description provided for @summaryTitle.
  ///
  /// In en, this message translates to:
  /// **'Past month'**
  String get summaryTitle;

  /// No description provided for @summaryUp.
  ///
  /// In en, this message translates to:
  /// **'Over the past month your holdings gained {amount} ({percent}).'**
  String summaryUp(String amount, String percent);

  /// No description provided for @summaryDown.
  ///
  /// In en, this message translates to:
  /// **'Over the past month your holdings lost {amount} ({percent}).'**
  String summaryDown(String amount, String percent);

  /// No description provided for @summaryFlat.
  ///
  /// In en, this message translates to:
  /// **'Your holdings barely moved over the past month.'**
  String get summaryFlat;

  /// No description provided for @summaryTopMover.
  ///
  /// In en, this message translates to:
  /// **'{asset} moved them most, {amount}.'**
  String summaryTopMover(String asset, String amount);

  /// No description provided for @summaryTransactions.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{You recorded 1 transaction.} other{You recorded {count} transactions.}}'**
  String summaryTransactions(int count);

  /// No description provided for @chartDescription.
  ///
  /// In en, this message translates to:
  /// **'{from} to {to}: {start} to {end}, {change}. High {high} on {highDate}, low {low} on {lowDate}.'**
  String chartDescription(
    String from,
    String to,
    String start,
    String end,
    String change,
    String high,
    String highDate,
    String low,
    String lowDate,
  );

  /// No description provided for @chartDescriptionHidden.
  ///
  /// In en, this message translates to:
  /// **'{from} to {to}: {change}.'**
  String chartDescriptionHidden(String from, String to, String change);

  /// No description provided for @dictationStart.
  ///
  /// In en, this message translates to:
  /// **'Speak a purchase'**
  String get dictationStart;

  /// Tooltip on the button that picks the language New transaction listens in.
  ///
  /// In en, this message translates to:
  /// **'Language you speak'**
  String get dictationLanguage;

  /// No description provided for @dictationStop.
  ///
  /// In en, this message translates to:
  /// **'Stop listening'**
  String get dictationStop;

  /// No description provided for @dictationUnsupported.
  ///
  /// In en, this message translates to:
  /// **'Voice input in this language isn\'t available on this device. Qima only listens on the device, never through a server.'**
  String get dictationUnsupported;

  /// No description provided for @dictationDenied.
  ///
  /// In en, this message translates to:
  /// **'Microphone or speech recognition is off for Qima. Turn them on in Settings to speak a purchase.'**
  String get dictationDenied;

  /// No description provided for @settingsIntelligence.
  ///
  /// In en, this message translates to:
  /// **'On-device intelligence'**
  String get settingsIntelligence;

  /// No description provided for @settingsUseModel.
  ///
  /// In en, this message translates to:
  /// **'Use the on-device model'**
  String get settingsUseModel;

  /// No description provided for @settingsUseModelFooter.
  ///
  /// In en, this message translates to:
  /// **'Helps read purchases Qima can\'t place on its own, and words the month summary. It runs only on this device, never gives advice, and never supplies a number: every figure comes from your own records.'**
  String get settingsUseModelFooter;

  /// No description provided for @settingsUseModelAndroid.
  ///
  /// In en, this message translates to:
  /// **'On Android, Google’s ML Kit runs the model: your messages and records stay on the phone, and ML Kit sends Google figures about its own use, such as the phone model and error codes.'**
  String get settingsUseModelAndroid;

  /// No description provided for @settingsUseModelDownload.
  ///
  /// In en, this message translates to:
  /// **'On Windows and Linux, turning this on downloads an open model (Qwen2.5, about 1.1 GB) once from Hugging Face. After that it runs only on this computer.'**
  String get settingsUseModelDownload;

  /// No description provided for @modelReady.
  ///
  /// In en, this message translates to:
  /// **'Ready on this device'**
  String get modelReady;

  /// No description provided for @modelUnsupported.
  ///
  /// In en, this message translates to:
  /// **'Not available on this device'**
  String get modelUnsupported;

  /// No description provided for @modelTurnedOff.
  ///
  /// In en, this message translates to:
  /// **'Turn on Apple Intelligence in system Settings to use it'**
  String get modelTurnedOff;

  /// No description provided for @modelNotReady.
  ///
  /// In en, this message translates to:
  /// **'The model is still downloading'**
  String get modelNotReady;

  /// No description provided for @modelUnsupportedLanguage.
  ///
  /// In en, this message translates to:
  /// **'Not available in this language yet'**
  String get modelUnsupportedLanguage;

  /// No description provided for @receiptScan.
  ///
  /// In en, this message translates to:
  /// **'Scan a receipt'**
  String get receiptScan;

  /// No description provided for @receiptTakePhoto.
  ///
  /// In en, this message translates to:
  /// **'Take a photo'**
  String get receiptTakePhoto;

  /// No description provided for @receiptChoosePhoto.
  ///
  /// In en, this message translates to:
  /// **'Choose a photo'**
  String get receiptChoosePhoto;

  /// No description provided for @receiptNoText.
  ///
  /// In en, this message translates to:
  /// **'No text found in that photo. Try again closer, with the receipt flat and well lit.'**
  String get receiptNoText;

  /// No description provided for @addButton.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get addButton;

  /// No description provided for @addSheetWatch.
  ///
  /// In en, this message translates to:
  /// **'Add to watchlist'**
  String get addSheetWatch;

  /// No description provided for @addSheetWatchSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Track a price. No purchase needed.'**
  String get addSheetWatchSubtitle;

  /// No description provided for @addHoldingTitle.
  ///
  /// In en, this message translates to:
  /// **'Add holding'**
  String get addHoldingTitle;

  /// No description provided for @addSheetHoldingSpeakScan.
  ///
  /// In en, this message translates to:
  /// **'Speak, scan a receipt or type it.'**
  String get addSheetHoldingSpeakScan;

  /// No description provided for @addSheetHoldingSpeak.
  ///
  /// In en, this message translates to:
  /// **'Speak or type what you bought.'**
  String get addSheetHoldingSpeak;

  /// No description provided for @addSheetHoldingScan.
  ///
  /// In en, this message translates to:
  /// **'Scan a receipt or type it.'**
  String get addSheetHoldingScan;

  /// No description provided for @addSheetHoldingType.
  ///
  /// In en, this message translates to:
  /// **'Type what you bought.'**
  String get addSheetHoldingType;

  /// No description provided for @addSheetSiriTip.
  ///
  /// In en, this message translates to:
  /// **'Ask Siri: “What\'s my Qima portfolio worth”'**
  String get addSheetSiriTip;

  /// No description provided for @addTypeExample.
  ///
  /// In en, this message translates to:
  /// **'For example: bought 20 g of 21K gold at 4,100 EGP'**
  String get addTypeExample;

  /// No description provided for @currencyFieldShowIn.
  ///
  /// In en, this message translates to:
  /// **'Show prices in'**
  String get currencyFieldShowIn;

  /// No description provided for @currencyFieldTransaction.
  ///
  /// In en, this message translates to:
  /// **'Transaction currency'**
  String get currencyFieldTransaction;

  /// No description provided for @currencyFieldCount.
  ///
  /// In en, this message translates to:
  /// **'{count} currencies available'**
  String currencyFieldCount(int count);

  /// No description provided for @currencyFieldMore.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get currencyFieldMore;

  /// No description provided for @helpAddAssetStep5Title.
  ///
  /// In en, this message translates to:
  /// **'Add a holding'**
  String get helpAddAssetStep5Title;

  /// No description provided for @helpAddAssetStep5Body.
  ///
  /// In en, this message translates to:
  /// **'Tap +, then Add holding. Type what you bought, or speak it or scan a receipt where this device can. Check what was read, then confirm.'**
  String get helpAddAssetStep5Body;

  /// No description provided for @helpAddAssetStep6Title.
  ///
  /// In en, this message translates to:
  /// **'Read on this device'**
  String get helpAddAssetStep6Title;

  /// No description provided for @helpAddAssetStep6Body.
  ///
  /// In en, this message translates to:
  /// **'Speech and receipts are read on this device and never sent anywhere. Nothing is saved until you confirm, and every number comes from what you typed, said or scanned.'**
  String get helpAddAssetStep6Body;

  /// No description provided for @navHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// No description provided for @navMoney.
  ///
  /// In en, this message translates to:
  /// **'Money'**
  String get navMoney;

  /// No description provided for @navPrices.
  ///
  /// In en, this message translates to:
  /// **'Prices'**
  String get navPrices;

  /// No description provided for @netWorth.
  ///
  /// In en, this message translates to:
  /// **'Net worth'**
  String get netWorth;

  /// No description provided for @balanceSheet.
  ///
  /// In en, this message translates to:
  /// **'Balance sheet'**
  String get balanceSheet;

  /// No description provided for @youOwn.
  ///
  /// In en, this message translates to:
  /// **'You own'**
  String get youOwn;

  /// No description provided for @youOweSide.
  ///
  /// In en, this message translates to:
  /// **'You owe'**
  String get youOweSide;

  /// No description provided for @ownOweLine.
  ///
  /// In en, this message translates to:
  /// **'You own {own} · You owe {owe}'**
  String ownOweLine(String own, String owe);

  /// No description provided for @sheetHoldings.
  ///
  /// In en, this message translates to:
  /// **'Holdings'**
  String get sheetHoldings;

  /// No description provided for @sheetHoldingsLive.
  ///
  /// In en, this message translates to:
  /// **'At live prices'**
  String get sheetHoldingsLive;

  /// No description provided for @sheetCash.
  ///
  /// In en, this message translates to:
  /// **'Cash and bank'**
  String get sheetCash;

  /// No description provided for @sheetOwedToYou.
  ///
  /// In en, this message translates to:
  /// **'Money owed to you'**
  String get sheetOwedToYou;

  /// No description provided for @sheetAssets.
  ///
  /// In en, this message translates to:
  /// **'Property and more'**
  String get sheetAssets;

  /// No description provided for @sheetCards.
  ///
  /// In en, this message translates to:
  /// **'Cards'**
  String get sheetCards;

  /// No description provided for @sheetLoans.
  ///
  /// In en, this message translates to:
  /// **'Loans'**
  String get sheetLoans;

  /// No description provided for @sheetYouOwe.
  ///
  /// In en, this message translates to:
  /// **'Money you owe people'**
  String get sheetYouOwe;

  /// No description provided for @sheetNothingOwed.
  ///
  /// In en, this message translates to:
  /// **'Nothing owed. Cards, loans and money you owe people appear here once added.'**
  String get sheetNothingOwed;

  /// No description provided for @sheetMissingRates.
  ///
  /// In en, this message translates to:
  /// **'No exchange rate yet for {codes}; those amounts are left out of the total.'**
  String sheetMissingRates(String codes);

  /// No description provided for @acctCash.
  ///
  /// In en, this message translates to:
  /// **'Cash'**
  String get acctCash;

  /// No description provided for @acctDebit.
  ///
  /// In en, this message translates to:
  /// **'Bank account'**
  String get acctDebit;

  /// No description provided for @acctCredit.
  ///
  /// In en, this message translates to:
  /// **'Card'**
  String get acctCredit;

  /// No description provided for @acctLoan.
  ///
  /// In en, this message translates to:
  /// **'Loan'**
  String get acctLoan;

  /// No description provided for @acctReceivable.
  ///
  /// In en, this message translates to:
  /// **'Owes you'**
  String get acctReceivable;

  /// No description provided for @acctPayable.
  ///
  /// In en, this message translates to:
  /// **'You owe'**
  String get acctPayable;

  /// No description provided for @acctAsset.
  ///
  /// In en, this message translates to:
  /// **'Asset'**
  String get acctAsset;

  /// No description provided for @acctCategory.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get acctCategory;

  /// No description provided for @assetKindProperty.
  ///
  /// In en, this message translates to:
  /// **'Property'**
  String get assetKindProperty;

  /// No description provided for @assetKindVehicle.
  ///
  /// In en, this message translates to:
  /// **'Vehicle'**
  String get assetKindVehicle;

  /// No description provided for @assetKindBusiness.
  ///
  /// In en, this message translates to:
  /// **'Business'**
  String get assetKindBusiness;

  /// No description provided for @assetKindValuables.
  ///
  /// In en, this message translates to:
  /// **'Valuables'**
  String get assetKindValuables;

  /// No description provided for @assetKindOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get assetKindOther;

  /// No description provided for @assetKindPropertyHint.
  ///
  /// In en, this message translates to:
  /// **'A home, land, a shop'**
  String get assetKindPropertyHint;

  /// No description provided for @assetKindVehicleHint.
  ///
  /// In en, this message translates to:
  /// **'A car, a motorbike, a boat'**
  String get assetKindVehicleHint;

  /// No description provided for @assetKindBusinessHint.
  ///
  /// In en, this message translates to:
  /// **'Your share in a business'**
  String get assetKindBusinessHint;

  /// No description provided for @assetKindValuablesHint.
  ///
  /// In en, this message translates to:
  /// **'A watch, art, a collection'**
  String get assetKindValuablesHint;

  /// No description provided for @assetKindOtherHint.
  ///
  /// In en, this message translates to:
  /// **'Anything else you own'**
  String get assetKindOtherHint;

  /// No description provided for @tplOpening.
  ///
  /// In en, this message translates to:
  /// **'Opening balance'**
  String get tplOpening;

  /// No description provided for @tplSpend.
  ///
  /// In en, this message translates to:
  /// **'Spend'**
  String get tplSpend;

  /// No description provided for @tplIncome.
  ///
  /// In en, this message translates to:
  /// **'Income'**
  String get tplIncome;

  /// No description provided for @tplTransfer.
  ///
  /// In en, this message translates to:
  /// **'Transfer'**
  String get tplTransfer;

  /// No description provided for @tplAtm.
  ///
  /// In en, this message translates to:
  /// **'ATM withdrawal'**
  String get tplAtm;

  /// No description provided for @tplSwap.
  ///
  /// In en, this message translates to:
  /// **'Currency swap'**
  String get tplSwap;

  /// No description provided for @tplCardPayment.
  ///
  /// In en, this message translates to:
  /// **'Card payment'**
  String get tplCardPayment;

  /// No description provided for @tplLoanPayment.
  ///
  /// In en, this message translates to:
  /// **'Loan payment'**
  String get tplLoanPayment;

  /// No description provided for @tplLent.
  ///
  /// In en, this message translates to:
  /// **'Lent'**
  String get tplLent;

  /// No description provided for @tplBorrowed.
  ///
  /// In en, this message translates to:
  /// **'Borrowed'**
  String get tplBorrowed;

  /// No description provided for @tplRepaymentIn.
  ///
  /// In en, this message translates to:
  /// **'Repayment received'**
  String get tplRepaymentIn;

  /// No description provided for @tplRepaymentOut.
  ///
  /// In en, this message translates to:
  /// **'Repayment made'**
  String get tplRepaymentOut;

  /// No description provided for @tplRefund.
  ///
  /// In en, this message translates to:
  /// **'Refund'**
  String get tplRefund;

  /// No description provided for @tplDeclined.
  ///
  /// In en, this message translates to:
  /// **'Declined'**
  String get tplDeclined;

  /// No description provided for @tplCashCount.
  ///
  /// In en, this message translates to:
  /// **'Cash count'**
  String get tplCashCount;

  /// No description provided for @tplBillSplit.
  ///
  /// In en, this message translates to:
  /// **'Bill split'**
  String get tplBillSplit;

  /// No description provided for @tplValuation.
  ///
  /// In en, this message translates to:
  /// **'New value'**
  String get tplValuation;

  /// No description provided for @tplAssetSale.
  ///
  /// In en, this message translates to:
  /// **'Sold'**
  String get tplAssetSale;

  /// No description provided for @tplAdjustment.
  ///
  /// In en, this message translates to:
  /// **'Adjustment'**
  String get tplAdjustment;

  /// No description provided for @catGroceries.
  ///
  /// In en, this message translates to:
  /// **'Groceries'**
  String get catGroceries;

  /// No description provided for @catDining.
  ///
  /// In en, this message translates to:
  /// **'Dining'**
  String get catDining;

  /// No description provided for @catTransport.
  ///
  /// In en, this message translates to:
  /// **'Transport'**
  String get catTransport;

  /// No description provided for @catBills.
  ///
  /// In en, this message translates to:
  /// **'Bills'**
  String get catBills;

  /// No description provided for @catShopping.
  ///
  /// In en, this message translates to:
  /// **'Shopping'**
  String get catShopping;

  /// No description provided for @catHealth.
  ///
  /// In en, this message translates to:
  /// **'Health'**
  String get catHealth;

  /// No description provided for @catHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get catHome;

  /// No description provided for @catOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get catOther;

  /// No description provided for @catSalary.
  ///
  /// In en, this message translates to:
  /// **'Salary'**
  String get catSalary;

  /// No description provided for @catOtherIncome.
  ///
  /// In en, this message translates to:
  /// **'Other income'**
  String get catOtherIncome;

  /// No description provided for @catInterestFees.
  ///
  /// In en, this message translates to:
  /// **'Interest & fees'**
  String get catInterestFees;

  /// No description provided for @sysOpening.
  ///
  /// In en, this message translates to:
  /// **'Opening balances'**
  String get sysOpening;

  /// No description provided for @sysChange.
  ///
  /// In en, this message translates to:
  /// **'Change in value'**
  String get sysChange;

  /// No description provided for @sysRounding.
  ///
  /// In en, this message translates to:
  /// **'Rounding'**
  String get sysRounding;

  /// No description provided for @featBudget.
  ///
  /// In en, this message translates to:
  /// **'Budget'**
  String get featBudget;

  /// No description provided for @featRecurring.
  ///
  /// In en, this message translates to:
  /// **'Planned payments'**
  String get featRecurring;

  /// No description provided for @featPeople.
  ///
  /// In en, this message translates to:
  /// **'Lent and borrowed'**
  String get featPeople;

  /// No description provided for @featLoans.
  ///
  /// In en, this message translates to:
  /// **'Loans'**
  String get featLoans;

  /// No description provided for @featBillSplit.
  ///
  /// In en, this message translates to:
  /// **'Bill split'**
  String get featBillSplit;

  /// No description provided for @featZakat.
  ///
  /// In en, this message translates to:
  /// **'Zakat'**
  String get featZakat;

  /// No description provided for @featBudgetDetail.
  ///
  /// In en, this message translates to:
  /// **'A monthly amount per category, and what\'s left'**
  String get featBudgetDetail;

  /// No description provided for @featRecurringDetail.
  ///
  /// In en, this message translates to:
  /// **'Bills, installments and income, shown before they are due'**
  String get featRecurringDetail;

  /// No description provided for @featPeopleDetail.
  ///
  /// In en, this message translates to:
  /// **'Who owes you, and whom you owe'**
  String get featPeopleDetail;

  /// No description provided for @featLoansDetail.
  ///
  /// In en, this message translates to:
  /// **'What\'s left on a loan, and each payment\'s profit'**
  String get featLoansDetail;

  /// No description provided for @featBillSplitDetail.
  ///
  /// In en, this message translates to:
  /// **'Pay a bill and split it; only your share is spending'**
  String get featBillSplitDetail;

  /// No description provided for @featZakatDetail.
  ///
  /// In en, this message translates to:
  /// **'Zakat over your holdings, cash and debts'**
  String get featZakatDetail;

  /// No description provided for @featureTurnedOn.
  ///
  /// In en, this message translates to:
  /// **'{feature} is on'**
  String featureTurnedOn(String feature);

  /// No description provided for @featuresTitle.
  ///
  /// In en, this message translates to:
  /// **'Features'**
  String get featuresTitle;

  /// No description provided for @featuresSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Budget, recurring, loans and more'**
  String get featuresSubtitle;

  /// No description provided for @featuresIntro.
  ///
  /// In en, this message translates to:
  /// **'Turning a feature off hides its screens, never your money: its amounts still count and still show on the balance sheet.'**
  String get featuresIntro;

  /// No description provided for @cardNeedsReview.
  ///
  /// In en, this message translates to:
  /// **'Needs review'**
  String get cardNeedsReview;

  /// No description provided for @cardComingUp.
  ///
  /// In en, this message translates to:
  /// **'Coming up'**
  String get cardComingUp;

  /// No description provided for @cardLeftToSpend.
  ///
  /// In en, this message translates to:
  /// **'Left to spend'**
  String get cardLeftToSpend;

  /// No description provided for @cardAccounts.
  ///
  /// In en, this message translates to:
  /// **'Accounts'**
  String get cardAccounts;

  /// No description provided for @editHome.
  ///
  /// In en, this message translates to:
  /// **'Edit Home'**
  String get editHome;

  /// No description provided for @editHomeIntro.
  ///
  /// In en, this message translates to:
  /// **'Move cards, or hide the ones you don\'t need. Qima never adds back a card you hid.'**
  String get editHomeIntro;

  /// No description provided for @editHomeTotalFixed.
  ///
  /// In en, this message translates to:
  /// **'Always first: the balance sheet opens from it'**
  String get editHomeTotalFixed;

  /// No description provided for @editHomeCantHide.
  ///
  /// In en, this message translates to:
  /// **'Shows only when something needs you'**
  String get editHomeCantHide;

  /// No description provided for @moveUp.
  ///
  /// In en, this message translates to:
  /// **'Move up'**
  String get moveUp;

  /// No description provided for @moveDown.
  ///
  /// In en, this message translates to:
  /// **'Move down'**
  String get moveDown;

  /// No description provided for @moveToTop.
  ///
  /// In en, this message translates to:
  /// **'Move to top'**
  String get moveToTop;

  /// No description provided for @startTitle.
  ///
  /// In en, this message translates to:
  /// **'Start with what you have'**
  String get startTitle;

  /// No description provided for @startMessage.
  ///
  /// In en, this message translates to:
  /// **'Add a bank account, a holding or a property. Qima adds them up into your net worth.'**
  String get startMessage;

  /// No description provided for @holdingsGainLine.
  ///
  /// In en, this message translates to:
  /// **'Gain {amount}'**
  String holdingsGainLine(String amount);

  /// No description provided for @reviewValue.
  ///
  /// In en, this message translates to:
  /// **'Review the value of {name}'**
  String reviewValue(String name);

  /// No description provided for @accountAdd.
  ///
  /// In en, this message translates to:
  /// **'Add an account'**
  String get accountAdd;

  /// No description provided for @accountEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit account'**
  String get accountEdit;

  /// No description provided for @accountNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get accountNameLabel;

  /// No description provided for @accountCurrency.
  ///
  /// In en, this message translates to:
  /// **'Currency'**
  String get accountCurrency;

  /// No description provided for @accountBalanceToday.
  ///
  /// In en, this message translates to:
  /// **'Balance today'**
  String get accountBalanceToday;

  /// No description provided for @accountOwedToday.
  ///
  /// In en, this message translates to:
  /// **'Owed on it today'**
  String get accountOwedToday;

  /// No description provided for @accountLoanLeft.
  ///
  /// In en, this message translates to:
  /// **'Left to pay (principal)'**
  String get accountLoanLeft;

  /// No description provided for @accountTheyOwe.
  ///
  /// In en, this message translates to:
  /// **'They owe you'**
  String get accountTheyOwe;

  /// No description provided for @accountYouOwe.
  ///
  /// In en, this message translates to:
  /// **'You owe them'**
  String get accountYouOwe;

  /// No description provided for @accountBalanceHelp.
  ///
  /// In en, this message translates to:
  /// **'Qima starts from this figure; leave it empty for zero.'**
  String get accountBalanceHelp;

  /// No description provided for @accountSince.
  ///
  /// In en, this message translates to:
  /// **'As of'**
  String get accountSince;

  /// No description provided for @accountLimit.
  ///
  /// In en, this message translates to:
  /// **'Card limit'**
  String get accountLimit;

  /// No description provided for @accountCounts.
  ///
  /// In en, this message translates to:
  /// **'Count in net worth'**
  String get accountCounts;

  /// No description provided for @accountCountsHelp.
  ///
  /// In en, this message translates to:
  /// **'Off leaves it out of the total; its history still adds up.'**
  String get accountCountsHelp;

  /// No description provided for @accountErrorName.
  ///
  /// In en, this message translates to:
  /// **'Give it a name.'**
  String get accountErrorName;

  /// No description provided for @accountLeftOut.
  ///
  /// In en, this message translates to:
  /// **'Not counted in net worth'**
  String get accountLeftOut;

  /// No description provided for @accountAvailable.
  ///
  /// In en, this message translates to:
  /// **'{amount} available'**
  String accountAvailable(String amount);

  /// No description provided for @accountCountCash.
  ///
  /// In en, this message translates to:
  /// **'Count cash'**
  String get accountCountCash;

  /// No description provided for @accountCheckBalance.
  ///
  /// In en, this message translates to:
  /// **'Check the balance'**
  String get accountCheckBalance;

  /// No description provided for @accountPayCard.
  ///
  /// In en, this message translates to:
  /// **'Pay the card'**
  String get accountPayCard;

  /// No description provided for @accountPayLoan.
  ///
  /// In en, this message translates to:
  /// **'Pay the loan'**
  String get accountPayLoan;

  /// No description provided for @accountRemoveTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove account'**
  String get accountRemoveTitle;

  /// No description provided for @accountRemoveMessage.
  ///
  /// In en, this message translates to:
  /// **'An account with transactions is archived so its history still adds up. One never used is deleted.'**
  String get accountRemoveMessage;

  /// No description provided for @accountsEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No accounts yet'**
  String get accountsEmptyTitle;

  /// No description provided for @accountsEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'Add a bank account, cash, a card or a loan with what\'s in it today.'**
  String get accountsEmptyMessage;

  /// No description provided for @reconcileTracked.
  ///
  /// In en, this message translates to:
  /// **'Qima has {amount}.'**
  String reconcileTracked(String amount);

  /// No description provided for @reconcileCounted.
  ///
  /// In en, this message translates to:
  /// **'What you counted'**
  String get reconcileCounted;

  /// No description provided for @reconcileStatement.
  ///
  /// In en, this message translates to:
  /// **'Balance on the statement or app'**
  String get reconcileStatement;

  /// No description provided for @reconcileDone.
  ///
  /// In en, this message translates to:
  /// **'The difference is recorded under Other, so the balance matches.'**
  String get reconcileDone;

  /// No description provided for @entryAmount.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get entryAmount;

  /// No description provided for @entryPrincipal.
  ///
  /// In en, this message translates to:
  /// **'Principal'**
  String get entryPrincipal;

  /// No description provided for @entryProfit.
  ///
  /// In en, this message translates to:
  /// **'Profit or interest'**
  String get entryProfit;

  /// No description provided for @entryProfitHelp.
  ///
  /// In en, this message translates to:
  /// **'Counts as spending in Interest & fees; the principal never does.'**
  String get entryProfitHelp;

  /// No description provided for @entrySent.
  ///
  /// In en, this message translates to:
  /// **'Sent'**
  String get entrySent;

  /// No description provided for @entryClearsTheirs.
  ///
  /// In en, this message translates to:
  /// **'Clears of what they owe'**
  String get entryClearsTheirs;

  /// No description provided for @entryClearsMine.
  ///
  /// In en, this message translates to:
  /// **'Clears of what you owe'**
  String get entryClearsMine;

  /// No description provided for @entryClearsHelp.
  ///
  /// In en, this message translates to:
  /// **'Leave empty for today\'s rate: {amount}'**
  String entryClearsHelp(String amount);

  /// No description provided for @entryReceived.
  ///
  /// In en, this message translates to:
  /// **'Received'**
  String get entryReceived;

  /// No description provided for @entryPaidFrom.
  ///
  /// In en, this message translates to:
  /// **'Paid from'**
  String get entryPaidFrom;

  /// No description provided for @entryFrom.
  ///
  /// In en, this message translates to:
  /// **'From'**
  String get entryFrom;

  /// No description provided for @entryTo.
  ///
  /// In en, this message translates to:
  /// **'To'**
  String get entryTo;

  /// No description provided for @entryPerson.
  ///
  /// In en, this message translates to:
  /// **'Person'**
  String get entryPerson;

  /// No description provided for @entryCategory.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get entryCategory;

  /// No description provided for @entryDate.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get entryDate;

  /// No description provided for @entryMerchant.
  ///
  /// In en, this message translates to:
  /// **'Where'**
  String get entryMerchant;

  /// No description provided for @entryNote.
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get entryNote;

  /// No description provided for @entryDeclined.
  ///
  /// In en, this message translates to:
  /// **'Declined'**
  String get entryDeclined;

  /// No description provided for @entryDeclinedHelp.
  ///
  /// In en, this message translates to:
  /// **'Shown struck through; never in a balance.'**
  String get entryDeclinedHelp;

  /// No description provided for @entryEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit transaction'**
  String get entryEditTitle;

  /// No description provided for @entryDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete transaction?'**
  String get entryDeleteTitle;

  /// No description provided for @entryDeleteMessage.
  ///
  /// In en, this message translates to:
  /// **'Every account it touched goes back to what it was before.'**
  String get entryDeleteMessage;

  /// No description provided for @entryErrorAmount.
  ///
  /// In en, this message translates to:
  /// **'Enter an amount above zero.'**
  String get entryErrorAmount;

  /// No description provided for @entryErrorAccount.
  ///
  /// In en, this message translates to:
  /// **'Choose the accounts.'**
  String get entryErrorAccount;

  /// No description provided for @entryErrorSameCurrency.
  ///
  /// In en, this message translates to:
  /// **'Both accounts need the same currency. For different currencies, use Currency swap.'**
  String get entryErrorSameCurrency;

  /// No description provided for @entryErrorSwap.
  ///
  /// In en, this message translates to:
  /// **'Choose two accounts in different currencies.'**
  String get entryErrorSwap;

  /// No description provided for @entryErrorPerson.
  ///
  /// In en, this message translates to:
  /// **'Enter who it is.'**
  String get entryErrorPerson;

  /// No description provided for @entryErrorRate.
  ///
  /// In en, this message translates to:
  /// **'There\'s no exchange rate for this currency yet. Try again once prices refresh.'**
  String get entryErrorRate;

  /// No description provided for @entryNeedsAccountTitle.
  ///
  /// In en, this message translates to:
  /// **'Add an account first'**
  String get entryNeedsAccountTitle;

  /// No description provided for @entryNeedsAccountMessage.
  ///
  /// In en, this message translates to:
  /// **'This needs an account to come from or go to. Add one in Accounts.'**
  String get entryNeedsAccountMessage;

  /// No description provided for @howItAddsUp.
  ///
  /// In en, this message translates to:
  /// **'How it adds up'**
  String get howItAddsUp;

  /// No description provided for @hiuUp.
  ///
  /// In en, this message translates to:
  /// **'{name} up by {amount}'**
  String hiuUp(String name, String amount);

  /// No description provided for @hiuDown.
  ///
  /// In en, this message translates to:
  /// **'{name} down by {amount}'**
  String hiuDown(String name, String amount);

  /// No description provided for @hiuSpending.
  ///
  /// In en, this message translates to:
  /// **'Spending: it counts in your budget.'**
  String get hiuSpending;

  /// No description provided for @hiuIncome.
  ///
  /// In en, this message translates to:
  /// **'Income: it counts in your cash flow.'**
  String get hiuIncome;

  /// No description provided for @hiuRefund.
  ///
  /// In en, this message translates to:
  /// **'A refund lowers spending in its category.'**
  String get hiuRefund;

  /// No description provided for @hiuWorth.
  ///
  /// In en, this message translates to:
  /// **'A change in value moves net worth only; it\'s never income or spending.'**
  String get hiuWorth;

  /// No description provided for @hiuMove.
  ///
  /// In en, this message translates to:
  /// **'A move between your own accounts: not spending, and your net worth stays the same.'**
  String get hiuMove;

  /// No description provided for @hiuDeclined.
  ///
  /// In en, this message translates to:
  /// **'Declined: nothing moved.'**
  String get hiuDeclined;

  /// No description provided for @allTransactions.
  ///
  /// In en, this message translates to:
  /// **'All transactions'**
  String get allTransactions;

  /// No description provided for @transactionsSearch.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get transactionsSearch;

  /// No description provided for @transactionsEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No transactions'**
  String get transactionsEmptyTitle;

  /// No description provided for @transactionsEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'Add one with the + button.'**
  String get transactionsEmptyMessage;

  /// No description provided for @moneySpent.
  ///
  /// In en, this message translates to:
  /// **'Spent'**
  String get moneySpent;

  /// No description provided for @moneySpentOf.
  ///
  /// In en, this message translates to:
  /// **'{spent} of {budget}'**
  String moneySpentOf(String spent, String budget);

  /// No description provided for @moneySpentSoFar.
  ///
  /// In en, this message translates to:
  /// **'Spent {amount} this month'**
  String moneySpentSoFar(String amount);

  /// No description provided for @moneyPace.
  ///
  /// In en, this message translates to:
  /// **'At this pace: {amount} by the month\'s end'**
  String moneyPace(String amount);

  /// No description provided for @moneyNothingSpent.
  ///
  /// In en, this message translates to:
  /// **'Nothing spent this month.'**
  String get moneyNothingSpent;

  /// No description provided for @moneyIn.
  ///
  /// In en, this message translates to:
  /// **'Money in'**
  String get moneyIn;

  /// No description provided for @moneyOut.
  ///
  /// In en, this message translates to:
  /// **'Money out'**
  String get moneyOut;

  /// No description provided for @moneyLeftOver.
  ///
  /// In en, this message translates to:
  /// **'Left over'**
  String get moneyLeftOver;

  /// No description provided for @moneyShort.
  ///
  /// In en, this message translates to:
  /// **'Short'**
  String get moneyShort;

  /// No description provided for @moneyTrend.
  ///
  /// In en, this message translates to:
  /// **'Spending by month'**
  String get moneyTrend;

  /// No description provided for @moneyTransactions.
  ///
  /// In en, this message translates to:
  /// **'Transactions'**
  String get moneyTransactions;

  /// No description provided for @moneyStartMessage.
  ///
  /// In en, this message translates to:
  /// **'Add an account first, then record what you spend.'**
  String get moneyStartMessage;

  /// No description provided for @whereItWent.
  ///
  /// In en, this message translates to:
  /// **'Where it went'**
  String get whereItWent;

  /// No description provided for @cashFlow.
  ///
  /// In en, this message translates to:
  /// **'Cash flow'**
  String get cashFlow;

  /// No description provided for @worthALook.
  ///
  /// In en, this message translates to:
  /// **'Worth a look'**
  String get worthALook;

  /// No description provided for @aheadOfPace.
  ///
  /// In en, this message translates to:
  /// **'{name} is ahead of its budget'**
  String aheadOfPace(String name);

  /// No description provided for @spareIn.
  ///
  /// In en, this message translates to:
  /// **'{name} has {amount} to spare'**
  String spareIn(String name, String amount);

  /// No description provided for @previousMonth.
  ///
  /// In en, this message translates to:
  /// **'Previous month'**
  String get previousMonth;

  /// No description provided for @nextMonth.
  ///
  /// In en, this message translates to:
  /// **'Next month'**
  String get nextMonth;

  /// No description provided for @ask.
  ///
  /// In en, this message translates to:
  /// **'Ask'**
  String get ask;

  /// No description provided for @askSpentMonth.
  ///
  /// In en, this message translates to:
  /// **'How much did I spend this month?'**
  String get askSpentMonth;

  /// No description provided for @askSpentMonthAnswer.
  ///
  /// In en, this message translates to:
  /// **'{amount}'**
  String askSpentMonthAnswer(String amount);

  /// No description provided for @askTopCategory.
  ///
  /// In en, this message translates to:
  /// **'Where did most of it go?'**
  String get askTopCategory;

  /// No description provided for @askTopCategoryAnswer.
  ///
  /// In en, this message translates to:
  /// **'{name}: {amount}'**
  String askTopCategoryAnswer(String name, String amount);

  /// No description provided for @askVsLastMonth.
  ///
  /// In en, this message translates to:
  /// **'Is it more than last month?'**
  String get askVsLastMonth;

  /// No description provided for @askMore.
  ///
  /// In en, this message translates to:
  /// **'{amount} more than last month'**
  String askMore(String amount);

  /// No description provided for @askLess.
  ///
  /// In en, this message translates to:
  /// **'{amount} less than last month'**
  String askLess(String amount);

  /// No description provided for @askSame.
  ///
  /// In en, this message translates to:
  /// **'About the same as last month'**
  String get askSame;

  /// No description provided for @askOwed.
  ///
  /// In en, this message translates to:
  /// **'Who owes me money?'**
  String get askOwed;

  /// No description provided for @askNobodyOwes.
  ///
  /// In en, this message translates to:
  /// **'Nobody owes you money.'**
  String get askNobodyOwes;

  /// No description provided for @assetAdd.
  ///
  /// In en, this message translates to:
  /// **'Add an asset'**
  String get assetAdd;

  /// No description provided for @assetEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit asset'**
  String get assetEdit;

  /// No description provided for @assetGoldNote.
  ///
  /// In en, this message translates to:
  /// **'Gold and silver by weight stay holdings, because Qima prices them. Add them with Add a holding.'**
  String get assetGoldNote;

  /// No description provided for @assetValueToday.
  ///
  /// In en, this message translates to:
  /// **'Value today'**
  String get assetValueToday;

  /// No description provided for @assetCost.
  ///
  /// In en, this message translates to:
  /// **'Price paid'**
  String get assetCost;

  /// No description provided for @assetBought.
  ///
  /// In en, this message translates to:
  /// **'Date bought'**
  String get assetBought;

  /// No description provided for @optional.
  ///
  /// In en, this message translates to:
  /// **'Optional'**
  String get optional;

  /// No description provided for @assetLoan.
  ///
  /// In en, this message translates to:
  /// **'Loan secured on it'**
  String get assetLoan;

  /// No description provided for @assetNoLoan.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get assetNoLoan;

  /// No description provided for @assetForSale.
  ///
  /// In en, this message translates to:
  /// **'Held for sale'**
  String get assetForSale;

  /// No description provided for @assetForSaleHelp.
  ///
  /// In en, this message translates to:
  /// **'Counts for zakat at its value. Off for things you use.'**
  String get assetForSaleHelp;

  /// No description provided for @assetErrorValue.
  ///
  /// In en, this message translates to:
  /// **'Enter today\'s value.'**
  String get assetErrorValue;

  /// No description provided for @assetsTotal.
  ///
  /// In en, this message translates to:
  /// **'Total value'**
  String get assetsTotal;

  /// No description provided for @assetsTotalHelp.
  ///
  /// In en, this message translates to:
  /// **'Values you set yourself, each with its date'**
  String get assetsTotalHelp;

  /// No description provided for @assetsEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No assets yet'**
  String get assetsEmptyTitle;

  /// No description provided for @assetsEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'Add a home, land, a car or a share in a business. You set the value; Qima keeps its history.'**
  String get assetsEmptyMessage;

  /// No description provided for @assetUpdated.
  ///
  /// In en, this message translates to:
  /// **'Updated {date}'**
  String assetUpdated(String date);

  /// No description provided for @assetSinceBought.
  ///
  /// In en, this message translates to:
  /// **'{amount} since bought'**
  String assetSinceBought(String amount);

  /// No description provided for @assetUpdateValue.
  ///
  /// In en, this message translates to:
  /// **'Update the value'**
  String get assetUpdateValue;

  /// No description provided for @assetUpdateHelp.
  ///
  /// In en, this message translates to:
  /// **'Every update is dated. The latest counts; older values stay as history.'**
  String get assetUpdateHelp;

  /// No description provided for @assetNewValue.
  ///
  /// In en, this message translates to:
  /// **'New value'**
  String get assetNewValue;

  /// No description provided for @assetValueSource.
  ///
  /// In en, this message translates to:
  /// **'Where the value comes from'**
  String get assetValueSource;

  /// No description provided for @assetSold.
  ///
  /// In en, this message translates to:
  /// **'Sold it'**
  String get assetSold;

  /// No description provided for @assetSellTitle.
  ///
  /// In en, this message translates to:
  /// **'Sell {name}'**
  String assetSellTitle(String name);

  /// No description provided for @assetLastValue.
  ///
  /// In en, this message translates to:
  /// **'Last value: {amount}'**
  String assetLastValue(String amount);

  /// No description provided for @assetSoldInto.
  ///
  /// In en, this message translates to:
  /// **'Money went into'**
  String get assetSoldInto;

  /// No description provided for @assetSoldFor.
  ///
  /// In en, this message translates to:
  /// **'Sold for'**
  String get assetSoldFor;

  /// No description provided for @assetGain.
  ///
  /// In en, this message translates to:
  /// **'Gain of {amount}'**
  String assetGain(String amount);

  /// No description provided for @assetLoss.
  ///
  /// In en, this message translates to:
  /// **'Loss of {amount}'**
  String assetLoss(String amount);

  /// No description provided for @assetGainHelp.
  ///
  /// In en, this message translates to:
  /// **'Compared with the last value. It\'s a change in value, never income.'**
  String get assetGainHelp;

  /// No description provided for @assetPayOff.
  ///
  /// In en, this message translates to:
  /// **'The sale paid off {name}'**
  String assetPayOff(String name);

  /// No description provided for @assetPayOffHelp.
  ///
  /// In en, this message translates to:
  /// **'{amount} still owed, paid from the same account'**
  String assetPayOffHelp(String amount);

  /// No description provided for @assetYours.
  ///
  /// In en, this message translates to:
  /// **'What is yours'**
  String get assetYours;

  /// No description provided for @assetValue.
  ///
  /// In en, this message translates to:
  /// **'Value'**
  String get assetValue;

  /// No description provided for @assetStillOwed.
  ///
  /// In en, this message translates to:
  /// **'Still owed on {name}'**
  String assetStillOwed(String name);

  /// No description provided for @assetYoursTotal.
  ///
  /// In en, this message translates to:
  /// **'Yours'**
  String get assetYoursTotal;

  /// No description provided for @assetYoursHelp.
  ///
  /// In en, this message translates to:
  /// **'The balance sheet still lists the asset under what you own and the loan under what you owe.'**
  String get assetYoursHelp;

  /// No description provided for @assetHistory.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get assetHistory;

  /// No description provided for @assetRemoveTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove asset'**
  String get assetRemoveTitle;

  /// No description provided for @assetRemoveMessage.
  ///
  /// In en, this message translates to:
  /// **'To record a sale, use Sold it instead. Removing archives it with its history.'**
  String get assetRemoveMessage;

  /// No description provided for @howTotalWorked.
  ///
  /// In en, this message translates to:
  /// **'How the total is worked out'**
  String get howTotalWorked;

  /// No description provided for @howTotalIntro.
  ///
  /// In en, this message translates to:
  /// **'Net worth is what you own minus what you owe.'**
  String get howTotalIntro;

  /// No description provided for @howTotalHoldings.
  ///
  /// In en, this message translates to:
  /// **'Holdings use live prices, as on the watchlist.'**
  String get howTotalHoldings;

  /// No description provided for @howTotalAssets.
  ///
  /// In en, this message translates to:
  /// **'Assets you value yourself use their latest value, with its date; each can be left out.'**
  String get howTotalAssets;

  /// No description provided for @howTotalLoans.
  ///
  /// In en, this message translates to:
  /// **'Loans count principal only; future profit isn\'t a debt until it falls due.'**
  String get howTotalLoans;

  /// No description provided for @howTotalRates.
  ///
  /// In en, this message translates to:
  /// **'Other currencies use the live rate.'**
  String get howTotalRates;

  /// No description provided for @sheetAccountsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No accounts} =1{1 account} other{{count} accounts}}'**
  String sheetAccountsCount(int count);

  /// No description provided for @budgetFor.
  ///
  /// In en, this message translates to:
  /// **'Budget for {name}'**
  String budgetFor(String name);

  /// No description provided for @budgetIntro.
  ///
  /// In en, this message translates to:
  /// **'Set a monthly amount for the categories you want to watch. Card payments, transfers and loan principal never count.'**
  String get budgetIntro;

  /// No description provided for @budgetMonthly.
  ///
  /// In en, this message translates to:
  /// **'Each month'**
  String get budgetMonthly;

  /// No description provided for @budgetZeroHelp.
  ///
  /// In en, this message translates to:
  /// **'Zero removes it.'**
  String get budgetZeroHelp;

  /// No description provided for @budgetNone.
  ///
  /// In en, this message translates to:
  /// **'No budget'**
  String get budgetNone;

  /// No description provided for @budgetAdd.
  ///
  /// In en, this message translates to:
  /// **'New budget'**
  String get budgetAdd;

  /// No description provided for @budgetOf.
  ///
  /// In en, this message translates to:
  /// **'Budget {amount}'**
  String budgetOf(String amount);

  /// No description provided for @budgetSet.
  ///
  /// In en, this message translates to:
  /// **'Set a budget'**
  String get budgetSet;

  /// No description provided for @budgetTotal.
  ///
  /// In en, this message translates to:
  /// **'This month\'s budget'**
  String get budgetTotal;

  /// No description provided for @recurringAdd.
  ///
  /// In en, this message translates to:
  /// **'Add a planned payment'**
  String get recurringAdd;

  /// No description provided for @recurringDay.
  ///
  /// In en, this message translates to:
  /// **'Day of the month'**
  String get recurringDay;

  /// No description provided for @recurringEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No planned payments'**
  String get recurringEmptyTitle;

  /// No description provided for @recurringEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'Add rent, bills, installments or your salary to see them in Coming up before they\'re due.'**
  String get recurringEmptyMessage;

  /// No description provided for @recurringNext.
  ///
  /// In en, this message translates to:
  /// **'Next {date}'**
  String recurringNext(String date);

  /// No description provided for @recurringRecord.
  ///
  /// In en, this message translates to:
  /// **'Record {name} for {date}'**
  String recurringRecord(String name, String date);

  /// No description provided for @peopleEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Nobody yet'**
  String get peopleEmptyTitle;

  /// No description provided for @peopleEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'Record money you lend or borrow, and the repayments.'**
  String get peopleEmptyMessage;

  /// No description provided for @splitTotal.
  ///
  /// In en, this message translates to:
  /// **'Bill total'**
  String get splitTotal;

  /// No description provided for @splitWho.
  ///
  /// In en, this message translates to:
  /// **'Who else shared it'**
  String get splitWho;

  /// No description provided for @splitShare.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get splitShare;

  /// No description provided for @splitAddPerson.
  ///
  /// In en, this message translates to:
  /// **'Add a person'**
  String get splitAddPerson;

  /// No description provided for @splitEvenly.
  ///
  /// In en, this message translates to:
  /// **'Split evenly'**
  String get splitEvenly;

  /// No description provided for @splitMine.
  ///
  /// In en, this message translates to:
  /// **'Your share (spending)'**
  String get splitMine;

  /// No description provided for @splitOwedToYou.
  ///
  /// In en, this message translates to:
  /// **'Owed to you'**
  String get splitOwedToYou;

  /// No description provided for @splitHelp.
  ///
  /// In en, this message translates to:
  /// **'The full amount leaves the account; only your share is spending, and each other share becomes money owed to you.'**
  String get splitHelp;

  /// No description provided for @splitErrorPerson.
  ///
  /// In en, this message translates to:
  /// **'Each person needs a name and a share.'**
  String get splitErrorPerson;

  /// No description provided for @splitErrorShares.
  ///
  /// In en, this message translates to:
  /// **'Add at least one person, with shares no more than the total.'**
  String get splitErrorShares;

  /// No description provided for @categoriesTitle.
  ///
  /// In en, this message translates to:
  /// **'Categories'**
  String get categoriesTitle;

  /// No description provided for @categoriesSpending.
  ///
  /// In en, this message translates to:
  /// **'Spending'**
  String get categoriesSpending;

  /// No description provided for @categoriesIncome.
  ///
  /// In en, this message translates to:
  /// **'Income'**
  String get categoriesIncome;

  /// No description provided for @categoryRename.
  ///
  /// In en, this message translates to:
  /// **'Rename category'**
  String get categoryRename;

  /// No description provided for @categoryRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove category'**
  String get categoryRemove;

  /// No description provided for @categoryRemoveMessage.
  ///
  /// In en, this message translates to:
  /// **'Transactions in it keep it in their history.'**
  String get categoryRemoveMessage;

  /// No description provided for @categoryAddSpending.
  ///
  /// In en, this message translates to:
  /// **'New spending category'**
  String get categoryAddSpending;

  /// No description provided for @categoryAddIncome.
  ///
  /// In en, this message translates to:
  /// **'New income category'**
  String get categoryAddIncome;

  /// No description provided for @valueReview.
  ///
  /// In en, this message translates to:
  /// **'Review asset values'**
  String get valueReview;

  /// No description provided for @valueReviewHelp.
  ///
  /// In en, this message translates to:
  /// **'A reminder in Needs review'**
  String get valueReviewHelp;

  /// No description provided for @valueReviewOff.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get valueReviewOff;

  /// No description provided for @valueReviewMonths.
  ///
  /// In en, this message translates to:
  /// **'{months, plural, =1{Every month} other{Every {months} months}}'**
  String valueReviewMonths(int months);

  /// No description provided for @addSheetTransaction.
  ///
  /// In en, this message translates to:
  /// **'Transaction'**
  String get addSheetTransaction;

  /// No description provided for @addSheetTransactionSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Money spent, earned or moved'**
  String get addSheetTransactionSubtitle;

  /// The large voice button at the top of New transaction.
  ///
  /// In en, this message translates to:
  /// **'Say it instead of typing'**
  String get entryVoiceTitle;

  /// No description provided for @entryVoiceListening.
  ///
  /// In en, this message translates to:
  /// **'Listening… tap to stop'**
  String get entryVoiceListening;

  /// No description provided for @entryVoiceHint.
  ///
  /// In en, this message translates to:
  /// **'Say what happened, like “Spent 45 at Panda with Visa yesterday”'**
  String get entryVoiceHint;

  /// No description provided for @entryVoiceNothing.
  ///
  /// In en, this message translates to:
  /// **'Didn’t catch an amount or a name. Try again, or type it.'**
  String get entryVoiceNothing;

  /// No description provided for @entryNewTitle.
  ///
  /// In en, this message translates to:
  /// **'New transaction'**
  String get entryNewTitle;

  /// No description provided for @addSheetMore.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get addSheetMore;

  /// No description provided for @addSheetMoreSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Income, transfers, loans, lending, accounts, assets'**
  String get addSheetMoreSubtitle;

  /// No description provided for @whatsNewTitle.
  ///
  /// In en, this message translates to:
  /// **'What\'s new in Qima'**
  String get whatsNewTitle;

  /// No description provided for @whatsNewTabs.
  ///
  /// In en, this message translates to:
  /// **'Three tabs: Home for where you stand, Money for where it goes, Prices for the market.'**
  String get whatsNewTabs;

  /// No description provided for @whatsNewBalanceSheet.
  ///
  /// In en, this message translates to:
  /// **'Your holdings, accounts, cards and loans add up on one balance sheet. Tap the total to see it.'**
  String get whatsNewBalanceSheet;

  /// No description provided for @whatsNewAssets.
  ///
  /// In en, this message translates to:
  /// **'Add property, a car or a business and update its value yourself.'**
  String get whatsNewAssets;

  /// No description provided for @whatsNewPick.
  ///
  /// In en, this message translates to:
  /// **'What would you like to use?'**
  String get whatsNewPick;

  /// No description provided for @whatsNewLater.
  ///
  /// In en, this message translates to:
  /// **'You can change these any time in Settings › Features.'**
  String get whatsNewLater;

  /// No description provided for @zakatDueTitle.
  ///
  /// In en, this message translates to:
  /// **'Zakat due'**
  String get zakatDueTitle;

  /// No description provided for @zakatDueLine.
  ///
  /// In en, this message translates to:
  /// **'{amount} due'**
  String zakatDueLine(String amount);

  /// No description provided for @zakatBelowLine.
  ///
  /// In en, this message translates to:
  /// **'Below the nisab'**
  String get zakatBelowLine;

  /// No description provided for @zakatBaseLine.
  ///
  /// In en, this message translates to:
  /// **'Counted: {amount}'**
  String zakatBaseLine(String amount);

  /// No description provided for @zakatAbove.
  ///
  /// In en, this message translates to:
  /// **'Above the nisab of {amount}'**
  String zakatAbove(String amount);

  /// No description provided for @zakatBelow.
  ///
  /// In en, this message translates to:
  /// **'Below the nisab of {amount}'**
  String zakatBelow(String amount);

  /// No description provided for @zakatNoThreshold.
  ///
  /// In en, this message translates to:
  /// **'The nisab is shown once gold and silver prices load.'**
  String get zakatNoThreshold;

  /// No description provided for @zakatBase.
  ///
  /// In en, this message translates to:
  /// **'Counted for zakat'**
  String get zakatBase;

  /// No description provided for @zakatHeldForSale.
  ///
  /// In en, this message translates to:
  /// **'Assets held for sale'**
  String get zakatHeldForSale;

  /// No description provided for @zakatDebtsDue.
  ///
  /// In en, this message translates to:
  /// **'Debts due now'**
  String get zakatDebtsDue;

  /// No description provided for @zakatBookHelp.
  ///
  /// In en, this message translates to:
  /// **'Holdings follow your zakat settings. Card balances and money you owe people are deducted; loans aren\'t, because only an instalment due now would be, and Qima doesn\'t know a loan\'s schedule.'**
  String get zakatBookHelp;

  /// No description provided for @zakatHoldingsDetail.
  ///
  /// In en, this message translates to:
  /// **'Holdings in detail'**
  String get zakatHoldingsDetail;

  /// No description provided for @importStatement.
  ///
  /// In en, this message translates to:
  /// **'Import a statement'**
  String get importStatement;

  /// No description provided for @importStatementSubtitle.
  ///
  /// In en, this message translates to:
  /// **'PDF, Excel, CSV or screenshots from your bank'**
  String get importStatementSubtitle;

  /// No description provided for @importFromFiles.
  ///
  /// In en, this message translates to:
  /// **'From Files'**
  String get importFromFiles;

  /// No description provided for @importFromFilesHint.
  ///
  /// In en, this message translates to:
  /// **'Statements as PDF, Excel or CSV'**
  String get importFromFilesHint;

  /// No description provided for @importFromPhotos.
  ///
  /// In en, this message translates to:
  /// **'Screenshots from Photos'**
  String get importFromPhotos;

  /// No description provided for @importFromPhotosHint.
  ///
  /// In en, this message translates to:
  /// **'Your banking app\'s transactions'**
  String get importFromPhotosHint;

  /// No description provided for @importFromClipboard.
  ///
  /// In en, this message translates to:
  /// **'From the clipboard'**
  String get importFromClipboard;

  /// No description provided for @importFromClipboardHint.
  ///
  /// In en, this message translates to:
  /// **'A copied statement, receipt, bank message or screenshot'**
  String get importFromClipboardHint;

  /// No description provided for @importPastedName.
  ///
  /// In en, this message translates to:
  /// **'Pasted'**
  String get importPastedName;

  /// No description provided for @importShareTip.
  ///
  /// In en, this message translates to:
  /// **'You can also share files to Qima from any app.'**
  String get importShareTip;

  /// No description provided for @importReadingFiles.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Reading 1 file…} other{Reading {count} files…}}'**
  String importReadingFiles(int count);

  /// No description provided for @importReadyRows.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Nothing found to add} =1{1 transaction to review} other{{count} transactions to review}}'**
  String importReadyRows(int count);

  /// No description provided for @importReadyBalance.
  ///
  /// In en, this message translates to:
  /// **'A balance to check'**
  String get importReadyBalance;

  /// No description provided for @bankMessagesTitle.
  ///
  /// In en, this message translates to:
  /// **'Bank text messages'**
  String get bankMessagesTitle;

  /// No description provided for @bankMessagesEntry.
  ///
  /// In en, this message translates to:
  /// **'Bank text messages'**
  String get bankMessagesEntry;

  /// No description provided for @bankMessagesEntryHint.
  ///
  /// In en, this message translates to:
  /// **'Add purchases from your bank’s messages'**
  String get bankMessagesEntryHint;

  /// No description provided for @bankMessagesIntro.
  ///
  /// In en, this message translates to:
  /// **'Your bank texts you each purchase, transfer and salary. Qima can read those messages and suggest them as transactions. You check each one before it’s added.'**
  String get bankMessagesIntro;

  /// No description provided for @bankMessagesRead.
  ///
  /// In en, this message translates to:
  /// **'Read new bank messages'**
  String get bankMessagesRead;

  /// No description provided for @bankMessagesReadHint.
  ///
  /// In en, this message translates to:
  /// **'Only messages with an amount. Codes and personal messages are skipped.'**
  String get bankMessagesReadHint;

  /// No description provided for @bankMessagesRecent.
  ///
  /// In en, this message translates to:
  /// **'Bring in the last 60 days'**
  String get bankMessagesRecent;

  /// No description provided for @bankMessagesRecentHint.
  ///
  /// In en, this message translates to:
  /// **'Messages already in Qima are skipped'**
  String get bankMessagesRecentHint;

  /// No description provided for @bankMessagesDenied.
  ///
  /// In en, this message translates to:
  /// **'Qima needs permission to read messages. You can allow it in Settings.'**
  String get bankMessagesDenied;

  /// No description provided for @bankMessagesSetUp.
  ///
  /// In en, this message translates to:
  /// **'Set it up once in Shortcuts'**
  String get bankMessagesSetUp;

  /// No description provided for @bankMessagesStep1.
  ///
  /// In en, this message translates to:
  /// **'Open Shortcuts, go to Automation and tap +, then choose Message.'**
  String get bankMessagesStep1;

  /// No description provided for @bankMessagesStep2.
  ///
  /// In en, this message translates to:
  /// **'Pick your bank as the sender, or a word its messages always have, such as SAR.'**
  String get bankMessagesStep2;

  /// No description provided for @bankMessagesStep3.
  ///
  /// In en, this message translates to:
  /// **'Choose Run Immediately.'**
  String get bankMessagesStep3;

  /// No description provided for @bankMessagesStep4.
  ///
  /// In en, this message translates to:
  /// **'Add Qima’s “Add a bank message” action and pass it the message and its sender.'**
  String get bankMessagesStep4;

  /// No description provided for @bankMessagesOpenShortcuts.
  ///
  /// In en, this message translates to:
  /// **'Open Shortcuts'**
  String get bankMessagesOpenShortcuts;

  /// No description provided for @bankMessagesUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Bank messages can be added on iPhone and Android.'**
  String get bankMessagesUnavailable;

  /// No description provided for @bankMessagesPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Messages are read on this device and never leave it.'**
  String get bankMessagesPrivacy;

  /// No description provided for @importMessagesInto.
  ///
  /// In en, this message translates to:
  /// **'Messages into'**
  String get importMessagesInto;

  /// No description provided for @importMessageFrom.
  ///
  /// In en, this message translates to:
  /// **'Message from {sender}'**
  String importMessageFrom(String sender);

  /// No description provided for @importMoveMessage.
  ///
  /// In en, this message translates to:
  /// **'Move to another account'**
  String get importMoveMessage;

  /// No description provided for @importRowAccount.
  ///
  /// In en, this message translates to:
  /// **'Card or account'**
  String get importRowAccount;

  /// No description provided for @importRowAccountWholeFile.
  ///
  /// In en, this message translates to:
  /// **'Moves every row from this file'**
  String get importRowAccountWholeFile;

  /// No description provided for @bankMessagesNotifyTitle.
  ///
  /// In en, this message translates to:
  /// **'Bank messages to check'**
  String get bankMessagesNotifyTitle;

  /// No description provided for @bankMessagesNotifyBody.
  ///
  /// In en, this message translates to:
  /// **'Open Qima to check them before they’re added.'**
  String get bankMessagesNotifyBody;

  /// No description provided for @bankMessagesAutoAdded.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Added 1 transaction from a bank message} other{Added {count} transactions from bank messages}}'**
  String bankMessagesAutoAdded(int count);

  /// No description provided for @bankMessagesAutoAdd.
  ///
  /// In en, this message translates to:
  /// **'Add the ones Qima is sure of'**
  String get bankMessagesAutoAdd;

  /// No description provided for @bankMessagesAutoAddHint.
  ///
  /// In en, this message translates to:
  /// **'When a message names its account and nothing needs checking, it’s added right away, with Undo. The rest wait for you.'**
  String get bankMessagesAutoAddHint;

  /// No description provided for @bankMessagesOfferTitle.
  ///
  /// In en, this message translates to:
  /// **'Add purchases from your bank’s texts'**
  String get bankMessagesOfferTitle;

  /// No description provided for @bankMessagesOfferBody.
  ///
  /// In en, this message translates to:
  /// **'Qima can read new bank messages on this phone and suggest each one as a transaction in its own account. Messages are read on this device only.'**
  String get bankMessagesOfferBody;

  /// No description provided for @bankMessagesOfferAllow.
  ///
  /// In en, this message translates to:
  /// **'Allow'**
  String get bankMessagesOfferAllow;

  /// No description provided for @bankMessagesOfferLater.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get bankMessagesOfferLater;

  /// No description provided for @bankMessagesFound.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No bank messages found} =1{1 bank message to check} other{{count} bank messages to check}}'**
  String bankMessagesFound(int count);

  /// No description provided for @importBannerTitle.
  ///
  /// In en, this message translates to:
  /// **'Shared to Qima'**
  String get importBannerTitle;

  /// No description provided for @importReviewTitle.
  ///
  /// In en, this message translates to:
  /// **'Review import'**
  String get importReviewTitle;

  /// No description provided for @importIntoAccount.
  ///
  /// In en, this message translates to:
  /// **'Statement of'**
  String get importIntoAccount;

  /// No description provided for @importNoAccountTitle.
  ///
  /// In en, this message translates to:
  /// **'Add the account first'**
  String get importNoAccountTitle;

  /// No description provided for @importNoAccountBody.
  ///
  /// In en, this message translates to:
  /// **'Add the bank account or card this statement is from, then come back here.'**
  String get importNoAccountBody;

  /// No description provided for @importNoAccountMessagesBody.
  ///
  /// In en, this message translates to:
  /// **'Add the bank account or card these messages are from, then come back here.'**
  String get importNoAccountMessagesBody;

  /// No description provided for @importAddCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Add} =1{Add 1 transaction} other{Add {count} transactions}}'**
  String importAddCount(int count);

  /// No description provided for @importAdded.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 transaction added} other{{count} transactions added}}'**
  String importAdded(int count);

  /// No description provided for @importDiscardAll.
  ///
  /// In en, this message translates to:
  /// **'Discard all'**
  String get importDiscardAll;

  /// Review button when no rows are ticked but the statement balance will be set
  ///
  /// In en, this message translates to:
  /// **'Apply the balance'**
  String get importApplyBalance;

  /// No description provided for @importDiscardConfirm.
  ///
  /// In en, this message translates to:
  /// **'Discard these files? Nothing from them is added.'**
  String get importDiscardConfirm;

  /// No description provided for @importDiscard.
  ///
  /// In en, this message translates to:
  /// **'Discard'**
  String get importDiscard;

  /// No description provided for @importRemoveFile.
  ///
  /// In en, this message translates to:
  /// **'Remove file'**
  String get importRemoveFile;

  /// No description provided for @importAddRow.
  ///
  /// In en, this message translates to:
  /// **'Add this transaction'**
  String get importAddRow;

  /// No description provided for @importSkipRow.
  ///
  /// In en, this message translates to:
  /// **'Skip this transaction'**
  String get importSkipRow;

  /// No description provided for @importFlagInBook.
  ///
  /// In en, this message translates to:
  /// **'Already in Qima'**
  String get importFlagInBook;

  /// No description provided for @importFlagMaybeInBook.
  ///
  /// In en, this message translates to:
  /// **'Same amount as {merchant} on {date}: check it isn\'t the same'**
  String importFlagMaybeInBook(String merchant, String date);

  /// No description provided for @importBetweenAccounts.
  ///
  /// In en, this message translates to:
  /// **'Between your accounts'**
  String get importBetweenAccounts;

  /// No description provided for @importTransferWith.
  ///
  /// In en, this message translates to:
  /// **'Transfer · {name}'**
  String importTransferWith(String name);

  /// No description provided for @importRowName.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get importRowName;

  /// No description provided for @importFlagRepeated.
  ///
  /// In en, this message translates to:
  /// **'Also in another file'**
  String get importFlagRepeated;

  /// No description provided for @importFlagCloseAmount.
  ///
  /// In en, this message translates to:
  /// **'Close to {merchant} on {date}, charged in another currency: check it isn\'t the same'**
  String importFlagCloseAmount(String merchant, String date);

  /// No description provided for @importFlagOtherAccount.
  ///
  /// In en, this message translates to:
  /// **'Already in {account}'**
  String importFlagOtherAccount(String account);

  /// No description provided for @importOverlap.
  ///
  /// In en, this message translates to:
  /// **'{count} of {total} rows are already in Qima: this file overlaps one you imported'**
  String importOverlap(int count, int total);

  /// No description provided for @importFlagCurrency.
  ///
  /// In en, this message translates to:
  /// **'In {currency}, not the account\'s currency'**
  String importFlagCurrency(String currency);

  /// No description provided for @importDateGuessed.
  ///
  /// In en, this message translates to:
  /// **'No date found: set to the day it was shared'**
  String get importDateGuessed;

  /// No description provided for @importSignGuessed.
  ///
  /// In en, this message translates to:
  /// **'Check: in or out?'**
  String get importSignGuessed;

  /// No description provided for @importFlagNotTransaction.
  ///
  /// In en, this message translates to:
  /// **'Looks like the bank\'s own text, not a transaction'**
  String get importFlagNotTransaction;

  /// No description provided for @importRefCard.
  ///
  /// In en, this message translates to:
  /// **'Card •••• {last4}'**
  String importRefCard(String last4);

  /// No description provided for @importRefAccount.
  ///
  /// In en, this message translates to:
  /// **'Account •••• {last4}'**
  String importRefAccount(String last4);

  /// No description provided for @importRefIban.
  ///
  /// In en, this message translates to:
  /// **'IBAN •••• {last4}'**
  String importRefIban(String last4);

  /// No description provided for @importBalances.
  ///
  /// In en, this message translates to:
  /// **'Opening {opening} → closing {closing}'**
  String importBalances(String opening, String closing);

  /// No description provided for @importAddsUp.
  ///
  /// In en, this message translates to:
  /// **'The ticked rows match the statement\'s opening and closing balances'**
  String get importAddsUp;

  /// No description provided for @importGap.
  ///
  /// In en, this message translates to:
  /// **'{amount} not accounted for: check for a missed row'**
  String importGap(String amount);

  /// No description provided for @importOpeningBalance.
  ///
  /// In en, this message translates to:
  /// **'Add the opening balance: {amount}'**
  String importOpeningBalance(String amount);

  /// No description provided for @importMatchBalance.
  ///
  /// In en, this message translates to:
  /// **'Bring the balance to {amount}'**
  String importMatchBalance(String amount);

  /// No description provided for @importBalanceDetail.
  ///
  /// In en, this message translates to:
  /// **'As the statement shows on {date}. Without it, Qima would have {tracked}.'**
  String importBalanceDetail(String date, String tracked);

  /// No description provided for @importStatusReading.
  ///
  /// In en, this message translates to:
  /// **'Reading…'**
  String get importStatusReading;

  /// No description provided for @importStatusWaiting.
  ///
  /// In en, this message translates to:
  /// **'Waiting'**
  String get importStatusWaiting;

  /// No description provided for @importStatusAlready.
  ///
  /// In en, this message translates to:
  /// **'Imported before'**
  String get importStatusAlready;

  /// No description provided for @importStatusUnsupported.
  ///
  /// In en, this message translates to:
  /// **'Qima can\'t read this kind of file'**
  String get importStatusUnsupported;

  /// No description provided for @importStatusUnreadable.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t read this file'**
  String get importStatusUnreadable;

  /// No description provided for @importStatusNothing.
  ///
  /// In en, this message translates to:
  /// **'No transactions found in this file'**
  String get importStatusNothing;

  /// No description provided for @importRowFound.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 found} other{{count} found}}'**
  String importRowFound(int count);

  /// No description provided for @importEditRow.
  ///
  /// In en, this message translates to:
  /// **'Transaction'**
  String get importEditRow;

  /// No description provided for @importCategory.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get importCategory;

  /// No description provided for @importRowOriginal.
  ///
  /// In en, this message translates to:
  /// **'Original message'**
  String get importRowOriginal;

  /// No description provided for @importRowRead.
  ///
  /// In en, this message translates to:
  /// **'What Qima read'**
  String get importRowRead;

  /// No description provided for @importNothingSelected.
  ///
  /// In en, this message translates to:
  /// **'Tick the transactions to add.'**
  String get importNothingSelected;

  /// No description provided for @importReadOnDevice.
  ///
  /// In en, this message translates to:
  /// **'Read on this device. Files are deleted once imported.'**
  String get importReadOnDevice;

  /// Tip on the import review when a bank message from an iOS Shortcuts automation came without its sender
  ///
  /// In en, this message translates to:
  /// **'Messages without a sender all go to one account. Pass the Sender to Qima’s action in your Shortcuts automation.'**
  String get importMessageNoSender;

  /// No description provided for @importEmpty.
  ///
  /// In en, this message translates to:
  /// **'Nothing waiting'**
  String get importEmpty;

  /// Categories: catUncategorized
  ///
  /// In en, this message translates to:
  /// **'Uncategorized'**
  String get catUncategorized;

  /// Categories: catUncategorizedIncome
  ///
  /// In en, this message translates to:
  /// **'Uncategorized income'**
  String get catUncategorizedIncome;

  /// Categories: toCategorizeTitle
  ///
  /// In en, this message translates to:
  /// **'To categorize'**
  String get toCategorizeTitle;

  /// Categories: toCategorizeCount
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 to categorize} other{{count} to categorize}}'**
  String toCategorizeCount(int count);

  /// Categories: toCategorizeHint
  ///
  /// In en, this message translates to:
  /// **'Pick a category once for each name. Imports from that name use it from now on.'**
  String get toCategorizeHint;

  /// Categories: toCategorizeEmpty
  ///
  /// In en, this message translates to:
  /// **'Everything has a category.'**
  String get toCategorizeEmpty;

  /// Categories: toCategorizeAlso
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Also put 1 earlier entry from {name} in {category}? It is in {from} now.} other{Also put {count} earlier entries from {name} in {category}? They are in {from} now.}}'**
  String toCategorizeAlso(int count, String name, String category, String from);

  /// Categories: toCategorizeAlsoYes
  ///
  /// In en, this message translates to:
  /// **'Move them'**
  String get toCategorizeAlsoYes;

  /// Categories: categoriesLearned
  ///
  /// In en, this message translates to:
  /// **'Learned from your choices'**
  String get categoriesLearned;

  /// Categories: categoriesForgetTitle
  ///
  /// In en, this message translates to:
  /// **'Forget this choice?'**
  String get categoriesForgetTitle;

  /// Categories: categoriesForgetMessage
  ///
  /// In en, this message translates to:
  /// **'Imports from {name} will no longer go to {category} on their own. Entries already there stay.'**
  String categoriesForgetMessage(String name, String category);

  /// Categories: categoriesForget
  ///
  /// In en, this message translates to:
  /// **'Forget'**
  String get categoriesForget;

  /// A price row's mark while its market is shut.
  ///
  /// In en, this message translates to:
  /// **'Closed'**
  String get marketClosed;

  /// No description provided for @marketClosedOpens.
  ///
  /// In en, this message translates to:
  /// **'Market closed · opens {time}'**
  String marketClosedOpens(String time);

  /// No description provided for @marketOpenCloses.
  ///
  /// In en, this message translates to:
  /// **'Market open · closes {time}'**
  String marketOpenCloses(String time);

  /// The detail screen's line when the next opening is unknown.
  ///
  /// In en, this message translates to:
  /// **'Market closed'**
  String get marketClosedLong;

  /// No description provided for @holdingsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 holding} other{{count} holdings}}'**
  String holdingsCount(int count);

  /// Under the holdings total on Home: when prices were last fetched.
  ///
  /// In en, this message translates to:
  /// **'prices {time}'**
  String pricesAt(String time);

  /// No description provided for @balanceWayTransaction.
  ///
  /// In en, this message translates to:
  /// **'Add a transaction'**
  String get balanceWayTransaction;

  /// No description provided for @balanceWayTransactionDetail.
  ///
  /// In en, this message translates to:
  /// **'The difference counts as spending or income in {other}'**
  String balanceWayTransactionDetail(String other);

  /// No description provided for @balanceWayOpening.
  ///
  /// In en, this message translates to:
  /// **'Change the opening balance'**
  String get balanceWayOpening;

  /// No description provided for @balanceWayOpeningDetail.
  ///
  /// In en, this message translates to:
  /// **'From its first day, not as spending or income'**
  String get balanceWayOpeningDetail;

  /// Under the figure in the middle of a donut: what is left after subtracting one side from the other.
  ///
  /// In en, this message translates to:
  /// **'Net'**
  String get netLabel;

  /// No description provided for @planOut.
  ///
  /// In en, this message translates to:
  /// **'Going out'**
  String get planOut;

  /// No description provided for @planIn.
  ///
  /// In en, this message translates to:
  /// **'Coming in'**
  String get planIn;

  /// No description provided for @planRepeat.
  ///
  /// In en, this message translates to:
  /// **'Repeats'**
  String get planRepeat;

  /// No description provided for @planRepeatOnce.
  ///
  /// In en, this message translates to:
  /// **'Once'**
  String get planRepeatOnce;

  /// No description provided for @planRepeatWeekly.
  ///
  /// In en, this message translates to:
  /// **'Every week'**
  String get planRepeatWeekly;

  /// No description provided for @planRepeatMonthly.
  ///
  /// In en, this message translates to:
  /// **'Every month'**
  String get planRepeatMonthly;

  /// No description provided for @planRepeatQuarterly.
  ///
  /// In en, this message translates to:
  /// **'Every 3 months'**
  String get planRepeatQuarterly;

  /// No description provided for @planRepeatYearly.
  ///
  /// In en, this message translates to:
  /// **'Every year'**
  String get planRepeatYearly;

  /// No description provided for @planDate.
  ///
  /// In en, this message translates to:
  /// **'Due on'**
  String get planDate;

  /// No description provided for @planTimes.
  ///
  /// In en, this message translates to:
  /// **'Number of payments'**
  String get planTimes;

  /// No description provided for @planTimesHelp.
  ///
  /// In en, this message translates to:
  /// **'Leave empty for no end, or 4 for an installment plan in 4 parts.'**
  String get planTimesHelp;

  /// No description provided for @planPaidInto.
  ///
  /// In en, this message translates to:
  /// **'Paid into'**
  String get planPaidInto;

  /// No description provided for @planRemind.
  ///
  /// In en, this message translates to:
  /// **'Remind me the day before'**
  String get planRemind;

  /// No description provided for @planLeft.
  ///
  /// In en, this message translates to:
  /// **'{left} of {total} left'**
  String planLeft(int left, int total);

  /// No description provided for @planFinished.
  ///
  /// In en, this message translates to:
  /// **'Finished'**
  String get planFinished;

  /// No description provided for @planOverdue.
  ///
  /// In en, this message translates to:
  /// **'Overdue since {date}'**
  String planOverdue(String date);

  /// No description provided for @planRecord.
  ///
  /// In en, this message translates to:
  /// **'Record'**
  String get planRecord;

  /// No description provided for @planSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip this one'**
  String get planSkip;

  /// No description provided for @planDueTomorrow.
  ///
  /// In en, this message translates to:
  /// **'{name} is due tomorrow'**
  String planDueTomorrow(String name);

  /// No description provided for @planExpectedTomorrow.
  ///
  /// In en, this message translates to:
  /// **'{name} is expected tomorrow'**
  String planExpectedTomorrow(String name);

  /// No description provided for @planReminderBody.
  ///
  /// In en, this message translates to:
  /// **'Open Qima to record it when it happens.'**
  String get planReminderBody;

  /// No description provided for @plannedThisMonth.
  ///
  /// In en, this message translates to:
  /// **'{amount} still planned this month'**
  String plannedThisMonth(String amount);

  /// No description provided for @categoryNew.
  ///
  /// In en, this message translates to:
  /// **'New category…'**
  String get categoryNew;

  /// No description provided for @categoryNewTitle.
  ///
  /// In en, this message translates to:
  /// **'New category'**
  String get categoryNewTitle;

  /// No description provided for @planEdit.
  ///
  /// In en, this message translates to:
  /// **'Change it'**
  String get planEdit;

  /// No description provided for @accountNumberAccount.
  ///
  /// In en, this message translates to:
  /// **'Account number'**
  String get accountNumberAccount;

  /// No description provided for @accountNumberIban.
  ///
  /// In en, this message translates to:
  /// **'IBAN'**
  String get accountNumberIban;

  /// No description provided for @accountNumberCard.
  ///
  /// In en, this message translates to:
  /// **'Card number'**
  String get accountNumberCard;

  /// No description provided for @accountNumberHelp.
  ///
  /// In en, this message translates to:
  /// **'The last 4 digits are enough. Qima keeps only the last 4, to match statements and bank messages to this account.'**
  String get accountNumberHelp;

  /// No description provided for @accountNumberShort.
  ///
  /// In en, this message translates to:
  /// **'Enter at least the last 4 digits'**
  String get accountNumberShort;

  /// No description provided for @applePaySetUp.
  ///
  /// In en, this message translates to:
  /// **'Apple Pay payments'**
  String get applePaySetUp;

  /// No description provided for @applePayIntro.
  ///
  /// In en, this message translates to:
  /// **'Each Apple Pay payment can come to Qima as you pay, even from cards that never text you.'**
  String get applePayIntro;

  /// No description provided for @applePayStep1.
  ///
  /// In en, this message translates to:
  /// **'In Shortcuts, go to Automation, tap + and choose Wallet.'**
  String get applePayStep1;

  /// No description provided for @applePayStep2.
  ///
  /// In en, this message translates to:
  /// **'Pick your cards, then choose Run Immediately.'**
  String get applePayStep2;

  /// No description provided for @applePayStep3.
  ///
  /// In en, this message translates to:
  /// **'Add Qima’s “Add a Wallet payment” action.'**
  String get applePayStep3;

  /// No description provided for @applePayStep4.
  ///
  /// In en, this message translates to:
  /// **'Set its Amount, Merchant and Card to the Shortcut Input’s Amount, Merchant and Card or Pass.'**
  String get applePayStep4;

  /// No description provided for @entryMarkAs.
  ///
  /// In en, this message translates to:
  /// **'Mark as'**
  String get entryMarkAs;

  /// No description provided for @splitByAmount.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get splitByAmount;

  /// No description provided for @splitByEqually.
  ///
  /// In en, this message translates to:
  /// **'Equally'**
  String get splitByEqually;

  /// No description provided for @splitByPercent.
  ///
  /// In en, this message translates to:
  /// **'Percent'**
  String get splitByPercent;

  /// No description provided for @splitByShares.
  ///
  /// In en, this message translates to:
  /// **'Shares'**
  String get splitByShares;

  /// No description provided for @splitYou.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get splitYou;

  /// No description provided for @tplHoldingTrade.
  ///
  /// In en, this message translates to:
  /// **'Holdings trade'**
  String get tplHoldingTrade;

  /// No description provided for @sysHoldings.
  ///
  /// In en, this message translates to:
  /// **'Holdings'**
  String get sysHoldings;

  /// No description provided for @holdingPaidFrom.
  ///
  /// In en, this message translates to:
  /// **'Paid from'**
  String get holdingPaidFrom;

  /// No description provided for @holdingPaidInto.
  ///
  /// In en, this message translates to:
  /// **'Paid into'**
  String get holdingPaidInto;

  /// No description provided for @holdingNoCash.
  ///
  /// In en, this message translates to:
  /// **'No cash moved (already held)'**
  String get holdingNoCash;

  /// No description provided for @holdingCashHelp.
  ///
  /// In en, this message translates to:
  /// **'Takes the amount off this account so it isn\'t counted twice.'**
  String get holdingCashHelp;

  /// No description provided for @entryFromHoldings.
  ///
  /// In en, this message translates to:
  /// **'This came from a holdings trade. Change or delete it in Holdings.'**
  String get entryFromHoldings;

  /// No description provided for @settingsAiApps.
  ///
  /// In en, this message translates to:
  /// **'AI apps'**
  String get settingsAiApps;

  /// No description provided for @aiAppsToggle.
  ///
  /// In en, this message translates to:
  /// **'Let AI apps read Qima'**
  String get aiAppsToggle;

  /// No description provided for @aiAppsFooter.
  ///
  /// In en, this message translates to:
  /// **'Claude and other AI apps on this computer that support MCP can read your accounts, transactions, budget and net worth. They can\'t change anything. What they read goes to that app\'s AI service. Account, card and IBAN numbers and account notes are never shared, and turning this off removes the shared copy.'**
  String get aiAppsFooter;

  /// No description provided for @aiAppsSetupTitle.
  ///
  /// In en, this message translates to:
  /// **'Add Qima to your AI app'**
  String get aiAppsSetupTitle;

  /// No description provided for @aiAppsSetupBody.
  ///
  /// In en, this message translates to:
  /// **'In Claude Desktop, open Settings, then Developer, then Edit Config, and add this to the file. Other apps that support MCP use the same command and arguments.'**
  String get aiAppsSetupBody;

  /// No description provided for @aiAppsCopy.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get aiAppsCopy;

  /// No description provided for @aiAppsCopied.
  ///
  /// In en, this message translates to:
  /// **'Copied'**
  String get aiAppsCopied;

  /// No description provided for @aiAppsFreshness.
  ///
  /// In en, this message translates to:
  /// **'The copy updates while Qima is open.'**
  String get aiAppsFreshness;

  /// No description provided for @aiAppsNoHelper.
  ///
  /// In en, this message translates to:
  /// **'The connector isn\'t in this copy of Qima. Install Qima from the store or the website to use it.'**
  String get aiAppsNoHelper;

  /// No description provided for @aiAppsAddToggle.
  ///
  /// In en, this message translates to:
  /// **'Let AI apps add transactions'**
  String get aiAppsAddToggle;

  /// No description provided for @aiAppsAddFooter.
  ///
  /// In en, this message translates to:
  /// **'An AI app can hand transactions to Qima. They wait in the import review, and nothing is saved until you check them and choose the account. Turning this off keeps what is already waiting.'**
  String get aiAppsAddFooter;

  /// No description provided for @setupWelcomeTitle.
  ///
  /// In en, this message translates to:
  /// **'Let’s set Qima up for you'**
  String get setupWelcomeTitle;

  /// No description provided for @setupWelcomeBody.
  ///
  /// In en, this message translates to:
  /// **'Answer a few questions and Qima shows only what you need. It takes about a minute.'**
  String get setupWelcomeBody;

  /// No description provided for @setupWelcomeNoAccount.
  ///
  /// In en, this message translates to:
  /// **'No account needed'**
  String get setupWelcomeNoAccount;

  /// No description provided for @setupWelcomeOnDevice.
  ///
  /// In en, this message translates to:
  /// **'Your answers stay on this device'**
  String get setupWelcomeOnDevice;

  /// No description provided for @setupWelcomeChangeLater.
  ///
  /// In en, this message translates to:
  /// **'Change anything later in Settings'**
  String get setupWelcomeChangeLater;

  /// No description provided for @setupWelcomeSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip, I’ll set it up myself'**
  String get setupWelcomeSkip;

  /// No description provided for @setupChosen.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Nothing chosen} other{{count} chosen}}'**
  String setupChosen(int count);

  /// No description provided for @setupListSeparator.
  ///
  /// In en, this message translates to:
  /// **', '**
  String get setupListSeparator;

  /// No description provided for @setupCurrencyTitle.
  ///
  /// In en, this message translates to:
  /// **'What is your main currency?'**
  String get setupCurrencyTitle;

  /// No description provided for @setupCurrencyBody.
  ///
  /// In en, this message translates to:
  /// **'Totals, budgets and prices are shown in it.'**
  String get setupCurrencyBody;

  /// No description provided for @setupCurrencyFromRegion.
  ///
  /// In en, this message translates to:
  /// **'From your region'**
  String get setupCurrencyFromRegion;

  /// No description provided for @setupCurrencyMore.
  ///
  /// In en, this message translates to:
  /// **'More currencies'**
  String get setupCurrencyMore;

  /// No description provided for @setupUsesTitle.
  ///
  /// In en, this message translates to:
  /// **'How do you want to use Qima?'**
  String get setupUsesTitle;

  /// No description provided for @setupChooseAll.
  ///
  /// In en, this message translates to:
  /// **'Choose all that apply.'**
  String get setupChooseAll;

  /// No description provided for @setupUseMoney.
  ///
  /// In en, this message translates to:
  /// **'Manage my money'**
  String get setupUseMoney;

  /// No description provided for @setupUseMoneyBody.
  ///
  /// In en, this message translates to:
  /// **'Spending, accounts, budgets and bills'**
  String get setupUseMoneyBody;

  /// No description provided for @setupUsePortfolio.
  ///
  /// In en, this message translates to:
  /// **'Manage my portfolio'**
  String get setupUsePortfolio;

  /// No description provided for @setupUsePortfolioBody.
  ///
  /// In en, this message translates to:
  /// **'What I hold, what it cost and what it is worth'**
  String get setupUsePortfolioBody;

  /// No description provided for @setupUsePrices.
  ///
  /// In en, this message translates to:
  /// **'Watch prices'**
  String get setupUsePrices;

  /// No description provided for @setupUsePricesBody.
  ///
  /// In en, this message translates to:
  /// **'Gold, stocks, currencies and alerts'**
  String get setupUsePricesBody;

  /// No description provided for @setupUseNetWorth.
  ///
  /// In en, this message translates to:
  /// **'Know my net worth'**
  String get setupUseNetWorth;

  /// No description provided for @setupUseNetWorthBody.
  ///
  /// In en, this message translates to:
  /// **'Everything I own and owe, in one number'**
  String get setupUseNetWorthBody;

  /// No description provided for @setupUseZakat.
  ///
  /// In en, this message translates to:
  /// **'Work out my zakat'**
  String get setupUseZakat;

  /// No description provided for @setupUseZakatBody.
  ///
  /// In en, this message translates to:
  /// **'Over my holdings, cash and debts'**
  String get setupUseZakatBody;

  /// No description provided for @setupProductsTitle.
  ///
  /// In en, this message translates to:
  /// **'What do you invest in or follow?'**
  String get setupProductsTitle;

  /// No description provided for @setupProductsBody.
  ///
  /// In en, this message translates to:
  /// **'Qima suggests prices to watch from your choices.'**
  String get setupProductsBody;

  /// No description provided for @setupProductMetals.
  ///
  /// In en, this message translates to:
  /// **'Gold and silver'**
  String get setupProductMetals;

  /// No description provided for @setupProductMetalsBody.
  ///
  /// In en, this message translates to:
  /// **'Bars, coins and jewellery, by karat'**
  String get setupProductMetalsBody;

  /// No description provided for @setupProductStocks.
  ///
  /// In en, this message translates to:
  /// **'Stocks'**
  String get setupProductStocks;

  /// No description provided for @setupProductStocksBody.
  ///
  /// In en, this message translates to:
  /// **'Shares you own or follow'**
  String get setupProductStocksBody;

  /// No description provided for @setupProductCurrencies.
  ///
  /// In en, this message translates to:
  /// **'Currencies'**
  String get setupProductCurrencies;

  /// No description provided for @setupProductCurrenciesBody.
  ///
  /// In en, this message translates to:
  /// **'Dollar, euro and riyal rates'**
  String get setupProductCurrenciesBody;

  /// No description provided for @setupProductCrypto.
  ///
  /// In en, this message translates to:
  /// **'Crypto'**
  String get setupProductCrypto;

  /// No description provided for @setupProductCryptoBody.
  ///
  /// In en, this message translates to:
  /// **'Bitcoin, Ethereum and others'**
  String get setupProductCryptoBody;

  /// No description provided for @setupProductIndices.
  ///
  /// In en, this message translates to:
  /// **'Indices'**
  String get setupProductIndices;

  /// No description provided for @setupProductIndicesBody.
  ///
  /// In en, this message translates to:
  /// **'S&P 500, Nasdaq and others'**
  String get setupProductIndicesBody;

  /// No description provided for @setupProductProperty.
  ///
  /// In en, this message translates to:
  /// **'Property and other'**
  String get setupProductProperty;

  /// No description provided for @setupProductPropertyBody.
  ///
  /// In en, this message translates to:
  /// **'A home, land, a car or a business'**
  String get setupProductPropertyBody;

  /// No description provided for @setupPricesTitle.
  ///
  /// In en, this message translates to:
  /// **'Start with these prices'**
  String get setupPricesTitle;

  /// No description provided for @setupPricesBody.
  ///
  /// In en, this message translates to:
  /// **'Picked from your choices and shown in {currency}. Untick any you do not want.'**
  String setupPricesBody(String currency);

  /// No description provided for @setupPricesAdd.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Add to my watchlist} =1{Add 1 to my watchlist} other{Add {count} to my watchlist}}'**
  String setupPricesAdd(int count);

  /// No description provided for @setupPricesNotNow.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get setupPricesNotNow;

  /// No description provided for @setupGoalsTitle.
  ///
  /// In en, this message translates to:
  /// **'What do you want from your money?'**
  String get setupGoalsTitle;

  /// No description provided for @setupGoalWhere.
  ///
  /// In en, this message translates to:
  /// **'Know where my money goes'**
  String get setupGoalWhere;

  /// No description provided for @setupGoalWhereBody.
  ///
  /// In en, this message translates to:
  /// **'Spending by category, every month'**
  String get setupGoalWhereBody;

  /// No description provided for @setupGoalSave.
  ///
  /// In en, this message translates to:
  /// **'Save more each month'**
  String get setupGoalSave;

  /// No description provided for @setupGoalSaveBody.
  ///
  /// In en, this message translates to:
  /// **'Money in, money out and what is left over'**
  String get setupGoalSaveBody;

  /// No description provided for @setupGoalBudget.
  ///
  /// In en, this message translates to:
  /// **'Stick to a budget'**
  String get setupGoalBudget;

  /// No description provided for @setupGoalBudgetBody.
  ///
  /// In en, this message translates to:
  /// **'A monthly amount for each category'**
  String get setupGoalBudgetBody;

  /// No description provided for @setupGoalBills.
  ///
  /// In en, this message translates to:
  /// **'Never miss a bill'**
  String get setupGoalBills;

  /// No description provided for @setupGoalBillsBody.
  ///
  /// In en, this message translates to:
  /// **'Bills and installments before they are due'**
  String get setupGoalBillsBody;

  /// No description provided for @setupGoalPeople.
  ///
  /// In en, this message translates to:
  /// **'Track who owes me'**
  String get setupGoalPeople;

  /// No description provided for @setupGoalPeopleBody.
  ///
  /// In en, this message translates to:
  /// **'Money lent and borrowed, by person'**
  String get setupGoalPeopleBody;

  /// No description provided for @setupCaptureTitle.
  ///
  /// In en, this message translates to:
  /// **'How will you add your spending?'**
  String get setupCaptureTitle;

  /// No description provided for @setupCaptureBody.
  ///
  /// In en, this message translates to:
  /// **'You can use more than one.'**
  String get setupCaptureBody;

  /// No description provided for @setupCaptureType.
  ///
  /// In en, this message translates to:
  /// **'Type or say it'**
  String get setupCaptureType;

  /// No description provided for @setupCaptureTypeBody.
  ///
  /// In en, this message translates to:
  /// **'“Coffee 85 from cash” becomes a transaction'**
  String get setupCaptureTypeBody;

  /// No description provided for @setupCaptureMessages.
  ///
  /// In en, this message translates to:
  /// **'Read my bank messages'**
  String get setupCaptureMessages;

  /// No description provided for @setupCaptureMessagesBody.
  ///
  /// In en, this message translates to:
  /// **'Each bank message becomes a transaction to review'**
  String get setupCaptureMessagesBody;

  /// No description provided for @setupCaptureStatement.
  ///
  /// In en, this message translates to:
  /// **'Import a statement'**
  String get setupCaptureStatement;

  /// No description provided for @setupCaptureStatementBody.
  ///
  /// In en, this message translates to:
  /// **'A PDF, Excel or CSV file, or a screenshot'**
  String get setupCaptureStatementBody;

  /// No description provided for @setupCapturePrivacy.
  ///
  /// In en, this message translates to:
  /// **'Messages and files are read on this device. Nothing is uploaded.'**
  String get setupCapturePrivacy;

  /// No description provided for @setupSummaryTitle.
  ///
  /// In en, this message translates to:
  /// **'Qima is ready'**
  String get setupSummaryTitle;

  /// No description provided for @setupSummaryBody.
  ///
  /// In en, this message translates to:
  /// **'This is what your answers set up. Tap a row to change it.'**
  String get setupSummaryBody;

  /// No description provided for @setupSummaryCurrency.
  ///
  /// In en, this message translates to:
  /// **'Main currency'**
  String get setupSummaryCurrency;

  /// No description provided for @setupSummaryHome.
  ///
  /// In en, this message translates to:
  /// **'On your Home'**
  String get setupSummaryHome;

  /// No description provided for @setupSummaryFeatures.
  ///
  /// In en, this message translates to:
  /// **'Turned on'**
  String get setupSummaryFeatures;

  /// No description provided for @setupSummaryNothingNew.
  ///
  /// In en, this message translates to:
  /// **'Nothing extra'**
  String get setupSummaryNothingNew;

  /// No description provided for @setupSummaryWatchlist.
  ///
  /// In en, this message translates to:
  /// **'Watchlist'**
  String get setupSummaryWatchlist;

  /// No description provided for @setupSummaryWatchlistKept.
  ///
  /// In en, this message translates to:
  /// **'Left as it is'**
  String get setupSummaryWatchlistKept;

  /// No description provided for @setupSummaryPrices.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 price} other{{count} prices}}'**
  String setupSummaryPrices(int count);

  /// No description provided for @setupSummaryCapture.
  ///
  /// In en, this message translates to:
  /// **'Adding spending'**
  String get setupSummaryCapture;

  /// No description provided for @setupSummaryLater.
  ///
  /// In en, this message translates to:
  /// **'You can change any of this later in Settings.'**
  String get setupSummaryLater;

  /// No description provided for @setupSummaryTour.
  ///
  /// In en, this message translates to:
  /// **'Show me around'**
  String get setupSummaryTour;

  /// No description provided for @setupSummaryGoHome.
  ///
  /// In en, this message translates to:
  /// **'Go to Home'**
  String get setupSummaryGoHome;

  /// No description provided for @tourTabsTitle.
  ///
  /// In en, this message translates to:
  /// **'Three places'**
  String get tourTabsTitle;

  /// No description provided for @tourTabsBody.
  ///
  /// In en, this message translates to:
  /// **'Home is where you stand. Money is where it goes. Prices is the market.'**
  String get tourTabsBody;

  /// No description provided for @tourAddTitle.
  ///
  /// In en, this message translates to:
  /// **'Add anything from here'**
  String get tourAddTitle;

  /// No description provided for @tourAddBody.
  ///
  /// In en, this message translates to:
  /// **'A transaction, an account, a holding or a price. You can type it or say it.'**
  String get tourAddBody;

  /// No description provided for @tourMoneyTitle.
  ///
  /// In en, this message translates to:
  /// **'Your month at a glance'**
  String get tourMoneyTitle;

  /// No description provided for @tourMoneyBody.
  ///
  /// In en, this message translates to:
  /// **'Money in, money out and what is left over, month by month.'**
  String get tourMoneyBody;

  /// No description provided for @tourPricesTitle.
  ///
  /// In en, this message translates to:
  /// **'Tap a price for its chart'**
  String get tourPricesTitle;

  /// No description provided for @tourPricesBody.
  ///
  /// In en, this message translates to:
  /// **'Set an alert there and Qima tells you when it crosses a level.'**
  String get tourPricesBody;

  /// No description provided for @tourStepOf.
  ///
  /// In en, this message translates to:
  /// **'{step} of {total}'**
  String tourStepOf(int step, int total);

  /// No description provided for @tourSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip tour'**
  String get tourSkip;

  /// No description provided for @tourNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get tourNext;

  /// No description provided for @startCardTitle.
  ///
  /// In en, this message translates to:
  /// **'Get started'**
  String get startCardTitle;

  /// No description provided for @startCardProgress.
  ///
  /// In en, this message translates to:
  /// **'{done} of {total}'**
  String startCardProgress(int done, int total);

  /// No description provided for @startCardSetUp.
  ///
  /// In en, this message translates to:
  /// **'Set up Qima'**
  String get startCardSetUp;

  /// No description provided for @startCardDismiss.
  ///
  /// In en, this message translates to:
  /// **'Hide Get started'**
  String get startCardDismiss;

  /// No description provided for @startTaskAccount.
  ///
  /// In en, this message translates to:
  /// **'Add your first account'**
  String get startTaskAccount;

  /// No description provided for @startTaskTransaction.
  ///
  /// In en, this message translates to:
  /// **'Record a transaction'**
  String get startTaskTransaction;

  /// No description provided for @startTaskHolding.
  ///
  /// In en, this message translates to:
  /// **'Add what you hold'**
  String get startTaskHolding;

  /// No description provided for @startTaskAsset.
  ///
  /// In en, this message translates to:
  /// **'Add a property, a car or another asset'**
  String get startTaskAsset;

  /// No description provided for @startTaskAlert.
  ///
  /// In en, this message translates to:
  /// **'Set a price alert'**
  String get startTaskAlert;

  /// No description provided for @startTaskBankMessages.
  ///
  /// In en, this message translates to:
  /// **'Set up bank messages'**
  String get startTaskBankMessages;

  /// No description provided for @settingsHelpRunSetup.
  ///
  /// In en, this message translates to:
  /// **'Run setup again'**
  String get settingsHelpRunSetup;

  /// No description provided for @settingsHelpRunSetupSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Answer the setup questions again. Nothing you use is turned off.'**
  String get settingsHelpRunSetupSubtitle;

  /// Scrub callout: change from the first price in view to the touched one.
  ///
  /// In en, this message translates to:
  /// **'{change} since {date}'**
  String chartSince(String change, String date);

  /// Pill on a zoomed price chart that shows the whole range again.
  ///
  /// In en, this message translates to:
  /// **'Reset zoom'**
  String get chartResetZoom;

  /// Chip under a price chart that picks another asset to draw against this one.
  ///
  /// In en, this message translates to:
  /// **'Compare'**
  String get chartCompare;

  /// What a comparison's chip under the price chart does when tapped.
  ///
  /// In en, this message translates to:
  /// **'Stop comparing with {name}'**
  String chartStopComparingWith(String name);

  /// Title of the screen that picks the asset to compare a price with.
  ///
  /// In en, this message translates to:
  /// **'Compare with'**
  String get comparePickerTitle;

  /// Section of the compare picker: gold, the US dollar and the S&P 500.
  ///
  /// In en, this message translates to:
  /// **'Suggested'**
  String get comparePickerSuggested;

  /// Section of the compare picker: what the person watches and holds.
  ///
  /// In en, this message translates to:
  /// **'Your assets'**
  String get comparePickerYours;

  /// Shown over the chart while older prices download.
  ///
  /// In en, this message translates to:
  /// **'Loading older prices'**
  String get chartLoadingOlder;

  /// Key stat: yesterday's closing price.
  ///
  /// In en, this message translates to:
  /// **'Previous close'**
  String get statPreviousClose;

  /// Key stat: dividends over the past year against today's price.
  ///
  /// In en, this message translates to:
  /// **'Dividend yield'**
  String get statDividendYield;

  /// Bar showing the lowest and highest price over 52 weeks.
  ///
  /// In en, this message translates to:
  /// **'52-week range'**
  String get statYearRange;

  /// Bar showing today's lowest and highest price.
  ///
  /// In en, this message translates to:
  /// **'Day range'**
  String get statDayRange;

  /// Warning under the price when the exchange hasn't traded it for over a week.
  ///
  /// In en, this message translates to:
  /// **'Last traded {date}. This price may be out of date.'**
  String factsStale(String date);

  /// How a split reads, like 11-for-10.
  ///
  /// In en, this message translates to:
  /// **'{numerator}-for-{denominator}'**
  String splitRatio(String numerator, String denominator);

  /// Notice title when a stock the person holds was split.
  ///
  /// In en, this message translates to:
  /// **'{ratio} split on {date}'**
  String splitTitle(String ratio, String date);

  /// Notice body under the split title.
  ///
  /// In en, this message translates to:
  /// **'Your trades before then are in the old shares, so the quantity held and its average cost are off. Restate them in today\'s shares? Each trade\'s total stays the same.'**
  String get splitBody;

  /// Button that restates trades before a split in today's shares.
  ///
  /// In en, this message translates to:
  /// **'Adjust my trades'**
  String get splitAdjust;

  /// Button saying the trades already use today's shares.
  ///
  /// In en, this message translates to:
  /// **'Already in today\'s shares'**
  String get splitAlreadyAdjusted;

  /// Chart mark label for a dividend paid on that day.
  ///
  /// In en, this message translates to:
  /// **'Dividend {amount}'**
  String chartDividendMark(String amount);

  /// Holding stat: everything gained, with sales, dividends and fees.
  ///
  /// In en, this message translates to:
  /// **'Total return'**
  String get holdingsTotalReturn;

  /// Holding stat: the total return as a yearly rate.
  ///
  /// In en, this message translates to:
  /// **'Per year'**
  String get holdingsPerYear;

  /// Line on a holding: dividends received and the yearly estimate.
  ///
  /// In en, this message translates to:
  /// **'Dividends: {received} so far · about {yearly} a year'**
  String holdingsDividendsLine(String received, String yearly);

  /// Section title: realised gains and losses for each year.
  ///
  /// In en, this message translates to:
  /// **'Realised by year'**
  String get realisedByYear;

  /// Line on the net worth card: what changed net worth this month.
  ///
  /// In en, this message translates to:
  /// **'This month {change}: saved {saved}, prices and other {other}'**
  String netWorthThisMonth(String change, String saved, String other);

  /// Row title: the share of income kept this month.
  ///
  /// In en, this message translates to:
  /// **'Savings rate'**
  String get savingsRate;

  /// Subtitle under the savings rate.
  ///
  /// In en, this message translates to:
  /// **'Average {percent} over {months} months'**
  String savingsRateAverage(String percent, int months);

  /// Row title: how long cash lasts at usual spending.
  ///
  /// In en, this message translates to:
  /// **'Cash runway'**
  String get cashRunway;

  /// Cash runway figure in months.
  ///
  /// In en, this message translates to:
  /// **'About {months} months'**
  String cashRunwayValue(String months);

  /// Subtitle under cash runway.
  ///
  /// In en, this message translates to:
  /// **'At your usual {amount} a month'**
  String cashRunwaySubtitle(String amount);

  /// Under a category: its average over the previous three months.
  ///
  /// In en, this message translates to:
  /// **'Usual {amount}'**
  String categoryUsual(String amount);

  /// Line on the balance sheet: what is owed against what is owned.
  ///
  /// In en, this message translates to:
  /// **'You owe {percent} of what you own'**
  String debtRatio(String percent);

  /// Key stat: today's opening price.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get statOpen;

  /// Key stat: shares traded today.
  ///
  /// In en, this message translates to:
  /// **'Volume'**
  String get statVolume;

  /// Key stat: average daily shares traded over three months.
  ///
  /// In en, this message translates to:
  /// **'Avg. volume (3 mo)'**
  String get statAverageVolume;

  /// Key stat: when the company next reports results.
  ///
  /// In en, this message translates to:
  /// **'Earnings date'**
  String get statEarningsDate;

  /// An earnings date the company hasn't confirmed.
  ///
  /// In en, this message translates to:
  /// **'{date} (estimated)'**
  String statEarningsEstimated(String date);

  /// Card title: how the market values the company.
  ///
  /// In en, this message translates to:
  /// **'Valuation'**
  String get valuationTitle;

  /// Valuation: the value of all the company's shares.
  ///
  /// In en, this message translates to:
  /// **'Market cap'**
  String get statMarketCap;

  /// Valuation: market cap plus debt minus cash.
  ///
  /// In en, this message translates to:
  /// **'Enterprise value'**
  String get statEnterpriseValue;

  /// Valuation: price over the past year's earnings per share.
  ///
  /// In en, this message translates to:
  /// **'P/E'**
  String get statPeRatio;

  /// Valuation: price over next year's expected earnings per share.
  ///
  /// In en, this message translates to:
  /// **'Forward P/E'**
  String get statForwardPe;

  /// Valuation: P/E against expected earnings growth.
  ///
  /// In en, this message translates to:
  /// **'PEG ratio'**
  String get statPegRatio;

  /// Valuation: market cap over revenue.
  ///
  /// In en, this message translates to:
  /// **'Price/sales'**
  String get statPriceToSales;

  /// Valuation: price over book value per share.
  ///
  /// In en, this message translates to:
  /// **'Price/book'**
  String get statPriceToBook;

  /// Valuation: enterprise value over EBITDA.
  ///
  /// In en, this message translates to:
  /// **'EV/EBITDA'**
  String get statEvToEbitda;

  /// Valuation: how much the price moves with the market, over 5 years of months.
  ///
  /// In en, this message translates to:
  /// **'Beta (5Y monthly)'**
  String get statBeta;

  /// Card title: the company's latest reported results.
  ///
  /// In en, this message translates to:
  /// **'Financials'**
  String get financialsTitle;

  /// Under the financials title: the date of the latest report.
  ///
  /// In en, this message translates to:
  /// **'Latest report {date}'**
  String financialsAsOf(String date);

  /// Financials: revenue over the past twelve months.
  ///
  /// In en, this message translates to:
  /// **'Revenue (12 mo)'**
  String get statRevenue;

  /// Financials: net income over the past twelve months.
  ///
  /// In en, this message translates to:
  /// **'Net income (12 mo)'**
  String get statNetIncome;

  /// Financials: net income as a share of revenue.
  ///
  /// In en, this message translates to:
  /// **'Profit margin'**
  String get statProfitMargin;

  /// Financials: earnings per share over the past twelve months.
  ///
  /// In en, this message translates to:
  /// **'EPS (12 mo)'**
  String get statEps;

  /// Financials: net income over shareholders' equity.
  ///
  /// In en, this message translates to:
  /// **'Return on equity'**
  String get statReturnOnEquity;

  /// Financials: net income over total assets.
  ///
  /// In en, this message translates to:
  /// **'Return on assets'**
  String get statReturnOnAssets;

  /// Financials: cash at the latest quarter's end.
  ///
  /// In en, this message translates to:
  /// **'Cash'**
  String get statCash;

  /// Financials: total debt over shareholders' equity.
  ///
  /// In en, this message translates to:
  /// **'Debt/equity'**
  String get statDebtToEquity;

  /// Financials: free cash flow over the past twelve months.
  ///
  /// In en, this message translates to:
  /// **'Free cash flow (12 mo)'**
  String get statFreeCashFlow;

  /// No description provided for @settingsNeedsAttention.
  ///
  /// In en, this message translates to:
  /// **'Needs attention'**
  String get settingsNeedsAttention;

  /// No description provided for @settingsICloudSyncStatusAttention.
  ///
  /// In en, this message translates to:
  /// **'Sync needs attention. See below.'**
  String get settingsICloudSyncStatusAttention;

  /// No description provided for @bookHealthMigration.
  ///
  /// In en, this message translates to:
  /// **'Some holdings from before the update could not be read. They are still stored on this device and will be tried again the next time Qima starts.'**
  String get bookHealthMigration;

  /// No description provided for @bookHealthNewerBuild.
  ///
  /// In en, this message translates to:
  /// **'Another device saved data with a newer version of Qima, so sync for it is paused here. Update Qima on this device.'**
  String get bookHealthNewerBuild;

  /// No description provided for @bookHealthLegacy.
  ///
  /// In en, this message translates to:
  /// **'Data that an older version of Qima left in iCloud could not be read. Qima will try again on the next sync.'**
  String get bookHealthLegacy;

  /// No description provided for @bookHealthLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Some of your data could not be loaded, so parts of Qima may look empty. Nothing was deleted. Close and reopen Qima to try again.'**
  String get bookHealthLoadFailed;

  /// No description provided for @backupErrorHoldingsUnreadable.
  ///
  /// In en, this message translates to:
  /// **'Your holdings from before the update could not be read yet, so a backup now would leave them out. Close and reopen Qima, then try again.'**
  String get backupErrorHoldingsUnreadable;

  /// No description provided for @tradeSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t save this. Nothing was changed. Try again.'**
  String get tradeSaveFailed;

  /// No description provided for @tradeRejectedNothing.
  ///
  /// In en, this message translates to:
  /// **'This trade has nothing in it: the quantity or the amount is zero.'**
  String get tradeRejectedNothing;

  /// No description provided for @tradeRejectedCash.
  ///
  /// In en, this message translates to:
  /// **'The money paid or received doesn\'t match this trade. Check the amount and the account\'s currency.'**
  String get tradeRejectedCash;

  /// No description provided for @backupImportReplaceDropsCash.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Replacing removes the account that 1 trade was paid from or into, because this older backup doesn\'t have it.} other{Replacing removes the accounts that {count} trades were paid from or into, because this older backup doesn\'t have them.}}'**
  String backupImportReplaceDropsCash(int count);

  /// Title of the card and screen listing what a price did each day, month and year.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get historyTitle;

  /// History switch: one row per day.
  ///
  /// In en, this message translates to:
  /// **'Day'**
  String get historyDay;

  /// History switch: one row per month.
  ///
  /// In en, this message translates to:
  /// **'Month'**
  String get historyMonth;

  /// History switch: one row per year.
  ///
  /// In en, this message translates to:
  /// **'Year'**
  String get historyYear;

  /// Opens the full History screen from the card.
  ///
  /// In en, this message translates to:
  /// **'Show all history'**
  String get historyShowAll;

  /// Column header over the day, month or year of each History row.
  ///
  /// In en, this message translates to:
  /// **'Period'**
  String get historyPeriod;

  /// Caption on the History row for today.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get historyToday;

  /// Caption on the History row for yesterday.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get historyYesterday;

  /// Caption on the History row for the month or year still under way.
  ///
  /// In en, this message translates to:
  /// **'So far'**
  String get historySoFar;

  /// Shown under an older day whose average and median are dashes.
  ///
  /// In en, this message translates to:
  /// **'Average and median need prices from within the day. Qima keeps those for the last 2 days.'**
  String get historyDayAverageNote;

  /// Screen reader hint on a History row that opens when tapped.
  ///
  /// In en, this message translates to:
  /// **'Shows open, close, high, low, average and median'**
  String get historyRowHint;

  /// The last price of a period.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get statClose;

  /// The mean price over a period.
  ///
  /// In en, this message translates to:
  /// **'Average'**
  String get statAverage;

  /// The median price over a period.
  ///
  /// In en, this message translates to:
  /// **'Median'**
  String get statMedian;

  /// Chart type switch: draw the price as a line.
  ///
  /// In en, this message translates to:
  /// **'Line chart'**
  String get chartStyleLine;

  /// Chart type switch: draw the price as candles.
  ///
  /// In en, this message translates to:
  /// **'Candle chart'**
  String get chartStyleCandles;

  /// Scrub callout line under a candle’s closing price.
  ///
  /// In en, this message translates to:
  /// **'Open {open} · High {high} · Low {low}'**
  String chartCandleFigures(String open, String high, String low);

  /// Title of the card listing what a stock has paid its shareholders.
  ///
  /// In en, this message translates to:
  /// **'Dividends'**
  String get dividendsTitle;

  /// Dividends paid per share over the past year.
  ///
  /// In en, this message translates to:
  /// **'Last 12 months'**
  String get dividendsTrailing;

  /// The amount per share of the latest dividend.
  ///
  /// In en, this message translates to:
  /// **'Last payment'**
  String get dividendsLastPayment;

  /// The day a stock began trading without its latest dividend.
  ///
  /// In en, this message translates to:
  /// **'Ex-dividend date'**
  String get dividendsExDate;

  /// Heading over the list of recent dividends.
  ///
  /// In en, this message translates to:
  /// **'Recent payments, per share'**
  String get dividendsRecent;

  /// Small print under the Dividends card.
  ///
  /// In en, this message translates to:
  /// **'Dates are ex-dividend dates. The yield is the last 12 months against today\'s price.'**
  String get dividendsNote;

  /// Help step on the asset page.
  ///
  /// In en, this message translates to:
  /// **'Dividends and 52-week range'**
  String get helpAssetDetailStep7Title;

  /// Help step body on the asset page.
  ///
  /// In en, this message translates to:
  /// **'A stock shows where its price sits between its 52-week low and high, and a Dividends card with the last 12 months, the yield and recent payments.'**
  String get helpAssetDetailStep7Body;

  /// Home card: a newer version of the app exists.
  ///
  /// In en, this message translates to:
  /// **'Qima {version} is on the App Store'**
  String updateAvailableTitle(String version);

  /// Home card body under the update title.
  ///
  /// In en, this message translates to:
  /// **'Update to get the latest version of Qima.'**
  String get updateAvailableBody;

  /// Button that opens the app's App Store page.
  ///
  /// In en, this message translates to:
  /// **'Update'**
  String get updateAvailableOpen;

  /// Button that hides the update card for this version.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get updateAvailableLater;

  /// Help step on Home.
  ///
  /// In en, this message translates to:
  /// **'Updates'**
  String get helpHomeStep6Title;

  /// Help step body on Home.
  ///
  /// In en, this message translates to:
  /// **'On iPhone, iPad and Mac, a card tells you when the App Store has a newer version. Tap Update to open it, or Not now to hide it until the next version. Qima asks the App Store at most once a day and sends nothing about you.'**
  String get helpHomeStep6Body;

  /// Tooltip of the button on the History screen that shares the table as a CSV file.
  ///
  /// In en, this message translates to:
  /// **'Export as CSV'**
  String get historyExportCsv;

  /// Shown when sharing the History CSV fails.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t export the history. Try again.'**
  String get historyExportFailed;

  /// CSV column header: the currency the History prices are in.
  ///
  /// In en, this message translates to:
  /// **'Currency'**
  String get historyCsvCurrency;

  /// Help step on the asset page.
  ///
  /// In en, this message translates to:
  /// **'Share or export the history'**
  String get helpAssetDetailStep8Title;

  /// Help step body on the asset page.
  ///
  /// In en, this message translates to:
  /// **'Open Show all history, by day, month or year. Tap share to post the list as an image, or the table icon to send the whole table as a CSV file.'**
  String get helpAssetDetailStep8Body;

  /// Shown for a market on a day that may be a public holiday worked out from the calendar, which the exchange has not been seen to confirm.
  ///
  /// In en, this message translates to:
  /// **'May be closed (holiday)'**
  String get marketMayBeClosed;

  /// Help step on the asset page.
  ///
  /// In en, this message translates to:
  /// **'Market holidays'**
  String get helpAssetDetailStep9Title;

  /// Help step body on the asset page.
  ///
  /// In en, this message translates to:
  /// **'Saudi and Egyptian holidays follow the moon and are announced late. On a day that may be one, Qima says \"May be closed (holiday)\" and switches to \"open\" as soon as the market is seen trading.'**
  String get helpAssetDetailStep9Body;

  /// No description provided for @rulesTitle.
  ///
  /// In en, this message translates to:
  /// **'Rules'**
  String get rulesTitle;

  /// No description provided for @rulesCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Names, categories and business, by merchant} =1{1 rule} other{{count} rules}}'**
  String rulesCount(int count);

  /// No description provided for @rulesEmpty.
  ///
  /// In en, this message translates to:
  /// **'No rules yet'**
  String get rulesEmpty;

  /// No description provided for @rulesEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Rename or recategorize a transaction and choose Always do this. Qima keeps the rule here and uses it on every import.'**
  String get rulesEmptyBody;

  /// No description provided for @ruleNew.
  ///
  /// In en, this message translates to:
  /// **'New rule'**
  String get ruleNew;

  /// No description provided for @ruleEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Rule'**
  String get ruleEditTitle;

  /// No description provided for @ruleWhen.
  ///
  /// In en, this message translates to:
  /// **'When'**
  String get ruleWhen;

  /// No description provided for @ruleThen.
  ///
  /// In en, this message translates to:
  /// **'Then'**
  String get ruleThen;

  /// No description provided for @ruleFieldMerchant.
  ///
  /// In en, this message translates to:
  /// **'Merchant name has'**
  String get ruleFieldMerchant;

  /// No description provided for @ruleFieldDescriptor.
  ///
  /// In en, this message translates to:
  /// **'Bank’s text has'**
  String get ruleFieldDescriptor;

  /// No description provided for @ruleFieldBeneficiary.
  ///
  /// In en, this message translates to:
  /// **'Transfer beneficiary has'**
  String get ruleFieldBeneficiary;

  /// No description provided for @ruleFieldAccountSuffix.
  ///
  /// In en, this message translates to:
  /// **'Account, IBAN or card ends in'**
  String get ruleFieldAccountSuffix;

  /// No description provided for @ruleFieldNote.
  ///
  /// In en, this message translates to:
  /// **'Note has'**
  String get ruleFieldNote;

  /// No description provided for @rulePattern.
  ///
  /// In en, this message translates to:
  /// **'Words to look for (Arabic or English)'**
  String get rulePattern;

  /// No description provided for @rulePatternDigits.
  ///
  /// In en, this message translates to:
  /// **'Last digits'**
  String get rulePatternDigits;

  /// No description provided for @ruleEitherWay.
  ///
  /// In en, this message translates to:
  /// **'In or out'**
  String get ruleEitherWay;

  /// No description provided for @ruleShowAsLabel.
  ///
  /// In en, this message translates to:
  /// **'Show as'**
  String get ruleShowAsLabel;

  /// No description provided for @ruleShowAsHint.
  ///
  /// In en, this message translates to:
  /// **'Leave empty to keep the bank’s name'**
  String get ruleShowAsHint;

  /// No description provided for @ruleShownAs.
  ///
  /// In en, this message translates to:
  /// **'Shown as {name}'**
  String ruleShownAs(String name);

  /// No description provided for @ruleKeepCategory.
  ///
  /// In en, this message translates to:
  /// **'Keep the category'**
  String get ruleKeepCategory;

  /// No description provided for @ruleLeaveAsIs.
  ///
  /// In en, this message translates to:
  /// **'Leave'**
  String get ruleLeaveAsIs;

  /// No description provided for @entryPersonal.
  ///
  /// In en, this message translates to:
  /// **'Personal'**
  String get entryPersonal;

  /// No description provided for @entryBusiness.
  ///
  /// In en, this message translates to:
  /// **'Business'**
  String get entryBusiness;

  /// No description provided for @entryBusinessHint.
  ///
  /// In en, this message translates to:
  /// **'Spent or earned for your business'**
  String get entryBusinessHint;

  /// No description provided for @ruleMatchesExisting.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Nothing in your book matches yet} =1{1 transaction in your book matches} other{{count} transactions in your book match}}'**
  String ruleMatchesExisting(int count);

  /// No description provided for @ruleApplyExisting.
  ///
  /// In en, this message translates to:
  /// **'Change them too (you’ll check them first)'**
  String get ruleApplyExisting;

  /// No description provided for @ruleDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete rule'**
  String get ruleDeleteTitle;

  /// No description provided for @ruleDeleteMessage.
  ///
  /// In en, this message translates to:
  /// **'Qima stops using this rule. Transactions it already changed stay as they are.'**
  String get ruleDeleteMessage;

  /// No description provided for @ruleOffer.
  ///
  /// In en, this message translates to:
  /// **'Changed. Do the same for every transaction like it?'**
  String get ruleOffer;

  /// No description provided for @ruleAlwaysDoThis.
  ///
  /// In en, this message translates to:
  /// **'Always do this'**
  String get ruleAlwaysDoThis;

  /// No description provided for @importAlwaysHint.
  ///
  /// In en, this message translates to:
  /// **'Use this name and category for this merchant from now on'**
  String get importAlwaysHint;

  /// No description provided for @rulePreviewTitle.
  ///
  /// In en, this message translates to:
  /// **'Check the changes'**
  String get rulePreviewTitle;

  /// No description provided for @rulePreviewEmpty.
  ///
  /// In en, this message translates to:
  /// **'Nothing to change'**
  String get rulePreviewEmpty;

  /// No description provided for @rulePreviewEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Every matching transaction already looks like this.'**
  String get rulePreviewEmptyBody;

  /// No description provided for @rulePreviewApply.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Change nothing} =1{Change 1 transaction} other{Change {count} transactions}}'**
  String rulePreviewApply(int count);

  /// No description provided for @rulePreviewDone.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Nothing changed} =1{1 transaction changed} other{{count} transactions changed}}'**
  String rulePreviewDone(int count);

  /// No description provided for @entryOriginal.
  ///
  /// In en, this message translates to:
  /// **'Bank’s text: {text}'**
  String entryOriginal(String text);

  /// No description provided for @entryNameAndCategory.
  ///
  /// In en, this message translates to:
  /// **'Name and category'**
  String get entryNameAndCategory;

  /// No description provided for @entryRename.
  ///
  /// In en, this message translates to:
  /// **'Rename'**
  String get entryRename;

  /// No description provided for @entryChangeCategory.
  ///
  /// In en, this message translates to:
  /// **'Change category'**
  String get entryChangeCategory;

  /// No description provided for @helpRulesSummary.
  ///
  /// In en, this message translates to:
  /// **'Teach Qima what a merchant is: the name to show, its category, and whether it is business.'**
  String get helpRulesSummary;

  /// No description provided for @helpRulesStep1Title.
  ///
  /// In en, this message translates to:
  /// **'Change it once'**
  String get helpRulesStep1Title;

  /// No description provided for @helpRulesStep1Body.
  ///
  /// In en, this message translates to:
  /// **'Rename a transaction or change its category, then tap Always do this.'**
  String get helpRulesStep1Body;

  /// No description provided for @helpRulesStep2Title.
  ///
  /// In en, this message translates to:
  /// **'What it matches'**
  String get helpRulesStep2Title;

  /// No description provided for @helpRulesStep2Body.
  ///
  /// In en, this message translates to:
  /// **'The merchant, the bank’s text, a transfer’s beneficiary, the last digits of an IBAN or account, or the note. Arabic and English both work.'**
  String get helpRulesStep2Body;

  /// No description provided for @helpRulesStep3Title.
  ///
  /// In en, this message translates to:
  /// **'Old transactions too'**
  String get helpRulesStep3Title;

  /// No description provided for @helpRulesStep3Body.
  ///
  /// In en, this message translates to:
  /// **'Qima shows what a rule would change in your book, and changes only what you leave ticked.'**
  String get helpRulesStep3Body;

  /// No description provided for @helpRulesStep4Title.
  ///
  /// In en, this message translates to:
  /// **'The bank’s name stays'**
  String get helpRulesStep4Title;

  /// No description provided for @helpRulesStep4Body.
  ///
  /// In en, this message translates to:
  /// **'A merchant shown under your name keeps the bank’s text next to it, so you remember the mapping.'**
  String get helpRulesStep4Body;

  /// No description provided for @askMeTitle.
  ///
  /// In en, this message translates to:
  /// **'Ask me'**
  String get askMeTitle;

  /// No description provided for @askMeCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 question about your imports} other{{count} questions about your imports}}'**
  String askMeCount(int count);

  /// No description provided for @askMeEmpty.
  ///
  /// In en, this message translates to:
  /// **'Nothing to ask'**
  String get askMeEmpty;

  /// No description provided for @askMeEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'When an import leaves Qima unsure what something is, it asks here.'**
  String get askMeEmptyBody;

  /// No description provided for @askRemember.
  ///
  /// In en, this message translates to:
  /// **'Remember my answers'**
  String get askRemember;

  /// No description provided for @askRememberHint.
  ///
  /// In en, this message translates to:
  /// **'Each answer becomes a rule, used on the next import'**
  String get askRememberHint;

  /// No description provided for @askMerchant.
  ///
  /// In en, this message translates to:
  /// **'What was {name}?'**
  String askMerchant(String name);

  /// No description provided for @askTransferOut.
  ///
  /// In en, this message translates to:
  /// **'What was this transfer for?'**
  String get askTransferOut;

  /// No description provided for @askTransferIn.
  ///
  /// In en, this message translates to:
  /// **'What was this money for?'**
  String get askTransferIn;

  /// No description provided for @askDirection.
  ///
  /// In en, this message translates to:
  /// **'Did this money come in or go out?'**
  String get askDirection;

  /// No description provided for @askDate.
  ///
  /// In en, this message translates to:
  /// **'Did this happen on {date}?'**
  String askDate(String date);

  /// No description provided for @askReading.
  ///
  /// In en, this message translates to:
  /// **'Is this a real transaction?'**
  String get askReading;

  /// No description provided for @askMoreCategories.
  ///
  /// In en, this message translates to:
  /// **'Other…'**
  String get askMoreCategories;

  /// No description provided for @askToMyAccount.
  ///
  /// In en, this message translates to:
  /// **'To my account…'**
  String get askToMyAccount;

  /// No description provided for @askFromMyAccount.
  ///
  /// In en, this message translates to:
  /// **'From my account…'**
  String get askFromMyAccount;

  /// No description provided for @askYes.
  ///
  /// In en, this message translates to:
  /// **'Yes'**
  String get askYes;

  /// No description provided for @askChangeDate.
  ///
  /// In en, this message translates to:
  /// **'Another day'**
  String get askChangeDate;

  /// No description provided for @askKeep.
  ///
  /// In en, this message translates to:
  /// **'Keep it'**
  String get askKeep;

  /// No description provided for @askDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete it'**
  String get askDelete;

  /// No description provided for @askMoreEntries.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{and 1 more} other{and {count} more}}'**
  String askMoreEntries(int count);

  /// No description provided for @helpAskMeSummary.
  ///
  /// In en, this message translates to:
  /// **'The questions an import left: a merchant Qima doesn’t know, a transfer with no name, a direction or date it guessed.'**
  String get helpAskMeSummary;

  /// No description provided for @helpAskMeStep1Title.
  ///
  /// In en, this message translates to:
  /// **'One question each'**
  String get helpAskMeStep1Title;

  /// No description provided for @helpAskMeStep1Body.
  ///
  /// In en, this message translates to:
  /// **'Entries from the same merchant come together, so one answer sorts them all.'**
  String get helpAskMeStep1Body;

  /// No description provided for @helpAskMeStep2Title.
  ///
  /// In en, this message translates to:
  /// **'Tap an answer'**
  String get helpAskMeStep2Title;

  /// No description provided for @helpAskMeStep2Body.
  ///
  /// In en, this message translates to:
  /// **'Your most used categories are one tap away. A transfer can also go to one of your own accounts.'**
  String get helpAskMeStep2Body;

  /// No description provided for @helpAskMeStep3Title.
  ///
  /// In en, this message translates to:
  /// **'Remember the answer'**
  String get helpAskMeStep3Title;

  /// No description provided for @helpAskMeStep3Body.
  ///
  /// In en, this message translates to:
  /// **'Turn on Remember my answers and each one becomes a rule, so the next import doesn’t ask again.'**
  String get helpAskMeStep3Body;

  /// No description provided for @reconcileTitle.
  ///
  /// In en, this message translates to:
  /// **'Balance checks'**
  String get reconcileTitle;

  /// No description provided for @reconcileAdd.
  ///
  /// In en, this message translates to:
  /// **'Add the bank’s balance'**
  String get reconcileAdd;

  /// No description provided for @reconcileEmpty.
  ///
  /// In en, this message translates to:
  /// **'No balance checked yet'**
  String get reconcileEmpty;

  /// No description provided for @reconcileEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Add the balance your bank’s app or statement shows. Qima works out what it expected that day and explains any difference.'**
  String get reconcileEmptyBody;

  /// No description provided for @reconcileSourceManual.
  ///
  /// In en, this message translates to:
  /// **'Typed in'**
  String get reconcileSourceManual;

  /// No description provided for @reconcileSourceScreenshot.
  ///
  /// In en, this message translates to:
  /// **'Screenshot'**
  String get reconcileSourceScreenshot;

  /// No description provided for @reconcileSourceStatement.
  ///
  /// In en, this message translates to:
  /// **'Statement'**
  String get reconcileSourceStatement;

  /// No description provided for @reconcileOn.
  ///
  /// In en, this message translates to:
  /// **'{date} · {source}'**
  String reconcileOn(String date, String source);

  /// No description provided for @reconcileStart.
  ///
  /// In en, this message translates to:
  /// **'Statement closing, {date}'**
  String reconcileStart(String date);

  /// No description provided for @reconcileOpening.
  ///
  /// In en, this message translates to:
  /// **'Opening balance'**
  String get reconcileOpening;

  /// No description provided for @reconcileCharges.
  ///
  /// In en, this message translates to:
  /// **'Charges since'**
  String get reconcileCharges;

  /// No description provided for @reconcilePayments.
  ///
  /// In en, this message translates to:
  /// **'Payments and refunds since'**
  String get reconcilePayments;

  /// No description provided for @reconcileMoneyIn.
  ///
  /// In en, this message translates to:
  /// **'Money in since'**
  String get reconcileMoneyIn;

  /// No description provided for @reconcileMoneyOut.
  ///
  /// In en, this message translates to:
  /// **'Money out since'**
  String get reconcileMoneyOut;

  /// No description provided for @reconcilePending.
  ///
  /// In en, this message translates to:
  /// **'Pending holds'**
  String get reconcilePending;

  /// No description provided for @reconcileExpected.
  ///
  /// In en, this message translates to:
  /// **'Qima expects'**
  String get reconcileExpected;

  /// No description provided for @reconcileBankShows.
  ///
  /// In en, this message translates to:
  /// **'The bank shows'**
  String get reconcileBankShows;

  /// No description provided for @reconcileGap.
  ///
  /// In en, this message translates to:
  /// **'Difference'**
  String get reconcileGap;

  /// No description provided for @reconcileStatusResolved.
  ///
  /// In en, this message translates to:
  /// **'Resolved'**
  String get reconcileStatusResolved;

  /// No description provided for @reconcileStatusExplained.
  ///
  /// In en, this message translates to:
  /// **'Explained, not confirmed'**
  String get reconcileStatusExplained;

  /// No description provided for @reconcileStatusOpen.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get reconcileStatusOpen;

  /// No description provided for @reconcileLikely.
  ///
  /// In en, this message translates to:
  /// **'Likely explanation'**
  String get reconcileLikely;

  /// No description provided for @reconcileSmall.
  ///
  /// In en, this message translates to:
  /// **'A small difference, likely rounding.'**
  String get reconcileSmall;

  /// No description provided for @reconcileReasonPending.
  ///
  /// In en, this message translates to:
  /// **'Pending; the bank may not count it yet'**
  String get reconcileReasonPending;

  /// No description provided for @reconcileReasonNotPosted.
  ///
  /// In en, this message translates to:
  /// **'Posts after this day'**
  String get reconcileReasonNotPosted;

  /// No description provided for @reconcileReasonEarly.
  ///
  /// In en, this message translates to:
  /// **'Dated just after; the bank may already show it'**
  String get reconcileReasonEarly;

  /// No description provided for @reconcileReasonFee.
  ///
  /// In en, this message translates to:
  /// **'A fee the bank may not have charged yet'**
  String get reconcileReasonFee;

  /// No description provided for @reconcileReasonFxFee.
  ///
  /// In en, this message translates to:
  /// **'Foreign currency fee, billed apart'**
  String get reconcileReasonFxFee;

  /// No description provided for @reconcileReasonRefund.
  ///
  /// In en, this message translates to:
  /// **'Money back not credited yet'**
  String get reconcileReasonRefund;

  /// No description provided for @reconcileLeft.
  ///
  /// In en, this message translates to:
  /// **'{amount} still unexplained'**
  String reconcileLeft(String amount);

  /// No description provided for @reconcileConfirm.
  ///
  /// In en, this message translates to:
  /// **'That’s it'**
  String get reconcileConfirm;

  /// No description provided for @reconcileBook.
  ///
  /// In en, this message translates to:
  /// **'Book the difference'**
  String get reconcileBook;

  /// No description provided for @reconcileBookedNote.
  ///
  /// In en, this message translates to:
  /// **'The difference is booked, so the book matches the bank.'**
  String get reconcileBookedNote;

  /// No description provided for @reconcileBookedEntry.
  ///
  /// In en, this message translates to:
  /// **'See what was booked'**
  String get reconcileBookedEntry;

  /// No description provided for @reconcileReopen.
  ///
  /// In en, this message translates to:
  /// **'Open again'**
  String get reconcileReopen;

  /// No description provided for @reconcileHistory.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get reconcileHistory;

  /// No description provided for @reconcileDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete this check'**
  String get reconcileDelete;

  /// No description provided for @reconcileDeleteMessage.
  ///
  /// In en, this message translates to:
  /// **'Only the balance you added goes; nothing booked is changed.'**
  String get reconcileDeleteMessage;

  /// No description provided for @helpReconcileSummary.
  ///
  /// In en, this message translates to:
  /// **'Check an account against the balance your bank shows, and see what explains any difference.'**
  String get helpReconcileSummary;

  /// No description provided for @helpReconcileStep1Title.
  ///
  /// In en, this message translates to:
  /// **'Add the bank’s balance'**
  String get helpReconcileStep1Title;

  /// No description provided for @helpReconcileStep1Body.
  ///
  /// In en, this message translates to:
  /// **'Type it in, or import a statement or screenshot: its closing balance is kept here on its own.'**
  String get helpReconcileStep1Body;

  /// No description provided for @helpReconcileStep2Title.
  ///
  /// In en, this message translates to:
  /// **'What Qima expects'**
  String get helpReconcileStep2Title;

  /// No description provided for @helpReconcileStep2Body.
  ///
  /// In en, this message translates to:
  /// **'The last statement’s closing, plus what was posted since, less payments and refunds, plus pending holds.'**
  String get helpReconcileStep2Body;

  /// No description provided for @helpReconcileStep3Title.
  ///
  /// In en, this message translates to:
  /// **'The likely explanation'**
  String get helpReconcileStep3Title;

  /// No description provided for @helpReconcileStep3Body.
  ///
  /// In en, this message translates to:
  /// **'Qima looks for the fewest pending or unposted items, fees, foreign currency fees and refunds that add up to the difference.'**
  String get helpReconcileStep3Body;

  /// No description provided for @helpReconcileStep4Title.
  ///
  /// In en, this message translates to:
  /// **'Settle it'**
  String get helpReconcileStep4Title;

  /// No description provided for @helpReconcileStep4Body.
  ///
  /// In en, this message translates to:
  /// **'Confirm the explanation, or book the difference as a transaction or a changed opening balance. Each check stays in the history.'**
  String get helpReconcileStep4Body;

  /// No description provided for @budgetAlertNearTitle.
  ///
  /// In en, this message translates to:
  /// **'{category}: {percent}% of the budget used'**
  String budgetAlertNearTitle(String category, int percent);

  /// No description provided for @budgetAlertOverTitle.
  ///
  /// In en, this message translates to:
  /// **'{category}: budget reached'**
  String budgetAlertOverTitle(String category);

  /// No description provided for @budgetAlertBody.
  ///
  /// In en, this message translates to:
  /// **'{spent} of {limit} spent ({percent}%) · {days, plural, =1{last day of the month} other{{days} days left}}'**
  String budgetAlertBody(String spent, String limit, int percent, int days);

  /// No description provided for @budgetAlertBodyHidden.
  ///
  /// In en, this message translates to:
  /// **'{percent}% used · {days, plural, =1{last day of the month} other{{days} days left}}'**
  String budgetAlertBodyHidden(int percent, int days);

  /// No description provided for @budgetDigestTitle.
  ///
  /// In en, this message translates to:
  /// **'Your budget today'**
  String get budgetDigestTitle;

  /// No description provided for @budgetAlertsTitle.
  ///
  /// In en, this message translates to:
  /// **'Alerts at 80% and 100%'**
  String get budgetAlertsTitle;

  /// No description provided for @budgetAlertsHint.
  ///
  /// In en, this message translates to:
  /// **'Once per category each month'**
  String get budgetAlertsHint;

  /// No description provided for @budgetDigestSetting.
  ///
  /// In en, this message translates to:
  /// **'Daily summary'**
  String get budgetDigestSetting;

  /// No description provided for @budgetDigestHint.
  ///
  /// In en, this message translates to:
  /// **'Spent, limit and days left, at a time you pick'**
  String get budgetDigestHint;

  /// No description provided for @budgetDigestTime.
  ///
  /// In en, this message translates to:
  /// **'Every day at {time}'**
  String budgetDigestTime(String time);

  /// No description provided for @helpBudgetStep4Title.
  ///
  /// In en, this message translates to:
  /// **'Alerts and a daily summary'**
  String get helpBudgetStep4Title;

  /// No description provided for @helpBudgetStep4Body.
  ///
  /// In en, this message translates to:
  /// **'Qima tells you once when a category reaches 80% of its budget and once at 100%. A daily summary can come at a time you pick. Amounts are left out when you hide balances.'**
  String get helpBudgetStep4Body;

  /// No description provided for @loanFinanced.
  ///
  /// In en, this message translates to:
  /// **'Amount financed'**
  String get loanFinanced;

  /// No description provided for @loanFinancedHelp.
  ///
  /// In en, this message translates to:
  /// **'The price the loan paid for, before profit, insurance or fees'**
  String get loanFinancedHelp;

  /// No description provided for @loanCheckTitle.
  ///
  /// In en, this message translates to:
  /// **'Loan check'**
  String get loanCheckTitle;

  /// No description provided for @loanBorrowed.
  ///
  /// In en, this message translates to:
  /// **'Borrowed'**
  String get loanBorrowed;

  /// No description provided for @loanCharges.
  ///
  /// In en, this message translates to:
  /// **'Charges in Qima'**
  String get loanCharges;

  /// No description provided for @loanPrincipalPaid.
  ///
  /// In en, this message translates to:
  /// **'Paid toward the principal'**
  String get loanPrincipalPaid;

  /// No description provided for @loanProfitPaid.
  ///
  /// In en, this message translates to:
  /// **'Profit paid'**
  String get loanProfitPaid;

  /// No description provided for @loanShouldBeLeft.
  ///
  /// In en, this message translates to:
  /// **'Should be left'**
  String get loanShouldBeLeft;

  /// No description provided for @loanLenderLeft.
  ///
  /// In en, this message translates to:
  /// **'The lender says is left ({date})'**
  String loanLenderLeft(String date);

  /// No description provided for @loanBookLeft.
  ///
  /// In en, this message translates to:
  /// **'Left in Qima'**
  String get loanBookLeft;

  /// No description provided for @loanExcess.
  ///
  /// In en, this message translates to:
  /// **'Unexplained'**
  String get loanExcess;

  /// No description provided for @loanExcessBody.
  ///
  /// In en, this message translates to:
  /// **'The loan holds {amount} more than the amount financed and your payments explain. It may be insurance or a fee bundled into it.'**
  String loanExcessBody(String amount);

  /// No description provided for @loanCountCost.
  ///
  /// In en, this message translates to:
  /// **'Count it as a cost'**
  String get loanCountCost;

  /// No description provided for @loanPartOfLoan.
  ///
  /// In en, this message translates to:
  /// **'It was part of the loan'**
  String get loanPartOfLoan;

  /// No description provided for @loanAddFinanced.
  ///
  /// In en, this message translates to:
  /// **'Add the amount financed to check this loan'**
  String get loanAddFinanced;

  /// No description provided for @loanCostCategory.
  ///
  /// In en, this message translates to:
  /// **'Which kind of cost?'**
  String get loanCostCategory;

  /// No description provided for @loanSettled.
  ///
  /// In en, this message translates to:
  /// **'Booked. The loan now adds up.'**
  String get loanSettled;

  /// No description provided for @loanReview.
  ///
  /// In en, this message translates to:
  /// **'{name}: {amount} unexplained'**
  String loanReview(String name, String amount);

  /// No description provided for @helpAccountsStep6Title.
  ///
  /// In en, this message translates to:
  /// **'Check a loan'**
  String get helpAccountsStep6Title;

  /// No description provided for @helpAccountsStep6Body.
  ///
  /// In en, this message translates to:
  /// **'Give a loan the amount financed. Qima compares it with what you paid toward the principal and what is left, and asks about anything more, such as bundled insurance.'**
  String get helpAccountsStep6Body;

  /// No description provided for @helpImportStatementStep5Title.
  ///
  /// In en, this message translates to:
  /// **'Scans and foreign charges'**
  String get helpImportStatementStep5Title;

  /// No description provided for @helpImportStatementStep5Body.
  ///
  /// In en, this message translates to:
  /// **'A scanned PDF is read page by page from its pictures. A charge in another currency keeps what you paid in it, what you were billed and the bank’s fee as its own line.'**
  String get helpImportStatementStep5Body;

  /// No description provided for @entryForeign.
  ///
  /// In en, this message translates to:
  /// **'Paid {amount} · 1 {currency} = {rate} {billedIn}'**
  String entryForeign(
    String amount,
    String currency,
    String rate,
    String billedIn,
  );

  /// Settings: title of the row and screen that pick whose inflation Qima follows.
  ///
  /// In en, this message translates to:
  /// **'Inflation country'**
  String get inflationCountryTitle;

  /// Settings: footer under the inflation country row.
  ///
  /// In en, this message translates to:
  /// **'Whose prices Qima follows on the Inflation screen and in Real terms. Until you choose, it is the country of your base currency.'**
  String get inflationCountryFooter;

  /// Inflation country picker: the first row, which follows the base currency.
  ///
  /// In en, this message translates to:
  /// **'Same as base currency'**
  String get inflationCountryFollowBase;

  /// Inflation country picker: detail of the first row, naming the country the base currency gives.
  ///
  /// In en, this message translates to:
  /// **'Follows your base currency · {country}'**
  String inflationCountryFollowBaseDetail(String country);

  /// Inflation country picker: detail of the first row when the base currency maps to no country.
  ///
  /// In en, this message translates to:
  /// **'Your base currency has no single country. Choose one.'**
  String get inflationCountryNoneForBase;

  /// Settings: value of the inflation country row when there is none.
  ///
  /// In en, this message translates to:
  /// **'Choose a country'**
  String get inflationCountryNotChosen;

  /// Inflation country picker: search field hint.
  ///
  /// In en, this message translates to:
  /// **'Search countries'**
  String get inflationCountrySearchHint;

  /// Help topic title for the Inflation screen.
  ///
  /// In en, this message translates to:
  /// **'Inflation'**
  String get helpInflationTitle;

  /// Help topic summary for the Inflation screen.
  ///
  /// In en, this message translates to:
  /// **'Inflation is how fast prices rise. Qima shows it for one country at a time, from the IMF and the World Bank, and can show your net worth in what it could buy.'**
  String get helpInflationSummary;

  /// Inflation help step 1 title.
  ///
  /// In en, this message translates to:
  /// **'Pick the country'**
  String get helpInflationStep1Title;

  /// Inflation help step 1 body.
  ///
  /// In en, this message translates to:
  /// **'Settings › Inflation country. It starts as the country of your base currency. The euro follows the euro area, which has yearly figures only.'**
  String get helpInflationStep1Body;

  /// Inflation help step 2 title.
  ///
  /// In en, this message translates to:
  /// **'The rate'**
  String get helpInflationStep2Title;

  /// Inflation help step 2 body.
  ///
  /// In en, this message translates to:
  /// **'Every rate is a yearly one: a month, quarter or year against the same one a year before. By month, By quarter and By year only change how often a figure comes. Quarters and years are drawn as bars, so you can tap one and weigh it against another. “So far” is how much prices have moved since the start of this year, which is not a full year.'**
  String get helpInflationStep2Body;

  /// Inflation help step 3 title.
  ///
  /// In en, this message translates to:
  /// **'Real terms'**
  String get helpInflationStep3Title;

  /// Inflation help step 3 body.
  ///
  /// In en, this message translates to:
  /// **'On Home, Real terms shows your net worth in today’s purchasing power. It uses the chosen country’s inflation, even when your base currency is another country’s money.'**
  String get helpInflationStep3Body;

  /// Inflation help step 4 title.
  ///
  /// In en, this message translates to:
  /// **'Late, never guessed'**
  String get helpInflationStep4Title;

  /// Inflation help step 4 body.
  ///
  /// In en, this message translates to:
  /// **'Figures arrive weeks or months after the period. Qima never fills the gap with a guess: after the latest figure prices are held flat, and the chart says the date the data runs to.'**
  String get helpInflationStep4Body;

  /// Inflation help step 5 title.
  ///
  /// In en, this message translates to:
  /// **'Sources'**
  String get helpInflationStep5Title;

  /// Inflation help step 5 body.
  ///
  /// In en, this message translates to:
  /// **'Prices come from the IMF and the World Bank. Tap Source on the screen to read the credits.'**
  String get helpInflationStep5Body;

  /// Title of the Inflation screen, Home card and feature.
  ///
  /// In en, this message translates to:
  /// **'Inflation'**
  String get inflationTitle;

  /// Inflation screen: what the big rate covers, for a month or quarter. {period} is like 'Oct 2026'.
  ///
  /// In en, this message translates to:
  /// **'Year to {period}'**
  String inflationRateTo(String period);

  /// Inflation screen: what the big rate covers, for a whole year. {period} is like '2025'.
  ///
  /// In en, this message translates to:
  /// **'Full year {period}'**
  String inflationRateYear(String period);

  /// Inflation screen: how old the latest figure is, counted from the end of its period.
  ///
  /// In en, this message translates to:
  /// **'{months, plural, =0{Published less than a month ago} =1{Published 1 month ago} other{Published {months} months ago}}'**
  String inflationDataAge(int months);

  /// Inflation screen: shown above saved figures when the sources could not be reached.
  ///
  /// In en, this message translates to:
  /// **'Can’t reach the data sources. Showing figures saved on {date}.'**
  String inflationOffline(String date);

  /// Inflation screen: offline note when the date the figures were saved is not known.
  ///
  /// In en, this message translates to:
  /// **'Can’t reach the data sources. Showing the figures saved so far.'**
  String get inflationOfflineNoDate;

  /// Screen reader label of the spinner on the Inflation screen.
  ///
  /// In en, this message translates to:
  /// **'Loading inflation figures'**
  String get inflationLoading;

  /// Inflation screen: title when neither source has the country.
  ///
  /// In en, this message translates to:
  /// **'No figures for {country}'**
  String inflationEmptyTitle(String country);

  /// Inflation screen: message when neither source has the country.
  ///
  /// In en, this message translates to:
  /// **'The IMF and the World Bank have not published consumer price figures for this country. You can choose another one.'**
  String get inflationEmptyMessage;

  /// Inflation screen: title when nothing could be loaded and nothing is saved.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t load inflation figures'**
  String get inflationErrorTitle;

  /// Inflation screen: message when nothing could be loaded.
  ///
  /// In en, this message translates to:
  /// **'Check your connection and try again.'**
  String get inflationErrorMessage;

  /// Inflation screen: button that asks the sources again.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get inflationRetry;

  /// Inflation screen: message when there is no country to show.
  ///
  /// In en, this message translates to:
  /// **'Your base currency has no single country. Choose whose inflation to follow.'**
  String get inflationNoCountryMessage;

  /// Inflation screen: switch to monthly figures.
  ///
  /// In en, this message translates to:
  /// **'By month'**
  String get inflationMonthly;

  /// Inflation screen: switch to quarterly figures.
  ///
  /// In en, this message translates to:
  /// **'By quarter'**
  String get inflationQuarterly;

  /// Inflation screen: switch to yearly figures.
  ///
  /// In en, this message translates to:
  /// **'By year'**
  String get inflationYearly;

  /// A quarter, like Q3 2026.
  ///
  /// In en, this message translates to:
  /// **'Q{quarter} {year}'**
  String inflationQuarter(String quarter, String year);

  /// Inflation screen: heading over the chart.
  ///
  /// In en, this message translates to:
  /// **'Annual rate over time'**
  String get inflationRateOverTime;

  /// Screen reader description of the inflation chart.
  ///
  /// In en, this message translates to:
  /// **'Inflation from {from} to {to}: {first}, then {last}. Highest {high}, lowest {low}.'**
  String inflationChartDescription(
    String from,
    String to,
    String first,
    String last,
    String high,
    String low,
  );

  /// Inflation screen: heading over the list of periods.
  ///
  /// In en, this message translates to:
  /// **'By period'**
  String get inflationPeriodsHeader;

  /// Inflation screen: under a period, how prices moved from the one before. {change} is like +0.8%.
  ///
  /// In en, this message translates to:
  /// **'{change} from {period}'**
  String inflationChangeFrom(String change, String period);

  /// Inflation screen: heading over the card that compares two periods.
  ///
  /// In en, this message translates to:
  /// **'Prices between two periods'**
  String get inflationPricesHeader;

  /// Inflation screen: the start period of the comparison.
  ///
  /// In en, this message translates to:
  /// **'From'**
  String get inflationFrom;

  /// Inflation screen: the end period of the comparison.
  ///
  /// In en, this message translates to:
  /// **'To'**
  String get inflationTo;

  /// Inflation screen: the comparison when it ends at the latest period.
  ///
  /// In en, this message translates to:
  /// **'Prices rose {change} since {from}.'**
  String inflationRoseSince(String change, String from);

  /// Inflation screen: the comparison when prices fell and it ends at the latest period.
  ///
  /// In en, this message translates to:
  /// **'Prices fell {change} since {from}.'**
  String inflationFellSince(String change, String from);

  /// Inflation screen: the comparison between two chosen periods.
  ///
  /// In en, this message translates to:
  /// **'Prices rose {change} from {from} to {to}.'**
  String inflationRoseBetween(String change, String from, String to);

  /// Inflation screen: the comparison between two chosen periods when prices fell.
  ///
  /// In en, this message translates to:
  /// **'Prices fell {change} from {from} to {to}.'**
  String inflationFellBetween(String change, String from, String to);

  /// Inflation screen: shown when the start is not before the end.
  ///
  /// In en, this message translates to:
  /// **'Pick a start that is earlier than the end.'**
  String get inflationPickEarlier;

  /// Inflation screen: note when the comparison comes from yearly rates, not a price index.
  ///
  /// In en, this message translates to:
  /// **'Worked out by chaining the yearly rates.'**
  String get inflationChained;

  /// Settings > Features: name of the inflation feature and its Home card.
  ///
  /// In en, this message translates to:
  /// **'Inflation'**
  String get featInflation;

  /// Settings > Features: one line under the inflation switch.
  ///
  /// In en, this message translates to:
  /// **'How fast prices are rising in your country, on Home'**
  String get featInflationDetail;

  /// Home net worth chart: switch that shows the line in today’s purchasing power.
  ///
  /// In en, this message translates to:
  /// **'Real terms'**
  String get netWorthRealTerms;

  /// Home net worth chart in real terms: the last period prices are known for; after it prices are held flat.
  ///
  /// In en, this message translates to:
  /// **'Inflation data through {period}'**
  String realTermsDataThrough(String period);

  /// Home net worth chart in real terms: shown when the inflation data starts after the start of the range, so the earlier part is left out.
  ///
  /// In en, this message translates to:
  /// **'Real terms from {date}, where inflation data starts.'**
  String realTermsFrom(String date);

  /// Home net worth chart: why the real terms switch is off when there is no inflation country.
  ///
  /// In en, this message translates to:
  /// **'Choose an inflation country in Settings to use real terms.'**
  String get realTermsNoCountry;

  /// Home net worth chart: why the real terms switch is off when the country has no figures.
  ///
  /// In en, this message translates to:
  /// **'Real terms needs inflation figures, and there are none for {country}.'**
  String realTermsNoData(String country);

  /// Home net worth chart: why the real terms switch is off when no part of the range is covered.
  ///
  /// In en, this message translates to:
  /// **'Inflation data for {country} starts in {date}, after the start of this range.'**
  String realTermsAfterRange(String country, String date);

  /// Inflation screen: the credit line under the latest rate; opens the credits.
  ///
  /// In en, this message translates to:
  /// **'Source: IMF, World Bank'**
  String get inflationSourceLine;

  /// Inflation credits sheet: title.
  ///
  /// In en, this message translates to:
  /// **'Sources and credits'**
  String get inflationCreditsTitle;

  /// Inflation credits sheet: the IMF credit.
  ///
  /// In en, this message translates to:
  /// **'Source: International Monetary Fund, Consumer Price Index (CPI), imf.org/data. Monthly, quarterly and yearly price indexes.'**
  String get inflationCreditsImf;

  /// Inflation credits sheet: the World Bank credit.
  ///
  /// In en, this message translates to:
  /// **'Source: World Bank, World Development Indicators, “Inflation, consumer prices (annual %)” (FP.CPI.TOTL.ZG), data.worldbank.org. Licensed under CC BY 4.0.'**
  String get inflationCreditsWorldBank;

  /// Inflation credits sheet: notice that the figures were changed, as the World Bank licence and the IMF terms require.
  ///
  /// In en, this message translates to:
  /// **'Qima has changed these figures: it works out rates over months, quarters and years, and the change between any two periods, and where only yearly rates exist it chains them. Those figures are Qima’s own calculations.'**
  String get inflationCreditsChanges;

  /// Inflation credits sheet: no endorsement.
  ///
  /// In en, this message translates to:
  /// **'The IMF and the World Bank have not reviewed or endorsed Qima.'**
  String get inflationCreditsNoEndorsement;

  /// No description provided for @inflationAnnualRateVs.
  ///
  /// In en, this message translates to:
  /// **'Annual rate · {period} against {before}'**
  String inflationAnnualRateVs(String period, String before);

  /// No description provided for @inflationLatestFullYear.
  ///
  /// In en, this message translates to:
  /// **'The latest full year published'**
  String get inflationLatestFullYear;

  /// No description provided for @inflationYtdLine.
  ///
  /// In en, this message translates to:
  /// **'{year} so far ({from} to {to}): {change}'**
  String inflationYtdLine(String year, String from, String to, String change);

  /// No description provided for @inflationYtdRow.
  ///
  /// In en, this message translates to:
  /// **'{year} so far'**
  String inflationYtdRow(String year);

  /// No description provided for @inflationYtdSpan.
  ///
  /// In en, this message translates to:
  /// **'{from} to {to}, not a full year'**
  String inflationYtdSpan(String from, String to);

  /// No description provided for @inflationYtdLegend.
  ///
  /// In en, this message translates to:
  /// **'Lighter bar: {year} so far, {from} to {to}'**
  String inflationYtdLegend(String year, String from, String to);

  /// No description provided for @inflationEstimateLine.
  ///
  /// In en, this message translates to:
  /// **'{year}: about {rate}, worked out from {used} of 12 months'**
  String inflationEstimateLine(String year, String rate, String used);

  /// No description provided for @inflationEstimateRow.
  ///
  /// In en, this message translates to:
  /// **'Worked out from {used} of 12 months. Not published: {months}'**
  String inflationEstimateRow(String used, String months);

  /// No description provided for @inflationEstimateLegend.
  ///
  /// In en, this message translates to:
  /// **'Dashed bar: {year} is worked out from {used} of 12 months. Not published: {months}'**
  String inflationEstimateLegend(String year, String used, String months);

  /// Label of the info button beside a figure such as P/E.
  ///
  /// In en, this message translates to:
  /// **'About {metric}'**
  String metricInfoAbout(String metric);

  /// No description provided for @metricInfoMeaning.
  ///
  /// In en, this message translates to:
  /// **'What it means'**
  String get metricInfoMeaning;

  /// No description provided for @metricInfoReading.
  ///
  /// In en, this message translates to:
  /// **'Better or worse'**
  String get metricInfoReading;

  /// No description provided for @metricInfoNote.
  ///
  /// In en, this message translates to:
  /// **'Compare with companies in the same industry and with the company\'s own past. One figure is never the whole story, and this is not advice to buy or sell.'**
  String get metricInfoNote;

  /// No description provided for @metricMarketCapMeaning.
  ///
  /// In en, this message translates to:
  /// **'What the whole company is worth on the market: the share price times the number of shares.'**
  String get metricMarketCapMeaning;

  /// No description provided for @metricMarketCapReading.
  ///
  /// In en, this message translates to:
  /// **'Neither high nor low is better. It tells you size: larger companies tend to move less, smaller ones can grow faster and fall harder.'**
  String get metricMarketCapReading;

  /// No description provided for @metricEnterpriseValueMeaning.
  ///
  /// In en, this message translates to:
  /// **'What it would cost to buy the whole company: its market cap plus its debt, minus its cash.'**
  String get metricEnterpriseValueMeaning;

  /// No description provided for @metricEnterpriseValueReading.
  ///
  /// In en, this message translates to:
  /// **'Neither high nor low is better by itself. Well above market cap means more debt than cash; below it means more cash than debt.'**
  String get metricEnterpriseValueReading;

  /// No description provided for @metricPeRatioMeaning.
  ///
  /// In en, this message translates to:
  /// **'How much you pay for each unit of yearly profit: 20 means 20 paid for every 1 earned.'**
  String get metricPeRatioMeaning;

  /// No description provided for @metricPeRatioReading.
  ///
  /// In en, this message translates to:
  /// **'Lower is cheaper, higher means the market expects growth. Very low can also be a warning that profit may fall. A company that loses money has no P/E.'**
  String get metricPeRatioReading;

  /// No description provided for @metricForwardPeMeaning.
  ///
  /// In en, this message translates to:
  /// **'The price against the profit analysts expect over the coming year.'**
  String get metricForwardPeMeaning;

  /// No description provided for @metricForwardPeReading.
  ///
  /// In en, this message translates to:
  /// **'Lower is cheaper. Below the P/E means profit is expected to grow; above it means profit is expected to shrink. It is only as good as the forecasts.'**
  String get metricForwardPeReading;

  /// No description provided for @metricPegRatioMeaning.
  ///
  /// In en, this message translates to:
  /// **'The P/E divided by the profit growth analysts expect each year.'**
  String get metricPegRatioMeaning;

  /// No description provided for @metricPegRatioReading.
  ///
  /// In en, this message translates to:
  /// **'Lower is better: about 1 is often seen as a fair price for the growth, below 1 as cheap, above 2 as expensive. It is unreliable when growth is near zero or negative.'**
  String get metricPegRatioReading;

  /// No description provided for @metricPriceToSalesMeaning.
  ///
  /// In en, this message translates to:
  /// **'How much you pay for each unit of yearly sales. Useful when a company makes no profit yet.'**
  String get metricPriceToSalesMeaning;

  /// No description provided for @metricPriceToSalesReading.
  ///
  /// In en, this message translates to:
  /// **'Lower is cheaper. A high figure needs fast growth or high margins to make sense, so compare it only within the same industry.'**
  String get metricPriceToSalesReading;

  /// No description provided for @metricPriceToBookMeaning.
  ///
  /// In en, this message translates to:
  /// **'The price against what would be left for shareholders on paper: assets minus debts.'**
  String get metricPriceToBookMeaning;

  /// No description provided for @metricPriceToBookReading.
  ///
  /// In en, this message translates to:
  /// **'Lower is cheaper, and below 1 means the price is under the paper value, which can be a bargain or a sign of trouble. It suits banks and industry better than software.'**
  String get metricPriceToBookReading;

  /// No description provided for @metricEvToEbitdaMeaning.
  ///
  /// In en, this message translates to:
  /// **'The whole company\'s value, debt included, against its yearly profit before interest, tax and wear on equipment.'**
  String get metricEvToEbitdaMeaning;

  /// No description provided for @metricEvToEbitdaReading.
  ///
  /// In en, this message translates to:
  /// **'Lower is cheaper. Since it counts debt, it compares companies with different borrowing more fairly than P/E. Negative means it loses money at this level.'**
  String get metricEvToEbitdaReading;

  /// No description provided for @metricBetaMeaning.
  ///
  /// In en, this message translates to:
  /// **'How much the price has moved with the market over five years. 1 moves with it.'**
  String get metricBetaMeaning;

  /// No description provided for @metricBetaReading.
  ///
  /// In en, this message translates to:
  /// **'Neither is better; it measures swings. Above 1 moves more than the market, up and down. Below 1 moves less. Below 0 has tended to move against it.'**
  String get metricBetaReading;

  /// No description provided for @metricRevenueMeaning.
  ///
  /// In en, this message translates to:
  /// **'Everything the company sold over the last 12 months, before any costs.'**
  String get metricRevenueMeaning;

  /// No description provided for @metricRevenueReading.
  ///
  /// In en, this message translates to:
  /// **'Higher is better, and growth year after year is better still. Sales that grow while losses also grow are a warning.'**
  String get metricRevenueReading;

  /// No description provided for @metricNetIncomeMeaning.
  ///
  /// In en, this message translates to:
  /// **'What was left for shareholders over the last 12 months after all costs, interest and tax.'**
  String get metricNetIncomeMeaning;

  /// No description provided for @metricNetIncomeReading.
  ///
  /// In en, this message translates to:
  /// **'Positive and growing is better; negative is a loss. One-time gains or charges can distort a year, so check it against free cash flow.'**
  String get metricNetIncomeReading;

  /// No description provided for @metricProfitMarginMeaning.
  ///
  /// In en, this message translates to:
  /// **'The share of sales left as profit. 20% means 20 kept from every 100 sold.'**
  String get metricProfitMarginMeaning;

  /// No description provided for @metricProfitMarginReading.
  ///
  /// In en, this message translates to:
  /// **'Higher is better, and negative means a loss on sales. Normal margins differ a lot: supermarkets keep a few percent, software can keep over 20%.'**
  String get metricProfitMarginReading;

  /// No description provided for @metricEpsMeaning.
  ///
  /// In en, this message translates to:
  /// **'The last 12 months\' profit divided among the shares.'**
  String get metricEpsMeaning;

  /// No description provided for @metricEpsReading.
  ///
  /// In en, this message translates to:
  /// **'Positive and growing is better; negative is a loss per share. Do not compare it between companies: the number of shares differs.'**
  String get metricEpsReading;

  /// No description provided for @metricReturnOnEquityMeaning.
  ///
  /// In en, this message translates to:
  /// **'The yearly profit made on the money shareholders have in the company.'**
  String get metricReturnOnEquityMeaning;

  /// No description provided for @metricReturnOnEquityReading.
  ///
  /// In en, this message translates to:
  /// **'Higher is better; above about 15% is often seen as strong. Heavy debt can push it up, so check debt/equity too. Negative means a loss.'**
  String get metricReturnOnEquityReading;

  /// No description provided for @metricReturnOnAssetsMeaning.
  ///
  /// In en, this message translates to:
  /// **'The yearly profit made on everything the company owns, whoever paid for it.'**
  String get metricReturnOnAssetsMeaning;

  /// No description provided for @metricReturnOnAssetsReading.
  ///
  /// In en, this message translates to:
  /// **'Higher is better; above about 5% is often seen as good, though banks run near 1%. Debt inflates it less than return on equity.'**
  String get metricReturnOnAssetsReading;

  /// No description provided for @metricCashMeaning.
  ///
  /// In en, this message translates to:
  /// **'The cash, and what can be turned into cash at once, at the end of the latest quarter.'**
  String get metricCashMeaning;

  /// No description provided for @metricCashReading.
  ///
  /// In en, this message translates to:
  /// **'More is safer, above all against debt and against what a loss-making company spends in a year. Far more than it needs can mean money sitting idle.'**
  String get metricCashReading;

  /// No description provided for @metricDebtToEquityMeaning.
  ///
  /// In en, this message translates to:
  /// **'What the company owes for every 100 of shareholders\' own money. 100% means as much debt as equity.'**
  String get metricDebtToEquityMeaning;

  /// No description provided for @metricDebtToEquityReading.
  ///
  /// In en, this message translates to:
  /// **'Lower is safer. Above about 200% is often seen as high, though banks and utilities normally carry more. Small equity can make it very large.'**
  String get metricDebtToEquityReading;

  /// No description provided for @metricFreeCashFlowMeaning.
  ///
  /// In en, this message translates to:
  /// **'The cash left over the last 12 months after running the business and paying for equipment and buildings.'**
  String get metricFreeCashFlowMeaning;

  /// No description provided for @metricFreeCashFlowReading.
  ///
  /// In en, this message translates to:
  /// **'Positive and growing is better: it can pay dividends, debt or growth. Negative means it burns cash, which can be fine while it invests heavily.'**
  String get metricFreeCashFlowReading;

  /// No description provided for @importStatusLocked.
  ///
  /// In en, this message translates to:
  /// **'This PDF needs its password'**
  String get importStatusLocked;

  /// No description provided for @importUnlock.
  ///
  /// In en, this message translates to:
  /// **'Enter password'**
  String get importUnlock;

  /// No description provided for @importPasswordTitle.
  ///
  /// In en, this message translates to:
  /// **'PDF password'**
  String get importPasswordTitle;

  /// No description provided for @importPasswordHint.
  ///
  /// In en, this message translates to:
  /// **'Used once to open it, never kept'**
  String get importPasswordHint;

  /// No description provided for @importPasswordWrong.
  ///
  /// In en, this message translates to:
  /// **'That password didn\'t open it'**
  String get importPasswordWrong;

  /// No description provided for @importPagesNotRead.
  ///
  /// In en, this message translates to:
  /// **'Only the first pages were read: {count} more were left out'**
  String importPagesNotRead(int count);

  /// No description provided for @modelUsage.
  ///
  /// In en, this message translates to:
  /// **'Since the app opened: {answered} answered, {silent} gave nothing'**
  String modelUsage(int answered, int silent);
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ar', 'en', 'es', 'fr'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
    case 'fr':
      return AppLocalizationsFr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
