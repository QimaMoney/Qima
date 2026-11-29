import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:qima/services/app_update_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

String _lookup(String version, {String bundleId = 'com.example.qima', String url = 'https://apps.apple.com/app/id1'}) => jsonEncode({
      'resultCount': 1,
      'results': [
        {'bundleId': bundleId, 'version': version, 'trackViewUrl': url},
      ],
    });

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late DateTime clock;
  late List<Uri> requests;
  late http.Response Function(http.Request) answer;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    clock = DateTime.utc(2026, 11, 29, 9);
    requests = [];
    answer = (_) => http.Response(_lookup('5.2.0'), 200);
  });

  AppUpdateService service({bool supported = true, bool isMac = false}) => AppUpdateService(
        client: MockClient((request) async {
          requests.add(request.url);
          return answer(request);
        }),
        now: () => clock,
        supported: supported,
        isMac: isMac,
      );

  Future<AppUpdate?> ask(AppUpdateService s, [String running = '5.1.0']) =>
      s.available(bundleId: 'com.example.qima', runningVersion: running);

  test('versions compare by number, not by text', () {
    expect(AppVersion.isNewer('5.10.0', '5.9.0'), isTrue);
    expect(AppVersion.isNewer('5.9.0', '5.10.0'), isFalse);
    expect(AppVersion.isNewer('5.2', '5.1.9'), isTrue);
    expect(AppVersion.isNewer('5.1.0', '5.1.0+31'), isFalse);
    expect(AppVersion.isNewer('5.1', '5.1.0'), isFalse);
    expect(AppVersion.isNewer('6.0.0', '5.99.99'), isTrue);
    expect(AppVersion.isNewer('beta', '5.0.0'), isFalse);
    expect(AppVersion.compare('', '1.0.0'), isNull);
  });

  test('offers a newer version, with the store page and the bundle id only in the request', () async {
    final update = await ask(service());
    expect(update?.version, '5.2.0');
    expect(update?.storeUrl.toString(), 'https://apps.apple.com/app/id1');
    expect(requests.single.host, 'itunes.apple.com');
    expect(requests.single.path, '/lookup');
    expect(requests.single.queryParameters, {'bundleId': 'com.example.qima'});
  });

  test('the Mac asks for the Mac app', () async {
    await ask(service(isMac: true));
    expect(requests.single.queryParameters, {'bundleId': 'com.example.qima', 'entity': 'macSoftware'});
  });

  test('nothing newer, or an older store version, offers nothing', () async {
    expect(await ask(service(), '5.2.0'), isNull);
    expect(await ask(service(), '5.3.0'), isNull);
  });

  test('asks at most once a day, answering from the last answer in between', () async {
    final s = service();
    expect(await ask(s), isNotNull);
    clock = clock.add(const Duration(hours: 23));
    expect(await ask(s), isNotNull);
    expect(requests, hasLength(1));
    clock = clock.add(const Duration(hours: 2));
    answer = (_) => http.Response(_lookup('5.3.0'), 200);
    expect((await ask(s))?.version, '5.3.0');
    expect(requests, hasLength(2));
  });

  test('a clock set back asks again', () async {
    final s = service();
    await ask(s);
    clock = clock.subtract(const Duration(days: 3));
    await ask(s);
    expect(requests, hasLength(2));
  });

  test('dismissing hides that version only', () async {
    final s = service();
    final update = (await ask(s))!;
    await s.dismiss(update);
    expect(await ask(s), isNull);
    clock = clock.add(const Duration(days: 2));
    answer = (_) => http.Response(_lookup('5.2.1'), 200);
    expect((await ask(s))?.version, '5.2.1');
  });

  test('offline, an error or nonsense is silent and keeps what was known', () async {
    final s = service();
    await ask(s);
    clock = clock.add(const Duration(days: 2));
    for (final bad in [
      (http.Request _) => http.Response('', 503),
      (http.Request _) => http.Response('<html>', 200),
      (http.Request _) => throw http.ClientException('offline'),
    ]) {
      answer = bad;
      expect((await ask(s))?.version, '5.2.0', reason: 'the last answer stands');
    }
    // No answer means the next launch asks again.
    expect(requests.length, 4);
  });

  test('an answer for another app, or a link that is not the App Store, is not offered', () async {
    answer = (_) => http.Response(_lookup('5.2.0', bundleId: 'com.other.app'), 200);
    expect(await ask(service()), isNull);
    SharedPreferences.setMockInitialValues({});
    answer = (_) => http.Response(_lookup('5.2.0', url: 'https://example.com/get'), 200);
    expect(await ask(service()), isNull);
    SharedPreferences.setMockInitialValues({});
    answer = (_) => http.Response(jsonEncode({'resultCount': 0, 'results': []}), 200);
    expect(await ask(service()), isNull);
  });

  test('a store that no longer lists the app clears the last answer', () async {
    final s = service();
    await ask(s);
    clock = clock.add(const Duration(days: 2));
    answer = (_) => http.Response(jsonEncode({'resultCount': 0, 'results': []}), 200);
    expect(await ask(s), isNull);
  });

  test('other platforms never ask', () async {
    expect(await ask(service(supported: false)), isNull);
    expect(requests, isEmpty);
  });
}
