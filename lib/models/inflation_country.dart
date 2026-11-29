import 'package:equatable/equatable.dart';

/// A country (or the euro area) the inflation screen can show prices for.
///
/// [code] is the ISO 3166-1 alpha-3 code both data sources take; the euro
/// area, which has no country code, uses the World Bank's own `EMU`. Every
/// entry was checked against the live IMF and World Bank feeds: each has at
/// least yearly rates, and all but `EMU` have the IMF's monthly or quarterly
/// index as well (the IMF publishes no euro-area aggregate).
class InflationCountry extends Equatable {
  final String code;

  /// The ISO 4217 currency this country's prices are in, when it is the one
  /// currency's home (see [InflationCountries.forCurrency]); null for the
  /// members of a currency union beyond the aggregate itself.
  final String? currency;

  /// Names by language code; English is the fallback.
  final Map<String, String> names;

  const InflationCountry(this.code, this.currency, this.names);

  String name(String languageCode) => names[languageCode] ?? names['en']!;

  @override
  List<Object?> get props => [code];
}

/// The countries the inflation screen offers, and which one a base currency
/// points to.
class InflationCountries {
  InflationCountries._();

  static InflationCountry? byCode(String? code) {
    if (code == null) return null;
    final upper = code.trim().toUpperCase();
    for (final country in all) {
      if (country.code == upper) return country;
    }
    return null;
  }

  /// The country whose inflation goes with a base currency: the currency's
  /// home country, and for the euro the euro area as a whole (`EMU`: the
  /// World Bank's yearly rates only, because the IMF has no euro-area
  /// series). Null for a currency with no single home (CFA francs, the East
  /// Caribbean dollar, crypto): nothing is guessed, and the person picks.
  static InflationCountry? forCurrency(String currency) {
    final upper = currency.trim().toUpperCase();
    for (final country in all) {
      if (country.currency == upper) return country;
    }
    return null;
  }

  /// The country shown: the person's own choice when they made one and it
  /// is still served, else the base currency's.
  static InflationCountry? effective({required String? chosen, required String baseCurrency}) =>
      byCode(chosen) ?? forCurrency(baseCurrency);

