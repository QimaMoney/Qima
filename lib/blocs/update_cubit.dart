import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../services/app_update_service.dart';
import 'guarded_emit.dart';

/// The App Store version newer than the running one, or null when there is
/// none to offer.
class UpdateCubit extends Cubit<AppUpdate?> with GuardedEmit<AppUpdate?> {
  final AppUpdateService service;

  /// The running app's bundle id and version; read from the platform when
  /// not given.
  final Future<({String bundleId, String version})> Function() _identity;

  UpdateCubit({required this.service, Future<({String bundleId, String version})> Function()? identity})
      : _identity = identity ?? _platformIdentity,
        super(null);

  static Future<({String bundleId, String version})> _platformIdentity() async {
    final info = await PackageInfo.fromPlatform();
    return (bundleId: info.packageName, version: info.version);
  }

  /// Checks (at most once a day) and shows the card when there is a newer
  /// version. Never throws.
  Future<void> check() async {
    try {
      final me = await _identity();
      emit(await service.available(bundleId: me.bundleId, runningVersion: me.version));
    } catch (_) {
      // Nothing to offer is the quiet answer to any failure.
    }
  }

  /// Hides the card for this version; a later version shows it again.
  Future<void> dismiss() async {
    final update = state;
    if (update == null) return;
    emit(null);
    await service.dismiss(update);
  }
}
