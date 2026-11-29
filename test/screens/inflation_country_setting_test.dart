import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:qima/blocs/app_blocs.dart';
import 'package:qima/l10n/app_localizations.dart';
import 'package:qima/screens/inflation_country_picker.dart';
import 'package:qima/screens/settings_screen.dart';
import 'package:qima/services/preferences.dart';
import 'package:qima/theme/app_theme.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers/app_blocs.dart';
import '../helpers/money_provider.dart';

void main() {
  Future<AppBlocs> blocsFor(String currency) async {
    SharedPreferences.setMockInitialValues({});
    final blocs = AppBlocs();
    await blocs.settings.load(await Preferences.create());
    blocs.seed(initialized: true, baseCurrency: currency);
    return blocs;
  }

  Widget harness(AppBlocs blocs, Widget home, {Locale locale = const Locale('en')}) => MultiBlocProvider(
        providers: [...blocs.providers, testMoneyProvider(blocs)],
        child: MaterialApp(
          locale: locale,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          theme: buildTheme(Brightness.dark),
          home: home,
        ),
      );

  Future<void> showRow(WidgetTester tester) async {
    await tester.scrollUntilVisible(find.byKey(const ValueKey('settingsInflationCountry')), 300);
    await tester.pumpAndSettle();
  }

  Future<void> openRow(WidgetTester tester) async {
    await showRow(tester);
    await tester.tap(find.byKey(const ValueKey('settingsInflationCountry')));
    await tester.pumpAndSettle();
  }

  testWidgets('Settings shows the base currency\'s country until another is picked', (tester) async {
    tester.view.physicalSize = const Size(400, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final blocs = await blocsFor('EGP');
    await tester.pumpWidget(harness(blocs, const SettingsScreen()));
    await tester.pumpAndSettle();
    await showRow(tester);

    expect(find.descendant(of: find.byKey(const ValueKey('settingsInflationCountry')), matching: find.text('Egypt')), findsOneWidget);

    await openRow(tester);
    expect(find.byType(InflationCountryPicker), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('inflationCountry.DEU')));
    await tester.pumpAndSettle();

    expect(blocs.settings.state.inflationCountry, 'DEU');
    expect(blocs.settings.preferences.local.getString('inflationCountry'), 'DEU');
    expect(find.descendant(of: find.byKey(const ValueKey('settingsInflationCountry')), matching: find.text('Germany')), findsOneWidget);
  });

  testWidgets('the first picker row goes back to following the base currency', (tester) async {
    tester.view.physicalSize = const Size(400, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final blocs = await blocsFor('SAR');
    await blocs.settings.setInflationCountry('DEU');
    await tester.pumpWidget(harness(blocs, const SettingsScreen()));
    await tester.pumpAndSettle();

    await openRow(tester);
    expect(find.text('Follows your base currency · Saudi Arabia'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('inflationCountry.followBase')));
    await tester.pumpAndSettle();

    expect(blocs.settings.state.inflationCountry, isNull);
    expect(find.descendant(of: find.byKey(const ValueKey('settingsInflationCountry')), matching: find.text('Saudi Arabia')), findsOneWidget);
  });

  testWidgets('a base currency with no country asks for a pick instead of guessing', (tester) async {
    tester.view.physicalSize = const Size(400, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final blocs = await blocsFor('XOF');
    final l10n = await AppLocalizations.delegate.load(const Locale('en'));
    await tester.pumpWidget(harness(blocs, const SettingsScreen()));
    await tester.pumpAndSettle();
    await showRow(tester);

    expect(find.descendant(of: find.byKey(const ValueKey('settingsInflationCountry')), matching: find.text(l10n.inflationCountryNotChosen)), findsOneWidget);
    await openRow(tester);
    expect(find.text(l10n.inflationCountryNoneForBase), findsOneWidget);
  });

  testWidgets('the picker searches in the app language, and reads right to left in Arabic', (tester) async {
    final blocs = await blocsFor('EGP');
    await tester.pumpWidget(harness(blocs, const InflationCountryPicker(selected: null, baseCurrency: 'EGP'), locale: const Locale('ar')));
    await tester.pumpAndSettle();

    expect(Directionality.of(tester.element(find.byType(InflationCountryPicker))), TextDirection.rtl);
    await tester.enterText(find.byType(TextField), 'ألمانيا');
    await tester.pump();
    expect(find.byKey(const ValueKey('inflationCountry.DEU')), findsOneWidget);
    expect(find.byKey(const ValueKey('inflationCountry.EGY')), findsNothing);
  });
}
