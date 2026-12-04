// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get appTitle => 'Qima';

  @override
  String get navWatchlist => 'Suivi';

  @override
  String get watchlistAdd => 'Ajouter au suivi';

  @override
  String get watchlistEmptyTitle => 'Votre liste de suivi est vide';

  @override
  String get watchlistEmptyMessage =>
      'Ajoutez des métaux, cryptomonnaies, actions ou devises pour suivre leurs prix.';

  @override
  String get watchlistFilterAll => 'Tous';

  @override
  String get addTitle => 'Ajouter au suivi';

  @override
  String get addSearchHint => 'Rechercher ou décrire un achat';

  @override
  String get addWatchSearchHint => 'Cherchez or, Bitcoin, AAPL…';

  @override
  String addSearchCustomTickerTitle(String query) {
    return 'Ajouter « $query » comme symbole personnalisé';
  }

  @override
  String addSearchMatchedAlias(String alias) {
    return 'Aussi « $alias »';
  }

  @override
  String get addSearchCustomTickerSubtitle =>
      'Pour les actions, ETF ou indices non listés ici';

  @override
  String addSearchNoResultsTitle(String query) {
    return 'Aucun résultat pour « $query »';
  }

  @override
  String get addSearchNoResultsMessage =>
      'Rien dans le catalogue ne correspond à cette recherche. Vous pouvez tout de même l\'ajouter comme symbole personnalisé.';

  @override
  String addSearchNoResultsButton(String query) {
    return 'Ajouter $query comme symbole personnalisé';
  }

  @override
  String addedToWatchlist(String name) {
    return '$name ajouté à la liste de suivi';
  }

  @override
  String alreadyInWatchlist(String name) {
    return '$name est déjà dans votre liste de suivi';
  }

  @override
  String get addCustomTickerTitle => 'Ajouter un symbole personnalisé';

  @override
  String get addMarketUs => 'États-Unis';

  @override
  String get addMarketSaudi => 'Arabie saoudite';

  @override
  String get addMarketEgypt => 'Égypte';

  @override
  String get addMarketOther => 'Autres marchés';

  @override
  String addShowAll(int count) {
    return 'Tout afficher ($count)';
  }

  @override
  String get addCustomTickerSymbol => 'Symbole boursier';

  @override
  String get addCustomTickerName => 'Nom affiché (facultatif)';

  @override
  String get addCustomTickerHint => 'p. ex. AAPL, TSLA, VOO';

  @override
  String get addCustomTickerSymbolRequired => 'Saisissez un symbole boursier.';

  @override
  String get addCustomTickerError =>
      'Impossible de vérifier ce symbole. Vérifiez-le et réessayez.';

  @override
  String get addCustomTickerSubmit => 'Ajouter le symbole';

  @override
  String get addCustomTickerConfirmBody =>
      'Voici ce que la source des cours a sous ce symbole. Ajoutez-le seulement si c’est bien celui que vous cherchez.';

  @override
  String get addCustomTickerConfirmNo => 'Ce n’est pas celui-ci';

  @override
  String get cardConfigAddToWatchlist => 'Ajouter à la liste de suivi';

  @override
  String get commonCurrency => 'Devise';

  @override
  String get currencyPickerSearchHint => 'Rechercher une devise';

  @override
  String get detailHoldings => 'Positions';

  @override
  String get detailHistory => 'Historique';

  @override
  String get detailLoadHistory => 'Charger l\'historique';

  @override
  String get detailNoHistoryTitle => 'Pas encore d\'historique';

  @override
  String get detailNoHistoryMessage =>
      'Chargez l\'historique pour voir le graphique de prix complet.';

  @override
  String get detailKeyStats => 'Statistiques clés';

  @override
  String get detailPricePerUnit => 'Prix par unité';

  @override
  String detailUpdatedAt(String time) {
    return 'Mis à jour à $time';
  }

  @override
  String get errorRefreshFailed =>
      'Impossible d\'actualiser les prix. Vérifiez votre connexion et réessayez.';

  @override
  String get detailChangeCurrency => 'Changer de devise';

  @override
  String detailShowPerUnit(String unit) {
    return 'Afficher par $unit';
  }

  @override
  String get holdingsEmpty =>
      'Aucune transaction pour l’instant. Ajoutez un achat pour suivre cet avoir.';

  @override
  String get holdingsValue => 'Valeur';

  @override
  String get holdingsCost => 'Coût';

  @override
  String get holdingsGain => 'Gain';

  @override
  String get holdingsGainPercent => '% de gain';

  @override
  String get holdingsQuantity => 'Quantité';

  @override
  String get holdingsCostModePerUnit => 'Par unité';

  @override
  String get holdingsCostModeTotal => 'Total';

  @override
  String get holdingsTotalCost => 'Coût total';

  @override
  String get holdingsDate => 'Date';

  @override
  String get holdingsSave => 'Enregistrer';

  @override
  String get holdingsTotalHeld => 'Total détenu';

  @override
  String get holdingsAverageCost => 'Coût moyen';

  @override
  String holdingsMixedNote(String karat) {
    return 'Carats mixtes comptés selon la teneur en or, affichés en $karat.';
  }

  @override
  String get holdingsMixedUnitsNote =>
      'Unités mixtes comptées selon la teneur en or.';

  @override
  String holdingsHeldLine(String quantity, String average) {
    return 'Détenu $quantity · moy. $average';
  }

  @override
  String get portfolioTitle => 'Portefeuille';

  @override
  String get portfolioValue => 'Valeur totale';

  @override
  String get portfolioEmpty =>
      'Aucune valeur de portefeuille pour l’instant — ajoutez un achat à un actif pour commencer.';

  @override
  String get portfolioNoChange =>
      'Pas encore assez d\'historique pour cette période';

  @override
  String get portfolioNoHistory =>
      'Ajoutez un achat pour voir le graphique de votre portefeuille';

  @override
  String get settingsTitle => 'Réglages';

  @override
  String get settingsAppearance => 'Apparence';

  @override
  String get settingsAppearanceSystem => 'Système';

  @override
  String get settingsAppearanceLight => 'Clair';

  @override
  String get settingsAppearanceDark => 'Sombre';

  @override
  String get settingsBaseCurrency => 'Devise de base';

  @override
  String get settingsPortfolioCurrency => 'Devise du portefeuille';

  @override
  String get settingsUnit => 'Unité';

  @override
  String get settingsKarat => 'Carat';

  @override
  String get settingsBaseCurrencyFooter =>
      'Utilisée pour totaliser la valeur de votre portefeuille.';

  @override
  String get settingsDefaultRange => 'Période par défaut du graphique';

  @override
  String get settingsDefaultRangeFooter =>
      'Les graphiques de l\'accueil et d\'un actif s\'ouvrent sur cette période. Choisir une période sur le graphique d\'un actif la met à jour.';

  @override
  String get settingsWidgetRefresh => 'Intervalle d\'actualisation du widget';

  @override
  String get settingsWidgetRefreshFooter =>
      'Fréquence à laquelle les widgets en arrière-plan récupèrent de nouveaux prix.';

  @override
  String get settingsLanguage => 'Langue';

  @override
  String get settingsLanguageSystem => 'Suivre le système';

  @override
  String get settingsDataSource =>
      'finance.yahoo.com · gold-api.com · er-api.com · imf.org · worldbank.org';

  @override
  String get settingsPrivacy => 'Confidentialité et sécurité';

  @override
  String get settingsHideBalances => 'Masquer les soldes';

  @override
  String get settingsHideBalancesFooter =>
      'Masque les montants du portefeuille, des positions et des transactions dans toute l’app.';

  @override
  String get settingsShareUsage => 'Partager les chiffres d’utilisation';

  @override
  String get settingsShareUsageFooter =>
      'Envoie les écrans et fonctions utilisés et les endroits où Qima plante, sans aucun nom. Jamais vos montants, écritures, messages ou fichiers.';

  @override
  String get settingsAppLock => 'Verrouillage de l\'app';

  @override
  String get settingsAppLockFooter =>
      'Exiger Face ID, Touch ID ou le code de l\'appareil pour ouvrir Qima.';

  @override
  String get settingsAppLockUnavailable =>
      'Configurez d\'abord Face ID, Touch ID ou un code sur cet appareil.';

  @override
  String get settingsAppLockFailed =>
      'Impossible de vous authentifier — le verrouillage reste désactivé.';

  @override
  String get settingsLockAfter => 'Verrouiller après';

  @override
  String get lockGraceImmediately => 'Immédiatement';

  @override
  String get lockGrace1m => '1 minute';

  @override
  String get lockGrace5m => '5 minutes';

  @override
  String get lockGrace15m => '15 minutes';

  @override
  String get privacyHideBalances => 'Masquer les soldes';

  @override
  String get privacyShowBalances => 'Afficher les soldes';

  @override
  String get appLockAuthReason =>
      'Déverrouillez Qima pour voir votre portefeuille';

  @override
  String get appLockLockedTitle => 'Qima est verrouillée';

  @override
  String get appLockLockedMessage =>
      'Déverrouillez pour voir votre portefeuille et vos positions.';

  @override
  String get appLockUnlockFaceID => 'Déverrouiller avec Face ID';

  @override
  String get appLockUnlockTouchID => 'Déverrouiller avec Touch ID';

  @override
  String get appLockUnlockGeneric => 'Déverrouiller';

  @override
  String get appLockUseDevicePasscode => 'Utiliser le code de l\'appareil';

  @override
  String get statChange => 'Variation';

  @override
  String get statHigh => 'Haut';

  @override
  String get statLow => 'Bas';

  @override
  String get statPoints => 'Points';

  @override
  String get pricePullToRefresh => 'Tirez pour actualiser';

  @override
  String get assetClassMetal => 'Métaux';

  @override
  String get assetClassCrypto => 'Cryptomonnaies';

  @override
  String get assetClassStock => 'Actions';

  @override
  String get assetClassIndex => 'Indices';

  @override
  String get assetClassFiat => 'Devises';

  @override
  String get assetGold => 'Or';

  @override
  String get assetSilver => 'Argent';

  @override
  String get assetPlatinum => 'Platine';

  @override
  String get assetPalladium => 'Palladium';

  @override
  String get assetBitcoin => 'Bitcoin';

  @override
  String get assetEthereum => 'Ethereum';

  @override
  String get assetApple => 'Apple';

  @override
  String get assetMicrosoft => 'Microsoft';

  @override
  String get assetNvidia => 'Nvidia';

  @override
  String get assetAmazon => 'Amazon';

  @override
  String get assetTesla => 'Tesla';

  @override
  String get assetAlphabet => 'Alphabet';

  @override
  String get assetSp500 => 'S&P 500';

  @override
  String get assetDowJones => 'Dow Jones';

  @override
  String get assetNasdaq => 'Nasdaq';

  @override
  String get assetRussell2000 => 'Russell 2000';

  @override
  String get assetFtse100 => 'FTSE 100';

  @override
  String get assetNikkei225 => 'Nikkei 225';

  @override
  String get assetDax => 'DAX';

  @override
  String get assetUsDollar => 'Dollar américain';

  @override
  String get assetEuro => 'Euro';

  @override
  String get assetBritishPound => 'Livre sterling';

  @override
  String get assetEgyptianPound => 'Livre égyptienne';

  @override
  String get assetSaudiRiyal => 'Riyal saoudien';

  @override
  String get assetEmiratiDirham => 'Dirham des ÉAU';

  @override
  String get assetQatariRiyal => 'Riyal qatari';

  @override
  String get assetKuwaitiDinar => 'Dinar koweïtien';

  @override
  String get assetOmaniRial => 'Rial omanais';

  @override
  String get assetBahrainiDinar => 'Dinar bahreïni';

  @override
  String get assetJordanianDinar => 'Dinar jordanien';

  @override
  String get unitTroyOunce => 'Once troy';

  @override
  String get unitGram => 'Gramme';

  @override
  String get unitKilogram => 'Kilogramme';

  @override
  String get unitEach => 'Unité';

  @override
  String get unitAbbrTroyOunce => 'oz t';

  @override
  String get unitAbbrGram => 'g';

  @override
  String get unitAbbrKilogram => 'kg';

  @override
  String get karatShort24 => '24K';

  @override
  String get karatShort22 => '22K';

  @override
  String get karatShort21 => '21K';

  @override
  String get karatShort18 => '18K';

  @override
  String get range1D => '1J';

  @override
  String get range3D => '3J';

  @override
  String get range7D => '7J';

  @override
  String get range1W => '1S';

  @override
  String get range1M => '1M';

  @override
  String get range3M => '3M';

  @override
  String get range6M => '6M';

  @override
  String get rangeYtd => 'DDA';

  @override
  String get range1Y => '1A';

  @override
  String get range5Y => '5A';

  @override
  String get rangeAll => 'Tout';

  @override
  String get refresh15m => '15 minutes';

  @override
  String get refresh30m => '30 minutes';

  @override
  String get refresh1h => '1 heure';

  @override
  String get refresh3h => '3 heures';

  @override
  String get refresh6h => '6 heures';

  @override
  String get commonCancel => 'Annuler';

  @override
  String get commonRemove => 'Retirer';

  @override
  String get commonDelete => 'Supprimer';

  @override
  String get commonUndo => 'Annuler l\'action';

  @override
  String confirmRemoveCardTitle(String name) {
    return 'Retirer $name de votre liste de suivi ?';
  }

  @override
  String get confirmRemoveCardMessage =>
      'Vos positions pour cet actif sont conservées.';

  @override
  String confirmRemoveTickerTitle(String symbol) {
    return 'Retirer le symbole personnalisé $symbol ?';
  }

  @override
  String get confirmRemoveTickerMessage =>
      'Ses cartes dans la liste de suivi seront aussi retirées.';

  @override
  String get alertKindAbove => 'Dépasse';

  @override
  String get alertKindBelow => 'Descend sous';

  @override
  String get alertKindPercentMove => 'Variation %';

  @override
  String get alertDirectionUp => 'Hausse';

  @override
  String get alertDirectionDown => 'Baisse';

  @override
  String get alertDirectionEither => 'Les deux';

  @override
  String get alertWindowWithin24h => 'En 24 heures';

  @override
  String get alertWindowWithin7d => 'En 7 jours';

  @override
  String get alertWindow24h => '24 heures';

  @override
  String get alertWindow7d => '7 jours';

  @override
  String get alertBellTooltip => 'Alertes de prix';

  @override
  String get alertsCardTitle => 'Alertes';

  @override
  String get alertsCardEmpty => 'Aucune alerte pour cet actif pour l\'instant.';

  @override
  String get alertsCardAdd => 'Ajouter une alerte';

  @override
  String get alertEditorNewTitle => 'Nouvelle alerte';

  @override
  String get alertEditorEditTitle => 'Modifier l\'alerte';

  @override
  String get alertEditorTypePrice => 'Prix';

  @override
  String get alertEditorTypePercent => 'Variation %';

  @override
  String get alertEditorGoesAbove => 'Dépasse';

  @override
  String get alertEditorGoesBelow => 'Descend sous';

  @override
  String get alertEditorTargetLabel => 'Prix cible';

  @override
  String get alertEditorTargetRequired =>
      'Saisissez un prix cible supérieur à zéro.';

  @override
  String alertEditorHelperAbove(String delta, String percent) {
    return '+$delta · $percent % au-dessus du prix actuel';
  }

  @override
  String alertEditorHelperBelow(String delta, String percent) {
    return '−$delta · $percent % en dessous du prix actuel';
  }

  @override
  String get alertEditorDirection => 'Direction';

  @override
  String get alertEditorWindow => 'Période';

  @override
  String alertEditorPercentSummary(String low, String high) {
    return 'Se déclenche sous $low ou au-dessus de $high';
  }

  @override
  String alertEditorPercentSummaryUp(String high) {
    return 'Se déclenche au-dessus de $high';
  }

  @override
  String alertEditorPercentSummaryDown(String low) {
    return 'Se déclenche sous $low';
  }

  @override
  String get alertEditorRepeat => 'Répéter';

  @override
  String get alertEditorRepeatFooter =>
      'Continue de surveiller après le déclenchement, au lieu de se désactiver.';

  @override
  String get alertEditorCreate => 'Créer l\'alerte';

  @override
  String get alertEditorSave => 'Enregistrer';

  @override
  String get alertEditorDelete => 'Supprimer';

  @override
  String get alertsScreenTitle => 'Alertes';

  @override
  String get alertsScreenEmptyTitle => 'Aucune alerte pour l\'instant';

  @override
  String get alertsScreenEmptyMessage =>
      'Ouvrez un actif et touchez la cloche pour définir une alerte de prix.';

  @override
  String alertsScreenFiredToday(String time) {
    return 'Déclenchée aujourd\'hui à $time · désactivée';
  }

  @override
  String get alertsScreenNotificationsOff =>
      'Les notifications sont désactivées';

  @override
  String get alertsScreenNotificationsOffMessage =>
      'Activez les notifications de Qima pour être averti quand un prix cible est atteint.';

  @override
  String get alertsScreenOpenSettings => 'Ouvrir les réglages';

  @override
  String get confirmDeleteAlertTitle => 'Supprimer cette alerte ?';

  @override
  String get confirmDeleteAlertMessage =>
      'Vous ne serez plus averti pour celle-ci.';

  @override
  String get settingsAlerts => 'Alertes';

  @override
  String get settingsAlertsPriceAlerts => 'Alertes de prix';

  @override
  String settingsAlertsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count alertes',
      one: '1 alerte',
      zero: 'Aucune alerte',
    );
    return '$_temp0';
  }

  @override
  String get settingsAlertsNotifications => 'Notifications';

  @override
  String get settingsAlertsNotificationsOn => 'Activées';

  @override
  String get settingsAlertsNotificationsOff => 'Désactivées';

  @override
  String get settingsAlertsDeliverOnDevice =>
      'Recevoir les alertes sur cet appareil';

  @override
  String get settingsAlertsDeliverOnDeviceFooter =>
      'Désactivez si vous ne voulez pas que cet appareil vous avertisse quand une alerte se déclenche.';

  @override
  String alertNotificationTitleAbove(String name, String target) {
    return '$name dépasse $target';
  }

  @override
  String alertNotificationTitleBelow(String name, String target) {
    return '$name passe sous $target';
  }

  @override
  String alertNotificationTitlePercent(
    String name,
    String percent,
    String window,
  ) {
    return '$name a varié de $percent % en $window';
  }

  @override
  String alertNotificationBodyOneOff(String price, String unit) {
    return 'Actuellement $price par $unit. Cette alerte est maintenant désactivée.';
  }

  @override
  String alertNotificationBodyRepeat(String price, String unit) {
    return 'Actuellement $price par $unit. Vous serez averti à nouveau la prochaine fois.';
  }

  @override
  String get settingsBackup => 'Sauvegarde et restauration';

  @override
  String get settingsBackupSubtitleNever => 'Aucune sauvegarde effectuée';

  @override
  String settingsBackupSubtitle(
    String date,
    int instruments,
    int transactions,
  ) {
    String _temp0 = intl.Intl.pluralLogic(
      transactions,
      locale: localeName,
      other: '$transactions transactions',
      one: '1 transaction',
    );
    return 'Dernière sauvegarde $date · $instruments actifs, $_temp0';
  }

  @override
  String get settingsICloudSync => 'Synchronisation iCloud';

  @override
  String get settingsICloudSyncSwitch => 'Synchroniser avec iCloud';

  @override
  String get settingsICloudSyncFooter =>
      'Garde votre liste de suivi, vos avoirs, vos tickers personnalisés et vos alertes de prix à jour sur tous vos appareils.';

  @override
  String settingsICloudSyncStatusUpToDate(String time) {
    return 'À jour · $time';
  }

  @override
  String get settingsICloudSyncStatusSyncing => 'Synchronisation…';

  @override
  String get settingsICloudSyncStatusNotSignedIn => 'Non connecté à iCloud';

  @override
  String get settingsICloudSyncStatusStorageFull =>
      'Le stockage iCloud de Qima est plein';

  @override
  String get settingsCloudLogSyncSwitch =>
      'Synchronisation plus rapide (version préliminaire)';

  @override
  String get settingsCloudLogSyncFooter =>
      'Une nouvelle façon de synchroniser votre livre via iCloud, encore en test. Elle fonctionne en parallèle de la synchronisation ci-dessus et ne supprime rien lorsque vous la désactivez.';

  @override
  String settingsCloudLogSyncStatusUpToDate(String time) {
    return 'À jour · $time';
  }

  @override
  String get settingsCloudLogSyncStatusSyncing => 'Synchronisation…';

  @override
  String get settingsCloudLogSyncStatusWaiting =>
      'En attente de la fin de l\'envoi par un autre appareil';

  @override
  String get settingsCloudLogSyncStatusOffline =>
      'iCloud est inaccessible. Nouvelle tentative bientôt.';

  @override
  String get settingsCloudLogSyncStatusQuota => 'Le stockage iCloud est plein';

  @override
  String get settingsCloudLogSyncStatusNotSignedIn => 'Non connecté à iCloud';

  @override
  String get settingsCloudLogSyncStatusUnavailable =>
      'Indisponible dans cette version';

  @override
  String get settingsCloudLogSyncStatusZoneMissing =>
      'Les données synchronisées sont absentes d\'iCloud et n\'ont pas pu être recréées';

  @override
  String get settingsCloudLogSyncStatusNewerVersion =>
      'Un autre appareil utilise une version plus récente. Mettez Qima à jour.';

  @override
  String get settingsCloudLogSyncStatusOther =>
      'La synchronisation s\'est arrêtée. Nouvelle tentative bientôt.';

  @override
  String get backupTitle => 'Sauvegarde et restauration';

  @override
  String get backupStatusTitle => 'Stocké uniquement sur ce téléphone';

  @override
  String get backupStatusMessage =>
      'Vos données existent uniquement sur cet appareil. Sauvegardez-les pour pouvoir les restaurer ici ou sur un autre appareil.';

  @override
  String backupLastBackup(String date) {
    return 'Dernière sauvegarde $date';
  }

  @override
  String get backupLastBackupNever => 'Aucune sauvegarde effectuée';

  @override
  String get backupReminderCardTitle => 'Il est temps de sauvegarder';

  @override
  String get backupReminderCardMessage =>
      'Cela fait plus de 30 jours depuis votre dernière sauvegarde et vos données ont changé.';

  @override
  String get backupReminderCardAction => 'Sauvegarder maintenant';

  @override
  String get backupReminderNotificationTitle => 'Il est temps de sauvegarder';

  @override
  String get backupReminderNotificationBody =>
      'Cela fait un moment depuis votre dernière sauvegarde Qima et vos données ont changé. Appuyez pour sauvegarder maintenant.';

  @override
  String get backupExportSection => 'Exporter';

  @override
  String get backupExportFullTitle => 'Sauvegarde complète';

  @override
  String get backupExportFullSubtitle =>
      'Liste de suivi, positions, tickers personnalisés, alertes et paramètres (.json)';

  @override
  String get backupExportCsvTitle => 'Tableur des positions';

  @override
  String get backupExportCsvSubtitle =>
      'Toutes les transactions dans un tableur (.csv), réimportable';

  @override
  String get backupRestoreSection => 'Restaurer';

  @override
  String get backupRestoreTitle => 'Importer une sauvegarde';

  @override
  String get backupRestoreSubtitle =>
      'Restaurer depuis un fichier de sauvegarde complète (.json)';

  @override
  String get backupReminderSection => 'Rappel';

  @override
  String get backupReminderToggleTitle => 'Me rappeler de sauvegarder';

  @override
  String get backupReminderToggleSubtitle =>
      'Recevez un rappel mensuel si vous n\'avez pas sauvegardé récemment et que vos données ont changé.';

  @override
  String get backupExportSheetTitle => 'Exporter la sauvegarde';

  @override
  String get backupExportSheetFileName => 'Nom du fichier';

  @override
  String get backupExportSheetFileSize => 'Taille';

  @override
  String get backupExportSheetFileContents => 'Contenu';

  @override
  String backupExportSheetContentsSummary(
    int cards,
    int transactions,
    int customTickers,
  ) {
    String _temp0 = intl.Intl.pluralLogic(
      transactions,
      locale: localeName,
      other: '$transactions transactions',
      one: '1 transaction',
    );
    return '$cards cartes de suivi · $_temp0 · $customTickers tickers personnalisés';
  }

  @override
  String get backupExportSheetProtectTitle => 'Protéger par mot de passe';

  @override
  String get backupExportSheetProtectSubtitle =>
      'Chiffre le fichier avec AES-256. Si vous oubliez ce mot de passe, la sauvegarde ne pourra pas être récupérée.';

  @override
  String get backupExportSheetPasswordLabel => 'Mot de passe';

  @override
  String get backupExportSheetPasswordConfirmLabel =>
      'Confirmer le mot de passe';

  @override
  String get backupExportSheetPasswordTooShort =>
      'Utilisez au moins 8 caractères.';

  @override
  String get backupExportSheetPasswordMismatch =>
      'Les mots de passe ne correspondent pas.';

  @override
  String get backupExportSheetUnprotectedWarning =>
      'Toute personne possédant ce fichier peut lire vos données. Protégez-le par un mot de passe si vous comptez le stocker ou l\'envoyer dans un endroit moins privé.';

  @override
  String get backupExportSheetAction => 'Enregistrer ou partager…';

  @override
  String get backupExportSheetWorking => 'Préparation de votre sauvegarde…';

  @override
  String get backupExportSheetFailed =>
      'Impossible de créer la sauvegarde. Réessayez.';

  @override
  String get backupImportPreviewTitle => 'Restaurer la sauvegarde';

  @override
  String backupImportFileCreated(String date) {
    return 'Créée le $date';
  }

  @override
  String backupImportFileAppVersion(String version) {
    return 'Créée avec Qima $version';
  }

  @override
  String get backupImportCountCards => 'Cartes de suivi';

  @override
  String get backupImportCountCustomTickers => 'Tickers personnalisés';

  @override
  String get backupImportCountSettings => 'Paramètres inclus';

  @override
  String get backupImportPasswordPrompt =>
      'Cette sauvegarde est protégée. Entrez le mot de passe pour continuer.';

  @override
  String get backupImportPasswordLabel => 'Mot de passe';

  @override
  String get backupImportPasswordIncorrect =>
      'Ce mot de passe n\'a pas fonctionné. Réessayez.';

  @override
  String get backupImportUnlock => 'Déverrouiller';

  @override
  String get backupImportModeMerge => 'Fusionner';

  @override
  String get backupImportModeReplace => 'Remplacer';

  @override
  String get backupImportModeMergeFooter =>
      'Conserve ce qui est sur ce téléphone et ajoute ce qui est nouveau ou plus récent dans la sauvegarde.';

  @override
  String get backupImportModeReplaceFooter =>
      'Remplace tout sur ce téléphone par le contenu de la sauvegarde.';

  @override
  String backupImportDiff(int added, int updated, int removed) {
    String _temp0 = intl.Intl.pluralLogic(
      added,
      locale: localeName,
      other: '+$added ajoutés',
      one: '+1 ajouté',
      zero: '',
    );
    return '$_temp0 · $updated mis à jour · $removed supprimés';
  }

  @override
  String get backupImportRestoreButton => 'Restaurer';

  @override
  String get backupImportReplaceConfirmTitle =>
      'Tout remplacer sur ce téléphone ?';

  @override
  String get backupImportReplaceConfirmMessage =>
      'Votre liste de suivi, vos positions, vos tickers personnalisés et vos alertes actuels seront remplacés par le contenu de la sauvegarde. Cette action est irréversible.';

  @override
  String get backupImportReplaceConfirmAction => 'Remplacer';

  @override
  String get backupImportSuccessSnackbar => 'Sauvegarde restaurée';

  @override
  String get backupImportFailedTitle =>
      'Impossible de restaurer cette sauvegarde';

  @override
  String get backupImportCsvErrorTitle =>
      'Ceci est un tableur, pas une sauvegarde';

  @override
  String get backupImportCsvErrorMessage =>
      'C’est un tableur, pas une sauvegarde Qima. Vous pouvez importer ses lignes comme transactions.';

  @override
  String get backupErrorNotQimaFile =>
      'Ce fichier ne ressemble pas à une sauvegarde Qima.';

  @override
  String get backupErrorNewerVersion =>
      'Cette sauvegarde a été créée avec une version plus récente de Qima. Mettez à jour l\'application pour la restaurer.';

  @override
  String get backupErrorWrongPassword => 'Ce mot de passe n\'a pas fonctionné.';

  @override
  String get backupErrorCorrupted =>
      'Ce fichier de sauvegarde est endommagé et ne peut pas être restauré.';

  @override
  String get backupCsvHeaderInstrument => 'Actif';

  @override
  String get backupCsvHeaderSymbol => 'Symbole';

  @override
  String get backupCsvHeaderQuantity => 'Quantité';

  @override
  String get backupCsvHeaderUnit => 'Unité';

  @override
  String get backupCsvHeaderKarat => 'Carat';

  @override
  String get backupCsvHeaderUnitCost => 'Prix unitaire';

  @override
  String get backupCsvHeaderCostCurrency => 'Devise';

  @override
  String get backupCsvHeaderTotalCost => 'Total';

  @override
  String get backupCsvHeaderDate => 'Date';

  @override
  String get commonContinue => 'Continuer';

  @override
  String get onboardingSkip => 'Passer';

  @override
  String get onboardingGetStarted => 'Commencer';

  @override
  String onboardingSemanticStepOf(int step, int total) {
    return 'Étape $step sur $total';
  }

  @override
  String get onboardingReplayTour => 'Revoir la visite';

  @override
  String get helpButtonTooltip => 'Aide';

  @override
  String get helpHomeSummary =>
      'Votre patrimoine net : tout ce que vous possédez moins tout ce que vous devez, avec les cartes que vous utilisez le plus.';

  @override
  String get helpHomeStep1Title => 'Patrimoine net';

  @override
  String get helpHomeStep1Body =>
      'Touchez-le pour ouvrir le bilan : ce que vous possédez et ce que vous devez, poste par poste.';

  @override
  String get helpHomeStep2Title => 'Vos cartes';

  @override
  String get helpHomeStep2Body =>
      'Comptes, Reste à dépenser, À venir et d’autres apparaissent quand vous les utilisez. Touchez une carte pour l’ouvrir.';

  @override
  String get helpHomeStep3Title => 'Modifier l’accueil';

  @override
  String get helpHomeStep3Body =>
      'Déplacez les cartes ou masquez celles dont vous n’avez pas besoin. Qima ne remet jamais une carte masquée.';

  @override
  String get helpHomeStep4Title => 'Masquer les soldes';

  @override
  String get helpHomeStep4Body =>
      'Touchez l’œil pour masquer tous les montants quand quelqu’un regarde.';

  @override
  String get helpHomeStep5Title => 'Tout ajouter';

  @override
  String get helpHomeStep5Body =>
      'Touchez + pour une opération, un relevé, un placement ou tout ce qui se trouve sous Plus.';

  @override
  String get helpMoneySummary =>
      'Où est passé l’argent ce mois-ci, ce qui est entré et ce qui est sorti.';

  @override
  String get helpMoneyStep1Title => 'Choisir un mois';

  @override
  String get helpMoneyStep1Body =>
      'Utilisez les flèches en haut pour voir un autre mois.';

  @override
  String get helpMoneyStep2Title => 'Dépensé et rythme';

  @override
  String get helpMoneyStep2Body =>
      'Ce que vous avez dépensé jusqu’ici, et où vous en serez en fin de mois à ce rythme.';

  @override
  String get helpMoneyStep3Title => 'Où il est passé';

  @override
  String get helpMoneyStep3Body =>
      'Les dépenses par catégorie, les plus grosses d’abord.';

  @override
  String get helpMoneyStep4Title => 'Flux de trésorerie';

  @override
  String get helpMoneyStep4Body =>
      'L’argent entré, sorti et ce qui reste. Les virements entre vos comptes ne comptent pas.';

  @override
  String get helpMoneyStep5Title => 'À regarder';

  @override
  String get helpMoneyStep5Body =>
      'Des remarques sur les budgets et les opérations à classer, quand il y a quelque chose à voir.';

  @override
  String get helpNewTransactionSummary =>
      'Enregistrez de l’argent dépensé, gagné ou déplacé entre vos comptes.';

  @override
  String get helpNewTransactionStep1Title => 'Choisir le type';

  @override
  String get helpNewTransactionStep1Body =>
      'Dépense, Revenu ou Virement. Le montant et la date restent quand vous changez.';

  @override
  String get helpNewTransactionStep2Title => 'Dites-le';

  @override
  String get helpNewTransactionStep2Body =>
      'Touchez le micro et dites par exemple « Payé 45 chez Carrefour avec la Visa hier ». Qima remplit le formulaire sur cet appareil ; vérifiez-le puis touchez Enregistrer.';

  @override
  String get helpNewTransactionStep3Title => 'Catégorie';

  @override
  String get helpNewTransactionStep3Body =>
      'Les dépenses et revenus vont dans une catégorie. Un virement entre vos comptes n’est jamais une dépense.';

  @override
  String get helpNewTransactionStep4Title => 'Refusée';

  @override
  String get helpNewTransactionStep4Body =>
      'Activez Refusée pour un paiement qui n’est pas passé : il apparaît barré et ne compte jamais.';

  @override
  String get helpTransactionsSummary =>
      'Toutes les opérations, les plus récentes d’abord, et leur effet sur vos comptes.';

  @override
  String get helpTransactionsStep1Title => 'En ouvrir une';

  @override
  String get helpTransactionsStep1Body =>
      'Touchez une opération pour voir chaque compte touché, et de combien.';

  @override
  String get helpTransactionsStep2Title => 'Comment elle compte';

  @override
  String get helpTransactionsStep2Body =>
      'Chacune indique s’il s’agit d’une dépense, d’un revenu, d’un virement entre vos comptes ou d’une variation de valeur.';

  @override
  String get helpTransactionsStep3Title => 'Modifier ou supprimer';

  @override
  String get helpTransactionsStep3Body =>
      'Ouvrez-la, puis modifiez-la ou supprimez-la. La suppression remet chaque compte comme avant.';

  @override
  String get helpAccountsSummary =>
      'Comptes bancaires, espèces, cartes et prêts, avec le solde de chacun aujourd’hui.';

  @override
  String get helpAccountsStep1Title => 'Ajouter un compte';

  @override
  String get helpAccountsStep1Body =>
      'Donnez-lui un nom, un type et son solde du jour. Qima part de ce chiffre.';

  @override
  String get helpAccountsStep2Title => 'Vérifier le solde';

  @override
  String get helpAccountsStep2Body =>
      'Ouvrez un compte et saisissez ce qu’affiche votre banque. En cas d’écart, choisissez : ajouter une opération, ou modifier le solde d’ouverture pour que rien ne compte comme dépense.';

  @override
  String get helpAccountsStep3Title => 'Compter les espèces';

  @override
  String get helpAccountsStep3Body =>
      'Pour les espèces, comptez ce qu’il y a dans votre portefeuille et Qima ajuste le solde.';

  @override
  String get helpAccountsStep4Title => 'Payer une carte ou un prêt';

  @override
  String get helpAccountsStep4Body =>
      'Ouvrez la carte ou le prêt et touchez Payer pour enregistrer un paiement depuis un autre compte.';

  @override
  String get helpAccountsStep5Title => 'En retirer un';

  @override
  String get helpAccountsStep5Body =>
      'Un compte avec des opérations est archivé pour que l’historique reste juste. Un compte jamais utilisé est supprimé.';

  @override
  String get helpBalanceSheetSummary =>
      'Tout ce que vous possédez et tout ce que vous devez, jusqu’à votre patrimoine net.';

  @override
  String get helpBalanceSheetStep1Title => 'Ce que vous possédez';

  @override
  String get helpBalanceSheetStep1Body =>
      'Les comptes, les placements aux prix en direct et les biens à la valeur que vous fixez.';

  @override
  String get helpBalanceSheetStep2Title => 'Ce que vous devez';

  @override
  String get helpBalanceSheetStep2Body =>
      'Les cartes, les prêts (capital seulement) et l’argent que vous devez à des personnes.';

  @override
  String get helpBalanceSheetStep3Title => 'Comment le total est calculé';

  @override
  String get helpBalanceSheetStep3Body =>
      'Ouvrez-le pour voir chaque règle, comme le taux en direct utilisé pour les autres devises.';

  @override
  String get helpBalanceSheetStep4Title => 'En exclure un';

  @override
  String get helpBalanceSheetStep4Body =>
      'Désactivez Compter dans la valeur nette sur un compte ou un bien ; son historique reste juste.';

  @override
  String get helpAssetsSummary =>
      'Un logement, un terrain, une voiture ou une part d’entreprise, à la valeur que vous fixez.';

  @override
  String get helpAssetsStep1Title => 'Ajouter un bien';

  @override
  String get helpAssetsStep1Body =>
      'Choisissez un type, puis donnez une valeur et une date. L’or et l’argent au poids sont des placements.';

  @override
  String get helpAssetsStep2Title => 'Mettre à jour la valeur';

  @override
  String get helpAssetsStep2Body =>
      'Chaque mise à jour est datée. La plus récente compte ; les anciennes restent dans l’historique.';

  @override
  String get helpAssetsStep3Title => 'Un prêt dessus';

  @override
  String get helpAssetsStep3Body =>
      'Liez le prêt garanti par ce bien pour voir ce qui reste dû à côté de sa valeur.';

  @override
  String get helpAssetsStep4Title => 'Vendu';

  @override
  String get helpAssetsStep4Body =>
      'Enregistrez la vente : l’argent va sur un compte et le bien quitte votre bilan.';

  @override
  String get helpImportStatementSummary =>
      'Importez des opérations depuis le PDF, l’Excel ou le CSV de votre banque, des captures d’écran ou un fichier copié.';

  @override
  String get helpImportStatementStep1Title => 'Choisir les fichiers';

  @override
  String get helpImportStatementStep1Body =>
      'Depuis Fichiers, Photos, le presse-papiers, ou Partager › Qima depuis n’importe quelle app, sur iPhone comme sur Android. Un message de la banque partagé en texte fonctionne aussi. Ils sont lus sur cet appareil.';

  @override
  String get helpImportStatementStep2Title => 'Vérifier chaque ligne';

  @override
  String get helpImportStatementStep2Body =>
      'Choisissez le compte, décochez ce que vous ne voulez pas et corrigez les catégories. Les lignes déjà dans Qima sont décochées.';

  @override
  String get helpImportStatementStep3Title => 'Aligner le solde';

  @override
  String get helpImportStatementStep3Body =>
      'Quand le relevé affiche un solde, cochez Ramener le solde. Puis choisissez : modifier le solde d’ouverture, ou ajouter une opération pour l’écart.';

  @override
  String get helpImportStatementStep4Title => 'Les ajouter';

  @override
  String get helpImportStatementStep4Body =>
      'Touchez Ajouter. Les fichiers sont supprimés une fois importés.';

  @override
  String get helpBankMessagesSummary =>
      'Ajoutez les achats depuis les messages de votre banque, après les avoir vérifiés un par un.';

  @override
  String get helpBankMessagesStep1Title => 'Sur Android';

  @override
  String get helpBankMessagesStep1Body =>
      'Activez Lire les nouveaux messages bancaires et autorisez l’accès. Importez les 60 derniers jours la première fois.';

  @override
  String get helpBankMessagesStep2Title => 'Sur iPhone';

  @override
  String get helpBankMessagesStep2Body =>
      'Configurez une fois une automatisation Raccourcis, pour que chaque message aille à l’action « Add a bank message » de Qima.';

  @override
  String get helpBankMessagesStep3Title => 'Vérifier avant d’ajouter';

  @override
  String get helpBankMessagesStep3Body =>
      'Les messages attendent dans la revue d’import, chacun sous le compte qu’il indique ; déplacez-en un s’il est mal placé et Qima retient l’expéditeur. Corrigez un message une fois et le suivant du même type sera lu comme vous l’avez montré. Les codes, offres et doublons sont ignorés.';

  @override
  String get helpBankMessagesStep4Title => 'Privé';

  @override
  String get helpBankMessagesStep4Body =>
      'Les messages sont lus sur cet appareil et ne le quittent jamais.';

  @override
  String get helpCategoriesSummary =>
      'Classez les dépenses par catégorie et apprenez à Qima où va chaque nom.';

  @override
  String get helpCategoriesStep1Title => 'À classer';

  @override
  String get helpCategoriesStep1Body =>
      'Choisissez une catégorie une fois par nom. Les imports de ce nom l’utiliseront désormais.';

  @override
  String get helpCategoriesStep2Title => 'Opérations précédentes';

  @override
  String get helpCategoriesStep2Body =>
      'Qima propose aussi de déplacer les opérations précédentes du même nom.';

  @override
  String get helpCategoriesStep3Title => 'Vos catégories';

  @override
  String get helpCategoriesStep3Body =>
      'Ajoutez, renommez ou supprimez des catégories. Les opérations d’une catégorie supprimée la gardent dans leur historique.';

  @override
  String get helpCategoriesStep4Title => 'Oublier un nom';

  @override
  String get helpCategoriesStep4Body =>
      'Oubliez ce que Qima a appris pour un nom, et ses imports se classent de nouveau à la main.';

  @override
  String get helpBudgetSummary =>
      'Un montant mensuel pour chaque catégorie à surveiller.';

  @override
  String get helpBudgetStep1Title => 'Fixer un montant';

  @override
  String get helpBudgetStep1Body =>
      'Touchez une catégorie et saisissez son montant mensuel. Zéro le retire.';

  @override
  String get helpBudgetStep2Title => 'Reste à dépenser';

  @override
  String get helpBudgetStep2Body =>
      'L’accueil montre ce qui reste ce mois-ci, et Argent signale une catégorie en avance sur son rythme.';

  @override
  String get helpBudgetStep3Title => 'Ce qui compte';

  @override
  String get helpBudgetStep3Body =>
      'Les paiements de carte, virements et le capital des prêts ne comptent jamais.';

  @override
  String get helpRecurringSummary =>
      'Loyer, factures, échéances et revenus, affichés dans À venir avant leur date.';

  @override
  String get helpRecurringStep1Title => 'En ajouter un';

  @override
  String get helpRecurringStep1Body =>
      'Donnez-lui un nom, un montant, le compte et sa date : une fois, ou chaque semaine, mois, trimestre ou année. Un paiement en plusieurs fois peut s’arrêter après un nombre d’échéances.';

  @override
  String get helpRecurringStep2Title => 'À venir';

  @override
  String get helpRecurringStep2Body =>
      'L’accueil liste les prochains, entrées et sorties, et un rappel peut arriver la veille.';

  @override
  String get helpRecurringStep3Title => 'Modifier ou retirer';

  @override
  String get helpRecurringStep3Body =>
      'Touchez-en un pour l’enregistrer, le passer, le modifier ou le retirer.';

  @override
  String get helpPeopleSummary =>
      'Qui vous doit, à qui vous devez, et les remboursements.';

  @override
  String get helpPeopleStep1Title => 'Prêté ou emprunté';

  @override
  String get helpPeopleStep1Body =>
      'Touchez + › Plus › Prêté ou Emprunté, puis tapez le nom de la personne.';

  @override
  String get helpPeopleStep2Title => 'Remboursements';

  @override
  String get helpPeopleStep2Body =>
      'Enregistrez Remboursement reçu ou Remboursement versé, et ce qui est dû baisse.';

  @override
  String get helpPeopleStep3Title => 'Partage d’addition';

  @override
  String get helpPeopleStep3Body =>
      'Payez toute l’addition et partagez-la : seule votre part est une dépense, le reste vous est dû.';

  @override
  String get helpFeaturesSummary =>
      'Activez ou désactivez des parties de Qima. Elles s’activent aussi d’elles-mêmes à la première utilisation.';

  @override
  String get helpFeaturesStep1Title => 'En désactiver une';

  @override
  String get helpFeaturesStep1Body =>
      'Ses écrans se masquent, jamais votre argent : ses montants comptent toujours dans le bilan.';

  @override
  String get helpFeaturesStep2Title => 'Activée à l’usage';

  @override
  String get helpFeaturesStep2Body =>
      'Enregistrez votre premier remboursement de prêt et Prêts s’active, avec Annuler si vous n’en voulez pas.';

  @override
  String get helpSheetAboutHeader => 'À PROPOS DE CETTE PAGE';

  @override
  String get helpSheetHowToHeader => 'COMMENT L\'UTILISER';

  @override
  String get helpSheetIndexHeader => 'AIDE';

  @override
  String get helpSheetWidgetsHeader => 'AIDE · RÉGLAGES';

  @override
  String get helpSheetCloseTooltip => 'Fermer';

  @override
  String get helpIndexIntro =>
      'Choisissez une page pour voir ce qu’elle fait et comment l’utiliser.';

  @override
  String get helpWatchlistTitle => 'Prix';

  @override
  String get helpWatchlistSummary =>
      'Les prix en direct de tout ce que vous suivez.';

  @override
  String get helpWatchlistStep1Title => 'Ouvrez une carte';

  @override
  String get helpWatchlistStep1Body =>
      'Appuyez sur une carte pour son graphique, ses statistiques clés et vos avoirs.';

  @override
  String get helpWatchlistStep2Title => 'Ajoutez un actif';

  @override
  String get helpWatchlistStep2Body =>
      'Touchez + en bas, puis Ajouter au suivi.';

  @override
  String get helpWatchlistStep3Title => 'Filtrez la liste';

  @override
  String get helpWatchlistStep3Body =>
      'Affichez uniquement les métaux, cryptos, actions, indices ou devises.';

  @override
  String get helpWatchlistStep4Title => 'Changez la période du graphique';

  @override
  String get helpWatchlistStep4Body =>
      'Choisissez de 1S à Tout sous le graphique du portefeuille.';

  @override
  String get helpWatchlistStep5Title => 'Actualisez les prix';

  @override
  String get helpWatchlistStep5Body =>
      'Appuyez sur actualiser pour récupérer les derniers prix maintenant.';

  @override
  String get helpAssetDetailTitle => 'Détail de l\'actif';

  @override
  String get helpAssetDetailSummary =>
      'Le prix, le graphique et les statistiques d\'un actif, plus ce que vous en détenez.';

  @override
  String get helpAssetDetailStep1Title => 'Choisissez une période';

  @override
  String get helpAssetDetailStep1Body =>
      'Basculez entre 1J et Tout sous le graphique.';

  @override
  String get helpAssetDetailStep2Title =>
      'Changez l\'unité, le carat ou la devise';

  @override
  String get helpAssetDetailStep2Body =>
      'Appuyez sur les réglages en haut de la page.';

  @override
  String get helpAssetDetailStep3Title => 'Comparez les unités';

  @override
  String get helpAssetDetailStep3Body =>
      'Le prix par unité affiche l\'once, le kilogramme et chaque carat côte à côte.';

  @override
  String get helpAssetDetailStep4Title => 'Configurez une alerte';

  @override
  String get helpAssetDetailStep4Body =>
      'Appuyez sur + dans la carte Alertes pour être averti quand le prix franchit un niveau ou évolue d’un pourcentage.';

  @override
  String get helpAssetDetailStep5Title => 'Suivez ce que vous détenez';

  @override
  String get helpAssetDetailStep5Body =>
      'Appuyez sur Positions pour voir vos transactions ou ajouter un achat ou une vente.';

  @override
  String get helpPortfolioTitle => 'Portefeuille';

  @override
  String get helpPortfolioSummary =>
      'Tout ce que vous détenez, additionné dans votre devise de base, avec la part et le gain de chaque actif.';

  @override
  String get helpPortfolioStep1Title => 'Lisez le donut';

  @override
  String get helpPortfolioStep1Body =>
      'Chaque portion représente la part d\'un actif dans votre valeur totale.';

  @override
  String get helpPortfolioStep2Title => 'Ouvrez un actif';

  @override
  String get helpPortfolioStep2Body =>
      'Appuyez sur une ligne pour voir ses transactions, son coût moyen et son gain.';

  @override
  String get helpPortfolioStep3Title => 'Ajoutez un achat';

  @override
  String get helpPortfolioStep3Body =>
      'Touchez + en bas, puis Ajouter une position. Ou ouvrez un actif et touchez Positions.';

  @override
  String get helpPortfolioStep4Title => 'Changez la devise';

  @override
  String get helpPortfolioStep4Body =>
      'Les totaux utilisent votre devise de base, définie dans Réglages.';

  @override
  String get helpPortfolioStep5Title => 'Masquez les montants';

  @override
  String get helpPortfolioStep5Body =>
      'Activez Masquer les montants dans Réglages pour masquer toutes les valeurs.';

  @override
  String get helpPortfolioStep6Title => 'Le mois dernier';

  @override
  String get helpPortfolioStep6Body =>
      'Un court résumé de l\'évolution de vos positions, calculé à partir de vos propres données. Désactivez-le dans Réglages.';

  @override
  String get helpPortfolioStep7Title => 'Demandez à Siri';

  @override
  String get helpPortfolioStep7Body =>
      'Demandez à Siri ou utilisez Raccourcis pour connaître la valeur de votre portefeuille ou un prix, sans ouvrir Qima.';

  @override
  String get helpLotEditorTitle => 'Transaction';

  @override
  String get helpLotEditorSummary =>
      'Enregistrez un achat, une vente, un transfert ou des frais. Votre avoir, votre coût moyen et vos gains en découlent.';

  @override
  String get helpLotEditorStep1Title => 'Type';

  @override
  String get helpLotEditorStep1Body =>
      'Achat ajoute à un coût. Vente retire et réalise un gain ou une perte. Transfert fait entrer ou sortir une quantité. Frais enregistre une charge.';

  @override
  String get helpLotEditorStep2Title => 'Carat';

  @override
  String get helpLotEditorStep2Body =>
      'Pour l’or au gramme ou au kilo, choisissez 24K, 22K, 21K ou 18K. Tout est compté en or fin, les carats se combinent donc correctement.';

  @override
  String get helpLotEditorStep3Title => 'Prix et frais';

  @override
  String get helpLotEditorStep3Body =>
      'Saisissez le prix unitaire ou le total, et l’éventuelle commission. Une vente affiche ce qu’elle réalise avant l’enregistrement.';

  @override
  String get helpLotEditorStep4Title => 'Date';

  @override
  String get helpLotEditorStep4Body =>
      'Le jour où elle a eu lieu. Une vente ne peut pas être datée d’avant que vous déteniez assez.';

  @override
  String get helpLotEditorStep5Title => 'Enregistrez';

  @override
  String get helpLotEditorStep5Body =>
      'Modifiez ou supprimez une transaction à tout moment depuis le registre de l’avoir.';

  @override
  String get helpAddAssetTitle => 'Ajouter au suivi ou une position';

  @override
  String get helpAddAssetSummary =>
      'Suivez un prix dans votre liste de suivi, ou enregistrez un achat.';

  @override
  String get helpAddAssetStep1Title => 'Recherchez';

  @override
  String get helpAddAssetStep1Body =>
      'Touchez +, puis Ajouter au suivi. Cherchez par nom ou symbole dans n\'importe quelle langue de l\'app, comme or, ذهب ou BTC.';

  @override
  String get helpAddAssetStep2Title => 'Choisissez un résultat';

  @override
  String get helpAddAssetStep2Body =>
      'Choisissez la devise et l\'unité de son prix, puis ajoutez-le à votre liste.';

  @override
  String get helpAddAssetStep3Title => 'Absent de la liste ?';

  @override
  String get helpAddAssetStep3Body =>
      'Ajoutez le symbole comme ticker personnalisé. Qima le vérifie d’abord auprès du fournisseur de prix.';

  @override
  String get helpAddAssetStep4Title => 'Vous avez changé d\'avis ?';

  @override
  String get helpAddAssetStep4Body =>
      'Appuyez sur Annuler dans la confirmation en bas.';

  @override
  String get helpPriceAlertsTitle => 'Alertes de prix';

  @override
  String get helpPriceAlertsSummary =>
      'Toutes vos alertes, groupées par actif.';

  @override
  String get helpPriceAlertsStep1Title => 'Nouvelle alerte';

  @override
  String get helpPriceAlertsStep1Body =>
      'Appuyez sur +, ou ouvrez un actif et appuyez sur la cloche.';

  @override
  String get helpPriceAlertsStep2Title => 'Suspendez ou reprenez';

  @override
  String get helpPriceAlertsStep2Body =>
      'Utilisez l\'interrupteur. Les alertes ponctuelles se désactivent d\'elles-mêmes après s\'être déclenchées.';

  @override
  String get helpPriceAlertsStep3Title => 'Modifiez ou supprimez';

  @override
  String get helpPriceAlertsStep3Body =>
      'Appuyez sur une alerte pour la modifier ou la supprimer.';

  @override
  String get helpPriceAlertsStep4Title => 'Quand les alertes arrivent';

  @override
  String get helpPriceAlertsStep4Body =>
      'Les prix sont vérifiés environ toutes les 15 minutes en arrière-plan, une alerte peut donc arriver avec quelques minutes de retard.';

  @override
  String get helpPriceAlertsStep5Title => 'Pas de notifications ?';

  @override
  String get helpPriceAlertsStep5Body =>
      'Autorisez les notifications pour Qima dans les réglages système, sinon les alertes ne pourront pas vous parvenir.';

  @override
  String get helpAlertEditorTitle => 'Éditeur d\'alerte';

  @override
  String get helpAlertEditorSummary =>
      'Choisissez quand Qima doit vous avertir au sujet de cet actif.';

  @override
  String get helpAlertEditorStep1Title => 'Prix';

  @override
  String get helpAlertEditorStep1Body =>
      'Avertit quand le prix dépasse ou descend sous votre cible.';

  @override
  String get helpAlertEditorStep2Title => '% de variation';

  @override
  String get helpAlertEditorStep2Body =>
      'Avertit en cas de variation à la hausse, à la baisse, ou dans les deux sens, de 1 à 10 % en 24 heures ou 7 jours.';

  @override
  String get helpAlertEditorStep3Title => 'Vérifiez le déclencheur';

  @override
  String get helpAlertEditorStep3Body =>
      'La ligne sous votre choix indique exactement quels prix la déclencheront.';

  @override
  String get helpAlertEditorStep4Title => 'Répétition';

  @override
  String get helpAlertEditorStep4Body =>
      'Désactivé : l’alerte se déclenche une fois puis s’éteint. Activé : elle se déclenche à chaque fois.';

  @override
  String get helpSettingsTitle => 'Réglages';

  @override
  String get helpSettingsSummary =>
      'Choix qui s\'appliquent à toute l\'application.';

  @override
  String get helpSettingsStep1Title => 'Apparence';

  @override
  String get helpSettingsStep1Body => 'Système, Clair ou Sombre.';

  @override
  String get helpSettingsStep2Title => 'Confidentialité et sécurité';

  @override
  String get helpSettingsStep2Body =>
      'Masquez les montants et verrouillez Qima avec Face ID ou une empreinte digitale.';

  @override
  String get helpSettingsStep3Title => 'Alertes';

  @override
  String get helpSettingsStep3Body =>
      'Consultez toutes les alertes de prix et vérifiez que les notifications sont autorisées.';

  @override
  String get helpSettingsStep4Title => 'Sauvegarde';

  @override
  String get helpSettingsStep4Body =>
      'Enregistrez tout dans un fichier et restaurez-le plus tard.';

  @override
  String get helpSettingsStep5Title => 'Valeurs par défaut';

  @override
  String get helpSettingsStep5Body =>
      'Devise de base, période du graphique, actualisation du widget et langue.';

  @override
  String get helpSettingsStep6Title => 'Intelligence sur l\'appareil';

  @override
  String get helpSettingsStep6Body =>
      'Si vous le souhaitez, laissez le modèle de langage de cet appareil aider à lire les achats et à rédiger le résumé. Il ne fonctionne qu\'ici, ne donne jamais de conseil et ne fournit jamais de nombre.';

  @override
  String get helpBackupTitle => 'Sauvegarde et restauration';

  @override
  String get helpBackupSummary =>
      'Qima n\'a pas de compte : un fichier de sauvegarde est le moyen de conserver vos données si ce téléphone est perdu ou réinitialisé.';

  @override
  String get helpBackupStep1Title => 'Sauvegarde complète';

  @override
  String get helpBackupStep1Body =>
      'Enregistre vos comptes, opérations, biens, liste de suivi, placements et réglages dans un fichier .json.';

  @override
  String get helpBackupStep2Title => 'Ajoutez un mot de passe';

  @override
  String get helpBackupStep2Body =>
      'Facultatif. Vous en aurez besoin pour restaurer, et il ne peut pas être récupéré.';

  @override
  String get helpBackupStep3Title => 'Enregistrez ou partagez';

  @override
  String get helpBackupStep3Body =>
      'Conservez le fichier dans Fichiers ou iCloud Drive, ou envoyez-le-vous.';

  @override
  String get helpBackupStep4Title => 'Restaurer';

  @override
  String get helpBackupStep4Body =>
      'Importez une sauvegarde .json. Fusionner ajoute ce qui manque et ne supprime rien ; Remplacer échange tout contre le fichier.';

  @override
  String get helpBackupStep5Title => 'Tableurs';

  @override
  String get helpBackupStep5Body =>
      'Exportez toutes les transactions en .csv ou importez-en un depuis Qima, un tableur ou un courtier. Cela ajoute des transactions, sans restaurer les réglages.';

  @override
  String get helpWidgetsTitle => 'Widgets';

  @override
  String get helpWidgetsSummary =>
      'Affichez les prix en direct et votre portefeuille sur l\'écran d\'accueil et de verrouillage.';

  @override
  String get helpWidgetsStep1Title =>
      'Touchez et maintenez l\'écran d\'accueil';

  @override
  String get helpWidgetsStep1Body =>
      'Quand les applis se mettent à trembler, appuyez sur Modifier, puis Ajouter un widget.';

  @override
  String get helpWidgetsStep2Title => 'Trouvez Qima';

  @override
  String get helpWidgetsStep2Body =>
      'Recherchez Qima, choisissez Prix ou Portefeuille, sélectionnez une taille et appuyez sur Ajouter le widget.';

  @override
  String get helpWidgetsStep3Title => 'Choisissez ce qu\'il affiche';

  @override
  String get helpWidgetsStep3Body =>
      'Touchez et maintenez le widget, appuyez sur Modifier le widget, puis choisissez l\'actif, l\'unité, le carat, la devise et la période.';

  @override
  String get helpWidgetsStep4Title => 'Écran verrouillé';

  @override
  String get helpWidgetsStep4Body =>
      'Touchez et maintenez l’écran verrouillé, appuyez sur Personnaliser, puis ajoutez un widget Qima.';

  @override
  String get helpWidgetsNote =>
      'Les widgets s\'actualisent toutes les 15 minutes par défaut. Modifiez cela dans Réglages, sous Intervalle d\'actualisation du widget.';

  @override
  String get helpHoldingsTitle => 'Avoirs';

  @override
  String get helpHoldingsSummary =>
      'Toutes les transactions de cet actif — achats, ventes, transferts et frais — et leur résultat.';

  @override
  String get helpHoldingsStep1Title => 'Lisez les totaux';

  @override
  String get helpHoldingsStep1Body =>
      'Ce que vous détenez, votre coût moyen, sa valeur et son gain, ainsi que ce que les ventes ont réalisé.';

  @override
  String get helpHoldingsStep2Title => 'Ajouter une transaction';

  @override
  String get helpHoldingsStep2Body =>
      'Touchez Ajouter pour enregistrer un achat, une vente, un transfert ou des frais.';

  @override
  String get helpHoldingsStep3Title => 'Modifier ou supprimer';

  @override
  String get helpHoldingsStep3Body =>
      'Touchez une ligne pour la modifier ou glissez pour la supprimer. Qima refuse toute modification qui ferait vendre plus que ce que vous déteniez.';

  @override
  String get helpCardConfigTitle => 'Réglages de l\'actif';

  @override
  String get helpCardConfigSummary =>
      'Choisissez la devise, l’unité et le carat affichés par cette carte avant de l’ajouter.';

  @override
  String get helpCardConfigStep1Title => 'Devise';

  @override
  String get helpCardConfigStep1Body =>
      'Les prix s’affichent dans cette devise sur la carte et son graphique.';

  @override
  String get helpCardConfigStep2Title => 'Unité';

  @override
  String get helpCardConfigStep2Body =>
      'Pour les métaux, choisissez once troy, gramme ou kilogramme.';

  @override
  String get helpCardConfigStep3Title => 'Carat';

  @override
  String get helpCardConfigStep3Body =>
      'Pour l\'or au poids, choisissez la pureté à coter.';

  @override
  String get helpCardConfigStep4Title => 'Ajoutez-le';

  @override
  String get helpCardConfigStep4Body =>
      'Vous pourrez modifier ces réglages plus tard depuis la page de détail de l’actif.';

  @override
  String get helpCustomTickerTitle => 'Ticker personnalisé';

  @override
  String get helpCustomTickerSummary =>
      'Suivez une action, un ETF ou un indice absent du catalogue Qima grâce à son symbole.';

  @override
  String get helpCustomTickerStep1Title => 'Saisissez le symbole';

  @override
  String get helpCustomTickerStep1Body =>
      'Saisissez le symbole exact du ticker, comme TSLA ou VOO.';

  @override
  String get helpCustomTickerStep2Title => 'Qima le vérifie';

  @override
  String get helpCustomTickerStep2Body =>
      'Il est d\'abord recherché auprès du fournisseur de prix, ce qui permet de détecter une faute de frappe avant l\'ajout.';

  @override
  String get helpCustomTickerStep3Title => 'Ajoutez-le';

  @override
  String get helpCustomTickerStep3Body =>
      'Il est ajouté à votre liste de suivi avec son nom et son prix réels.';

  @override
  String get helpCurrencyPickerTitle => 'Sélecteur de devise';

  @override
  String get helpCurrencyPickerSummary =>
      'Choisissez la devise dans laquelle afficher les prix et les totaux.';

  @override
  String get helpCurrencyPickerStep1Title => 'Recherchez';

  @override
  String get helpCurrencyPickerStep1Body =>
      'Saisissez un code ISO ou le nom d’une devise, comme EUR ou dirham.';

  @override
  String get helpCurrencyPickerStep2Title => 'Choisissez-en une';

  @override
  String get helpCurrencyPickerStep2Body =>
      'Appuyez sur une devise pour l’utiliser immédiatement.';

  @override
  String get helpImportPreviewTitle => 'Aperçu de la restauration';

  @override
  String get helpImportPreviewSummary =>
      'Consultez le contenu d\'un fichier de sauvegarde avant qu\'il ne modifie quoi que ce soit sur ce téléphone.';

  @override
  String get helpImportPreviewStep1Title => 'Vérifiez le contenu';

  @override
  String get helpImportPreviewStep1Body =>
      'Voyez combien de cartes, transactions et alertes contient le fichier avant de restaurer.';

  @override
  String get helpImportPreviewStep2Title => 'Fusionner ou Remplacer';

  @override
  String get helpImportPreviewStep2Body =>
      'Fusionner ajoute ce qui manque et ne supprime rien. Remplacer échange tout contre le fichier.';

  @override
  String get helpImportPreviewStep3Title => 'Confirmez';

  @override
  String get helpImportPreviewStep3Body =>
      'Un fichier protégé par mot de passe demande d\'abord ce mot de passe.';

  @override
  String get settingsHelpGroup => 'Aide';

  @override
  String get settingsHelpReplayTour => 'Revoir la visite';

  @override
  String get settingsHelpReplayTourSubtitle =>
      'Une courte visite d’Accueil, Argent et Prix';

  @override
  String get settingsHelpHowQimaWorks => 'Comment fonctionne Qima';

  @override
  String get settingsHelpHowQimaWorksSubtitle =>
      'Un guide rapide de chaque page';

  @override
  String get settingsHelpAddWidget => 'Ajoutez un widget';

  @override
  String get settingsHelpAddWidgetSubtitle =>
      'Écran d\'accueil et de verrouillage';

  @override
  String get commonDone => 'OK';

  @override
  String get zakatTitle => 'Zakat';

  @override
  String get zakatSettingsTitle => 'Réglages de la zakat';

  @override
  String get settingsZakatSubtitle =>
      'Base du nisab, ce qui compte, date du hawl et rappel';

  @override
  String get zakatEmptyTitle => 'Rien à calculer pour l’instant';

  @override
  String get zakatEmptyMessage =>
      'La zakat se calcule à partir de vos avoirs. Ajoutez un achat à un actif : il apparaîtra ici, avec ce qui compte pour le nisab.';

  @override
  String get zakatNisabSection => 'Nisab';

  @override
  String get zakatWhatCountsSection => 'Ce qui compte';

  @override
  String get zakatStatusAbove => 'Au-dessus du nisab';

  @override
  String get zakatStatusBelow => 'En dessous du nisab';

  @override
  String get zakatStatusUnknown => 'Nisab pas encore évalué';

  @override
  String zakatDueLabel(String rate) {
    return 'Zakat due · $rate';
  }

  @override
  String zakatExplainAboveNoHawl(String base) {
    return 'Sur une assiette de $base. Indiquez la date de votre hawl pour savoir quand elle est due.';
  }

  @override
  String zakatExplainAboveToday(String base) {
    return 'Sur une assiette de $base. Votre hawl s’achève aujourd’hui.';
  }

  @override
  String zakatExplainAboveUpcoming(String base, String date, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'dans $days jours',
      one: 'dans 1 jour',
    );
    return 'Sur une assiette de $base. Due à la fin de votre hawl, le $date ($_temp0), si votre patrimoine reste au-dessus du nisab.';
  }

  @override
  String zakatExplainBelow(String base, String threshold) {
    return 'Votre assiette de $base est inférieure au nisab du jour, $threshold : aucune zakat n’est due.';
  }

  @override
  String zakatExplainUnknown(String metal) {
    return 'Le cours du jour de l’$metal n’est pas encore chargé : impossible de vérifier le nisab pour l’instant.';
  }

  @override
  String get zakatRetry => 'Réessayer';

  @override
  String get zakatUnpricedNote =>
      'Certains actifs n’ont pas encore de cours et ne sont pas comptés. Ils le seront dès que leur cours sera chargé.';

  @override
  String get zakatBasisRow => 'Base';

  @override
  String zakatBasisValue(String metal, String grams) {
    return '$metal · $grams g';
  }

  @override
  String zakatOtherBasisLine(String metal, String amount) {
    return 'Sur la base de l’$metal : $amount';
  }

  @override
  String get zakatThresholdToday => 'Seuil du jour';

  @override
  String get zakatYourBase => 'Votre assiette';

  @override
  String get zakatHawlStart => 'Début du hawl';

  @override
  String get zakatHawlSet => 'Choisir';

  @override
  String get zakatHawlNotSetSubtitle =>
      'Le jour où votre patrimoine a atteint le nisab pour la première fois';

  @override
  String get zakatHawlCompletesToday => 's’achève aujourd’hui';

  @override
  String zakatHawlNext(String date) {
    return 'prochain le $date';
  }

  @override
  String get zakatWhatCountsFooter =>
      'Désactivez un actif pour l’exclure, par exemple des bijoux portés au quotidien si vous suivez l’avis qui les exempte.';

  @override
  String zakatExcludedClass(String cls) {
    return '$cls désactivé';
  }

  @override
  String get zakatExcludedHolding => 'exclu';

  @override
  String get zakatExcludedNoPrice => 'pas encore de cours';

  @override
  String zakatLineTitle(String name, String quantity) {
    return '$name · $quantity';
  }

  @override
  String get zakatDisclaimer =>
      'Qima calcule, il ne rend pas d’avis. La base et ce qui compte sont à vous de fixer : en cas de doute, consultez un savant de confiance.';

  @override
  String get assetGroupMetals => 'Métaux';

  @override
  String get assetGroupCrypto => 'Crypto';

  @override
  String get assetGroupEquities => 'Actions';

  @override
  String get assetGroupCash => 'Liquidités et devises';

  @override
  String get zakatClassMetalsSubtitle => 'Or, argent, platine, palladium';

  @override
  String get zakatClassCryptoSubtitle => 'Traitées comme un actif négociable';

  @override
  String get zakatClassEquitiesSubtitle =>
      'Désactivé par défaut : les avis divergent sur les actions détenues à long terme';

  @override
  String get zakatClassCashSubtitle => 'Les devises que vous détenez';

  @override
  String zakatOverridesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count actifs réglés individuellement',
      one: '1 actif réglé individuellement',
    );
    return '$_temp0';
  }

  @override
  String get zakatOverridesSubtitle =>
      'Choisis sur l’écran zakat, en dérogation à leur catégorie';

  @override
  String get zakatOverridesReset => 'Réinitialiser';

  @override
  String get zakatNisabBasisSection => 'Base du nisab';

  @override
  String get zakatClassesSection => 'Catégories soumises';

  @override
  String get zakatHawlSection => 'Hawl';

  @override
  String get zakatBasisPriceMissing => 'Cours pas encore chargé';

  @override
  String zakatBasisToday(String amount) {
    return '$amount aujourd’hui';
  }

  @override
  String zakatBasisHigher(String amount) {
    return 'Seuil plus élevé · $amount aujourd’hui';
  }

  @override
  String zakatBasisLower(String amount) {
    return 'Seuil plus bas · $amount aujourd’hui · plus de personnes redevables';
  }

  @override
  String get zakatCalendar => 'Calendrier';

  @override
  String get zakatCalendarHijri => 'Hégirien';

  @override
  String get zakatCalendarGregorian => 'Grégorien';

  @override
  String get zakatGregorianNote =>
      'Les dates s’affichent dans le calendrier grégorien. Le hawl reste une année lunaire : il se termine environ 11 jours plus tôt chaque année grégorienne.';

  @override
  String get zakatHawlClear => 'Effacer la date du hawl';

  @override
  String get zakatRemind => 'Me le rappeler';

  @override
  String get zakatRemindSubtitle =>
      'Une notification le jour où votre hawl s’achève';

  @override
  String get zakatRemindNeedsStart =>
      'Indiquez d’abord la date de début du hawl';

  @override
  String get zakatRemindNotificationsOff =>
      'Les notifications de Qima sont désactivées : activez-les dans les réglages du système pour recevoir ce rappel';

  @override
  String get zakatHawlPickerTitle => 'Début du hawl';

  @override
  String get zakatHawlPickerDay => 'Jour';

  @override
  String get zakatHawlPickerMonth => 'Mois';

  @override
  String get zakatHawlPickerYear => 'Année';

  @override
  String get zakatHawlPickerFuture =>
      'Un hawl ne peut pas commencer dans le futur';

  @override
  String zakatHawlPickerGregorian(String date) {
    return 'Grégorien : $date';
  }

  @override
  String zakatEntryDue(String amount) {
    return '$amount dus · au-dessus du nisab';
  }

  @override
  String get zakatEntryCalculate => 'Voir ce qui est dû';

  @override
  String get zakatReminderNotificationTitle => 'Votre hawl est achevé';

  @override
  String get zakatReminderNotificationBody =>
      'Votre année de zakat s’est achevée aujourd’hui. Ouvrez Qima pour voir ce qui est dû.';

  @override
  String get hijriMonth1 => 'Mouharram';

  @override
  String get hijriMonth2 => 'Safar';

  @override
  String get hijriMonth3 => 'Rabia al-Awal';

  @override
  String get hijriMonth4 => 'Rabia ath-Thani';

  @override
  String get hijriMonth5 => 'Joumada al-Oula';

  @override
  String get hijriMonth6 => 'Joumada ath-Thania';

  @override
  String get hijriMonth7 => 'Rajab';

  @override
  String get hijriMonth8 => 'Chaabane';

  @override
  String get hijriMonth9 => 'Ramadan';

  @override
  String get hijriMonth10 => 'Chawwal';

  @override
  String get hijriMonth11 => 'Dhou al-Qi’da';

  @override
  String get hijriMonth12 => 'Dhou al-Hijja';

  @override
  String hijriDate(int day, String month, int year) {
    return '$day $month $year H';
  }

  @override
  String get helpZakatTitle => 'Zakat';

  @override
  String get helpZakatSummary =>
      'Qima calcule la zakat à partir de ce que vous possédez aux prix du jour. Il calcule ; les choix derrière le calcul vous appartiennent.';

  @override
  String get helpZakatStep1Title => 'Nisab';

  @override
  String get helpZakatStep1Body =>
      'Le seuil est de 85 g d’or fin ou 595 g d’argent, au cours du moment. Choisissez la base dans les réglages ; celle de l’argent est plus basse, donc plus de personnes sont redevables.';

  @override
  String get helpZakatStep2Title => 'Ce qui compte';

  @override
  String get helpZakatStep2Body =>
      'Les espèces, métaux et cryptos comptent par défaut, et les biens destinés à la vente à leur valeur ; pas les actions. Les soldes de carte et l’argent dû à des personnes sont déduits. Désactivez n’importe quel élément.';

  @override
  String get helpZakatStep3Title => 'Hawl';

  @override
  String get helpZakatStep3Body =>
      'Indiquez le jour où votre patrimoine a atteint le nisab. La zakat est due chaque année lunaire ensuite, et Qima peut vous le rappeler le jour venu.';

  @override
  String get helpZakatStep4Title => 'Un calculateur, pas une fatwa';

  @override
  String get helpZakatStep4Body =>
      'Les savants divergent sur la base, les actions et les bijoux. Chaque réglage par défaut peut être modifié ; en cas de doute, consultez un savant de confiance.';

  @override
  String get allocationTitle => 'Répartition';

  @override
  String get allocationDetails => 'Détails';

  @override
  String get allocationByGroup => 'Par catégorie';

  @override
  String get allocationMetalsByForm => 'Métaux · par carat et type';

  @override
  String allocationMetalForm(String metal, String karat) {
    return '$metal $karat';
  }

  @override
  String get allocationDriftTitle => 'Évolution';

  @override
  String allocationDriftSince(String date) {
    return 'Évolution · depuis le $date';
  }

  @override
  String allocationDriftChange(String from, String to) {
    return '$from → $to';
  }

  @override
  String get allocationDriftPendingTitle => 'Avant d’avoir un historique';

  @override
  String allocationDriftPending(String date) {
    return 'L’évolution de votre répartition apparaîtra quand vos avoirs auront 14 jours, le $date. D’ici là, voici la répartition du jour : aucune tendance n’est inventée.';
  }

  @override
  String get allocationDriftNoHistory =>
      'Il n’y a pas encore assez de cours enregistrés pour connaître votre répartition à cette date. Elle se complétera au fil du chargement de l’historique.';

  @override
  String allocationSingleGroup(String group) {
    return 'Tout en $group';
  }

  @override
  String get backupImportCountTransactions => 'Transactions';

  @override
  String portfolioTransactionCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count transactions',
      one: '1 transaction',
    );
    return '$_temp0';
  }

  @override
  String get portfolioClosedPositions => 'Positions clôturées';

  @override
  String ledgerTitleWithKarat(String name, String karat) {
    return '$name · $karat';
  }

  @override
  String get ledgerAdd => 'Ajouter';

  @override
  String get ledgerAddFirst => 'Ajouter une transaction';

  @override
  String get ledgerHolding => 'Détention';

  @override
  String get ledgerNothingHeld => 'Plus rien de détenu';

  @override
  String ledgerPerUnit(String amount, String unit) {
    return '$amount / $unit';
  }

  @override
  String get ledgerMarketValue => 'Valeur de marché';

  @override
  String get ledgerUnrealised => 'Latent';

  @override
  String get ledgerRealised => 'Réalisé';

  @override
  String ledgerGainWithPercent(String amount, String percent) {
    return '$amount ($percent)';
  }

  @override
  String ledgerDetail(String date, String detail) {
    return '$date · $detail';
  }

  @override
  String ledgerDetailWithFee(String date, String price, String fee) {
    return '$date · $price · frais $fee';
  }

  @override
  String get ledgerNoCostBasis => 'sans coût de base';

  @override
  String get ledgerCostCarried => 'coût reporté';

  @override
  String get ledgerFootnote =>
      'Le coût de base est calculé à partir de ce registre, il n’est pas stocké. Modifier une ligne recalcule l’avoir.';

  @override
  String get ledgerOverdrawnBanner =>
      'Une vente ici dépasse ce qui était détenu à sa date, souvent après des modifications sur deux appareils à la fois. Elle compte comme la vente du reste ; modifiez-la ou supprimez-la pour corriger les totaux.';

  @override
  String ledgerClosedLine(String amount) {
    return 'Plus rien de détenu · réalisé $amount';
  }

  @override
  String get ledgerConflictSaveTitle => 'Cela vendrait trop';

  @override
  String get ledgerConflictDeleteTitle =>
      'Suppression impossible pour l’instant';

  @override
  String ledgerConflictMessage(String kind, String date) {
    return 'L’opération « $kind » du $date vendrait alors plus que ce qui était détenu. Modifiez-la ou supprimez-la d’abord.';
  }

  @override
  String get confirmDeleteTransactionTitle => 'Supprimer cette transaction ?';

  @override
  String confirmDeleteTransactionMessage(String details) {
    return '$details. L’avoir sera recalculé sans elle. Action irréversible.';
  }

  @override
  String get transactionNewTitle => 'Nouvelle transaction';

  @override
  String get transactionEditTitle => 'Modifier la transaction';

  @override
  String get transactionKindBuy => 'Achat';

  @override
  String get transactionKindSell => 'Vente';

  @override
  String get transactionKindTransfer => 'Transfert';

  @override
  String get transactionKindTransferIn => 'Transfert entrant';

  @override
  String get transactionKindTransferOut => 'Transfert sortant';

  @override
  String get transactionKindFee => 'Frais';

  @override
  String get transactionTransferInLabel => 'Entrant';

  @override
  String get transactionTransferOutLabel => 'Sortant';

  @override
  String transactionFineHint(String quantity) {
    return '= $quantity d’or fin';
  }

  @override
  String transactionPerUnitKarat(String unit, String karat) {
    return '$unit · $karat';
  }

  @override
  String transactionBuyPrice(String unit) {
    return 'Prix payé (par $unit)';
  }

  @override
  String transactionSalePrice(String unit) {
    return 'Prix de vente (par $unit)';
  }

  @override
  String transactionCarriedCost(String unit) {
    return 'Coût d’origine (par $unit, facultatif)';
  }

  @override
  String get transactionTotalProceeds => 'Montant total de la vente';

  @override
  String get transactionTotalCarriedCost => 'Coût total d’origine (facultatif)';

  @override
  String get transactionTransferCostHelper =>
      'Son coût d’origine, si vous le connaissez. Laissé vide, il s’ajoute sans coût de base.';

  @override
  String get transactionFee => 'Frais (facultatif)';

  @override
  String get transactionFeeAmount => 'Montant des frais';

  @override
  String get transactionFeeLabel => 'Motif (facultatif)';

  @override
  String get transactionNote => 'Note (facultatif)';

  @override
  String get transactionNeedsQuantity => 'Saisissez une quantité.';

  @override
  String get transactionNeedsPrice => 'Saisissez un prix.';

  @override
  String get transactionNeedsFee => 'Saisissez le montant des frais.';

  @override
  String transactionMoreThanHeld(String held) {
    return 'C’est plus que ce que vous déteniez à cette date ($held).';
  }

  @override
  String get transactionPreviewTitle => 'Aperçu du gain réalisé';

  @override
  String get transactionProceeds => 'Produit';

  @override
  String get transactionBasisReleased => 'Coût de base libéré';

  @override
  String get transactionRealisedGain => 'Gain réalisé';

  @override
  String transactionPreviewRemaining(String quantity, String average) {
    return 'Base du coût moyen pondéré. Restera détenu : $quantity à $average.';
  }

  @override
  String get transactionPreviewClosesPosition =>
      'Base du coût moyen pondéré. Cela vend tout ce que vous détenez.';

  @override
  String get backupCsvHeaderType => 'Type';

  @override
  String get backupCsvHeaderFee => 'Frais';

  @override
  String get backupCsvHeaderNote => 'Note';

  @override
  String get csvImportTitle => 'Importer depuis un tableur';

  @override
  String get csvImportEntryTitle => 'Importer des transactions depuis un CSV';

  @override
  String get csvImportEntrySubtitle =>
      'Depuis un tableur, un courtier ou une autre app';

  @override
  String get csvImportFromBackupError => 'Les importer comme transactions';

  @override
  String csvImportRowCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count lignes',
      one: '1 ligne',
    );
    return '$_temp0';
  }

  @override
  String get csvImportEmptyFile =>
      'Ce fichier a une ligne d’en-tête mais aucune donnée.';

  @override
  String get csvImportColumnsSection => 'Colonnes';

  @override
  String get csvImportColumnsFooter =>
      'Associées depuis la ligne d’en-tête quand c’était possible. Un prix ou un total suffit ; l’actif peut être un symbole ou un nom. * requis.';

  @override
  String get csvImportNotInFile => 'Absent du fichier';

  @override
  String get csvImportOptionsSection => 'Lecture du fichier';

  @override
  String get csvImportFallbackCurrency => 'Devise';

  @override
  String get csvImportFallbackCurrencySubtitle =>
      'Pour les lignes qui n’en indiquent pas';

  @override
  String get csvImportDateOrder => 'Les dates comme 03/04/2026 signifient';

  @override
  String get csvImportDayFirst => '3 avril';

  @override
  String get csvImportMonthFirst => '4 mars';

  @override
  String get csvImportDecimalComma => 'La virgule est le séparateur décimal';

  @override
  String get csvImportDecimalCommaSubtitle =>
      'Lire 1.234,56 comme mille deux cents…';

  @override
  String get csvImportNeedsColumns =>
      'Choisissez au moins l’actif, la date et la quantité.';

  @override
  String get csvImportReview => 'Vérifier les lignes';

  @override
  String get csvImportReadyCount => 'Prêtes';

  @override
  String get csvImportDuplicateCount => 'Déjà dans Qima';

  @override
  String get csvImportProblemCount => 'Non importables';

  @override
  String get csvImportSkipNote =>
      'Les lignes illisibles ou déjà dans Qima sont ignorées. Rien n’est deviné.';

  @override
  String get csvImportShowAll => 'Toutes';

  @override
  String get csvImportShowProblems => 'Ignorées seulement';

  @override
  String get csvImportSkipped => 'Ignorée';

  @override
  String get csvImportDuplicate => 'Doublon';

  @override
  String get csvImportBackToColumns => 'Colonnes';

  @override
  String csvImportConfirm(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Importer $count transactions',
      one: 'Importer 1 transaction',
      zero: 'Rien à importer',
    );
    return '$_temp0';
  }

  @override
  String csvImportDoneTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count transactions importées',
      one: '1 transaction importée',
    );
    return '$_temp0';
  }

  @override
  String get csvImportDoneMessage =>
      'Elles sont dans le registre de chaque actif. Si quelque chose cloche, annuler retire exactement ce que cet import a ajouté.';

  @override
  String get csvImportUndo => 'Annuler cet import';

  @override
  String csvImportUndone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count transactions importées supprimées',
      one: '1 transaction importée supprimée',
    );
    return '$_temp0';
  }

  @override
  String get csvFieldType => 'Type';

  @override
  String get csvFieldAsset => 'Nom de l’actif';

  @override
  String get csvFieldSymbol => 'Symbole';

  @override
  String get csvFieldQuantity => 'Quantité';

  @override
  String get csvFieldUnit => 'Unité';

  @override
  String get csvFieldKarat => 'Carats';

  @override
  String get csvFieldUnitPrice => 'Prix unitaire';

  @override
  String get csvFieldTotal => 'Total';

  @override
  String get csvFieldFee => 'Frais';

  @override
  String get csvFieldCurrency => 'Devise';

  @override
  String get csvFieldDate => 'Date';

  @override
  String get csvFieldNote => 'Note';

  @override
  String get csvProblemUnknownAsset => 'actif inconnu';

  @override
  String get csvProblemMissingQuantity => 'pas de quantité';

  @override
  String get csvProblemBadNumber => 'un nombre est illisible';

  @override
  String get csvProblemMissingPrice => 'pas de prix';

  @override
  String get csvProblemMissingDate => 'pas de date';

  @override
  String get csvProblemBadDate => 'date illisible';

  @override
  String get csvProblemFutureDate => 'date dans le futur';

  @override
  String get csvProblemUnknownType => 'type inconnu';

  @override
  String get csvProblemUnknownCurrency => 'devise inconnue';

  @override
  String get csvProblemUnsupportedUnit => 'unité inadaptée à cet actif';

  @override
  String get csvProblemUnsupportedKarat => 'carats inadaptés à cet actif';

  @override
  String get csvProblemOversell => 'vend plus que ce qui était détenu';

  @override
  String get csvProblemDuplicate => 'déjà dans Qima';

  @override
  String get transactionBuyPricePlain => 'Prix payé';

  @override
  String get transactionSalePricePlain => 'Prix de vente';

  @override
  String get transactionCarriedCostPlain => 'Coût d’origine (facultatif)';

  @override
  String settingsVersion(String version, String build) {
    return 'Version $version ($build)';
  }

  @override
  String get watchlistEditOrder => 'Modifier l\'ordre';

  @override
  String get watchlistSortBy => 'Trier par';

  @override
  String get watchlistSortName => 'Nom';

  @override
  String get watchlistSortChange => 'Meilleures performances';

  @override
  String get watchlistSortAssetClass => 'Classe d\'actifs';

  @override
  String watchlistDragHandle(String name) {
    return 'Déplacer $name';
  }

  @override
  String get watchlistEditOrderHint =>
      'Faites glisser les poignées pour réorganiser. Un tri fixe un nouvel ordre que vous pouvez encore ajuster.';

  @override
  String get shareAction => 'Partager';

  @override
  String shareTitle(String name) {
    return 'Partager $name';
  }

  @override
  String get shareToWhatsappMessage => 'Message WhatsApp';

  @override
  String get shareToWhatsappStatus => 'Statut WhatsApp';

  @override
  String get shareToInstagramPost => 'Publication Instagram';

  @override
  String get shareToInstagramStory => 'Story Instagram';

  @override
  String get shareToFacebookPost => 'Publication Facebook';

  @override
  String get shareToFacebookStory => 'Story Facebook';

  @override
  String get shareToLinkedinPost => 'Publication LinkedIn';

  @override
  String get shareToXPost => 'Publication X';

  @override
  String shareCaption(String name, String price) {
    return '$name est à $price.';
  }

  @override
  String shareCaptionWithChange(
    String name,
    String price,
    String change,
    String range,
  ) {
    return '$name est à $price ($change, $range).';
  }

  @override
  String shareCaptionFooter(String url) {
    return 'Suivi avec Qima : $url';
  }

  @override
  String get shareCaptionCopied =>
      'Texte copié. Collez-le si l\'app ne l\'ajoute pas.';

  @override
  String get shareFailed => 'Impossible de créer l\'image. Réessayez.';

  @override
  String get helpWatchlistStep6Title => 'Changez l\'ordre';

  @override
  String get helpWatchlistStep6Body =>
      'Touchez les flèches en haut pour faire glisser les cartes par leurs poignées, ou triez-les par nom, performance ou classe d\'actifs. Vous pouvez aussi maintenir une carte appuyée pour la déplacer.';

  @override
  String get helpAssetDetailStep6Title => 'Partagez-le';

  @override
  String get helpAssetDetailStep6Body =>
      'Touchez partager pour publier le prix et le graphique en image au format WhatsApp, Instagram, Facebook, LinkedIn ou X, avec un texte prêt.';

  @override
  String get captureRecordThis => 'Enregistrer ceci';

  @override
  String get captureCheckTitle => 'Vérifiez';

  @override
  String get captureYouWrote => 'Vous avez écrit';

  @override
  String get captureRead => 'Compris comme';

  @override
  String get captureFieldType => 'Type';

  @override
  String get captureFieldAsset => 'Actif';

  @override
  String get captureFieldQuantity => 'Quantité';

  @override
  String get captureFieldPrice => 'Prix';

  @override
  String get captureFieldFee => 'Frais';

  @override
  String get captureFieldDate => 'Date';

  @override
  String captureFrom(String words) {
    return 'de « $words »';
  }

  @override
  String get captureBaseCurrency => 'votre devise de référence';

  @override
  String get captureTotalDivided => 'total ÷ quantité';

  @override
  String get captureAssumed => 'supposé';

  @override
  String get captureToday => 'aujourd’hui';

  @override
  String get captureCheck => 'à vérifier';

  @override
  String get captureConfirm => 'Confirmer';

  @override
  String get captureEditFields => 'Modifier';

  @override
  String get captureFootnote =>
      'Chaque champ indique d’où il vient, et rien n’est enregistré avant votre confirmation.';

  @override
  String get captureOnDevice => 'Sur l’appareil';

  @override
  String get captureNothingSent =>
      'Lu sur cet appareil. Rien n’est envoyé nulle part.';

  @override
  String get captureNeedsPrice =>
      'Aucun prix trouvé. Modifiez les champs pour en ajouter un.';

  @override
  String captureRecorded(String summary) {
    return 'Enregistré : $summary';
  }

  @override
  String get settingsSummaries => 'Résumés';

  @override
  String get settingsPlainSummaries => 'Le mois en une phrase';

  @override
  String get settingsPlainSummariesFooter =>
      'Affiche dans Portefeuille, en une phrase, ce qui a fait bouger vos avoirs le mois dernier. Rédigé sur cet appareil à partir de vos propres chiffres.';

  @override
  String get summaryTitle => 'Le mois dernier';

  @override
  String summaryUp(String amount, String percent) {
    return 'Le mois dernier, vos avoirs ont gagné $amount ($percent).';
  }

  @override
  String summaryDown(String amount, String percent) {
    return 'Le mois dernier, vos avoirs ont perdu $amount ($percent).';
  }

  @override
  String get summaryFlat => 'Vos avoirs ont à peine bougé le mois dernier.';

  @override
  String summaryTopMover(String asset, String amount) {
    return '$asset les a le plus fait bouger, $amount.';
  }

  @override
  String summaryTransactions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Vous avez enregistré $count transactions.',
      one: 'Vous avez enregistré 1 transaction.',
    );
    return '$_temp0';
  }

  @override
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
  ) {
    return 'Du $from au $to : de $start à $end, $change. Plus haut $high le $highDate, plus bas $low le $lowDate.';
  }

  @override
  String chartDescriptionHidden(String from, String to, String change) {
    return 'Du $from au $to : $change.';
  }

  @override
  String get dictationStart => 'Dicter un achat';

  @override
  String get dictationLanguage => 'Langue parlée';

  @override
  String get dictationStop => 'Arrêter l’écoute';

  @override
  String get dictationUnsupported =>
      'La saisie vocale dans cette langue n’est pas disponible sur cet appareil. Qima n’écoute que sur l’appareil, jamais via un serveur.';

  @override
  String get dictationDenied =>
      'Le micro ou la reconnaissance vocale est désactivé pour Qima. Activez-les dans Réglages pour dicter un achat.';

  @override
  String get settingsIntelligence => 'Intelligence sur l’appareil';

  @override
  String get settingsUseModel => 'Utiliser le modèle de l’appareil';

  @override
  String get settingsUseModelFooter =>
      'Aide à lire les achats que Qima ne comprend pas seule, et rédige le résumé du mois. Il fonctionne uniquement sur cet appareil, ne donne jamais de conseil et n’apporte jamais de chiffre : chaque montant vient de vos propres données.';

  @override
  String get settingsUseModelAndroid =>
      'Sur Android, le modèle tourne avec ML Kit de Google : vos messages et vos données restent sur le téléphone, et ML Kit envoie à Google des chiffres sur son propre usage, comme le modèle du téléphone et les codes d’erreur.';

  @override
  String get settingsUseModelDownload =>
      'Sur Windows et Linux, l’activer télécharge une fois un modèle ouvert (Qwen2.5, environ 1,1 Go) depuis Hugging Face. Ensuite, il tourne uniquement sur cet ordinateur.';

  @override
  String get modelReady => 'Prêt sur cet appareil';

  @override
  String get modelUnsupported => 'Indisponible sur cet appareil';

  @override
  String get modelTurnedOff =>
      'Activez Apple Intelligence dans les Réglages du système pour l’utiliser';

  @override
  String get modelNotReady => 'Le modèle est encore en téléchargement';

  @override
  String get modelUnsupportedLanguage =>
      'Pas encore disponible dans cette langue';

  @override
  String get receiptScan => 'Scanner un reçu';

  @override
  String get receiptTakePhoto => 'Prendre une photo';

  @override
  String get receiptChoosePhoto => 'Choisir une photo';

  @override
  String get receiptNoText =>
      'Aucun texte trouvé sur cette photo. Réessayez de plus près, avec le reçu bien à plat et bien éclairé.';

  @override
  String get addButton => 'Ajouter';

  @override
  String get addSheetWatch => 'Ajouter au suivi';

  @override
  String get addSheetWatchSubtitle => 'Suivez un prix. Aucun achat nécessaire.';

  @override
  String get addHoldingTitle => 'Ajouter une position';

  @override
  String get addSheetHoldingSpeakScan =>
      'Dictez, scannez un reçu ou saisissez-le.';

  @override
  String get addSheetHoldingSpeak => 'Dictez ou saisissez votre achat.';

  @override
  String get addSheetHoldingScan => 'Scannez un reçu ou saisissez-le.';

  @override
  String get addSheetHoldingType => 'Saisissez votre achat.';

  @override
  String get addSheetSiriTip =>
      'Demandez à Siri : « Combien vaut mon portefeuille Qima »';

  @override
  String get addTypeExample => 'Par exemple : acheté 20 g d\'or 21K à 4100 EGP';

  @override
  String get currencyFieldShowIn => 'Afficher les prix en';

  @override
  String get currencyFieldTransaction => 'Devise de l\'opération';

  @override
  String currencyFieldCount(int count) {
    return '$count devises disponibles';
  }

  @override
  String get currencyFieldMore => 'Plus';

  @override
  String get helpAddAssetStep5Title => 'Ajouter une position';

  @override
  String get helpAddAssetStep5Body =>
      'Touchez +, puis Ajouter une position. Saisissez votre achat, ou dictez-le ou scannez un reçu si cet appareil le permet. Vérifiez ce qui a été lu, puis confirmez.';

  @override
  String get helpAddAssetStep6Title => 'Lu sur cet appareil';

  @override
  String get helpAddAssetStep6Body =>
      'La voix et les reçus sont lus sur cet appareil et ne sont jamais envoyés. Rien n\'est enregistré avant votre confirmation, et chaque nombre vient de ce que vous avez saisi, dit ou scanné.';

  @override
  String get navHome => 'Accueil';

  @override
  String get navMoney => 'Argent';

  @override
  String get navPrices => 'Prix';

  @override
  String get netWorth => 'Valeur nette';

  @override
  String get balanceSheet => 'Bilan';

  @override
  String get youOwn => 'Ce que vous possédez';

  @override
  String get youOweSide => 'Ce que vous devez';

  @override
  String ownOweLine(String own, String owe) {
    return 'Vous possédez $own · Vous devez $owe';
  }

  @override
  String get sheetHoldings => 'Placements';

  @override
  String get sheetHoldingsLive => 'Aux prix actuels';

  @override
  String get sheetCash => 'Espèces et banque';

  @override
  String get sheetOwedToYou => 'On vous doit';

  @override
  String get sheetAssets => 'Biens et plus';

  @override
  String get sheetCards => 'Cartes';

  @override
  String get sheetLoans => 'Prêts';

  @override
  String get sheetYouOwe => 'Vous devez à des proches';

  @override
  String get sheetNothingOwed =>
      'Aucune dette. Cartes, prêts et dettes apparaissent ici une fois ajoutés.';

  @override
  String sheetMissingRates(String codes) {
    return 'Pas encore de taux pour $codes ; ces montants sont exclus du total.';
  }

  @override
  String get acctCash => 'Espèces';

  @override
  String get acctDebit => 'Compte bancaire';

  @override
  String get acctCredit => 'Carte';

  @override
  String get acctLoan => 'Prêt';

  @override
  String get acctReceivable => 'Vous doit';

  @override
  String get acctPayable => 'Vous lui devez';

  @override
  String get acctAsset => 'Bien';

  @override
  String get acctCategory => 'Catégorie';

  @override
  String get assetKindProperty => 'Immobilier';

  @override
  String get assetKindVehicle => 'Véhicule';

  @override
  String get assetKindBusiness => 'Entreprise';

  @override
  String get assetKindValuables => 'Objets de valeur';

  @override
  String get assetKindOther => 'Autre';

  @override
  String get assetKindPropertyHint => 'Une maison, un terrain, un local';

  @override
  String get assetKindVehicleHint => 'Une voiture, une moto, un bateau';

  @override
  String get assetKindBusinessHint => 'Votre part d’une entreprise';

  @override
  String get assetKindValuablesHint => 'Une montre, une œuvre, une collection';

  @override
  String get assetKindOtherHint => 'Tout autre bien';

  @override
  String get tplOpening => 'Solde d’ouverture';

  @override
  String get tplSpend => 'Dépense';

  @override
  String get tplIncome => 'Revenu';

  @override
  String get tplTransfer => 'Virement';

  @override
  String get tplAtm => 'Retrait au distributeur';

  @override
  String get tplSwap => 'Change de devise';

  @override
  String get tplCardPayment => 'Paiement de carte';

  @override
  String get tplLoanPayment => 'Remboursement de prêt';

  @override
  String get tplLent => 'Prêté';

  @override
  String get tplBorrowed => 'Emprunté';

  @override
  String get tplRepaymentIn => 'Remboursement reçu';

  @override
  String get tplRepaymentOut => 'Remboursement versé';

  @override
  String get tplRefund => 'Remboursement';

  @override
  String get tplDeclined => 'Refusée';

  @override
  String get tplCashCount => 'Comptage d’espèces';

  @override
  String get tplBillSplit => 'Addition partagée';

  @override
  String get tplValuation => 'Nouvelle valeur';

  @override
  String get tplAssetSale => 'Vendu';

  @override
  String get tplAdjustment => 'Ajustement';

  @override
  String get catGroceries => 'Courses';

  @override
  String get catDining => 'Restaurants';

  @override
  String get catTransport => 'Transport';

  @override
  String get catBills => 'Factures';

  @override
  String get catShopping => 'Achats';

  @override
  String get catHealth => 'Santé';

  @override
  String get catHome => 'Maison';

  @override
  String get catOther => 'Autres';

  @override
  String get catSalary => 'Salaire';

  @override
  String get catOtherIncome => 'Autres revenus';

  @override
  String get catInterestFees => 'Intérêts et frais';

  @override
  String get sysOpening => 'Soldes d’ouverture';

  @override
  String get sysChange => 'Variation de valeur';

  @override
  String get sysRounding => 'Arrondi';

  @override
  String get featBudget => 'Budget';

  @override
  String get featRecurring => 'Paiements prévus';

  @override
  String get featPeople => 'Prêts entre proches';

  @override
  String get featLoans => 'Prêts';

  @override
  String get featBillSplit => 'Partage d’addition';

  @override
  String get featZakat => 'Zakat';

  @override
  String get featBudgetDetail => 'Un montant mensuel par catégorie et le reste';

  @override
  String get featRecurringDetail =>
      'Factures, échéances et revenus avant leur date';

  @override
  String get featPeopleDetail => 'Qui vous doit et à qui vous devez';

  @override
  String get featLoansDetail =>
      'Le restant dû et les intérêts de chaque échéance';

  @override
  String get featBillSplitDetail =>
      'Payez et partagez ; seule votre part est une dépense';

  @override
  String get featZakatDetail => 'Zakat sur placements, espèces et dettes';

  @override
  String featureTurnedOn(String feature) {
    return '$feature activé';
  }

  @override
  String get featuresTitle => 'Fonctions';

  @override
  String get featuresSubtitle => 'Budget, récurrents, prêts et plus';

  @override
  String get featuresIntro =>
      'Désactiver une fonction masque ses écrans, jamais votre argent : ses montants comptent toujours dans le bilan.';

  @override
  String get cardNeedsReview => 'À vérifier';

  @override
  String get cardComingUp => 'À venir';

  @override
  String get cardLeftToSpend => 'Reste à dépenser';

  @override
  String get cardAccounts => 'Comptes';

  @override
  String get editHome => 'Modifier l’accueil';

  @override
  String get editHomeIntro =>
      'Déplacez ou masquez des cartes. Qima ne réaffiche jamais une carte masquée.';

  @override
  String get editHomeTotalFixed => 'Toujours en premier : il ouvre le bilan';

  @override
  String get editHomeCantHide => 'N’apparaît que si quelque chose vous attend';

  @override
  String get moveUp => 'Monter';

  @override
  String get moveDown => 'Descendre';

  @override
  String get moveToTop => 'Placer en haut';

  @override
  String get startTitle => 'Commencez par ce que vous avez';

  @override
  String get startMessage =>
      'Ajoutez un compte, un placement ou un bien. Qima les additionne dans votre valeur nette.';

  @override
  String holdingsGainLine(String amount) {
    return 'Gain $amount';
  }

  @override
  String reviewValue(String name) {
    return 'Revoir la valeur de $name';
  }

  @override
  String get accountAdd => 'Ajouter un compte';

  @override
  String get accountEdit => 'Modifier le compte';

  @override
  String get accountNameLabel => 'Nom';

  @override
  String get accountCurrency => 'Devise';

  @override
  String get accountBalanceToday => 'Solde aujourd’hui';

  @override
  String get accountOwedToday => 'Dû aujourd’hui';

  @override
  String get accountLoanLeft => 'Capital restant dû';

  @override
  String get accountTheyOwe => 'Vous doit';

  @override
  String get accountYouOwe => 'Vous lui devez';

  @override
  String get accountBalanceHelp =>
      'Qima part de ce montant ; laissez vide pour zéro.';

  @override
  String get accountSince => 'En date du';

  @override
  String get accountLimit => 'Plafond de la carte';

  @override
  String get accountCounts => 'Compter dans la valeur nette';

  @override
  String get accountCountsHelp =>
      'Désactivé, il est exclu du total ; son historique reste juste.';

  @override
  String get accountErrorName => 'Donnez-lui un nom.';

  @override
  String get accountLeftOut => 'Non compté dans la valeur nette';

  @override
  String accountAvailable(String amount) {
    return '$amount disponible';
  }

  @override
  String get accountCountCash => 'Compter les espèces';

  @override
  String get accountCheckBalance => 'Vérifier le solde';

  @override
  String get accountPayCard => 'Payer la carte';

  @override
  String get accountPayLoan => 'Payer le prêt';

  @override
  String get accountRemoveTitle => 'Supprimer le compte';

  @override
  String get accountRemoveMessage =>
      'Un compte avec des opérations est archivé pour garder l’historique juste. Un compte inutilisé est supprimé.';

  @override
  String get accountsEmptyTitle => 'Aucun compte';

  @override
  String get accountsEmptyMessage =>
      'Ajoutez un compte, des espèces, une carte ou un prêt avec son solde du jour.';

  @override
  String reconcileTracked(String amount) {
    return 'Qima indique $amount.';
  }

  @override
  String get reconcileCounted => 'Ce que vous avez compté';

  @override
  String get reconcileStatement => 'Solde sur le relevé ou l’appli';

  @override
  String get reconcileDone =>
      'L’écart est noté dans Autres et le solde correspond.';

  @override
  String get entryAmount => 'Montant';

  @override
  String get entryPrincipal => 'Capital';

  @override
  String get entryProfit => 'Intérêts';

  @override
  String get entryProfitHelp =>
      'Compte comme dépense en Intérêts et frais ; jamais le capital.';

  @override
  String get entrySent => 'Envoyé';

  @override
  String get entryClearsTheirs => 'Règle sur ce qu\'on vous doit';

  @override
  String get entryClearsMine => 'Règle sur ce que vous devez';

  @override
  String entryClearsHelp(String amount) {
    return 'Laissez vide pour le taux du jour : $amount';
  }

  @override
  String get entryReceived => 'Reçu';

  @override
  String get entryPaidFrom => 'Payé avec';

  @override
  String get entryFrom => 'Depuis';

  @override
  String get entryTo => 'Vers';

  @override
  String get entryPerson => 'Personne';

  @override
  String get entryCategory => 'Catégorie';

  @override
  String get entryDate => 'Date';

  @override
  String get entryMerchant => 'Où';

  @override
  String get entryNote => 'Note';

  @override
  String get entryDeclined => 'Refusée';

  @override
  String get entryDeclinedHelp => 'Affichée barrée ; jamais dans un solde.';

  @override
  String get entryEditTitle => 'Modifier l’opération';

  @override
  String get entryDeleteTitle => 'Supprimer l’opération ?';

  @override
  String get entryDeleteMessage =>
      'Chaque compte concerné revient à son état d’avant.';

  @override
  String get entryErrorAmount => 'Saisissez un montant supérieur à zéro.';

  @override
  String get entryErrorAccount => 'Choisissez les comptes.';

  @override
  String get entryErrorSameCurrency =>
      'Les deux comptes doivent avoir la même devise. Sinon, utilisez Change de devise.';

  @override
  String get entryErrorSwap =>
      'Choisissez deux comptes de devises différentes.';

  @override
  String get entryErrorPerson => 'Indiquez qui c’est.';

  @override
  String get entryErrorRate =>
      'Pas encore de taux pour cette devise. Réessayez après la mise à jour.';

  @override
  String get entryNeedsAccountTitle => 'Ajoutez d’abord un compte';

  @override
  String get entryNeedsAccountMessage =>
      'Il faut un compte d’origine ou de destination. Ajoutez-en un dans Comptes.';

  @override
  String get howItAddsUp => 'Comment ça s’équilibre';

  @override
  String hiuUp(String name, String amount) {
    return '$name augmente de $amount';
  }

  @override
  String hiuDown(String name, String amount) {
    return '$name diminue de $amount';
  }

  @override
  String get hiuSpending => 'Dépense : elle compte dans votre budget.';

  @override
  String get hiuIncome => 'Revenu : il compte dans vos flux.';

  @override
  String get hiuRefund => 'Un remboursement réduit la dépense de sa catégorie.';

  @override
  String get hiuWorth =>
      'Une variation de valeur ne touche que la valeur nette ; jamais revenu ni dépense.';

  @override
  String get hiuMove =>
      'Un mouvement entre vos comptes : pas une dépense, votre valeur nette ne change pas.';

  @override
  String get hiuDeclined => 'Refusée : rien n’a bougé.';

  @override
  String get allTransactions => 'Toutes les opérations';

  @override
  String get transactionsSearch => 'Rechercher';

  @override
  String get transactionsEmptyTitle => 'Aucune opération';

  @override
  String get transactionsEmptyMessage => 'Ajoutez-en une avec le bouton +.';

  @override
  String get moneySpent => 'Dépensé';

  @override
  String moneySpentOf(String spent, String budget) {
    return '$spent sur $budget';
  }

  @override
  String moneySpentSoFar(String amount) {
    return '$amount dépensés ce mois-ci';
  }

  @override
  String moneyPace(String amount) {
    return 'À ce rythme : $amount en fin de mois';
  }

  @override
  String get moneyNothingSpent => 'Aucune dépense ce mois-ci.';

  @override
  String get moneyIn => 'Entrées';

  @override
  String get moneyOut => 'Sorties';

  @override
  String get moneyLeftOver => 'Excédent';

  @override
  String get moneyShort => 'Déficit';

  @override
  String get moneyTrend => 'Dépenses par mois';

  @override
  String get moneyTransactions => 'Opérations';

  @override
  String get moneyStartMessage => 'Ajoutez un compte, puis notez vos dépenses.';

  @override
  String get whereItWent => 'Où est passé l’argent';

  @override
  String get cashFlow => 'Flux de trésorerie';

  @override
  String get worthALook => 'À regarder';

  @override
  String aheadOfPace(String name) {
    return '$name dépasse le rythme de son budget';
  }

  @override
  String spareIn(String name, String amount) {
    return '$name a $amount de marge';
  }

  @override
  String get previousMonth => 'Mois précédent';

  @override
  String get nextMonth => 'Mois suivant';

  @override
  String get ask => 'Demander';

  @override
  String get askSpentMonth => 'Combien ai-je dépensé ce mois-ci ?';

  @override
  String askSpentMonthAnswer(String amount) {
    return '$amount';
  }

  @override
  String get askTopCategory => 'Où est passé l’essentiel ?';

  @override
  String askTopCategoryAnswer(String name, String amount) {
    return '$name : $amount';
  }

  @override
  String get askVsLastMonth => 'Est-ce plus que le mois dernier ?';

  @override
  String askMore(String amount) {
    return '$amount de plus que le mois dernier';
  }

  @override
  String askLess(String amount) {
    return '$amount de moins que le mois dernier';
  }

  @override
  String get askSame => 'À peu près comme le mois dernier';

  @override
  String get askOwed => 'Qui me doit de l’argent ?';

  @override
  String get askNobodyOwes => 'Personne ne vous doit d’argent.';

  @override
  String get assetAdd => 'Ajouter un bien';

  @override
  String get assetEdit => 'Modifier le bien';

  @override
  String get assetGoldNote =>
      'L’or et l’argent au poids restent des placements, car Qima les évalue. Ajoutez-les via Ajouter un placement.';

  @override
  String get assetValueToday => 'Valeur aujourd’hui';

  @override
  String get assetCost => 'Prix payé';

  @override
  String get assetBought => 'Date d’achat';

  @override
  String get optional => 'Facultatif';

  @override
  String get assetLoan => 'Prêt adossé';

  @override
  String get assetNoLoan => 'Aucun';

  @override
  String get assetForSale => 'Destiné à la vente';

  @override
  String get assetForSaleHelp =>
      'Compte pour la zakat à sa valeur. Désactivé pour ce que vous utilisez.';

  @override
  String get assetErrorValue => 'Saisissez la valeur du jour.';

  @override
  String get assetsTotal => 'Valeur totale';

  @override
  String get assetsTotalHelp => 'Valeurs fixées par vous, chacune datée';

  @override
  String get assetsEmptyTitle => 'Aucun bien';

  @override
  String get assetsEmptyMessage =>
      'Ajoutez une maison, un terrain, une voiture ou une part d’entreprise. Vous fixez la valeur, Qima garde l’historique.';

  @override
  String assetUpdated(String date) {
    return 'Mis à jour le $date';
  }

  @override
  String assetSinceBought(String amount) {
    return '$amount depuis l’achat';
  }

  @override
  String get assetUpdateValue => 'Mettre à jour la valeur';

  @override
  String get assetUpdateHelp =>
      'Chaque mise à jour est datée. La dernière compte ; les autres restent dans l’historique.';

  @override
  String get assetNewValue => 'Nouvelle valeur';

  @override
  String get assetValueSource => 'Origine de la valeur';

  @override
  String get assetSold => 'Vendu';

  @override
  String assetSellTitle(String name) {
    return 'Vendre $name';
  }

  @override
  String assetLastValue(String amount) {
    return 'Dernière valeur : $amount';
  }

  @override
  String get assetSoldInto => 'L’argent est allé sur';

  @override
  String get assetSoldFor => 'Vendu pour';

  @override
  String assetGain(String amount) {
    return 'Plus-value de $amount';
  }

  @override
  String assetLoss(String amount) {
    return 'Moins-value de $amount';
  }

  @override
  String get assetGainHelp =>
      'Par rapport à la dernière valeur. C’est une variation, jamais un revenu.';

  @override
  String assetPayOff(String name) {
    return 'La vente a soldé $name';
  }

  @override
  String assetPayOffHelp(String amount) {
    return '$amount restant, payé depuis le même compte';
  }

  @override
  String get assetYours => 'Ce qui est à vous';

  @override
  String get assetValue => 'Valeur';

  @override
  String assetStillOwed(String name) {
    return 'Restant dû sur $name';
  }

  @override
  String get assetYoursTotal => 'À vous';

  @override
  String get assetYoursHelp =>
      'Le bilan liste toujours le bien dans vos avoirs et le prêt dans vos dettes.';

  @override
  String get assetHistory => 'Historique';

  @override
  String get assetRemoveTitle => 'Supprimer le bien';

  @override
  String get assetRemoveMessage =>
      'Pour une vente, utilisez Vendu. Supprimer l’archive avec son historique.';

  @override
  String get howTotalWorked => 'Comment le total est calculé';

  @override
  String get howTotalIntro =>
      'La valeur nette est ce que vous possédez moins ce que vous devez.';

  @override
  String get howTotalHoldings =>
      'Les placements utilisent les prix actuels, comme dans Prix.';

  @override
  String get howTotalAssets =>
      'Les biens que vous évaluez utilisent leur dernière valeur datée ; chacun peut être exclu.';

  @override
  String get howTotalLoans =>
      'Les prêts ne comptent que le capital ; les intérêts futurs ne sont pas une dette avant l’échéance.';

  @override
  String get howTotalRates => 'Les autres devises utilisent le taux actuel.';

  @override
  String sheetAccountsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count comptes',
      one: '1 compte',
      zero: 'Aucun compte',
    );
    return '$_temp0';
  }

  @override
  String budgetFor(String name) {
    return 'Budget pour $name';
  }

  @override
  String get budgetIntro =>
      'Fixez un montant mensuel pour les catégories à suivre. Paiements de carte, virements et capital ne comptent jamais.';

  @override
  String get budgetMonthly => 'Chaque mois';

  @override
  String get budgetZeroHelp => 'Zéro le supprime.';

  @override
  String get budgetNone => 'Sans budget';

  @override
  String get budgetAdd => 'Nouveau budget';

  @override
  String budgetOf(String amount) {
    return 'Budget $amount';
  }

  @override
  String get budgetSet => 'Définir un budget';

  @override
  String get budgetTotal => 'Budget du mois';

  @override
  String get recurringAdd => 'Ajouter un paiement prévu';

  @override
  String get recurringDay => 'Jour du mois';

  @override
  String get recurringEmptyTitle => 'Aucun paiement prévu';

  @override
  String get recurringEmptyMessage =>
      'Ajoutez loyer, factures, échéances ou salaire pour les voir dans À venir avant leur date.';

  @override
  String recurringNext(String date) {
    return 'Prochain le $date';
  }

  @override
  String recurringRecord(String name, String date) {
    return 'Enregistrer $name du $date';
  }

  @override
  String get peopleEmptyTitle => 'Personne pour l’instant';

  @override
  String get peopleEmptyMessage =>
      'Notez ce que vous prêtez ou empruntez, et les remboursements.';

  @override
  String get splitTotal => 'Total de l’addition';

  @override
  String get splitWho => 'Avec qui';

  @override
  String get splitShare => 'Part';

  @override
  String get splitAddPerson => 'Ajouter une personne';

  @override
  String get splitEvenly => 'Partager à parts égales';

  @override
  String get splitMine => 'Votre part (dépense)';

  @override
  String get splitOwedToYou => 'On vous doit';

  @override
  String get splitHelp =>
      'Le montant total quitte le compte ; seule votre part est une dépense, les autres vous sont dues.';

  @override
  String get splitErrorPerson =>
      'Chaque personne doit avoir un nom et une part.';

  @override
  String get splitErrorShares =>
      'Ajoutez au moins une personne, avec des parts n’excédant pas le total.';

  @override
  String get categoriesTitle => 'Catégories';

  @override
  String get categoriesSpending => 'Dépenses';

  @override
  String get categoriesIncome => 'Revenus';

  @override
  String get categoryRename => 'Renommer la catégorie';

  @override
  String get categoryRemove => 'Supprimer la catégorie';

  @override
  String get categoryRemoveMessage =>
      'Les opérations la gardent dans leur historique.';

  @override
  String get categoryAddSpending => 'Nouvelle catégorie de dépense';

  @override
  String get categoryAddIncome => 'Nouvelle catégorie de revenu';

  @override
  String get valueReview => 'Revoir la valeur des biens';

  @override
  String get valueReviewHelp => 'Un rappel dans À vérifier';

  @override
  String get valueReviewOff => 'Désactivé';

  @override
  String valueReviewMonths(int months) {
    String _temp0 = intl.Intl.pluralLogic(
      months,
      locale: localeName,
      other: 'Tous les $months mois',
      one: 'Chaque mois',
    );
    return '$_temp0';
  }

  @override
  String get addSheetTransaction => 'Opération';

  @override
  String get addSheetTransactionSubtitle => 'Argent dépensé, reçu ou déplacé';

  @override
  String get entryVoiceTitle => 'Dites-le au lieu de taper';

  @override
  String get entryVoiceListening => 'J’écoute… touchez pour arrêter';

  @override
  String get entryVoiceHint =>
      'Dites ce qui s’est passé, par exemple « Payé 45 chez Carrefour avec la Visa hier »';

  @override
  String get entryVoiceNothing =>
      'Aucun montant ni nom compris. Réessayez ou tapez-le.';

  @override
  String get entryNewTitle => 'Nouvelle opération';

  @override
  String get addSheetMore => 'Plus';

  @override
  String get addSheetMoreSubtitle =>
      'Revenus, virements, prêts, comptes, biens';

  @override
  String get whatsNewTitle => 'Nouveautés de Qima';

  @override
  String get whatsNewTabs =>
      'Trois onglets : Accueil pour votre situation, Argent pour vos dépenses, Prix pour le marché.';

  @override
  String get whatsNewBalanceSheet =>
      'Placements, comptes, cartes et prêts s’additionnent dans un bilan. Touchez le total pour le voir.';

  @override
  String get whatsNewAssets =>
      'Ajoutez un bien, une voiture ou une entreprise et mettez sa valeur à jour.';

  @override
  String get whatsNewPick => 'Que souhaitez-vous utiliser ?';

  @override
  String get whatsNewLater =>
      'Modifiable à tout moment dans Réglages › Fonctions.';

  @override
  String get zakatDueTitle => 'Zakat due';

  @override
  String zakatDueLine(String amount) {
    return '$amount dus';
  }

  @override
  String get zakatBelowLine => 'Sous le nisab';

  @override
  String zakatBaseLine(String amount) {
    return 'Compté : $amount';
  }

  @override
  String zakatAbove(String amount) {
    return 'Au-dessus du nisab de $amount';
  }

  @override
  String zakatBelow(String amount) {
    return 'Sous le nisab de $amount';
  }

  @override
  String get zakatNoThreshold =>
      'Le nisab s’affiche une fois les prix de l’or et de l’argent chargés.';

  @override
  String get zakatBase => 'Compté pour la zakat';

  @override
  String get zakatHeldForSale => 'Biens destinés à la vente';

  @override
  String get zakatDebtsDue => 'Dettes exigibles';

  @override
  String get zakatBookHelp =>
      'Les placements suivent vos réglages de zakat. Les cartes et dettes envers des proches sont déduites ; pas les prêts, car seule l’échéance due compterait et Qima ne connaît pas leur échéancier.';

  @override
  String get zakatHoldingsDetail => 'Détail des placements';

  @override
  String get importStatement => 'Importer un relevé';

  @override
  String get importStatementSubtitle =>
      'PDF, Excel, CSV ou captures de votre banque';

  @override
  String get importFromFiles => 'Depuis Fichiers';

  @override
  String get importFromFilesHint => 'Relevés en PDF, Excel ou CSV';

  @override
  String get importFromPhotos => 'Captures depuis Photos';

  @override
  String get importFromPhotosHint => 'Les opérations de votre appli bancaire';

  @override
  String get importFromClipboard => 'Depuis le presse-papiers';

  @override
  String get importFromClipboardHint =>
      'Un relevé, reçu, message bancaire ou capture copié';

  @override
  String get importPastedName => 'Collé';

  @override
  String get importShareTip =>
      'Vous pouvez aussi partager des fichiers vers Qima depuis n’importe quelle appli.';

  @override
  String importReadingFiles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Lecture de $count fichiers…',
      one: 'Lecture d’1 fichier…',
    );
    return '$_temp0';
  }

  @override
  String importReadyRows(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count opérations à vérifier',
      one: '1 opération à vérifier',
      zero: 'Rien à ajouter',
    );
    return '$_temp0';
  }

  @override
  String get importReadyBalance => 'Un solde à vérifier';

  @override
  String get bankMessagesTitle => 'Messages de la banque';

  @override
  String get bankMessagesEntry => 'Messages de la banque';

  @override
  String get bankMessagesEntryHint =>
      'Ajoutez les achats depuis les messages de votre banque';

  @override
  String get bankMessagesIntro =>
      'Votre banque vous envoie un message à chaque achat, virement et salaire. Qima peut lire ces messages et les proposer comme opérations. Vous vérifiez chacune avant qu’elle soit ajoutée.';

  @override
  String get bankMessagesRead => 'Lire les nouveaux messages bancaires';

  @override
  String get bankMessagesReadHint =>
      'Seulement les messages avec un montant. Les codes et messages personnels sont ignorés.';

  @override
  String get bankMessagesRecent => 'Importer les 60 derniers jours';

  @override
  String get bankMessagesRecentHint =>
      'Les messages déjà dans Qima sont ignorés';

  @override
  String get bankMessagesDenied =>
      'Qima a besoin de l’autorisation de lire les messages. Vous pouvez l’accorder dans les Réglages.';

  @override
  String get bankMessagesSetUp => 'Configurez-le une fois dans Raccourcis';

  @override
  String get bankMessagesStep1 =>
      'Ouvrez Raccourcis, allez dans Automatisation et touchez +, puis choisissez Message.';

  @override
  String get bankMessagesStep2 =>
      'Choisissez votre banque comme expéditeur, ou un mot toujours présent dans ses messages, comme EUR.';

  @override
  String get bankMessagesStep3 => 'Choisissez Exécuter immédiatement.';

  @override
  String get bankMessagesStep4 =>
      'Ajoutez l’action « Add a bank message » de Qima et passez-lui le message et son expéditeur.';

  @override
  String get bankMessagesOpenShortcuts => 'Ouvrir Raccourcis';

  @override
  String get bankMessagesUnavailable =>
      'Les messages bancaires peuvent être ajoutés sur iPhone et Android.';

  @override
  String get bankMessagesPrivacy =>
      'Les messages sont lus sur cet appareil et ne le quittent jamais.';

  @override
  String get importMessagesInto => 'Messages vers';

  @override
  String importMessageFrom(String sender) {
    return 'Message de $sender';
  }

  @override
  String get importMoveMessage => 'Déplacer vers un autre compte';

  @override
  String get importRowAccount => 'Carte ou compte';

  @override
  String get importRowAccountWholeFile =>
      'Déplace toutes les lignes de ce fichier';

  @override
  String get bankMessagesNotifyTitle => 'Messages bancaires à vérifier';

  @override
  String get bankMessagesNotifyBody =>
      'Ouvrez Qima pour les vérifier avant leur ajout.';

  @override
  String bankMessagesAutoAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count transactions ajoutées depuis des messages bancaires',
      one: '1 transaction ajoutée depuis un message bancaire',
    );
    return '$_temp0';
  }

  @override
  String get bankMessagesAutoAdd => 'Ajouter ceux dont Qima est sûr';

  @override
  String get bankMessagesAutoAddHint =>
      'Quand un message indique son compte et que rien n’est à vérifier, il est ajouté tout de suite, avec Annuler. Les autres vous attendent.';

  @override
  String get bankMessagesOfferTitle =>
      'Ajoutez vos achats depuis les SMS de votre banque';

  @override
  String get bankMessagesOfferBody =>
      'Qima peut lire les nouveaux messages bancaires sur ce téléphone et proposer chacun comme transaction dans son propre compte. Les messages sont lus sur cet appareil uniquement.';

  @override
  String get bankMessagesOfferAllow => 'Autoriser';

  @override
  String get bankMessagesOfferLater => 'Plus tard';

  @override
  String bankMessagesFound(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count messages bancaires à vérifier',
      one: '1 message bancaire à vérifier',
      zero: 'Aucun message bancaire trouvé',
    );
    return '$_temp0';
  }

  @override
  String get importBannerTitle => 'Partagé avec Qima';

  @override
  String get importReviewTitle => 'Vérifier l’import';

  @override
  String get importIntoAccount => 'Relevé de';

  @override
  String get importNoAccountTitle => 'Ajoutez d’abord le compte';

  @override
  String get importNoAccountBody =>
      'Ajoutez le compte bancaire ou la carte de ce relevé, puis revenez ici.';

  @override
  String get importNoAccountMessagesBody =>
      'Ajoutez le compte bancaire ou la carte d’où viennent ces messages, puis revenez ici.';

  @override
  String importAddCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Ajouter $count opérations',
      one: 'Ajouter 1 opération',
      zero: 'Ajouter',
    );
    return '$_temp0';
  }

  @override
  String importAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count opérations ajoutées',
      one: '1 opération ajoutée',
    );
    return '$_temp0';
  }

  @override
  String get importDiscardAll => 'Tout ignorer';

  @override
  String get importApplyBalance => 'Appliquer le solde';

  @override
  String get importDiscardConfirm =>
      'Ignorer ces fichiers ? Rien n’en sera ajouté.';

  @override
  String get importDiscard => 'Ignorer';

  @override
  String get importRemoveFile => 'Retirer le fichier';

  @override
  String get importAddRow => 'Ajouter cette opération';

  @override
  String get importSkipRow => 'Ignorer cette opération';

  @override
  String get importFlagInBook => 'Déjà dans Qima';

  @override
  String importFlagMaybeInBook(String merchant, String date) {
    return 'Même montant que $merchant le $date : vérifiez que ce n’est pas la même';
  }

  @override
  String get importBetweenAccounts => 'Entre vos comptes';

  @override
  String importTransferWith(String name) {
    return 'Virement · $name';
  }

  @override
  String get importRowName => 'Libellé';

  @override
  String get importFlagRepeated => 'Aussi dans un autre fichier';

  @override
  String importFlagCloseAmount(String merchant, String date) {
    return 'Proche de $merchant le $date, payé dans une autre devise : vérifiez que ce n’est pas la même';
  }

  @override
  String importFlagOtherAccount(String account) {
    return 'Déjà dans $account';
  }

  @override
  String importOverlap(int count, int total) {
    return '$count lignes sur $total sont déjà dans Qima : ce fichier recoupe un fichier déjà importé';
  }

  @override
  String importFlagCurrency(String currency) {
    return 'En $currency, pas dans la devise du compte';
  }

  @override
  String get importDateGuessed => 'Pas de date : jour du partage utilisé';

  @override
  String get importSignGuessed => 'À vérifier : entrée ou sortie ?';

  @override
  String get importFlagNotTransaction =>
      'Ressemble à un texte de la banque, pas à une opération';

  @override
  String importRefCard(String last4) {
    return 'Carte •••• $last4';
  }

  @override
  String importRefAccount(String last4) {
    return 'Compte •••• $last4';
  }

  @override
  String importRefIban(String last4) {
    return 'IBAN •••• $last4';
  }

  @override
  String importBalances(String opening, String closing) {
    return 'Initial $opening → final $closing';
  }

  @override
  String get importAddsUp =>
      'Les lignes cochées correspondent aux soldes d’ouverture et de clôture du relevé';

  @override
  String importGap(String amount) {
    return '$amount non expliqués : vérifiez s\'il manque une opération';
  }

  @override
  String importOpeningBalance(String amount) {
    return 'Ajouter le solde initial : $amount';
  }

  @override
  String importMatchBalance(String amount) {
    return 'Ramener le solde à $amount';
  }

  @override
  String importBalanceDetail(String date, String tracked) {
    return 'Comme l\'indique le relevé au $date. Sans cela, Qima aurait $tracked.';
  }

  @override
  String get importStatusReading => 'Lecture…';

  @override
  String get importStatusWaiting => 'En attente';

  @override
  String get importStatusAlready => 'Déjà importé';

  @override
  String get importStatusUnsupported =>
      'Qima ne peut pas lire ce type de fichier';

  @override
  String get importStatusUnreadable => 'Impossible de lire ce fichier';

  @override
  String get importStatusNothing => 'Aucune opération trouvée dans ce fichier';

  @override
  String importRowFound(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count trouvées',
      one: '1 trouvée',
    );
    return '$_temp0';
  }

  @override
  String get importEditRow => 'Opération';

  @override
  String get importCategory => 'Catégorie';

  @override
  String get importRowOriginal => 'Message d\'origine';

  @override
  String get importRowRead => 'Ce que Qima a lu';

  @override
  String get importNothingSelected => 'Cochez les opérations à ajouter.';

  @override
  String get importReadOnDevice =>
      'Lu sur cet appareil. Les fichiers sont supprimés après l’import.';

  @override
  String get importMessageNoSender =>
      'Les messages sans expéditeur vont tous dans un seul compte. Transmettez l’expéditeur à l’action de Qima dans votre automatisation Raccourcis.';

  @override
  String get importEmpty => 'Rien en attente';

  @override
  String get catUncategorized => 'Non classé';

  @override
  String get catUncategorizedIncome => 'Revenus non classés';

  @override
  String get toCategorizeTitle => 'À classer';

  @override
  String toCategorizeCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count à classer',
      one: '1 à classer',
    );
    return '$_temp0';
  }

  @override
  String get toCategorizeHint =>
      'Choisissez une catégorie une fois par nom. Les imports de ce nom l’utiliseront désormais.';

  @override
  String get toCategorizeEmpty => 'Tout est classé.';

  @override
  String toCategorizeAlso(
    int count,
    String name,
    String category,
    String from,
  ) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Mettre aussi $count opérations antérieures de $name dans $category ? Elles sont dans $from.',
      one:
          'Mettre aussi 1 opération antérieure de $name dans $category ? Elle est dans $from.',
    );
    return '$_temp0';
  }

  @override
  String get toCategorizeAlsoYes => 'Les déplacer';

  @override
  String get categoriesLearned => 'Appris de vos choix';

  @override
  String get categoriesForgetTitle => 'Oublier ce choix ?';

  @override
  String categoriesForgetMessage(String name, String category) {
    return 'Les imports de $name n’iront plus d’eux-mêmes dans $category. Les opérations déjà classées restent.';
  }

  @override
  String get categoriesForget => 'Oublier';

  @override
  String get marketClosed => 'Fermé';

  @override
  String marketClosedOpens(String time) {
    return 'Marché fermé · ouvre $time';
  }

  @override
  String marketOpenCloses(String time) {
    return 'Marché ouvert · ferme $time';
  }

  @override
  String get marketClosedLong => 'Marché fermé';

  @override
  String holdingsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count placements',
      one: '1 placement',
    );
    return '$_temp0';
  }

  @override
  String pricesAt(String time) {
    return 'cours $time';
  }

  @override
  String get balanceWayTransaction => 'Ajouter une opération';

  @override
  String balanceWayTransactionDetail(String other) {
    return 'L’écart compte comme dépense ou revenu dans $other';
  }

  @override
  String get balanceWayOpening => 'Modifier le solde d’ouverture';

  @override
  String get balanceWayOpeningDetail =>
      'Depuis son premier jour, ni dépense ni revenu';

  @override
  String get netLabel => 'Net';

  @override
  String get planOut => 'Sortie';

  @override
  String get planIn => 'Entrée';

  @override
  String get planRepeat => 'Répétition';

  @override
  String get planRepeatOnce => 'Une fois';

  @override
  String get planRepeatWeekly => 'Chaque semaine';

  @override
  String get planRepeatMonthly => 'Chaque mois';

  @override
  String get planRepeatQuarterly => 'Tous les 3 mois';

  @override
  String get planRepeatYearly => 'Chaque année';

  @override
  String get planDate => 'Échéance';

  @override
  String get planTimes => 'Nombre d’échéances';

  @override
  String get planTimesHelp =>
      'Laissez vide pour sans fin, ou 4 pour un paiement en 4 fois.';

  @override
  String get planPaidInto => 'Versé sur';

  @override
  String get planRemind => 'Me le rappeler la veille';

  @override
  String planLeft(int left, int total) {
    return '$left sur $total restantes';
  }

  @override
  String get planFinished => 'Terminé';

  @override
  String planOverdue(String date) {
    return 'En retard depuis le $date';
  }

  @override
  String get planRecord => 'Enregistrer';

  @override
  String get planSkip => 'Passer celui-ci';

  @override
  String planDueTomorrow(String name) {
    return '$name est à payer demain';
  }

  @override
  String planExpectedTomorrow(String name) {
    return '$name est attendu demain';
  }

  @override
  String get planReminderBody =>
      'Ouvrez Qima pour l’enregistrer le moment venu.';

  @override
  String plannedThisMonth(String amount) {
    return '$amount encore prévus ce mois-ci';
  }

  @override
  String get categoryNew => 'Nouvelle catégorie…';

  @override
  String get categoryNewTitle => 'Nouvelle catégorie';

  @override
  String get planEdit => 'Modifier';

  @override
  String get accountNumberAccount => 'Numéro de compte';

  @override
  String get accountNumberIban => 'IBAN';

  @override
  String get accountNumberCard => 'Numéro de carte';

  @override
  String get accountNumberHelp =>
      'Les 4 derniers chiffres suffisent. Qima ne garde que ces 4 chiffres, pour rattacher relevés et messages de la banque à ce compte.';

  @override
  String get accountNumberShort => 'Saisissez au moins les 4 derniers chiffres';

  @override
  String get applePaySetUp => 'Paiements Apple Pay';

  @override
  String get applePayIntro =>
      'Chaque paiement Apple Pay peut arriver dans Qima au moment où vous payez, même pour les cartes qui n’envoient pas de SMS.';

  @override
  String get applePayStep1 =>
      'Dans Raccourcis, allez dans Automatisation, touchez + et choisissez Cartes.';

  @override
  String get applePayStep2 =>
      'Choisissez vos cartes, puis Exécuter immédiatement.';

  @override
  String get applePayStep3 =>
      'Ajoutez l’action « Add a Wallet payment » de Qima.';

  @override
  String get applePayStep4 =>
      'Réglez Amount, Merchant et Card sur Montant, Marchand et Carte ou carte de l’entrée du raccourci.';

  @override
  String get entryMarkAs => 'Marquer comme';

  @override
  String get splitByAmount => 'Montant';

  @override
  String get splitByEqually => 'À parts égales';

  @override
  String get splitByPercent => 'Pourcentage';

  @override
  String get splitByShares => 'Parts';

  @override
  String get splitYou => 'Vous';

  @override
  String get tplHoldingTrade => 'Opération de placement';

  @override
  String get sysHoldings => 'Placements';

  @override
  String get holdingPaidFrom => 'Payé depuis';

  @override
  String get holdingPaidInto => 'Versé sur';

  @override
  String get holdingNoCash => 'Aucun mouvement d’argent (déjà détenu)';

  @override
  String get holdingCashHelp =>
      'Le montant est retiré de ce compte pour ne pas être compté deux fois.';

  @override
  String get entryFromHoldings =>
      'Issue d’une opération de placement. Modifiez-la ou supprimez-la dans Placements.';

  @override
  String get settingsAiApps => 'Apps d’IA';

  @override
  String get aiAppsToggle => 'Autoriser les apps d’IA à lire Qima';

  @override
  String get aiAppsFooter =>
      'Claude et les autres apps d’IA de cet ordinateur compatibles MCP peuvent lire vos comptes, opérations, budget et patrimoine net, sans rien modifier. Ce qu’elles lisent est envoyé au service d’IA de l’app. Les numéros de compte, de carte et d’IBAN et les notes des comptes ne sont jamais partagés, et désactiver cette option supprime la copie partagée.';

  @override
  String get aiAppsSetupTitle => 'Ajouter Qima à votre app d’IA';

  @override
  String get aiAppsSetupBody =>
      'Dans Claude Desktop, ouvrez Réglages, puis Developer, puis Edit Config, et ajoutez ceci au fichier. Les autres apps compatibles MCP utilisent la même commande et les mêmes arguments.';

  @override
  String get aiAppsCopy => 'Copier';

  @override
  String get aiAppsCopied => 'Copié';

  @override
  String get aiAppsFreshness =>
      'La copie se met à jour tant que Qima est ouverte.';

  @override
  String get aiAppsNoHelper =>
      'Le connecteur n’est pas inclus dans cette copie de Qima. Installez Qima depuis le store ou le site pour l’utiliser.';

  @override
  String get aiAppsAddToggle =>
      'Autoriser les apps d’IA à ajouter des opérations';

  @override
  String get aiAppsAddFooter =>
      'Une app d’IA peut transmettre des opérations à Qima. Elles attendent dans la vérification de l’import, et rien n’est enregistré tant que vous ne les avez pas vérifiées et choisi le compte. Désactiver cette option conserve ce qui attend déjà.';

  @override
  String get setupWelcomeTitle => 'Préparons Qima pour vous';

  @override
  String get setupWelcomeBody =>
      'Répondez à quelques questions et Qima n’affichera que ce dont vous avez besoin. Cela prend environ une minute.';

  @override
  String get setupWelcomeNoAccount => 'Aucun compte requis';

  @override
  String get setupWelcomeOnDevice => 'Vos réponses restent sur cet appareil';

  @override
  String get setupWelcomeChangeLater => 'Tout se modifie ensuite dans Réglages';

  @override
  String get setupWelcomeSkip => 'Passer, je configurerai moi-même';

  @override
  String setupChosen(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count choix',
      one: '1 choix',
      zero: 'Aucun choix',
    );
    return '$_temp0';
  }

  @override
  String get setupListSeparator => ', ';

  @override
  String get setupCurrencyTitle => 'Quelle est votre devise principale ?';

  @override
  String get setupCurrencyBody =>
      'Les totaux, budgets et prix s’affichent dans cette devise.';

  @override
  String get setupCurrencyFromRegion => 'D’après votre région';

  @override
  String get setupCurrencyMore => 'Autres devises';

  @override
  String get setupUsesTitle => 'Comment voulez-vous utiliser Qima ?';

  @override
  String get setupChooseAll => 'Choisissez tout ce qui s’applique.';

  @override
  String get setupUseMoney => 'Gérer mon argent';

  @override
  String get setupUseMoneyBody => 'Dépenses, comptes, budgets et factures';

  @override
  String get setupUsePortfolio => 'Gérer mon portefeuille';

  @override
  String get setupUsePortfolioBody =>
      'Ce que je détiens, son coût et sa valeur';

  @override
  String get setupUsePrices => 'Suivre les prix';

  @override
  String get setupUsePricesBody => 'Or, actions, devises et alertes';

  @override
  String get setupUseNetWorth => 'Connaître ma valeur nette';

  @override
  String get setupUseNetWorthBody =>
      'Tout ce que je possède et dois, en un seul chiffre';

  @override
  String get setupUseZakat => 'Calculer ma zakat';

  @override
  String get setupUseZakatBody => 'Sur mes placements, liquidités et dettes';

  @override
  String get setupProductsTitle =>
      'Dans quoi investissez-vous, ou que suivez-vous ?';

  @override
  String get setupProductsBody =>
      'Qima propose des prix à suivre selon vos choix.';

  @override
  String get setupProductMetals => 'Or et argent';

  @override
  String get setupProductMetalsBody => 'Lingots, pièces et bijoux, par carat';

  @override
  String get setupProductStocks => 'Actions';

  @override
  String get setupProductStocksBody => 'Les actions que vous détenez ou suivez';

  @override
  String get setupProductCurrencies => 'Devises';

  @override
  String get setupProductCurrenciesBody =>
      'Cours du dollar, de l’euro et du riyal';

  @override
  String get setupProductCrypto => 'Crypto';

  @override
  String get setupProductCryptoBody => 'Bitcoin, Ethereum et autres';

  @override
  String get setupProductIndices => 'Indices';

  @override
  String get setupProductIndicesBody => 'S&P 500, Nasdaq et autres';

  @override
  String get setupProductProperty => 'Immobilier et autres';

  @override
  String get setupProductPropertyBody =>
      'Un logement, un terrain, une voiture ou une entreprise';

  @override
  String get setupPricesTitle => 'Commencez avec ces prix';

  @override
  String setupPricesBody(String currency) {
    return 'Choisis selon vos réponses et affichés en $currency. Décochez ceux dont vous ne voulez pas.';
  }

  @override
  String setupPricesAdd(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Ajouter $count prix à ma liste',
      one: 'Ajouter 1 prix à ma liste',
      zero: 'Ajouter à ma liste',
    );
    return '$_temp0';
  }

  @override
  String get setupPricesNotNow => 'Pas maintenant';

  @override
  String get setupGoalsTitle => 'Qu’attendez-vous de votre argent ?';

  @override
  String get setupGoalWhere => 'Savoir où va mon argent';

  @override
  String get setupGoalWhereBody => 'Dépenses par catégorie, chaque mois';

  @override
  String get setupGoalSave => 'Épargner davantage chaque mois';

  @override
  String get setupGoalSaveBody => 'Entrées, sorties et ce qu’il reste';

  @override
  String get setupGoalBudget => 'Tenir un budget';

  @override
  String get setupGoalBudgetBody => 'Un montant mensuel par catégorie';

  @override
  String get setupGoalBills => 'Ne manquer aucune facture';

  @override
  String get setupGoalBillsBody => 'Factures et échéances avant leur date';

  @override
  String get setupGoalPeople => 'Suivre qui me doit de l’argent';

  @override
  String get setupGoalPeopleBody => 'Argent prêté et emprunté, par personne';

  @override
  String get setupCaptureTitle => 'Comment ajouterez-vous vos dépenses ?';

  @override
  String get setupCaptureBody => 'Vous pouvez en utiliser plusieurs.';

  @override
  String get setupCaptureType => 'Le saisir ou le dire';

  @override
  String get setupCaptureTypeBody =>
      '« Café 85 en espèces » devient une opération';

  @override
  String get setupCaptureMessages => 'Lire les messages de ma banque';

  @override
  String get setupCaptureMessagesBody =>
      'Chaque message bancaire devient une opération à vérifier';

  @override
  String get setupCaptureStatement => 'Importer un relevé';

  @override
  String get setupCaptureStatementBody =>
      'Un fichier PDF, Excel ou CSV, ou une capture d’écran';

  @override
  String get setupCapturePrivacy =>
      'Les messages et fichiers sont lus sur cet appareil. Rien n’est envoyé.';

  @override
  String get setupSummaryTitle => 'Qima est prête';

  @override
  String get setupSummaryBody =>
      'Voici ce que vos réponses configurent. Touchez une ligne pour la modifier.';

  @override
  String get setupSummaryCurrency => 'Devise principale';

  @override
  String get setupSummaryHome => 'Sur l’Accueil';

  @override
  String get setupSummaryFeatures => 'Activé';

  @override
  String get setupSummaryNothingNew => 'Rien de plus';

  @override
  String get setupSummaryWatchlist => 'Liste de suivi';

  @override
  String get setupSummaryWatchlistKept => 'Laissée telle quelle';

  @override
  String setupSummaryPrices(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count prix',
      one: '1 prix',
    );
    return '$_temp0';
  }

  @override
  String get setupSummaryCapture => 'Ajout des dépenses';

  @override
  String get setupSummaryLater => 'Tout cela se modifie ensuite dans Réglages.';

  @override
  String get setupSummaryTour => 'Faire le tour';

  @override
  String get setupSummaryGoHome => 'Aller à l’Accueil';

  @override
  String get tourTabsTitle => 'Trois endroits';

  @override
  String get tourTabsBody =>
      'Accueil : votre situation. Argent : où il va. Prix : le marché.';

  @override
  String get tourAddTitle => 'Ajoutez tout depuis ici';

  @override
  String get tourAddBody =>
      'Une opération, un compte, une position ou un prix. Vous pouvez le saisir ou le dire.';

  @override
  String get tourMoneyTitle => 'Votre mois en un coup d’œil';

  @override
  String get tourMoneyBody =>
      'Entrées, sorties et ce qu’il reste, mois après mois.';

  @override
  String get tourPricesTitle => 'Touchez un prix pour voir son graphique';

  @override
  String get tourPricesBody =>
      'Créez-y une alerte et Qima vous prévient quand il franchit un seuil.';

  @override
  String tourStepOf(int step, int total) {
    return '$step sur $total';
  }

  @override
  String get tourSkip => 'Passer';

  @override
  String get tourNext => 'Suivant';

  @override
  String get startCardTitle => 'Premiers pas';

  @override
  String startCardProgress(int done, int total) {
    return '$done sur $total';
  }

  @override
  String get startCardSetUp => 'Configurer Qima';

  @override
  String get startCardDismiss => 'Masquer Premiers pas';

  @override
  String get startTaskAccount => 'Ajoutez votre premier compte';

  @override
  String get startTaskTransaction => 'Enregistrez une opération';

  @override
  String get startTaskHolding => 'Ajoutez ce que vous détenez';

  @override
  String get startTaskAsset =>
      'Ajoutez un bien immobilier, une voiture ou un autre bien';

  @override
  String get startTaskAlert => 'Créez une alerte de prix';

  @override
  String get startTaskBankMessages => 'Configurez les messages bancaires';

  @override
  String get settingsHelpRunSetup => 'Relancer la configuration';

  @override
  String get settingsHelpRunSetupSubtitle =>
      'Répondez de nouveau aux questions. Rien de ce que vous utilisez n’est désactivé.';

  @override
  String chartSince(String change, String date) {
    return '$change depuis le $date';
  }

  @override
  String get chartResetZoom => 'Réinitialiser le zoom';

  @override
  String get chartCompare => 'Comparer';

  @override
  String chartStopComparingWith(String name) {
    return 'Arrêter la comparaison avec $name';
  }

  @override
  String get comparePickerTitle => 'Comparer avec';

  @override
  String get comparePickerSuggested => 'Suggestions';

  @override
  String get comparePickerYours => 'Vos actifs';

  @override
  String get chartLoadingOlder => 'Chargement des prix plus anciens';

  @override
  String get statPreviousClose => 'Clôture précédente';

  @override
  String get statDividendYield => 'Rendement du dividende';

  @override
  String get statYearRange => 'Fourchette sur 52 semaines';

  @override
  String get statDayRange => 'Fourchette du jour';

  @override
  String factsStale(String date) {
    return 'Dernière transaction : $date. Ce prix n\'est peut-être plus à jour.';
  }

  @override
  String splitRatio(String numerator, String denominator) {
    return '$numerator pour $denominator';
  }

  @override
  String splitTitle(String ratio, String date) {
    return 'Division $ratio le $date';
  }

  @override
  String get splitBody =>
      'Vos opérations antérieures sont en anciennes actions : la quantité détenue et son coût moyen sont faussés. Les convertir en actions d\'aujourd\'hui ? Le total de chaque opération reste le même.';

  @override
  String get splitAdjust => 'Ajuster mes opérations';

  @override
  String get splitAlreadyAdjusted => 'Déjà en actions d\'aujourd\'hui';

  @override
  String chartDividendMark(String amount) {
    return 'Dividende $amount';
  }

  @override
  String get holdingsTotalReturn => 'Rendement total';

  @override
  String get holdingsPerYear => 'Par an';

  @override
  String holdingsDividendsLine(String received, String yearly) {
    return 'Dividendes : $received jusqu\'ici · environ $yearly par an';
  }

  @override
  String get realisedByYear => 'Réalisé par année';

  @override
  String netWorthThisMonth(String change, String saved, String other) {
    return 'Ce mois-ci $change : épargné $saved, prix et autres $other';
  }

  @override
  String get savingsRate => 'Taux d\'épargne';

  @override
  String savingsRateAverage(String percent, int months) {
    return 'Moyenne de $percent sur $months mois';
  }

  @override
  String get cashRunway => 'Autonomie de trésorerie';

  @override
  String cashRunwayValue(String months) {
    return 'Environ $months mois';
  }

  @override
  String cashRunwaySubtitle(String amount) {
    return 'À vos dépenses habituelles de $amount par mois';
  }

  @override
  String categoryUsual(String amount) {
    return 'Habituel $amount';
  }

  @override
  String debtRatio(String percent) {
    return 'Vous devez $percent de ce que vous possédez';
  }

  @override
  String get statOpen => 'Ouverture';

  @override
  String get statVolume => 'Volume';

  @override
  String get statAverageVolume => 'Volume moyen (3 mois)';

  @override
  String get statEarningsDate => 'Date des résultats';

  @override
  String statEarningsEstimated(String date) {
    return '$date (estimée)';
  }

  @override
  String get valuationTitle => 'Valorisation';

  @override
  String get statMarketCap => 'Capitalisation';

  @override
  String get statEnterpriseValue => 'Valeur d\'entreprise';

  @override
  String get statPeRatio => 'PER';

  @override
  String get statForwardPe => 'PER prévisionnel';

  @override
  String get statPegRatio => 'Ratio PEG';

  @override
  String get statPriceToSales => 'Cours/ventes';

  @override
  String get statPriceToBook => 'Cours/valeur comptable';

  @override
  String get statEvToEbitda => 'VE/EBITDA';

  @override
  String get statBeta => 'Bêta (5 ans, mensuel)';

  @override
  String get financialsTitle => 'Données financières';

  @override
  String financialsAsOf(String date) {
    return 'Dernier rapport : $date';
  }

  @override
  String get statRevenue => 'Chiffre d\'affaires (12 mois)';

  @override
  String get statNetIncome => 'Résultat net (12 mois)';

  @override
  String get statProfitMargin => 'Marge bénéficiaire';

  @override
  String get statEps => 'BPA (12 mois)';

  @override
  String get statReturnOnEquity => 'Rentabilité des capitaux propres';

  @override
  String get statReturnOnAssets => 'Rentabilité des actifs';

  @override
  String get statCash => 'Trésorerie';

  @override
  String get statDebtToEquity => 'Dette/capitaux propres';

  @override
  String get statFreeCashFlow => 'Flux de trésorerie disponible (12 mois)';

  @override
  String get settingsNeedsAttention => 'À vérifier';

  @override
  String get settingsICloudSyncStatusAttention =>
      'La synchronisation demande votre attention. Voir ci-dessous.';

  @override
  String get bookHealthMigration =>
      'Certaines positions d\'avant la mise à jour n\'ont pas pu être lues. Elles sont toujours stockées sur cet appareil et seront relues au prochain démarrage de Qima.';

  @override
  String get bookHealthNewerBuild =>
      'Un autre appareil a enregistré des données avec une version plus récente de Qima, la synchronisation est donc suspendue ici. Mettez Qima à jour sur cet appareil.';

  @override
  String get bookHealthLegacy =>
      'Des données laissées dans iCloud par une version plus ancienne de Qima n\'ont pas pu être lues. Qima réessaiera à la prochaine synchronisation.';

  @override
  String get bookHealthLoadFailed =>
      'Une partie de vos données n\'a pas pu être chargée, certaines zones de Qima peuvent donc sembler vides. Rien n\'a été supprimé. Fermez puis rouvrez Qima pour réessayer.';

  @override
  String get backupErrorHoldingsUnreadable =>
      'Vos positions d\'avant la mise à jour n\'ont pas encore pu être lues, une sauvegarde maintenant les laisserait de côté. Fermez puis rouvrez Qima, puis réessayez.';

  @override
  String get tradeSaveFailed =>
      'Impossible d\'enregistrer. Rien n\'a été modifié. Réessayez.';

  @override
  String get tradeRejectedNothing =>
      'Cette opération est vide : la quantité ou le montant est nul.';

  @override
  String get tradeRejectedCash =>
      'L\'argent payé ou reçu ne correspond pas à cette opération. Vérifiez le montant et la devise du compte.';

  @override
  String backupImportReplaceDropsCash(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Remplacer retire les comptes avec lesquels $count opérations ont été payées ou encaissées, car cette ancienne sauvegarde ne les a pas.',
      one:
          'Remplacer retire le compte avec lequel 1 opération a été payée ou encaissée, car cette ancienne sauvegarde ne l\'a pas.',
    );
    return '$_temp0';
  }

  @override
  String get historyTitle => 'Historique';

  @override
  String get historyDay => 'Jour';

  @override
  String get historyMonth => 'Mois';

  @override
  String get historyYear => 'Année';

  @override
  String get historyShowAll => 'Voir tout l’historique';

  @override
  String get historyPeriod => 'Période';

  @override
  String get historyToday => 'Aujourd’hui';

  @override
  String get historyYesterday => 'Hier';

  @override
  String get historySoFar => 'Jusqu’ici';

  @override
  String get historyDayAverageNote =>
      'La moyenne et la médiane demandent des prix relevés dans la journée. Qima les garde pour les 2 derniers jours.';

  @override
  String get historyRowHint =>
      'Affiche ouverture, clôture, haut, bas, moyenne et médiane';

  @override
  String get statClose => 'Clôture';

  @override
  String get statAverage => 'Moyenne';

  @override
  String get statMedian => 'Médiane';

  @override
  String get chartStyleLine => 'Graphique en ligne';

  @override
  String get chartStyleCandles => 'Graphique en chandeliers';

  @override
  String chartCandleFigures(String open, String high, String low) {
    return 'Ouverture $open · Haut $high · Bas $low';
  }

  @override
  String get dividendsTitle => 'Dividendes';

  @override
  String get dividendsTrailing => '12 derniers mois';

  @override
  String get dividendsLastPayment => 'Dernier versement';

  @override
  String get dividendsExDate => 'Date ex-dividende';

  @override
  String get dividendsRecent => 'Versements récents, par action';

  @override
  String get dividendsNote =>
      'Les dates sont celles de l\'ex-dividende. Le rendement compare les 12 derniers mois au cours du jour.';

  @override
  String get helpAssetDetailStep7Title =>
      'Dividendes et fourchette 52 semaines';

  @override
  String get helpAssetDetailStep7Body =>
      'Une action montre où se situe son cours entre son plus bas et son plus haut sur 52 semaines, et une carte Dividendes avec les 12 derniers mois, le rendement et les versements récents.';

  @override
  String updateAvailableTitle(String version) {
    return 'Qima $version est sur l\'App Store';
  }

  @override
  String get updateAvailableBody =>
      'Mettez à jour pour avoir la dernière version de Qima.';

  @override
  String get updateAvailableOpen => 'Mettre à jour';

  @override
  String get updateAvailableLater => 'Plus tard';

  @override
  String get helpHomeStep6Title => 'Mises à jour';

  @override
  String get helpHomeStep6Body =>
      'Sur iPhone, iPad et Mac, une carte signale qu\'une version plus récente est sur l\'App Store. Touchez Mettre à jour pour l\'ouvrir, ou Plus tard pour la masquer jusqu\'à la version suivante. Qima interroge l\'App Store au plus une fois par jour et n\'envoie rien sur vous.';

  @override
  String get historyExportCsv => 'Exporter en CSV';

  @override
  String get historyExportFailed =>
      'Impossible d\'exporter l\'historique. Réessayez.';

  @override
  String get historyCsvCurrency => 'Devise';

  @override
  String get helpAssetDetailStep8Title => 'Partager ou exporter l\'historique';

  @override
  String get helpAssetDetailStep8Body =>
      'Ouvrez Voir tout l’historique, par jour, mois ou année. Touchez partager pour publier la liste en image, ou l\'icône de tableau pour envoyer tout le tableau en fichier CSV.';

  @override
  String get marketMayBeClosed => 'Peut être fermé (jour férié)';

  @override
  String get helpAssetDetailStep9Title => 'Jours fériés des marchés';

  @override
  String get helpAssetDetailStep9Body =>
      'Les jours fériés des bourses saoudienne et égyptienne suivent la lune et sont annoncés tard. Un jour qui pourrait en être un, Qima affiche « Peut être fermé (jour férié) » et passe à « ouvert » dès que le marché se met à échanger.';

  @override
  String get rulesTitle => 'Règles';

  @override
  String rulesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count règles',
      one: '1 règle',
      zero: 'Noms, catégories et pro, par commerçant',
    );
    return '$_temp0';
  }

  @override
  String get rulesEmpty => 'Aucune règle pour l’instant';

  @override
  String get rulesEmptyBody =>
      'Renommez ou recatégorisez une opération et choisissez Toujours faire ça. Qima garde la règle ici et l’applique à chaque import.';

  @override
  String get ruleNew => 'Nouvelle règle';

  @override
  String get ruleEditTitle => 'Règle';

  @override
  String get ruleWhen => 'Quand';

  @override
  String get ruleThen => 'Alors';

  @override
  String get ruleFieldMerchant => 'Le nom du commerçant contient';

  @override
  String get ruleFieldDescriptor => 'Le texte de la banque contient';

  @override
  String get ruleFieldBeneficiary => 'Le bénéficiaire du virement contient';

  @override
  String get ruleFieldAccountSuffix =>
      'Le compte, l’IBAN ou la carte finit par';

  @override
  String get ruleFieldNote => 'La note contient';

  @override
  String get rulePattern => 'Mots à chercher (arabe ou anglais)';

  @override
  String get rulePatternDigits => 'Derniers chiffres';

  @override
  String get ruleEitherWay => 'Entrée ou sortie';

  @override
  String get ruleShowAsLabel => 'Afficher comme';

  @override
  String get ruleShowAsHint => 'Laissez vide pour garder le nom de la banque';

  @override
  String ruleShownAs(String name) {
    return 'Affiché comme $name';
  }

  @override
  String get ruleKeepCategory => 'Garder la catégorie';

  @override
  String get ruleLeaveAsIs => 'Laisser';

  @override
  String get entryPersonal => 'Perso';

  @override
  String get entryBusiness => 'Pro';

  @override
  String get entryBusinessHint => 'Dépensé ou gagné pour votre activité';

  @override
  String ruleMatchesExisting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count opérations de vos comptes correspondent',
      one: '1 opération de vos comptes correspond',
      zero: 'Rien dans vos comptes ne correspond encore',
    );
    return '$_temp0';
  }

  @override
  String get ruleApplyExisting =>
      'Les modifier aussi (vous les vérifierez d’abord)';

  @override
  String get ruleDeleteTitle => 'Supprimer la règle';

  @override
  String get ruleDeleteMessage =>
      'Qima n’utilisera plus cette règle. Les opérations déjà modifiées restent telles quelles.';

  @override
  String get ruleOffer =>
      'Modifié. Faire pareil pour toutes les opérations semblables ?';

  @override
  String get ruleAlwaysDoThis => 'Toujours faire ça';

  @override
  String get importAlwaysHint =>
      'Utiliser ce nom et cette catégorie pour ce commerçant désormais';

  @override
  String get rulePreviewTitle => 'Vérifiez les changements';

  @override
  String get rulePreviewEmpty => 'Rien à changer';

  @override
  String get rulePreviewEmptyBody =>
      'Toutes les opérations concernées sont déjà ainsi.';

  @override
  String rulePreviewApply(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Modifier $count opérations',
      one: 'Modifier 1 opération',
      zero: 'Ne rien changer',
    );
    return '$_temp0';
  }

  @override
  String rulePreviewDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count opérations modifiées',
      one: '1 opération modifiée',
      zero: 'Rien n’a changé',
    );
    return '$_temp0';
  }

  @override
  String entryOriginal(String text) {
    return 'Texte de la banque : $text';
  }

  @override
  String get entryNameAndCategory => 'Nom et catégorie';

  @override
  String get entryRename => 'Renommer';

  @override
  String get entryChangeCategory => 'Changer de catégorie';

  @override
  String get helpRulesSummary =>
      'Apprenez à Qima qui est un commerçant : le nom à afficher, sa catégorie et s’il est pro.';

  @override
  String get helpRulesStep1Title => 'Changez-le une fois';

  @override
  String get helpRulesStep1Body =>
      'Renommez une opération ou changez sa catégorie, puis touchez Toujours faire ça.';

  @override
  String get helpRulesStep2Title => 'Ce qu’elle reconnaît';

  @override
  String get helpRulesStep2Body =>
      'Le commerçant, le texte de la banque, le bénéficiaire d’un virement, les derniers chiffres d’un IBAN ou d’un compte, ou la note. En arabe comme en anglais.';

  @override
  String get helpRulesStep3Title => 'Les anciennes aussi';

  @override
  String get helpRulesStep3Body =>
      'Qima montre ce qu’une règle changerait et ne modifie que ce que vous laissez coché.';

  @override
  String get helpRulesStep4Title => 'Le nom de la banque reste';

  @override
  String get helpRulesStep4Body =>
      'Un commerçant affiché sous votre nom garde le texte de la banque à côté, pour vous souvenir du lien.';

  @override
  String get askMeTitle => 'Questions';

  @override
  String askMeCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count questions sur vos imports',
      one: '1 question sur vos imports',
    );
    return '$_temp0';
  }

  @override
  String get askMeEmpty => 'Aucune question';

  @override
  String get askMeEmptyBody =>
      'Quand un import laisse Qima dans le doute, la question arrive ici.';

  @override
  String get askRemember => 'Retenir mes réponses';

  @override
  String get askRememberHint =>
      'Chaque réponse devient une règle pour le prochain import';

  @override
  String askMerchant(String name) {
    return 'Qu’est-ce que $name ?';
  }

  @override
  String get askTransferOut => 'À quoi correspond ce virement ?';

  @override
  String get askTransferIn => 'À quoi correspond cet argent reçu ?';

  @override
  String get askDirection => 'Cet argent est-il entré ou sorti ?';

  @override
  String askDate(String date) {
    return 'Est-ce arrivé le $date ?';
  }

  @override
  String get askReading => 'Est-ce une vraie opération ?';

  @override
  String get askMoreCategories => 'Autre…';

  @override
  String get askToMyAccount => 'Vers mon compte…';

  @override
  String get askFromMyAccount => 'De mon compte…';

  @override
  String get askYes => 'Oui';

  @override
  String get askChangeDate => 'Un autre jour';

  @override
  String get askKeep => 'La garder';

  @override
  String get askDelete => 'La supprimer';

  @override
  String askMoreEntries(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'et $count autres',
      one: 'et 1 autre',
    );
    return '$_temp0';
  }

  @override
  String get helpAskMeSummary =>
      'Les questions laissées par un import : un commerçant inconnu, un virement sans nom, un sens ou une date devinés.';

  @override
  String get helpAskMeStep1Title => 'Une question chacune';

  @override
  String get helpAskMeStep1Body =>
      'Les opérations d’un même commerçant sont regroupées : une réponse les range toutes.';

  @override
  String get helpAskMeStep2Title => 'Touchez une réponse';

  @override
  String get helpAskMeStep2Body =>
      'Vos catégories les plus utilisées sont à portée d’un toucher. Un virement peut aussi aller vers un de vos comptes.';

  @override
  String get helpAskMeStep3Title => 'Retenir la réponse';

  @override
  String get helpAskMeStep3Body =>
      'Activez Retenir mes réponses : chacune devient une règle et le prochain import ne redemande pas.';

  @override
  String get reconcileTitle => 'Contrôles de solde';

  @override
  String get reconcileAdd => 'Ajouter le solde de la banque';

  @override
  String get reconcileEmpty => 'Aucun solde contrôlé';

  @override
  String get reconcileEmptyBody =>
      'Ajoutez le solde affiché par l’app ou le relevé de votre banque. Qima calcule ce qu’il attendait ce jour-là et explique l’écart.';

  @override
  String get reconcileSourceManual => 'Saisi';

  @override
  String get reconcileSourceScreenshot => 'Capture d’écran';

  @override
  String get reconcileSourceStatement => 'Relevé';

  @override
  String reconcileOn(String date, String source) {
    return '$date · $source';
  }

  @override
  String reconcileStart(String date) {
    return 'Solde de clôture du relevé, $date';
  }

  @override
  String get reconcileOpening => 'Solde d’ouverture';

  @override
  String get reconcileCharges => 'Dépenses depuis';

  @override
  String get reconcilePayments => 'Paiements et remboursements depuis';

  @override
  String get reconcileMoneyIn => 'Entrées depuis';

  @override
  String get reconcileMoneyOut => 'Sorties depuis';

  @override
  String get reconcilePending => 'Opérations en attente';

  @override
  String get reconcileExpected => 'Qima attend';

  @override
  String get reconcileBankShows => 'La banque affiche';

  @override
  String get reconcileGap => 'Écart';

  @override
  String get reconcileStatusResolved => 'Résolu';

  @override
  String get reconcileStatusExplained => 'Expliqué, non confirmé';

  @override
  String get reconcileStatusOpen => 'Ouvert';

  @override
  String get reconcileLikely => 'Explication probable';

  @override
  String get reconcileSmall => 'Un petit écart, sans doute un arrondi.';

  @override
  String get reconcileReasonPending =>
      'En attente ; la banque ne la compte peut-être pas encore';

  @override
  String get reconcileReasonNotPosted => 'Comptabilisée après ce jour';

  @override
  String get reconcileReasonEarly =>
      'Datée juste après ; la banque l’affiche peut-être déjà';

  @override
  String get reconcileReasonFee => 'Des frais peut-être pas encore prélevés';

  @override
  String get reconcileReasonFxFee => 'Frais de change, facturés à part';

  @override
  String get reconcileReasonRefund => 'Remboursement pas encore crédité';

  @override
  String reconcileLeft(String amount) {
    return '$amount encore inexpliqués';
  }

  @override
  String get reconcileConfirm => 'C’est bien ça';

  @override
  String get reconcileBook => 'Enregistrer l’écart';

  @override
  String get reconcileBookedNote =>
      'L’écart est enregistré : vos comptes correspondent à la banque.';

  @override
  String get reconcileBookedEntry => 'Voir l’écriture';

  @override
  String get reconcileReopen => 'Rouvrir';

  @override
  String get reconcileHistory => 'Historique';

  @override
  String get reconcileDelete => 'Supprimer ce contrôle';

  @override
  String get reconcileDeleteMessage =>
      'Seul le solde ajouté est supprimé ; rien d’enregistré ne change.';

  @override
  String get helpReconcileSummary =>
      'Comparez un compte au solde affiché par la banque et voyez ce qui explique l’écart.';

  @override
  String get helpReconcileStep1Title => 'Ajoutez le solde de la banque';

  @override
  String get helpReconcileStep1Body =>
      'Saisissez-le ou importez un relevé ou une capture : son solde de clôture est gardé ici.';

  @override
  String get helpReconcileStep2Title => 'Ce que Qima attend';

  @override
  String get helpReconcileStep2Body =>
      'Le solde du dernier relevé, plus ce qui a été comptabilisé depuis, moins les paiements et remboursements, plus les opérations en attente.';

  @override
  String get helpReconcileStep3Title => 'L’explication probable';

  @override
  String get helpReconcileStep3Body =>
      'Qima cherche le moins d’opérations en attente ou non comptabilisées, de frais, de frais de change et de remboursements dont la somme fait l’écart.';

  @override
  String get helpReconcileStep4Title => 'Régler l’écart';

  @override
  String get helpReconcileStep4Body =>
      'Confirmez l’explication ou enregistrez l’écart comme opération ou comme solde d’ouverture modifié. Chaque contrôle reste dans l’historique.';

  @override
  String budgetAlertNearTitle(String category, int percent) {
    return '$category : $percent % du budget utilisé';
  }

  @override
  String budgetAlertOverTitle(String category) {
    return '$category : budget atteint';
  }

  @override
  String budgetAlertBody(String spent, String limit, int percent, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days jours restants',
      one: 'dernier jour du mois',
    );
    return '$spent dépensés sur $limit ($percent %) · $_temp0';
  }

  @override
  String budgetAlertBodyHidden(int percent, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days jours restants',
      one: 'dernier jour du mois',
    );
    return '$percent % utilisé · $_temp0';
  }

  @override
  String get budgetDigestTitle => 'Votre budget aujourd’hui';

  @override
  String get budgetAlertsTitle => 'Alertes à 80 % et 100 %';

  @override
  String get budgetAlertsHint => 'Une fois par catégorie et par mois';

  @override
  String get budgetDigestSetting => 'Résumé quotidien';

  @override
  String get budgetDigestHint =>
      'Dépensé, limite et jours restants, à l’heure choisie';

  @override
  String budgetDigestTime(String time) {
    return 'Chaque jour à $time';
  }

  @override
  String get helpBudgetStep4Title => 'Alertes et résumé quotidien';

  @override
  String get helpBudgetStep4Body =>
      'Qima vous prévient une fois quand une catégorie atteint 80 % de son budget, et une fois à 100 %. Un résumé quotidien peut arriver à l’heure choisie. Les montants sont masqués si vous cachez les soldes.';

  @override
  String get loanFinanced => 'Montant financé';

  @override
  String get loanFinancedHelp =>
      'Le prix de ce que le prêt a financé, hors intérêts, assurance ou frais';

  @override
  String get loanCheckTitle => 'Contrôle du prêt';

  @override
  String get loanBorrowed => 'Emprunté';

  @override
  String get loanCharges => 'Frais dans Qima';

  @override
  String get loanPrincipalPaid => 'Remboursé sur le capital';

  @override
  String get loanProfitPaid => 'Intérêts payés';

  @override
  String get loanShouldBeLeft => 'Devrait rester';

  @override
  String loanLenderLeft(String date) {
    return 'Restant selon le prêteur ($date)';
  }

  @override
  String get loanBookLeft => 'Restant dans Qima';

  @override
  String get loanExcess => 'Inexpliqué';

  @override
  String loanExcessBody(String amount) {
    return 'Le prêt contient $amount de plus que ce qu’expliquent le montant financé et vos paiements. Cela peut être une assurance ou des frais inclus.';
  }

  @override
  String get loanCountCost => 'Le compter comme un coût';

  @override
  String get loanPartOfLoan => 'Il faisait partie du prêt';

  @override
  String get loanAddFinanced =>
      'Ajoutez le montant financé pour contrôler ce prêt';

  @override
  String get loanCostCategory => 'Quel type de coût ?';

  @override
  String get loanSettled => 'Enregistré. Le prêt est maintenant cohérent.';

  @override
  String loanReview(String name, String amount) {
    return '$name : $amount inexpliqués';
  }

  @override
  String get helpAccountsStep6Title => 'Contrôler un prêt';

  @override
  String get helpAccountsStep6Body =>
      'Indiquez le montant financé d’un prêt. Qima le compare au capital remboursé et au restant, et vous interroge sur tout surplus, comme une assurance incluse.';

  @override
  String get helpImportStatementStep5Title => 'Scans et achats en devises';

  @override
  String get helpImportStatementStep5Body =>
      'Un PDF scanné est lu page par page depuis ses images. Un achat en devise garde le montant payé, le montant facturé et les frais de la banque sur une ligne à part.';

  @override
  String entryForeign(
    String amount,
    String currency,
    String rate,
    String billedIn,
  ) {
    return 'Payé $amount · 1 $currency = $rate $billedIn';
  }

  @override
  String get inflationCountryTitle => 'Pays de l’inflation';

  @override
  String get inflationCountryFooter =>
      'Les prix de quel pays Qima suit dans l’écran Inflation et en valeur réelle. Tant que vous ne choisissez pas, c’est le pays de votre devise de base.';

  @override
  String get inflationCountryFollowBase => 'Comme la devise de base';

  @override
  String inflationCountryFollowBaseDetail(String country) {
    return 'Suit votre devise de base · $country';
  }

  @override
  String get inflationCountryNoneForBase =>
      'Votre devise de base n’a pas de pays unique. Choisissez-en un.';

  @override
  String get inflationCountryNotChosen => 'Choisir un pays';

  @override
  String get inflationCountrySearchHint => 'Rechercher un pays';

  @override
  String get helpInflationTitle => 'Inflation';

  @override
  String get helpInflationSummary =>
      'L’inflation est la vitesse à laquelle les prix montent. Qima l’affiche pour un pays à la fois, d’après le FMI et la Banque mondiale, et peut montrer votre patrimoine en pouvoir d’achat.';

  @override
  String get helpInflationStep1Title => 'Choisissez le pays';

  @override
  String get helpInflationStep1Body =>
      'Réglages › Pays de l’inflation. C’est d’abord le pays de votre devise de base. L’euro suit la zone euro, qui n’a que des chiffres annuels.';

  @override
  String get helpInflationStep2Title => 'Le taux';

  @override
  String get helpInflationStep2Body =>
      'Chaque taux est annuel : un mois, un trimestre ou une année par rapport au même un an plus tôt. Par mois, Par trimestre et Par an changent seulement la fréquence des chiffres. Les trimestres et les années sont tracés en barres, pour en toucher une et la comparer à une autre. « À ce jour » indique de combien les prix ont varié depuis le début de cette année, qui n’est pas une année complète.';

  @override
  String get helpInflationStep3Title => 'Valeur réelle';

  @override
  String get helpInflationStep3Body =>
      'Sur l’accueil, « Valeur réelle » montre votre patrimoine au pouvoir d’achat d’aujourd’hui. Elle utilise l’inflation du pays choisi, même si votre devise de base est celle d’un autre pays.';

  @override
  String get helpInflationStep4Title => 'En retard, jamais devinée';

  @override
  String get helpInflationStep4Body =>
      'Les chiffres arrivent des semaines ou des mois après la période. Qima ne comble jamais l’écart par une estimation : après le dernier chiffre les prix restent constants, et le graphique indique la date où s’arrêtent les données.';

  @override
  String get helpInflationStep5Title => 'Sources';

  @override
  String get helpInflationStep5Body =>
      'Les prix viennent du FMI et de la Banque mondiale. Touchez Source sur l’écran pour lire les mentions.';

  @override
  String get inflationTitle => 'Inflation';

  @override
  String inflationRateTo(String period) {
    return 'Sur un an à $period';
  }

  @override
  String inflationRateYear(String period) {
    return 'Année complète $period';
  }

  @override
  String inflationDataAge(int months) {
    String _temp0 = intl.Intl.pluralLogic(
      months,
      locale: localeName,
      other: 'Publié il y a $months mois',
      one: 'Publié il y a 1 mois',
      zero: 'Publié il y a moins d’un mois',
    );
    return '$_temp0';
  }

  @override
  String inflationOffline(String date) {
    return 'Impossible de joindre les sources de données. Chiffres enregistrés le $date.';
  }

  @override
  String get inflationOfflineNoDate =>
      'Impossible de joindre les sources de données. Chiffres enregistrés jusqu’ici.';

  @override
  String get inflationLoading => 'Chargement des chiffres d’inflation';

  @override
  String inflationEmptyTitle(String country) {
    return 'Aucun chiffre pour $country';
  }

  @override
  String get inflationEmptyMessage =>
      'Le FMI et la Banque mondiale n’ont pas publié de chiffres des prix à la consommation pour ce pays. Vous pouvez en choisir un autre.';

  @override
  String get inflationErrorTitle =>
      'Impossible de charger les chiffres d’inflation';

  @override
  String get inflationErrorMessage => 'Vérifiez votre connexion et réessayez.';

  @override
  String get inflationRetry => 'Réessayer';

  @override
  String get inflationNoCountryMessage =>
      'Votre devise de base n’a pas de pays unique. Choisissez l’inflation de quel pays suivre.';

  @override
  String get inflationMonthly => 'Par mois';

  @override
  String get inflationQuarterly => 'Par trimestre';

  @override
  String get inflationYearly => 'Par an';

  @override
  String inflationQuarter(String quarter, String year) {
    return 'T$quarter $year';
  }

  @override
  String get inflationRateOverTime => 'Taux annuel dans le temps';

  @override
  String inflationChartDescription(
    String from,
    String to,
    String first,
    String last,
    String high,
    String low,
  ) {
    return 'Inflation de $from à $to : $first, puis $last. Plus haut $high, plus bas $low.';
  }

  @override
  String get inflationPeriodsHeader => 'Par période';

  @override
  String inflationChangeFrom(String change, String period) {
    return '$change depuis $period';
  }

  @override
  String get inflationPricesHeader => 'Prix entre deux périodes';

  @override
  String get inflationFrom => 'De';

  @override
  String get inflationTo => 'À';

  @override
  String inflationRoseSince(String change, String from) {
    return 'Les prix ont augmenté de $change depuis $from.';
  }

  @override
  String inflationFellSince(String change, String from) {
    return 'Les prix ont baissé de $change depuis $from.';
  }

  @override
  String inflationRoseBetween(String change, String from, String to) {
    return 'Les prix ont augmenté de $change de $from à $to.';
  }

  @override
  String inflationFellBetween(String change, String from, String to) {
    return 'Les prix ont baissé de $change de $from à $to.';
  }

  @override
  String get inflationPickEarlier => 'Choisissez un début antérieur à la fin.';

  @override
  String get inflationChained => 'Calculé en enchaînant les taux annuels.';

  @override
  String get featInflation => 'Inflation';

  @override
  String get featInflationDetail =>
      'La vitesse de hausse des prix dans votre pays, sur l’accueil';

  @override
  String get netWorthRealTerms => 'Valeur réelle';

  @override
  String realTermsDataThrough(String period) {
    return 'Données d’inflation jusqu’à $period';
  }

  @override
  String realTermsFrom(String date) {
    return 'Valeur réelle à partir de $date, début des données d’inflation.';
  }

  @override
  String get realTermsNoCountry =>
      'Choisissez un pays d’inflation dans les Réglages pour la valeur réelle.';

  @override
  String realTermsNoData(String country) {
    return 'La valeur réelle exige des chiffres d’inflation, et il n’y en a pas pour $country.';
  }

  @override
  String realTermsAfterRange(String country, String date) {
    return 'Les données d’inflation de $country commencent en $date, après le début de cette période.';
  }

  @override
  String get inflationSourceLine => 'Source : FMI, Banque mondiale';

  @override
  String get inflationCreditsTitle => 'Sources et mentions';

  @override
  String get inflationCreditsImf =>
      'Source : Fonds monétaire international, Indice des prix à la consommation (IPC), imf.org/data. Indices de prix mensuels, trimestriels et annuels.';

  @override
  String get inflationCreditsWorldBank =>
      'Source : Banque mondiale, Indicateurs du développement dans le monde, « Inflation, prix à la consommation (% annuel) » (FP.CPI.TOTL.ZG), data.worldbank.org. Sous licence CC BY 4.0.';

  @override
  String get inflationCreditsChanges =>
      'Qima a modifié ces chiffres : elle calcule des taux sur des mois, des trimestres et des années, et la variation entre deux périodes, et enchaîne les taux annuels là où il n’y a que ceux-là. Ces chiffres sont des calculs propres à Qima.';

  @override
  String get inflationCreditsNoEndorsement =>
      'Le FMI et la Banque mondiale n’ont ni examiné ni approuvé Qima.';

  @override
  String inflationAnnualRateVs(String period, String before) {
    return 'Taux annuel · $period par rapport à $before';
  }

  @override
  String get inflationLatestFullYear => 'La dernière année complète publiée';

  @override
  String inflationYtdLine(String year, String from, String to, String change) {
    return '$year à ce jour ($from à $to) : $change';
  }

  @override
  String inflationYtdRow(String year) {
    return '$year à ce jour';
  }

  @override
  String inflationYtdSpan(String from, String to) {
    return 'De $from à $to, année incomplète';
  }

  @override
  String inflationYtdLegend(String year, String from, String to) {
    return 'Barre plus claire : $year à ce jour, de $from à $to';
  }

  @override
  String inflationEstimateLine(String year, String rate, String used) {
    return '$year : environ $rate, calculé à partir de $used mois sur 12';
  }

  @override
  String inflationEstimateRow(String used, String months) {
    return 'Calculé à partir de $used mois sur 12. Non publié : $months';
  }

  @override
  String inflationEstimateLegend(String year, String used, String months) {
    return 'Barre en pointillés : $year est calculé à partir de $used mois sur 12. Non publié : $months';
  }

  @override
  String metricInfoAbout(String metric) {
    return 'À propos : $metric';
  }

  @override
  String get metricInfoMeaning => 'Ce que cela signifie';

  @override
  String get metricInfoReading => 'Mieux ou moins bien';

  @override
  String get metricInfoNote =>
      'Comparez avec des entreprises du même secteur et avec le passé de l\'entreprise. Un seul chiffre ne dit jamais tout, et ceci n\'est pas un conseil d\'achat ou de vente.';

  @override
  String get metricMarketCapMeaning =>
      'Ce que vaut toute l\'entreprise en bourse : le cours de l\'action multiplié par le nombre d\'actions.';

  @override
  String get metricMarketCapReading =>
      'Ni haut ni bas n\'est mieux. Cela indique la taille : les grandes entreprises bougent souvent moins ; les petites peuvent croître plus vite et chuter plus fort.';

  @override
  String get metricEnterpriseValueMeaning =>
      'Ce qu\'il en coûterait d\'acheter toute l\'entreprise : sa capitalisation plus sa dette, moins sa trésorerie.';

  @override
  String get metricEnterpriseValueReading =>
      'Ni haut ni bas n\'est mieux en soi. Bien au-dessus de la capitalisation : plus de dette que de trésorerie ; en dessous : l\'inverse.';

  @override
  String get metricPeRatioMeaning =>
      'Combien vous payez pour chaque unité de bénéfice annuel.';

  @override
  String get metricPeRatioReading =>
      'Plus bas est moins cher ; plus haut, le marché attend de la croissance. Très bas peut aussi annoncer une baisse du bénéfice. Une entreprise en perte n\'a pas de PER.';

  @override
  String get metricForwardPeMeaning =>
      'Le cours face au bénéfice que les analystes attendent pour l\'année à venir.';

  @override
  String get metricForwardPeReading =>
      'Plus bas est moins cher. Sous le PER, une hausse du bénéfice est attendue ; au-dessus, une baisse. Il vaut ce que valent les prévisions.';

  @override
  String get metricPegRatioMeaning =>
      'Le PER divisé par la croissance annuelle du bénéfice attendue par les analystes.';

  @override
  String get metricPegRatioReading =>
      'Plus bas est mieux : environ 1 est souvent vu comme un prix juste pour cette croissance, moins de 1 bon marché, plus de 2 cher. Peu fiable si la croissance est proche de zéro ou négative.';

  @override
  String get metricPriceToSalesMeaning =>
      'Combien vous payez pour chaque unité de ventes annuelles. Utile quand l\'entreprise ne gagne pas encore d\'argent.';

  @override
  String get metricPriceToSalesReading =>
      'Plus bas est moins cher. Un chiffre élevé suppose une forte croissance ou de fortes marges : comparez seulement dans le même secteur.';

  @override
  String get metricPriceToBookMeaning =>
      'Le cours face à ce qui resterait aux actionnaires dans les comptes : actifs moins dettes.';

  @override
  String get metricPriceToBookReading =>
      'Plus bas est moins cher, et moins de 1 est sous la valeur comptable : une affaire ou un signe de difficulté. Convient mieux aux banques et à l\'industrie qu\'aux logiciels.';

  @override
  String get metricEvToEbitdaMeaning =>
      'La valeur de toute l\'entreprise, dette comprise, face à son bénéfice annuel avant intérêts, impôts et amortissements.';

  @override
  String get metricEvToEbitdaReading =>
      'Plus bas est moins cher. Comme il compte la dette, il compare mieux que le PER des entreprises diversement endettées. Négatif : perte à ce niveau.';

  @override
  String get metricBetaMeaning =>
      'À quel point le cours a suivi le marché sur cinq ans. 1 bouge comme lui.';

  @override
  String get metricBetaReading =>
      'Aucun n\'est mieux ; il mesure les variations. Plus de 1 bouge plus que le marché, à la hausse et à la baisse. Moins de 1, moins. Sous 0, il a eu tendance à aller à l\'inverse.';

  @override
  String get metricRevenueMeaning =>
      'Tout ce que l\'entreprise a vendu sur les 12 derniers mois, avant les coûts.';

  @override
  String get metricRevenueReading =>
      'Plus haut est mieux, et une hausse année après année encore mieux. Des ventes qui montent avec les pertes sont un avertissement.';

  @override
  String get metricNetIncomeMeaning =>
      'Ce qui est resté aux actionnaires sur les 12 derniers mois après coûts, intérêts et impôts.';

  @override
  String get metricNetIncomeReading =>
      'Positif et en hausse est mieux ; négatif est une perte. Des gains ou charges exceptionnels peuvent fausser une année : comparez au flux de trésorerie disponible.';

  @override
  String get metricProfitMarginMeaning =>
      'La part des ventes qui reste en bénéfice. 20 % signifie 20 gardés sur 100 vendus.';

  @override
  String get metricProfitMarginReading =>
      'Plus haut est mieux, et négatif est une perte sur les ventes. Cela varie beaucoup : les supermarchés gardent quelques pour cent, les logiciels parfois plus de 20 %.';

  @override
  String get metricEpsMeaning =>
      'Le bénéfice des 12 derniers mois réparti entre les actions.';

  @override
  String get metricEpsReading =>
      'Positif et en hausse est mieux ; négatif est une perte par action. Ne le comparez pas entre entreprises : le nombre d\'actions diffère.';

  @override
  String get metricReturnOnEquityMeaning =>
      'Le bénéfice annuel sur l\'argent des actionnaires dans l\'entreprise.';

  @override
  String get metricReturnOnEquityReading =>
      'Plus haut est mieux ; plus de 15 % environ est souvent vu comme solide. Beaucoup de dette peut le gonfler : regardez aussi dette/capitaux propres. Négatif est une perte.';

  @override
  String get metricReturnOnAssetsMeaning =>
      'Le bénéfice annuel sur tout ce que possède l\'entreprise, quel que soit le financement.';

  @override
  String get metricReturnOnAssetsReading =>
      'Plus haut est mieux ; plus de 5 % environ est souvent vu comme bon, même si les banques sont près de 1 %. La dette le gonfle moins que la rentabilité des capitaux propres.';

  @override
  String get metricCashMeaning =>
      'L\'argent disponible, et ce qui le devient aussitôt, à la fin du dernier trimestre.';

  @override
  String get metricCashReading =>
      'Plus est plus sûr, surtout face à la dette et à ce qu\'une entreprise en perte dépense en un an. Bien plus que nécessaire peut être de l\'argent qui dort.';

  @override
  String get metricDebtToEquityMeaning =>
      'Ce que l\'entreprise doit pour 100 d\'argent des actionnaires. 100 % signifie autant de dette que de capitaux propres.';

  @override
  String get metricDebtToEquityReading =>
      'Plus bas est plus sûr. Plus de 200 % environ est souvent vu comme élevé, même si banques et services publics en portent plus. De faibles capitaux propres peuvent le faire exploser.';

  @override
  String get metricFreeCashFlowMeaning =>
      'L\'argent restant sur les 12 derniers mois après l\'activité et l\'achat d\'équipements et de bâtiments.';

  @override
  String get metricFreeCashFlowReading =>
      'Positif et en hausse est mieux : il peut payer dividendes, dette ou croissance. Négatif, elle consomme de l\'argent, ce qui peut être normal si elle investit beaucoup.';

  @override
  String get importStatusLocked => 'Ce PDF est protégé par un mot de passe';

  @override
  String get importUnlock => 'Saisir le mot de passe';

  @override
  String get importPasswordTitle => 'Mot de passe du PDF';

  @override
  String get importPasswordHint =>
      'Utilisé une fois pour l\'ouvrir, jamais conservé';

  @override
  String get importPasswordWrong => 'Ce mot de passe ne l\'ouvre pas';

  @override
  String importPagesNotRead(int count) {
    return 'Seules les premières pages ont été lues : $count de plus ont été laissées de côté';
  }

  @override
  String modelUsage(int answered, int silent) {
    return 'Depuis l\'ouverture de l\'app : $answered réponses, $silent sans réponse';
  }
}
