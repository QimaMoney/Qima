import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';
import '../theme/design_system.dart';
import '../theme/qima_colors.dart';

/// The figures the Valuation and Financials cards show.
enum StockMetric {
  marketCap,
  enterpriseValue,
  peRatio,
  forwardPe,
  pegRatio,
  priceToSales,
  priceToBook,
  evToEbitda,
  beta,
  revenue,
  netIncome,
  profitMargin,
  eps,
  returnOnEquity,
  returnOnAssets,
  cash,
  debtToEquity,
  freeCashFlow;

  String title(AppLocalizations l10n) => switch (this) {
        marketCap => l10n.statMarketCap,
        enterpriseValue => l10n.statEnterpriseValue,
        peRatio => l10n.statPeRatio,
        forwardPe => l10n.statForwardPe,
        pegRatio => l10n.statPegRatio,
        priceToSales => l10n.statPriceToSales,
        priceToBook => l10n.statPriceToBook,
        evToEbitda => l10n.statEvToEbitda,
        beta => l10n.statBeta,
        revenue => l10n.statRevenue,
        netIncome => l10n.statNetIncome,
        profitMargin => l10n.statProfitMargin,
        eps => l10n.statEps,
        returnOnEquity => l10n.statReturnOnEquity,
        returnOnAssets => l10n.statReturnOnAssets,
        cash => l10n.statCash,
        debtToEquity => l10n.statDebtToEquity,
        freeCashFlow => l10n.statFreeCashFlow,
      };

  /// What the figure measures.
  String meaning(AppLocalizations l10n) => switch (this) {
        marketCap => l10n.metricMarketCapMeaning,
        enterpriseValue => l10n.metricEnterpriseValueMeaning,
        peRatio => l10n.metricPeRatioMeaning,
        forwardPe => l10n.metricForwardPeMeaning,
        pegRatio => l10n.metricPegRatioMeaning,
        priceToSales => l10n.metricPriceToSalesMeaning,
        priceToBook => l10n.metricPriceToBookMeaning,
        evToEbitda => l10n.metricEvToEbitdaMeaning,
        beta => l10n.metricBetaMeaning,
        revenue => l10n.metricRevenueMeaning,
        netIncome => l10n.metricNetIncomeMeaning,
        profitMargin => l10n.metricProfitMarginMeaning,
        eps => l10n.metricEpsMeaning,
        returnOnEquity => l10n.metricReturnOnEquityMeaning,
        returnOnAssets => l10n.metricReturnOnAssetsMeaning,
        cash => l10n.metricCashMeaning,
        debtToEquity => l10n.metricDebtToEquityMeaning,
        freeCashFlow => l10n.metricFreeCashFlowMeaning,
      };

  /// Which way is better and which is worse.
  String reading(AppLocalizations l10n) => switch (this) {
        marketCap => l10n.metricMarketCapReading,
        enterpriseValue => l10n.metricEnterpriseValueReading,
        peRatio => l10n.metricPeRatioReading,
        forwardPe => l10n.metricForwardPeReading,
        pegRatio => l10n.metricPegRatioReading,
        priceToSales => l10n.metricPriceToSalesReading,
        priceToBook => l10n.metricPriceToBookReading,
        evToEbitda => l10n.metricEvToEbitdaReading,
        beta => l10n.metricBetaReading,
        revenue => l10n.metricRevenueReading,
        netIncome => l10n.metricNetIncomeReading,
        profitMargin => l10n.metricProfitMarginReading,
        eps => l10n.metricEpsReading,
        returnOnEquity => l10n.metricReturnOnEquityReading,
        returnOnAssets => l10n.metricReturnOnAssetsReading,
        cash => l10n.metricCashReading,
        debtToEquity => l10n.metricDebtToEquityReading,
        freeCashFlow => l10n.metricFreeCashFlowReading,
      };
}

/// What [metric] means and how to tell better from worse, over the [value]
/// the card shows.
Future<void> showMetricInfo(BuildContext context, StockMetric metric, String value) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (sheetContext) {
      final l10n = AppLocalizations.of(sheetContext)!;
      final colors = sheetContext.colors;
      Widget section(String heading, String body) => Padding(
            padding: const EdgeInsets.only(bottom: DS.spaceMD),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(heading, style: TextStyle(color: colors.textPrimary, fontWeight: FontWeight.w700)),
                const SizedBox(height: DS.space2XS),
                Text(body, style: TextStyle(color: colors.textSecondary, height: 1.35)),
              ],
            ),
          );
      return SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(DS.spaceMD, 0, DS.spaceMD, DS.spaceMD + MediaQuery.paddingOf(sheetContext).bottom),
        child: Column(
          key: const ValueKey('metricInfo'),
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(metric.title(l10n), style: Theme.of(sheetContext).textTheme.headlineSmall),
            Text(value, style: TextStyle(color: colors.textSecondary, fontSize: 17, fontWeight: FontWeight.w600)),
            const SizedBox(height: DS.spaceMD),
            section(l10n.metricInfoMeaning, metric.meaning(l10n)),
            section(l10n.metricInfoReading, metric.reading(l10n)),
            Text(l10n.metricInfoNote, style: TextStyle(color: colors.textTertiary, fontSize: 12, height: 1.35)),
          ],
        ),
      );
    },
  );
}
