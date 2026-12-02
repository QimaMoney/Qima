// StatBoard for Flutter (iOS / Android / web).
//
// Vendored from https://app.statboard.app/sdk/statboard.dart. Local changes,
// to carry over when this file is updated:
//   - `redactMessages`: errors are sent as their type and stack trace only.
//   - `shutdown()`: stops sending and forgets the anonymous id and the queue.
//   - Desktop builds report their operating system and the `desktop` device.
//
// Dependencies (pubspec.yaml):
//   http: ^1.2.0
//   shared_preferences: ^2.2.0
//
// Setup (main.dart):
//   await StatBoard.init(host: 'https://analytics.example.com', writeKey: 'pk_...', appVersion: '2.4.0');
//   MaterialApp(navigatorObservers: [StatBoardNavigatorObserver()], ...)
//
// Usage:
//   StatBoard.track('order_completed', {'value': 120, 'currency': 'EGP'});
//   StatBoard.identify(user.id);   // after sign-in
//   StatBoard.reset();             // after sign-out
//   StatBoard.screen('Checkout');  // manual screen view, if you don't use the observer
//
// Errors and logs:
//   StatBoard.captureErrors();                         // uncaught Flutter and platform errors (call after init)
//   StatBoard.captureException(error, stackTrace);     // a caught error
//   StatBoard.log('warn', 'Payment retry', {'attempt': 2});
import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class StatBoard with WidgetsBindingObserver {
  StatBoard._(this._endpoint, this._logEndpoint, this._writeKey, this._appVersion, this._environment, this._prefs);

  static StatBoard? _instance;
  static const _sessionTimeout = Duration(minutes: 30);
  static const _maxQueue = 1000;

  /// When true, an error is sent as its type and stack trace, never its
  /// message: a message can quote what the person typed or imported.
  static bool redactMessages = false;

  final Uri _endpoint;
  final Uri _logEndpoint;
  final String _writeKey;
  final String? _appVersion;
  final String _environment;
  final SharedPreferences _prefs;
  final List<Map<String, dynamic>> _queue = [];
  final List<Map<String, dynamic>> _logQueue = [];
  int _errorsSent = 0;
  Timer? _timer;
  bool _sending = false;

  late String _anonymousId;
  String? _userId;
  String? _sessionId;
  DateTime _lastActivity = DateTime.fromMillisecondsSinceEpoch(0);

  /// Call once at startup, before runApp's first frame if possible.
  /// [environment] defaults to production in release builds and development otherwise.
  static Future<void> init({required String host, required String writeKey, String? appVersion, String? environment}) async {
    if (_instance != null) return;
    WidgetsFlutterBinding.ensureInitialized();
    final prefs = await SharedPreferences.getInstance();
    final base = host.replaceAll(RegExp(r'/$'), '');
    final statboard = StatBoard._(Uri.parse('$base/api/collect'), Uri.parse('$base/api/logs'), writeKey, appVersion,
        environment ?? (kReleaseMode ? 'production' : 'development'), prefs);
    statboard._anonymousId = prefs.getString('statboard_aid') ?? _uuid();
    await prefs.setString('statboard_aid', statboard._anonymousId);
    statboard._userId = prefs.getString('statboard_uid');
    // Restore events that were queued but not sent before the app was killed.
    final saved = prefs.getString('statboard_queue');
    if (saved != null) {
      statboard._queue.addAll((jsonDecode(saved) as List).cast<Map<String, dynamic>>());
    }
    final savedLogs = prefs.getString('statboard_log_queue');
    if (savedLogs != null) {
      statboard._logQueue.addAll((jsonDecode(savedLogs) as List).cast<Map<String, dynamic>>());
    }
    WidgetsBinding.instance.addObserver(statboard);
    _instance = statboard;
    statboard._enqueue('app_opened', const {});
  }

  static void track(String name, [Map<String, dynamic> properties = const {}]) => _instance?._enqueue(name, properties);

  static void screen(String name, [Map<String, dynamic> properties = const {}]) =>
      _instance?._enqueue(r'$screen', properties, path: name);

  static Future<void> identify(String userId, [Map<String, dynamic> traits = const {}]) async {
    final p = _instance;
    if (p == null) return;
    p._userId = userId;
    await p._prefs.setString('statboard_uid', userId);
    p._enqueue(r'$identify', traits);
  }

  static Future<void> reset() async {
    final p = _instance;
    if (p == null) return;
    await p._flush();
    p._userId = null;
    p._sessionId = null;
    p._anonymousId = _uuid();
    await p._prefs.remove('statboard_uid');
    await p._prefs.setString('statboard_aid', p._anonymousId);
  }

  static Future<void> flush() async => _instance?._flush();

  /// Stops sending, drops what is queued and forgets the anonymous id. A
  /// later [init] starts again as a new anonymous person.
  static Future<void> shutdown() async {
    final p = _instance;
    _instance = null;
    final prefs = p?._prefs ?? await SharedPreferences.getInstance();
    if (p != null) {
      WidgetsBinding.instance.removeObserver(p);
      p._timer?.cancel();
      p._timer = null;
      p._queue.clear();
      p._logQueue.clear();
    }
    for (final key in const ['statboard_aid', 'statboard_uid', 'statboard_queue', 'statboard_log_queue']) {
      await prefs.remove(key);
    }
  }

  /// Sends a log line. Levels: debug, info, warn, error, fatal.
  static void log(String level, String message, [Map<String, dynamic> attributes = const {}]) =>
      _instance?._log(level, message, attributes: attributes);

  /// Reports a caught error with its stack trace; identical errors are grouped into one issue.
  static void captureException(Object error, [StackTrace? stackTrace, Map<String, dynamic> attributes = const {}]) =>
      _instance?._log('error', error.toString(), type: error.runtimeType.toString(), stack: stackTrace?.toString(), attributes: attributes);

  /// Reports uncaught Flutter framework and platform errors, keeping any handlers already installed.
  static void captureErrors() {
    final previousFlutter = FlutterError.onError;
    FlutterError.onError = (details) {
      _instance?._log(details.silent ? 'warn' : 'fatal', details.exceptionAsString(),
          type: details.exception.runtimeType.toString(), stack: details.stack?.toString(), attributes: {'library': details.library});
      previousFlutter?.call(details);
    };
    final previousPlatform = PlatformDispatcher.instance.onError;
    PlatformDispatcher.instance.onError = (error, stack) {
      _instance?._log('fatal', error.toString(), type: error.runtimeType.toString(), stack: stack.toString());
      return previousPlatform?.call(error, stack) ?? false;
    };
  }

  // ---------------------------------------------------------------------------

  String get _platform {
    if (kIsWeb) return 'web';
    switch (defaultTargetPlatform) {
      case TargetPlatform.iOS:
        return 'ios';
      case TargetPlatform.android:
        return 'android';
      default:
        return 'other';
    }
  }

  String? get _os {
    if (kIsWeb) return null;
    return switch (defaultTargetPlatform) {
      TargetPlatform.iOS => 'iOS',
      TargetPlatform.android => 'Android',
      TargetPlatform.macOS => 'macOS',
      TargetPlatform.windows => 'Windows',
      TargetPlatform.linux => 'Linux',
      TargetPlatform.fuchsia => null,
    };
  }

  bool get _desktop =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.macOS ||
          defaultTargetPlatform == TargetPlatform.windows ||
          defaultTargetPlatform == TargetPlatform.linux);

  String _session() {
    final now = DateTime.now();
    if (_sessionId == null || now.difference(_lastActivity) > _sessionTimeout) _sessionId = _uuid();
    _lastActivity = now;
    return _sessionId!;
  }

  void _enqueue(String name, Map<String, dynamic> properties, {String? path}) {
    final dispatcher = WidgetsBinding.instance.platformDispatcher;
    final view = dispatcher.views.isEmpty ? null : dispatcher.views.first;
    final size = view == null ? Size.zero : view.physicalSize / view.devicePixelRatio;
    final shortest = size.shortestSide;
    _queue.add({
      'name': name,
      'ts': DateTime.now().toUtc().toIso8601String(),
      'anonymousId': _anonymousId,
      'userId': _userId,
      'sessionId': _session(),
      'platform': _platform,
      'path': path,
      'properties': properties,
      'context': {
        'locale': dispatcher.locale.toLanguageTag(),
        'timezone': DateTime.now().timeZoneName,
        'device': _desktop ? 'desktop' : shortest >= 600 ? 'tablet' : 'mobile',
        // Shortest side first, so rotating the device does not count as a second screen.
        'screen': size.isEmpty ? null : '${shortest.round()}x${size.longestSide.round()}',
        'os': _os,
        'appVersion': _appVersion,
        'environment': _environment,
      },
    });
    if (_queue.length > _maxQueue) _queue.removeRange(0, _queue.length - _maxQueue);
    if (_queue.length >= 20) {
      unawaited(_flush());
    } else {
      _timer ??= Timer(const Duration(seconds: 5), () => unawaited(_flush()));
    }
  }

  void _log(String level, String message, {String? type, String? stack, Map<String, dynamic> attributes = const {}}) {
    final isError = level == 'error' || level == 'fatal';
    // An app stuck in an error loop should not flood the project.
    if (isError && ++_errorsSent > 100) return;
    final view = WidgetsBinding.instance.platformDispatcher;
    if (redactMessages && type != null) message = type;
    _logQueue.add({
      'ts': DateTime.now().toUtc().toIso8601String(),
      'level': level,
      'message': message.length > 8000 ? message.substring(0, 8000) : message,
      'type': type,
      'stack': stack,
      'anonymousId': _anonymousId,
      'userId': _userId,
      'sessionId': _session(),
      'platform': _platform,
      'attributes': attributes,
      'context': {
        'locale': view.locale.toLanguageTag(),
        'os': _os,
        'appVersion': _appVersion,
        'environment': _environment,
      },
    });
    if (_logQueue.length > _maxQueue) _logQueue.removeRange(0, _logQueue.length - _maxQueue);
    if (isError || _logQueue.length >= 20) {
      unawaited(_flush());
    } else {
      _timer ??= Timer(const Duration(seconds: 5), () => unawaited(_flush()));
    }
  }

  Future<void> _flush() async {
    _timer?.cancel();
    _timer = null;
    if (_sending || (_queue.isEmpty && _logQueue.isEmpty)) return;
    _sending = true;
    try {
      await _drain(_queue, _endpoint, 'events');
      await _drain(_logQueue, _logEndpoint, 'logs');
    } catch (_) {
      // Offline: everything stays queued and is retried on the next flush.
    } finally {
      _sending = false;
      if (identical(_instance, this)) {
        await _prefs.setString('statboard_queue', jsonEncode(_queue));
        await _prefs.setString('statboard_log_queue', jsonEncode(_logQueue));
      }
    }
  }

  Future<void> _drain(List<Map<String, dynamic>> queue, Uri endpoint, String field) async {
    while (queue.isNotEmpty) {
      final batch = queue.take(100).toList();
      final res = await http
          .post(endpoint,
              headers: {'Content-Type': 'application/json', 'X-StatBoard-Key': _writeKey},
              body: jsonEncode({field: batch}))
          .timeout(const Duration(seconds: 10));
      // Drop on 4xx (bad data will never succeed); keep for retry on 5xx.
      if (res.statusCode >= 500) return;
      queue.removeRange(0, batch.length);
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused || state == AppLifecycleState.detached) {
      unawaited(_flush());
    } else if (state == AppLifecycleState.resumed && DateTime.now().difference(_lastActivity) > _sessionTimeout) {
      _enqueue('app_opened', const {});
    }
  }

  static String _uuid() {
    final r = Random.secure();
    final b = List<int>.generate(16, (_) => r.nextInt(256));
    b[6] = (b[6] & 0x0f) | 0x40;
    b[8] = (b[8] & 0x3f) | 0x80;
    final h = b.map((x) => x.toRadixString(16).padLeft(2, '0')).join();
    return '${h.substring(0, 8)}-${h.substring(8, 12)}-${h.substring(12, 16)}-${h.substring(16, 20)}-${h.substring(20)}';
  }
}

/// Records a screen view for every named route push/pop.
class StatBoardNavigatorObserver extends RouteObserver<ModalRoute<dynamic>> {
  void _record(Route<dynamic>? route) {
    final name = route?.settings.name;
    if (name != null && name.isNotEmpty) StatBoard.screen(name);
  }

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    super.didPush(route, previousRoute);
    _record(route);
  }

  @override
  void didReplace({Route<dynamic>? newRoute, Route<dynamic>? oldRoute}) {
    super.didReplace(newRoute: newRoute, oldRoute: oldRoute);
    _record(newRoute);
  }

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) {
    super.didPop(route, previousRoute);
    _record(previousRoute);
  }
}
