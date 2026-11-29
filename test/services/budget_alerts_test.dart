import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:qima/l10n/app_localizations.dart';
import 'package:qima/models/money_analysis.dart';
import 'package:qima/services/budget_alerts.dart';
import 'package:qima/services/notification_service.dart';
import 'package:qima/services/preferences.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Tray extends NotificationService {
  final shown = <(int, String, String)>[];
  final scheduled = <int, (DateTime, String, String)>{};

  @override
  Future<void> show({required int id, required String title, required String body, required String payload}) async => shown.add((id, title, body));

  @override
  Future<void> scheduleAt({required int id, required DateTime at, required String title, required String body, required String payload}) async {
    scheduled[id] = (at, title, body);
  }

  @override
  Future<void> cancel(int id) async => scheduled.remove(id);
}

/// A month with the figures given in whole riyals, held as the book holds
/// them: in minor units.
MonthAnalysis month(DateTime m, Map<String, int> spent, Map<String, int> budgets) => MonthAnalysis(
      month: DateTime(m.year, m.month),
      currency: 'SAR',
      byCategory: [for (final e in spent.entries) (e.key, e.value * 100)],
      spent: spent.values.fold(0, (a, b) => a + b) * 100,
      income: 0,
      budgets: {for (final e in budgets.entries) e.key: e.value * 100},
    );

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late AppLocalizations en;
  setUpAll(() async => en = await AppLocalizations.delegate.load(const Locale('en')));

  String name(String id) => id == 'dining' ? 'Dining' : 'Groceries';
  String sar(int minor) => 'SAR ${minor ~/ 100}';

  test('80% and 100% each go out once per category and month, with spent, limit, percent and days left', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await Preferences.create();
    final tray = _Tray();
    final alerts = BudgetAlerts(notifications: tray, preferences: prefs);
    final today = DateTime(2026, 11, 21);
    Future<List<BudgetAlert>> check(Map<String, int> spent, {DateTime? on, bool hide = false}) =>
        alerts.check(month(on ?? today, spent, {'dining': 1000, 'groceries': 2000}), today: on ?? today, categoryName: name, money: sar, l10n: en, hideAmounts: hide);

    expect(await check({'dining': 790, 'groceries': 100}), isEmpty);
    final first = await check({'dining': 820, 'groceries': 100});
    expect(first.single.threshold, 80);
    expect(tray.shown.single.$2, 'Dining: 82% of the budget used');
    expect(tray.shown.single.$3, 'SAR 820 of SAR 1000 spent (82%) · 10 days left');

    // Still over 80%: nothing new.
    expect(await check({'dining': 900, 'groceries': 100}), isEmpty);

    // Straight past 100% for groceries: only the 100% alert, which also
    // settles 80%; dining reaches 100%.
    final next = await check({'dining': 1000, 'groceries': 2100});
    expect({for (final a in next) a.categoryId: a.threshold}, {'dining': 100, 'groceries': 100});
    expect(await check({'dining': 1200, 'groceries': 2500}), isEmpty);
    // The same category's 100% replaces its 80% in the tray.
    expect(tray.shown.where((s) => s.$2.startsWith('Dining')).map((s) => s.$1).toSet().length, 1);

    // A new month starts again.
    final december = await check({'dining': 850}, on: DateTime(2026, 12, 31), hide: true);
    expect(december.single.threshold, 80);
    expect(tray.shown.last.$3, '85% used · last day of the month');
    expect(prefs.budgetAlertsSent.every((k) => k.startsWith('2026-12:')), isTrue);
  });

  test('the daily summary is scheduled a week ahead at the chosen time, each day with its own days left', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await Preferences.create();
    final tray = _Tray();
    final alerts = BudgetAlerts(notifications: tray, preferences: prefs);
    final now = DateTime(2026, 11, 28, 21);
    await alerts.scheduleDigest(20 * 60,
        now: now, analysisFor: (d) => month(d, d.month == 11 ? {'dining': 600} : const {}, {'dining': 1000}), money: sar, l10n: en, hideAmounts: false);
    expect(tray.scheduled.length, BudgetAlerts.digestDays);
    final first = tray.scheduled[BudgetAlerts.digestId]!;
    expect(first.$1, DateTime(2026, 11, 29, 20));
    expect(first.$3, 'SAR 600 of SAR 1000 spent (60%) · 2 days left');
    // December starts from nothing spent.
    expect(tray.scheduled[BudgetAlerts.digestId + 2]!.$3, 'SAR 0 of SAR 1000 spent (0%) · 31 days left');

    await alerts.scheduleDigest(null, now: now, analysisFor: (d) => month(d, const {}, const {}), money: sar, l10n: en, hideAmounts: false);
    expect(tray.scheduled, isEmpty);
  });

  test('the next summary is today when its time is still ahead, else tomorrow', () {
    expect(BudgetAlerts.nextDigest(9 * 60 + 30, DateTime(2026, 11, 10, 8)), DateTime(2026, 11, 10, 9, 30));
    expect(BudgetAlerts.nextDigest(9 * 60 + 30, DateTime(2026, 11, 30, 10)), DateTime(2026, 12, 1, 9, 30));
  });
}
