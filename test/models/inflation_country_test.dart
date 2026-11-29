import 'package:flutter_test/flutter_test.dart';
import 'package:qima/models/inflation_country.dart';
import 'package:qima/services/inflation_provider.dart';

void main() {
  group('the countries on offer', () {
    test('every code is one the data layer accepts, and none repeats', () {
      final codes = [for (final c in InflationCountries.all) c.code];
      expect(codes.toSet().length, codes.length);
      for (final code in codes) {
        expect(inflationCountryCode(code), code);
      }
    });

    test('every country is named in all four languages', () {
      for (final c in InflationCountries.all) {
        for (final language in ['en', 'ar', 'es', 'fr']) {
          expect(c.names[language], isNotNull, reason: '${c.code} has no $language name');
          expect(c.names[language], isNotEmpty);
        }
      }
    });

    test('a currency belongs to at most one country', () {
      final currencies = [for (final c in InflationCountries.all) if (c.currency != null) c.currency!];
      expect(currencies.toSet().length, currencies.length);
    });

    test('a name falls back to English for a language it does not have', () {
      expect(InflationCountries.byCode('EGY')!.name('de'), 'Egypt');
      expect(InflationCountries.byCode('EGY')!.name('ar'), 'مصر');
    });
  });

  group('the country of a base currency', () {
    test('the currency of a single country points to it', () {
      const expected = {
        'EGP': 'EGY',
        'SAR': 'SAU',
        'USD': 'USA',
        'AED': 'ARE',
        'GBP': 'GBR',
        'TRY': 'TUR',
        'INR': 'IND',
      };
      expected.forEach((currency, country) {
        expect(InflationCountries.forCurrency(currency)?.code, country, reason: currency);
      });
    });

    test('the euro points to the euro area, not to one member', () {
      expect(InflationCountries.forCurrency('EUR')?.code, 'EMU');
    });

    test('a currency with no home country points nowhere, and nothing is guessed', () {
      expect(InflationCountries.forCurrency('XOF'), isNull);
      expect(InflationCountries.forCurrency('XCD'), isNull);
      expect(InflationCountries.forCurrency('BTC'), isNull);
    });

    test('case and spaces do not matter', () {
      expect(InflationCountries.forCurrency(' egp ')?.code, 'EGY');
      expect(InflationCountries.byCode('sau')?.code, 'SAU');
    });
  });

  group('the country shown', () {
    test('the person\'s own pick wins over the base currency', () {
      expect(InflationCountries.effective(chosen: 'DEU', baseCurrency: 'EGP')?.code, 'DEU');
    });

    test('with no pick it follows the base currency', () {
      expect(InflationCountries.effective(chosen: null, baseCurrency: 'SAR')?.code, 'SAU');
    });

    test('a pick the list no longer serves falls back to the base currency', () {
      expect(InflationCountries.effective(chosen: 'ZZZ', baseCurrency: 'EGP')?.code, 'EGY');
    });

    test('with neither, there is no country', () {
      expect(InflationCountries.effective(chosen: null, baseCurrency: 'XOF'), isNull);
    });
  });
}
