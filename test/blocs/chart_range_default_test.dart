import 'package:flutter_test/flutter_test.dart';
import 'package:qima/blocs/app_blocs.dart';
import 'package:qima/models/chart_range.dart';
import 'package:qima/services/preferences.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('the default chart range', () {
    test('a new install opens charts on one day, on an asset and on Home', () async {
      SharedPreferences.setMockInitialValues({});
      final blocs = AppBlocs();
      await blocs.settings.load(await Preferences.create());
      expect(blocs.settings.state.preferredChartRange, ChartRange.day1);
      expect(blocs.settings.state.preferredPortfolioRange, ChartRange.day1);
    });

    test('Home follows the default in Settings, the moment it changes and after a restart', () async {
      SharedPreferences.setMockInitialValues({});
      final blocs = AppBlocs();
      await blocs.settings.load(await Preferences.create());
      await blocs.settings.setPreferredChartRange(ChartRange.month3);
      expect(blocs.settings.state.preferredPortfolioRange, ChartRange.month3);
      await blocs.settings.setPreferredChartRange(ChartRange.ytd);
      expect(blocs.settings.state.preferredPortfolioRange, ChartRange.year1);

      final again = AppBlocs();
      await again.settings.load(await Preferences.create());
      expect(again.settings.state.preferredChartRange, ChartRange.ytd);
      expect(again.settings.state.preferredPortfolioRange, ChartRange.year1);
    });

    test('a range picked on Home holds until the app is closed, and never changes the default', () async {
      SharedPreferences.setMockInitialValues({});
      final blocs = AppBlocs();
      await blocs.settings.load(await Preferences.create());
      await blocs.settings.setPreferredPortfolioRange(ChartRange.all);
      expect(blocs.settings.state.preferredPortfolioRange, ChartRange.all);
      expect(blocs.settings.state.preferredChartRange, ChartRange.day1);

      final again = AppBlocs();
      await again.settings.load(await Preferences.create());
      expect(again.settings.state.preferredPortfolioRange, ChartRange.day1);
    });

    test('a range Home remembered under an earlier build no longer overrides the default', () async {
      SharedPreferences.setMockInitialValues({'preferredPortfolioRange': 'all'});
      final blocs = AppBlocs();
      await blocs.settings.load(await Preferences.create());
      expect(blocs.settings.state.preferredPortfolioRange, ChartRange.day1);
    });
  });

  group('the inflation country', () {
    Future<AppBlocs> started() async {
      final blocs = AppBlocs();
      await blocs.settings.load(await Preferences.create());
      return blocs;
    }

    test('defaults to the base currency\'s country and follows it when that changes', () async {
      SharedPreferences.setMockInitialValues({});
      final blocs = await started();
      await blocs.settings.setBaseCurrency('EGP');
      expect(blocs.settings.state.inflationCountry, isNull);
      expect(blocs.settings.state.inflationCountryCode, 'EGY');
      await blocs.settings.setBaseCurrency('SAR');
      expect(blocs.settings.state.inflationCountryCode, 'SAU');
    });

    test('a pick survives a restart and no longer follows the base currency', () async {
      SharedPreferences.setMockInitialValues({});
      final blocs = await started();
      await blocs.settings.setBaseCurrency('EGP');
      await blocs.settings.setInflationCountry('DEU');
      await blocs.settings.setBaseCurrency('SAR');
      expect(blocs.settings.state.inflationCountryCode, 'DEU');

      final again = await started();
      expect(again.settings.state.inflationCountry, 'DEU');
      expect(again.settings.state.inflationCountryCode, 'DEU');
    });

    test('going back to the default is remembered too', () async {
      SharedPreferences.setMockInitialValues({});
      final blocs = await started();
      await blocs.settings.setBaseCurrency('EGP');
      await blocs.settings.setInflationCountry('DEU');
      await blocs.settings.setInflationCountry(null);
      expect(blocs.settings.state.inflationCountryCode, 'EGY');

      final again = await started();
      expect(again.settings.state.inflationCountry, isNull);
    });
  });
}