  /// In picker order: the Arab world first (the app's home), then the rest
  /// by region.
  static const List<InflationCountry> all = [
    InflationCountry('EGY', 'EGP', {'en': 'Egypt', 'ar': 'مصر', 'es': 'Egipto', 'fr': 'Égypte'}),
    InflationCountry('SAU', 'SAR', {'en': 'Saudi Arabia', 'ar': 'السعودية', 'es': 'Arabia Saudita', 'fr': 'Arabie saoudite'}),
    InflationCountry('ARE', 'AED', {'en': 'United Arab Emirates', 'ar': 'الإمارات العربية المتحدة', 'es': 'Emiratos Árabes Unidos', 'fr': 'Émirats arabes unis'}),
    InflationCountry('KWT', 'KWD', {'en': 'Kuwait', 'ar': 'الكويت', 'es': 'Kuwait', 'fr': 'Koweït'}),
    InflationCountry('QAT', 'QAR', {'en': 'Qatar', 'ar': 'قطر', 'es': 'Catar', 'fr': 'Qatar'}),
    InflationCountry('BHR', 'BHD', {'en': 'Bahrain', 'ar': 'البحرين', 'es': 'Baréin', 'fr': 'Bahreïn'}),
    InflationCountry('OMN', 'OMR', {'en': 'Oman', 'ar': 'عُمان', 'es': 'Omán', 'fr': 'Oman'}),
    InflationCountry('JOR', 'JOD', {'en': 'Jordan', 'ar': 'الأردن', 'es': 'Jordania', 'fr': 'Jordanie'}),
    InflationCountry('LBN', 'LBP', {'en': 'Lebanon', 'ar': 'لبنان', 'es': 'Líbano', 'fr': 'Liban'}),
    InflationCountry('MAR', 'MAD', {'en': 'Morocco', 'ar': 'المغرب', 'es': 'Marruecos', 'fr': 'Maroc'}),
    InflationCountry('TUN', 'TND', {'en': 'Tunisia', 'ar': 'تونس', 'es': 'Túnez', 'fr': 'Tunisie'}),
    InflationCountry('DZA', 'DZD', {'en': 'Algeria', 'ar': 'الجزائر', 'es': 'Argelia', 'fr': 'Algérie'}),
    InflationCountry('IRQ', 'IQD', {'en': 'Iraq', 'ar': 'العراق', 'es': 'Irak', 'fr': 'Irak'}),
    InflationCountry('LBY', 'LYD', {'en': 'Libya', 'ar': 'ليبيا', 'es': 'Libia', 'fr': 'Libye'}),
    InflationCountry('USA', 'USD', {'en': 'United States', 'ar': 'الولايات المتحدة', 'es': 'Estados Unidos', 'fr': 'États-Unis'}),
    InflationCountry('EMU', 'EUR', {'en': 'Euro area', 'ar': 'منطقة اليورو', 'es': 'Zona del euro', 'fr': 'Zone euro'}),
    InflationCountry('DEU', null, {'en': 'Germany', 'ar': 'ألمانيا', 'es': 'Alemania', 'fr': 'Allemagne'}),
    InflationCountry('FRA', null, {'en': 'France', 'ar': 'فرنسا', 'es': 'Francia', 'fr': 'France'}),
    InflationCountry('ITA', null, {'en': 'Italy', 'ar': 'إيطاليا', 'es': 'Italia', 'fr': 'Italie'}),
    InflationCountry('ESP', null, {'en': 'Spain', 'ar': 'إسبانيا', 'es': 'España', 'fr': 'Espagne'}),
    InflationCountry('NLD', null, {'en': 'Netherlands', 'ar': 'هولندا', 'es': 'Países Bajos', 'fr': 'Pays-Bas'}),
    InflationCountry('GBR', 'GBP', {'en': 'United Kingdom', 'ar': 'المملكة المتحدة', 'es': 'Reino Unido', 'fr': 'Royaume-Uni'}),
    InflationCountry('CHE', 'CHF', {'en': 'Switzerland', 'ar': 'سويسرا', 'es': 'Suiza', 'fr': 'Suisse'}),
    InflationCountry('SWE', 'SEK', {'en': 'Sweden', 'ar': 'السويد', 'es': 'Suecia', 'fr': 'Suède'}),
    InflationCountry('NOR', 'NOK', {'en': 'Norway', 'ar': 'النرويج', 'es': 'Noruega', 'fr': 'Norvège'}),
    InflationCountry('DNK', 'DKK', {'en': 'Denmark', 'ar': 'الدنمارك', 'es': 'Dinamarca', 'fr': 'Danemark'}),
    InflationCountry('POL', 'PLN', {'en': 'Poland', 'ar': 'بولندا', 'es': 'Polonia', 'fr': 'Pologne'}),
    InflationCountry('CZE', 'CZK', {'en': 'Czechia', 'ar': 'التشيك', 'es': 'Chequia', 'fr': 'Tchéquie'}),
    InflationCountry('HUN', 'HUF', {'en': 'Hungary', 'ar': 'المجر', 'es': 'Hungría', 'fr': 'Hongrie'}),
    InflationCountry('ROU', 'RON', {'en': 'Romania', 'ar': 'رومانيا', 'es': 'Rumanía', 'fr': 'Roumanie'}),
    InflationCountry('TUR', 'TRY', {'en': 'Türkiye', 'ar': 'تركيا', 'es': 'Turquía', 'fr': 'Turquie'}),
    InflationCountry('RUS', 'RUB', {'en': 'Russia', 'ar': 'روسيا', 'es': 'Rusia', 'fr': 'Russie'}),
    InflationCountry('UKR', 'UAH', {'en': 'Ukraine', 'ar': 'أوكرانيا', 'es': 'Ucrania', 'fr': 'Ukraine'}),
    InflationCountry('ISR', 'ILS', {'en': 'Israel', 'ar': 'إسرائيل', 'es': 'Israel', 'fr': 'Israël'}),
    InflationCountry('IRN', 'IRR', {'en': 'Iran', 'ar': 'إيران', 'es': 'Irán', 'fr': 'Iran'}),
    InflationCountry('JPN', 'JPY', {'en': 'Japan', 'ar': 'اليابان', 'es': 'Japón', 'fr': 'Japon'}),
    InflationCountry('CHN', 'CNY', {'en': 'China', 'ar': 'الصين', 'es': 'China', 'fr': 'Chine'}),
    InflationCountry('HKG', 'HKD', {'en': 'Hong Kong', 'ar': 'هونغ كونغ', 'es': 'Hong Kong', 'fr': 'Hong Kong'}),
    InflationCountry('KOR', 'KRW', {'en': 'South Korea', 'ar': 'كوريا الجنوبية', 'es': 'Corea del Sur', 'fr': 'Corée du Sud'}),
    InflationCountry('IND', 'INR', {'en': 'India', 'ar': 'الهند', 'es': 'India', 'fr': 'Inde'}),
    InflationCountry('PAK', 'PKR', {'en': 'Pakistan', 'ar': 'باكستان', 'es': 'Pakistán', 'fr': 'Pakistan'}),
    InflationCountry('BGD', 'BDT', {'en': 'Bangladesh', 'ar': 'بنغلاديش', 'es': 'Bangladés', 'fr': 'Bangladesh'}),
    InflationCountry('IDN', 'IDR', {'en': 'Indonesia', 'ar': 'إندونيسيا', 'es': 'Indonesia', 'fr': 'Indonésie'}),
    InflationCountry('MYS', 'MYR', {'en': 'Malaysia', 'ar': 'ماليزيا', 'es': 'Malasia', 'fr': 'Malaisie'}),
    InflationCountry('SGP', 'SGD', {'en': 'Singapore', 'ar': 'سنغافورة', 'es': 'Singapur', 'fr': 'Singapour'}),
    InflationCountry('THA', 'THB', {'en': 'Thailand', 'ar': 'تايلاند', 'es': 'Tailandia', 'fr': 'Thaïlande'}),
    InflationCountry('VNM', 'VND', {'en': 'Vietnam', 'ar': 'فيتنام', 'es': 'Vietnam', 'fr': 'Viêt Nam'}),
    InflationCountry('PHL', 'PHP', {'en': 'Philippines', 'ar': 'الفلبين', 'es': 'Filipinas', 'fr': 'Philippines'}),
    InflationCountry('CAN', 'CAD', {'en': 'Canada', 'ar': 'كندا', 'es': 'Canadá', 'fr': 'Canada'}),
    InflationCountry('AUS', 'AUD', {'en': 'Australia', 'ar': 'أستراليا', 'es': 'Australia', 'fr': 'Australie'}),
    InflationCountry('NZL', 'NZD', {'en': 'New Zealand', 'ar': 'نيوزيلندا', 'es': 'Nueva Zelanda', 'fr': 'Nouvelle-Zélande'}),
    InflationCountry('MEX', 'MXN', {'en': 'Mexico', 'ar': 'المكسيك', 'es': 'México', 'fr': 'Mexique'}),
    InflationCountry('BRA', 'BRL', {'en': 'Brazil', 'ar': 'البرازيل', 'es': 'Brasil', 'fr': 'Brésil'}),
    InflationCountry('ARG', 'ARS', {'en': 'Argentina', 'ar': 'الأرجنتين', 'es': 'Argentina', 'fr': 'Argentine'}),
    InflationCountry('CHL', 'CLP', {'en': 'Chile', 'ar': 'تشيلي', 'es': 'Chile', 'fr': 'Chili'}),
    InflationCountry('COL', 'COP', {'en': 'Colombia', 'ar': 'كولومبيا', 'es': 'Colombia', 'fr': 'Colombie'}),
    InflationCountry('PER', 'PEN', {'en': 'Peru', 'ar': 'بيرو', 'es': 'Perú', 'fr': 'Pérou'}),
    InflationCountry('ZAF', 'ZAR', {'en': 'South Africa', 'ar': 'جنوب أفريقيا', 'es': 'Sudáfrica', 'fr': 'Afrique du Sud'}),
    InflationCountry('NGA', 'NGN', {'en': 'Nigeria', 'ar': 'نيجيريا', 'es': 'Nigeria', 'fr': 'Nigéria'}),
    InflationCountry('KEN', 'KES', {'en': 'Kenya', 'ar': 'كينيا', 'es': 'Kenia', 'fr': 'Kenya'}),
    InflationCountry('GHA', 'GHS', {'en': 'Ghana', 'ar': 'غانا', 'es': 'Ghana', 'fr': 'Ghana'}),
    InflationCountry('ETH', 'ETB', {'en': 'Ethiopia', 'ar': 'إثيوبيا', 'es': 'Etiopía', 'fr': 'Éthiopie'}),
  ];
}
