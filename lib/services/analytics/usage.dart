import 'dart:async';
import 'dart:io' show Platform;

import 'package:flutter/foundation.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'statboard.dart';

/// Anonymous usage figures and error reports, sent to StatBoard.
///
/// What is sent says which parts of Qima are used and where it breaks:
/// screen names, a fixed list of actions (see the `track` calls in the
/// cubits), and the type and stack trace of an error. Nothing the person
/// entered or imported is ever sent: no amounts, balances, names, notes,
/// tickers held, messages or files. Nobody is identified; a device carries a
/// random id that [setEnabled] forgets when sharing is switched off.
///
/// On unless switched off in Settings (see [Preferences.shareUsage]).
abstract final class Usage {
  static const String _host = 'https://app.statboard.app';

  /// A write-only key: it can send events and nothing else, so it ships in
  /// the app.
  static const String _writeKey = String.fromEnvironment('STATBOARD_KEY', defaultValue: 'pk_m29vLxRhzAnDE1aW5MJ09RTE');

  /// The device preference behind the Settings switch. Local, never synced.
  static const String preferenceKey = 'shareUsage';

  static bool _handlersInstalled = false;

  /// Start-up: begins sending unless the person switched it off. Never runs
  /// under `flutter test`.
  static Future<void> start() async {
    if (_underTest) return;
    try {
      final prefs = await SharedPreferences.getInstance();
      if (prefs.getBool(preferenceKey) ?? true) await _begin();
    } catch (error) {
      // Usage figures never get in the way of the app starting.
      debugPrint('Usage sharing did not start: $error');
    }
  }

  /// The Settings switch. Off stops sending at once, drops what was waiting
  /// to be sent and forgets this device's random id.
  static Future<void> setEnabled(bool on) async {
    if (_underTest) return;
    if (on) {
      await _begin();
    } else {
      await StatBoard.shutdown();
    }
  }

  static void track(String name, [Map<String, Object?> properties = const {}]) => StatBoard.track(name, properties);

  static void screen(String name) => StatBoard.screen(name);

  static Future<void> _begin() async {
    final info = await PackageInfo.fromPlatform();
    StatBoard.redactMessages = true;
    await StatBoard.init(host: _host, writeKey: _writeKey, appVersion: info.version);
    if (!_handlersInstalled) {
      _handlersInstalled = true;
      StatBoard.captureErrors();
    }
  }

  static bool get _underTest => !kIsWeb && Platform.environment.containsKey('FLUTTER_TEST');
}
