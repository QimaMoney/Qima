import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:qima/l10n/app_localizations.dart';
import 'package:qima/models/asset.dart';
import 'package:qima/models/instrument_catalog.dart';
import 'package:qima/widgets/instrument_row.dart';
import 'package:qima/widgets/market_status.dart';

Widget _app(Widget child) => MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(body: child),
    );

void main() {
  final apple = InstrumentCatalog.instrument('stock.AAPL')!;
  final bitcoin = InstrumentCatalog.instrument('crypto.BTC')!;

  testWidgets('a closed market says when it opens', (tester) async {
    // Saturday: the US market opens Monday.
    final now = DateTime.utc(2026, 11, 7, 12).toLocal();
    await tester.pumpWidget(_app(MarketStatusLine(instrument: apple, now: now)));
    expect(find.byKey(const ValueKey('market:closed')), findsOneWidget);
    expect(find.textContaining('Market closed · opens'), findsOneWidget);
    expect(MarketClosedMark.closed(apple, now), isTrue);
  });

  testWidgets('an open market says when it closes', (tester) async {
    final now = DateTime.utc(2026, 11, 6, 20).toLocal();
    await tester.pumpWidget(_app(MarketStatusLine(instrument: apple, now: now)));
    expect(find.textContaining('Market open · closes'), findsOneWidget);
    expect(MarketClosedMark.closed(apple, now), isFalse);
  });

  testWidgets('a market that never closes shows nothing', (tester) async {
    final now = DateTime.utc(2026, 11, 7, 12).toLocal();
    await tester.pumpWidget(_app(Column(children: [MarketStatusLine(instrument: bitcoin, now: now)])));
    expect(find.byType(Text), findsNothing);
    expect(MarketClosedMark.closed(bitcoin, now), isFalse);
  });

  testWidgets('the closed mark reads in Arabic', (tester) async {
    await tester.pumpWidget(MaterialApp(
      locale: const Locale('ar'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(body: Builder(builder: (context) => Text.rich(TextSpan(children: MarketClosedMark.spans(context))))),
    ));
    expect(find.textContaining('مغلق', findRichText: true), findsOneWidget);
    expect(find.byKey(const ValueKey('marketClosed')), findsOneWidget);
  });

  group('a day the calendar says may be a holiday', () {
    final aramco = Instrument(id: 'stock.2222.SR', symbol: '2222.SR', assetClass: AssetClass.stock, nameKey: '2222.SR');
    // Wed 18 March 2026, noon in Riyadh, inside the Eid al-Fitr break.
    final now = DateTime.utc(2026, 3, 18, 9);

    testWidgets('the status line says "May be closed (holiday)" in every language, not "Closed"', (tester) async {
      for (final (locale, text) in [
        ('en', 'May be closed (holiday)'),
        ('ar', 'قد يكون مغلقًا (إجازة)'),
        ('es', 'Puede estar cerrado (festivo)'),
        ('fr', 'Peut être fermé (jour férié)'),
      ]) {
        await tester.pumpWidget(MaterialApp(
          locale: Locale(locale),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(body: SizedBox(width: 300, child: MarketStatusLine(instrument: aramco, now: now))),
        ));
        expect(find.byKey(const ValueKey('market:maybe')), findsOneWidget, reason: locale);
        expect(find.text(text), findsOneWidget, reason: locale);
        expect(tester.takeException(), isNull);
      }
      expect(MarketClosedMark.closed(aramco, now), isFalse, reason: 'not a firm closure');
      expect(MarketClosedMark.mayBeClosed(aramco, now), isTrue);
    });

    testWidgets('a feed session that says open does not turn it into open; a trade does', (tester) async {
      final session = (DateTime.utc(2026, 3, 18, 7), DateTime.utc(2026, 3, 18, 12));
      expect(MarketStatusLine.statusFor(aramco, now, session)?.mayBeHoliday, isTrue);
      final traded = DateTime.utc(2026, 3, 18, 8, 45);
      expect(MarketStatusLine.statusFor(aramco, now, session, lastTraded: traded)?.open, isTrue);
      expect(MarketClosedMark.mayBeClosed(aramco, now, lastTraded: traded), isFalse);
    });

    testWidgets('the price row shows the moon, with the words when they fit', (tester) async {
      await tester.pumpWidget(_app(const SizedBox(
        width: 700,
        child: InstrumentDetailLine(text: '2222.SR · SAR', closed: false, mayBeClosed: true, style: TextStyle(fontSize: 12)),
      )));
      expect(find.byKey(const ValueKey('marketClosed')), findsOneWidget);
      expect(tester.widget<RichText>(find.byType(RichText).first).text.toPlainText(), contains('May be closed (holiday)'));
    });
  });
}
