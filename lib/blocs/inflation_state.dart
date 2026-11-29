import 'package:equatable/equatable.dart';

import '../models/inflation.dart';

/// Where the price series for the chosen country stands.
enum InflationStatus {
  /// Nothing has asked for it yet, so nothing was downloaded.
  idle,

  /// Asked for and on its way. [InflationState.series] may still hold the
  /// saved copy, shown meanwhile.
  loading,

  /// [InflationState.series] holds what is known. It may be empty (neither
  /// source has figures for the country) and may be a saved copy
  /// ([InflationState.offline]).
  ready,

  /// Neither source answered and nothing is saved: there is nothing to show.
  failed,
}

/// The inflation figures of the country chosen in Settings (see
/// `SettingsState.inflationCountryCode`), kept for the Inflation screen, the
/// Home card and the real-terms chart.
class InflationState extends Equatable {
  /// ISO 3166-1 alpha-3, or null when the base currency has no country and
  /// none was picked.
  final String? country;
  final InflationSeries? series;
  final InflationStatus status;

  /// The figures shown are a saved copy: a source could not be reached or
  /// read when they were last asked for. Their date is `series.fetchedAt`.
  final bool offline;

  const InflationState({this.country, this.series, this.status = InflationStatus.idle, this.offline = false});

  InflationState copyWith({
    String? country,
    InflationSeries? series,
    InflationStatus? status,
    bool? offline,
    bool clearSeries = false,
  }) =>
      InflationState(
        country: country ?? this.country,
        series: clearSeries ? null : series ?? this.series,
        status: status ?? this.status,
        offline: offline ?? this.offline,
      );

  /// A series with figures in it.
  bool get hasFigures => series != null && !series!.isEmpty;

  @override
  List<Object?> get props => [country, series, status, offline];
}
