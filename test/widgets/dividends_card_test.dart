import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:qima/l10n/app_localizations.dart';
import 'package:qima/models/instrument_facts.dart';
import 'package:qima/widgets/dividends_card.dart';
import 'package:qima/widgets/key_stats_grid.dart';

Widget _app(Widget child, {Locale locale = const Locale('en')}) => MaterialApp(
      locale: locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(body: SingleChildScrollView(child: SizedBox(width: 360, child: child))),
    );

InstrumentFacts _facts({double? price = 100, List<Dividend> dividends = const []}) => InstrumentFacts(
      currency: 'SAR',
      fetchedAt: DateTime.utc(2026, 11, 25),
      price: price,
      dividends: dividends,
    );

void main() {
  final now = DateTime.utc(2026, 11, 25, 12);
  final dividends = [
    Dividend(date: DateTime.utc(2025, 3, 1), amount: 0.9),
    Dividend(date: DateTime.utc(2025, 12, 1), amount: 1.0),
    Dividend(date: DateTime.utc(2026, 6, 1), amount: 1.5),
    Dividend(date: DateTime.utc(2026, 12, 20), amount: 2.0),
  ];

  test('a dividend dated after today is not counted as paid', () {
    final facts = _facts(dividends: dividends);
    expect(facts.paidDividends(now).map((d) => d.amount), [1.5, 1.0, 0.9]);
    // The year to Nov 25, 2026: the 1.0 and the 1.5, not the 0.9 of March 2025.
    expect(facts.trailingDividends(now), closeTo(2.5, 1e-9));
    expect(facts.yieldOn(now), closeTo(0.025, 1e-9));
  });

  test('no price or no recent dividend gives no yield', () {
    expect(_facts(price: null, dividends: dividends).yieldOn(now), isNull);
    expect(_facts(dividends: [dividends.first]).yieldOn(now), isNull);
    expect(DividendsCard.hasData(_facts(), now), isFalse);
    expect(DividendsCard.hasData(_facts(dividends: [dividends.last]), now), isFalse);
  });

  testWidgets('the card shows the year, the yield, the last payment and the list', (tester) async {
    await tester.pumpWidget(_app(DividendsCard(facts: _facts(dividends: dividends), now: now, money: (v) => 'SAR ${v.toStringAsFixed(2)}')));
    expect(find.text('Dividends'), findsOneWidget);
    expect(find.text('SAR 2.50'), findsOneWidget);
    expect(find.text('2.50%'), findsOneWidget);
    expect(find.text('Jun 1, 2026'), findsNWidgets(2), reason: 'the last payment and its row in the list');
    expect(find.text('SAR 1.50'), findsNWidgets(2));
    expect(find.text('Mar 1, 2025'), findsOneWidget);
    expect(find.text('Dec 20, 2026'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('the card fits in Arabic and a narrow window', (tester) async {
    tester.view.physicalSize = const Size(320, 700);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(_app(
      DividendsCard(facts: _facts(dividends: dividends), now: now, money: (v) => 'SAR ${v.toStringAsFixed(2)}'),
      locale: const Locale('ar'),
    ));
    expect(find.text('التوزيعات'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('the 52-week bar puts the low at the start of the line in both directions', (tester) async {
    Future<(double, double)> dotAndLow(Locale locale) async {
      await tester.pumpWidget(_app(
        KeyStatsGrid(
          windowed: const [],
          changePercent: null,
          changeIsUp: null,
          currencyCode: 'USD',
          yearSpan: const PriceSpan(low: 80, high: 120, current: 85),
        ),
        locale: locale,
      ));
      final low = tester.getCenter(find.textContaining('80.00'));
      final high = tester.getCenter(find.textContaining('120.00'));
      expect(locale.languageCode == 'ar' ? low.dx > high.dx : low.dx < high.dx, isTrue);
      final dot = tester.getCenter(find.byWidgetPredicate((w) => w is Container && w.decoration is BoxDecoration && (w.decoration as BoxDecoration).shape == BoxShape.circle));
      return (dot.dx, low.dx);
    }

    final (enDot, enLow) = await dotAndLow(const Locale('en'));
    final (arDot, arLow) = await dotAndLow(const Locale('ar'));
    expect(enDot < 180, isTrue, reason: 'a price near the low sits on the low side');
    expect(arDot > 180, isTrue);
    expect(enLow < 180 && arLow > 180, isTrue);
  });

  test('a per-share amount shows two to four fraction digits, never a price\'s six', () {
    expect(DividendsCard.decimalsFor(0.27), 2);
    expect(DividendsCard.decimalsFor(1.07), 2);
    expect(DividendsCard.decimalsFor(1), 2);
    expect(DividendsCard.decimalsFor(0.265), 3);
    expect(DividendsCard.decimalsFor(0.2625), 4);
    expect(DividendsCard.decimalsFor(0.26251), 4);
    expect(DividendsCard.decimalsFor(0.1), 2);
  });
}
