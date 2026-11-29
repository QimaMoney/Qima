import 'dart:convert';

import 'package:flutter/foundation.dart' show TargetPlatform, defaultTargetPlatform, kIsWeb;
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

/// A version of the app the App Store has, and where to get it.
class AppUpdate {
  final String version;
  final Uri storeUrl;

  const AppUpdate({required this.version, required this.storeUrl});
}

/// Dotted version numbers compared by number, so 5.10.0 is above 5.9.0.
/// A build suffix ("5.1.0+31") and anything after a dash are ignored; a
/// version with no digits in a part, or empty, does not compare.
class AppVersion {
  AppVersion._();

  static List<int>? parse(String version) {
    final core = version.trim().split(RegExp(r'[+\-]')).first;
    if (core.isEmpty) return null;
    final parts = <int>[];
    for (final part in core.split('.')) {
      final n = int.tryParse(part);
      if (n == null || n < 0) return null;
      parts.add(n);
    }
    return parts;
  }

  /// Negative when [a] is older than [b], zero when equal, positive when
  /// newer; null when either does not parse. Missing parts count as zero.
  static int? compare(String a, String b) {
    final x = parse(a), y = parse(b);
    if (x == null || y == null) return null;
    for (var i = 0; i < (x.length > y.length ? x.length : y.length); i++) {
      final d = (i < x.length ? x[i] : 0) - (i < y.length ? y[i] : 0);
      if (d != 0) return d;
    }
    return 0;
  }

  static bool isNewer(String candidate, String running) => (compare(candidate, running) ?? 0) > 0;
}

/// What the update check remembers on this device: when it last asked, what
/// it found, and the version the person dismissed. Per device on purpose:
/// the running version differs between devices, so none of it is backed up
/// or synced.
class AppUpdateStore {
  static const _checkedKey = 'update.checkedAt';
  static const _versionKey = 'update.latestVersion';
  static const _urlKey = 'update.storeUrl';
  static const _dismissedKey = 'update.dismissedVersion';

  Future<DateTime?> lastChecked() async {
    final ms = (await SharedPreferences.getInstance()).getInt(_checkedKey);
    return ms == null ? null : DateTime.fromMillisecondsSinceEpoch(ms, isUtc: true);
  }

  Future<void> saveChecked(DateTime at, AppUpdate? found) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_checkedKey, at.toUtc().millisecondsSinceEpoch);
    if (found == null) {
      await prefs.remove(_versionKey);
      await prefs.remove(_urlKey);
    } else {
      await prefs.setString(_versionKey, found.version);
      await prefs.setString(_urlKey, found.storeUrl.toString());
    }
  }

  /// What the last check found, whatever the running version is.
  Future<AppUpdate?> latest() async {
    final prefs = await SharedPreferences.getInstance();
    final version = prefs.getString(_versionKey), url = Uri.tryParse(prefs.getString(_urlKey) ?? '');
    return version == null || url == null ? null : AppUpdate(version: version, storeUrl: url);
  }

  Future<String?> dismissedVersion() async => (await SharedPreferences.getInstance()).getString(_dismissedKey);

  Future<void> dismiss(String version) async => (await SharedPreferences.getInstance()).setString(_dismissedKey, version);
}

/// Asks Apple's public lookup whether the App Store has a newer version
/// than the running one. The request is a GET with the bundle id and
/// nothing else: no account, device or location detail, and no storefront
/// (the app does not know one without asking for a permission). At most one
/// request a day; any failure leaves things as they were.
class AppUpdateService {
  static const checkInterval = Duration(days: 1);

  final http.Client client;
  final AppUpdateStore store;
  final DateTime Function() now;
  final String host;

  /// Whether this platform's store can be asked: the App Store on iOS and
  /// the Mac App Store on macOS.
  final bool supported;
  final bool isMac;

  AppUpdateService({
    http.Client? client,
    AppUpdateStore? store,
    DateTime Function()? now,
    this.host = 'https://itunes.apple.com',
    bool? supported,
    bool? isMac,
  })  : client = client ?? http.Client(),
        store = store ?? AppUpdateStore(),
        now = now ?? DateTime.now,
        supported = supported ?? (!kIsWeb && (defaultTargetPlatform == TargetPlatform.iOS || defaultTargetPlatform == TargetPlatform.macOS)),
        isMac = isMac ?? (!kIsWeb && defaultTargetPlatform == TargetPlatform.macOS);

  /// The newer version to offer, or null: nothing newer, dismissed, or the
  /// store could not be asked. Asks at most once a day; in between it
  /// answers from what the last ask found.
  Future<AppUpdate?> available({required String bundleId, required String runningVersion}) async {
    if (!supported) return null;
    final at = now();
    final checked = await store.lastChecked();
    var found = await store.latest();
    // A clock set back counts as due, so a wrong date cannot silence it.
    final due = checked == null || at.isBefore(checked) || at.difference(checked) >= checkInterval;
    if (due) {
      final result = await _lookup(bundleId);
      if (result != null) {
        found = result.update;
        await store.saveChecked(at, found);
      }
    }
    if (found == null || !AppVersion.isNewer(found.version, runningVersion)) return null;
    if (await store.dismissedVersion() == found.version) return null;
    return found;
  }

  /// Remembers that the person does not want [update] offered again.
  Future<void> dismiss(AppUpdate update) => store.dismiss(update.version);

  /// What the store answered: [update] is its version, or null when it
  /// has none. Null overall when no answer came (offline, an error status,
  /// or something that is not the lookup's JSON): the last answer stands and
  /// the next launch asks again.
  Future<({AppUpdate? update})?> _lookup(String bundleId) async {
    try {
      final uri = Uri.parse('$host/lookup').replace(queryParameters: {'bundleId': bundleId, if (isMac) 'entity': 'macSoftware'});
      final response = await client.get(uri).timeout(const Duration(seconds: 10));
      if (response.statusCode != 200) return null;
      final results = (jsonDecode(response.body) as Map)['results'];
      if (results is! List) return null;
      for (final r in results) {
        if (r is! Map || r['bundleId'] != bundleId) continue;
        final version = r['version'], url = Uri.tryParse('${r['trackViewUrl']}');
        if (version is! String || AppVersion.parse(version) == null || url == null || !_isAppleStore(url)) continue;
        return (update: AppUpdate(version: version, storeUrl: url));
      }
      return (update: null);
    } catch (_) {
      return null;
    }
  }

  /// Only an App Store page is ever opened from the answer.
  static bool _isAppleStore(Uri url) =>
      url.scheme == 'https' && (url.host == 'apps.apple.com' || url.host == 'itunes.apple.com' || url.host.endsWith('.apps.apple.com'));
}
