import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:qima/blocs/update_cubit.dart';
import 'package:qima/l10n/app_localizations.dart';
import 'package:qima/services/app_update_service.dart';
import 'package:qima/widgets/update_available_card.dart';
import 'package:shared_preferences/shared_preferences.dart';

Widget _app(Widget child, {Locale locale = const Locale('en')}) => MaterialApp(
      locale: locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(body: SizedBox(width: 320, child: child)),
    );

UpdateCubit _cubit(String store, String running) => UpdateCubit(
      service: AppUpdateService(
        client: MockClient((_) async => http.Response(
            jsonEncode({
              'results': [
                {'bundleId': 'com.example.qima', 'version': store, 'trackViewUrl': 'https://apps.apple.com/app/id1'},
              ],
            }),
            200)),
        now: () => DateTime.utc(2026, 11, 29),
        supported: true,
        isMac: false,
      ),
      identity: () async => (bundleId: 'com.example.qima', version: running),
    );

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('shows when the store is ahead, opens its page, and Not now hides it', (tester) async {
    final opened = <Uri>[];
    await tester.pumpWidget(_app(UpdateAvailableCard(cubit: _cubit('5.10.0', '5.9.0'), open: (u) async => opened.add(u))));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('updateAvailable')), findsOneWidget);
    expect(find.text('Qima 5.10.0 is on the App Store'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('updateOpen')));
    expect(opened.single.toString(), 'https://apps.apple.com/app/id1');
    await tester.tap(find.byKey(const ValueKey('updateDismiss')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('updateAvailable')), findsNothing);
    // A later launch with the same store version stays hidden.
    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(_app(UpdateAvailableCard(cubit: _cubit('5.10.0', '5.9.0'), open: (_) async {})));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('updateAvailable')), findsNothing);
  });

  testWidgets('shows nothing when up to date', (tester) async {
    await tester.pumpWidget(_app(UpdateAvailableCard(cubit: _cubit('5.9.0', '5.9.0'), open: (_) async {})));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('updateAvailable')), findsNothing);
  });

  testWidgets('fits in Arabic at a narrow width', (tester) async {
    await tester.pumpWidget(_app(UpdateAvailableCard(cubit: _cubit('6.0.0', '5.9.0'), open: (_) async {}), locale: const Locale('ar')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('updateAvailable')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
