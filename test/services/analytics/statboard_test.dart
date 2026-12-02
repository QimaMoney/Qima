import 'package:flutter_test/flutter_test.dart';
import 'package:qima/services/analytics/statboard.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('shutdown forgets the random id and everything waiting to be sent', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();

    await StatBoard.init(host: 'https://statboard.invalid', writeKey: 'pk_test', appVersion: '1.0.0');
    StatBoard.track('entry_saved');
    final id = prefs.getString('statboard_aid');
    expect(id, isNotNull);

    await StatBoard.shutdown();
    expect(prefs.getKeys().where((k) => k.startsWith('statboard_')), isEmpty);

    // Switching back on starts again as someone new.
    await StatBoard.init(host: 'https://statboard.invalid', writeKey: 'pk_test', appVersion: '1.0.0');
    expect(prefs.getString('statboard_aid'), isNot(id));
    await StatBoard.shutdown();
  });
}
