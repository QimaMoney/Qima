import 'package:flutter_bloc/flutter_bloc.dart';

import '../services/inflation_repository.dart';
import 'guarded_emit.dart';
import 'inflation_state.dart';

/// The price series of the country chosen in Settings. It asks the
/// [InflationRepository] only once something wants to show it ([ensure]),
/// so a person who never opens inflation never makes a request; after that
/// it follows the chosen country ([select]).
class InflationCubit extends Cubit<InflationState> with GuardedEmit<InflationState> {
  final InflationRepository _repository;
  final DateTime Function() _now;

  /// Something has asked for the figures, so a change of country fetches
  /// the new country's at once.
  bool _wanted = false;

  InflationCubit({required InflationRepository repository, String? country, DateTime Function()? now})
      : _repository = repository,
        _now = now ?? DateTime.now,
        super(InflationState(country: country));

  /// The country now chosen in Settings (null: none). Figures of the
  /// country before are dropped, never shown under the new one's name.
  void select(String? country) {
    if (country == state.country) return;
    emit(InflationState(country: country));
    if (_wanted) _load(refresh: false);
  }

  /// Loads the figures if no one has yet, or if the last try got nothing.
  /// Safe to call on every build of a screen that shows them.
  Future<void> ensure() async {
    _wanted = true;
    if (state.status == InflationStatus.idle || state.status == InflationStatus.failed) await _load(refresh: false);
  }

  /// Asks both sources again now, for the pull to refresh.
  Future<void> refresh() {
    _wanted = true;
    return _load(refresh: true);
  }

  Future<void> _load({required bool refresh}) async {
    final country = state.country;
    if (country == null) return;
    emit(state.copyWith(status: InflationStatus.loading));
    final started = _now();
    final series = await _repository.series(country, refresh: refresh);
    // The person chose another country meanwhile: this answer is not theirs.
    if (state.country != country) return;
    // The repository never throws for a source that is down: it returns what
    // it has. An answer older than the ask means the sources did not give a
    // new one: a refresh that is not newer than its start, or a copy past
    // the age at which a plain call would have asked again.
    final answered = refresh ? !series.fetchedAt.isBefore(started) : started.difference(series.fetchedAt) < InflationRepository.maxAge;
    if (series.isEmpty && !answered) {
      emit(InflationState(country: country, status: InflationStatus.failed));
    } else {
      emit(InflationState(country: country, series: series, status: InflationStatus.ready, offline: !answered));
    }
  }
}
