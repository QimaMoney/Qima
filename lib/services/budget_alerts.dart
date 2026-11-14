import '../l10n/app_localizations.dart';
import '../models/money_analysis.dart';
import 'notification_service.dart';
import 'preferences.dart';

/// Notification payload for budget alerts and the daily summary, routed
/// to Budget by `main.dart`'s tap handler.
const String budgetAlertPayload = 'qima.budget';

/// One budgeted category that reached [threshold] percent of its month.
class BudgetAlert {
  final String categoryId;

  /// 80 or 100.
  final int threshold;

  /// In the budget's currency, major units.
  final double spent, limit;
  final int daysLeft;

  const BudgetAlert({required this.categoryId, required this.threshold, required this.spent, required this.limit, required this.daysLeft});

  int get percent => limit <= 0 ? 0 : (spent / limit * 100).floor();

  /// `<year-month>:<category id>:<threshold>`: what makes it go out once.
  static String keyFor(DateTime month, String categoryId, int threshold) =>
      '${month.year}-${month.month.toString().padLeft(2, '0')}:$categoryId:$threshold';
}

/// What the daily summary says: the month's budget so far.
class BudgetDigest {
  final double spent, limit;
  final int daysLeft;

  const BudgetDigest({required this.spent, required this.limit, required this.daysLeft});

  int get percent => limit <= 0 ? 0 : (spent / limit * 100).floor();
}

/// Budget alerts: a notification when a budgeted category first reaches
/// 80% of its month's budget and again at 100%, at most once per
/// threshold, category and month (on this device), and an optional daily
/// summary at a time the person picks.
///
/// Every figure comes from [MonthAnalysis]. The text names amounts unless
/// the person hides balances: a budget alert is about money, and saying
/// "82%" alone would not tell them how much is left.
class BudgetAlerts {
  static const int _alertIdBase = 0x51000000;
  static const int digestId = 0x52000000;
  static const List<int> thresholds = [80, 100];

  final NotificationService notifications;
  final Preferences preferences;

  const BudgetAlerts({required this.notifications, required this.preferences});

  /// Days left in [a]'s month after [today], today included.
  static int daysLeft(MonthAnalysis a, DateTime today) {
    if (!today.isBefore(a.end)) return 0;
    if (today.isBefore(a.month)) return a.daysInMonth;
    return a.daysInMonth - today.day + 1;
  }

  /// The alerts [a] calls for that are not in [sent]: the highest threshold
  /// each category has reached. One that jumps straight past 100% gets only
  /// the 100% alert.
  static List<BudgetAlert> due(MonthAnalysis a, Set<String> sent, DateTime today) {
    final out = <BudgetAlert>[];
    final left = daysLeft(a, today);
    for (final MapEntry(key: id, value: limit) in a.budgets.entries) {
      if (limit <= 0) continue;
      final spent = a.spentIn(id);
      final reached = thresholds.lastWhere((t) => spent >= limit * t / 100, orElse: () => 0);
      if (reached == 0) continue;
      if (sent.contains(BudgetAlert.keyFor(a.month, id, reached))) continue;
      out.add(BudgetAlert(categoryId: id, threshold: reached, spent: spent, limit: limit, daysLeft: left));
    }
    return out;
  }

  static int idFor(String key) => _alertIdBase | (key.hashCode & 0x00FFFFFF);

  /// Posts the alerts [a] calls for and remembers them, so each goes out
  /// once. Keys from earlier months are dropped. Returns what was posted.
  Future<List<BudgetAlert>> check(
    MonthAnalysis a, {
    required DateTime today,
    required String Function(String categoryId) categoryName,
    required String Function(double amount) money,
    required AppLocalizations l10n,
    required bool hideAmounts,
  }) async {
    final sent = preferences.budgetAlertsSent;
    final month = BudgetAlert.keyFor(a.month, '', 0).split(':').first;
    sent.removeWhere((k) => !k.startsWith('$month:'));
    final alerts = due(a, sent, today);
    for (final alert in alerts) {
      await notifications.show(
        // One per category and month: 100% replaces the 80% alert.
        id: idFor(BudgetAlert.keyFor(a.month, alert.categoryId, 0)),
        title: alert.threshold >= 100 ? l10n.budgetAlertOverTitle(categoryName(alert.categoryId)) : l10n.budgetAlertNearTitle(categoryName(alert.categoryId), alert.percent),
        body: hideAmounts
            ? l10n.budgetAlertBodyHidden(alert.percent, alert.daysLeft)
            : l10n.budgetAlertBody(money(alert.spent), money(alert.limit), alert.percent, alert.daysLeft),
        payload: budgetAlertPayload,
      );
      // Reaching 100% also settles 80%.
      for (final t in thresholds) {
        if (t <= alert.threshold) sent.add(BudgetAlert.keyFor(a.month, alert.categoryId, t));
      }
    }
    await preferences.setBudgetAlertsSent(sent);
    return alerts;
  }

  /// When the next summary goes out: today at [minutes] after midnight if
  /// that is still ahead, else tomorrow.
  static DateTime nextDigest(int minutes, DateTime now) {
    final today = DateTime(now.year, now.month, now.day, minutes ~/ 60, minutes % 60);
    return today.isAfter(now) ? today : DateTime(now.year, now.month, now.day + 1, minutes ~/ 60, minutes % 60);
  }

  /// The summary for [a] as it will read at [at].
  static BudgetDigest digest(MonthAnalysis a, DateTime at) => BudgetDigest(spent: a.spent, limit: a.budget, daysLeft: daysLeft(a, at));

  /// Summaries scheduled ahead, so they keep coming on days Qima isn't
  /// opened.
  static const int digestDays = 7;

  /// Schedules the daily summary for the next [digestDays] days with the
  /// figures as they are now (nothing is added to the book without Qima
  /// running, so they stay right) and each day's own days left; or
  /// withdraws them when [minutes] is null. Run again whenever the book or
  /// the time changes.
  Future<void> scheduleDigest(
    int? minutes, {
    required DateTime now,
    required MonthAnalysis Function(DateTime day) analysisFor,
    required String Function(double amount) money,
    required AppLocalizations l10n,
    required bool hideAmounts,
  }) async {
    for (var i = 0; i < digestDays; i++) {
      await notifications.cancel(digestId + i);
    }
    if (minutes == null) return;
    final first = nextDigest(minutes, now);
    for (var i = 0; i < digestDays; i++) {
      final at = DateTime(first.year, first.month, first.day + i, first.hour, first.minute);
      final a = analysisFor(at);
      if (!a.hasBudget) continue;
      final d = digest(a, at);
      await notifications.scheduleAt(
        id: digestId + i,
        at: at,
        title: l10n.budgetDigestTitle,
        body: hideAmounts ? l10n.budgetAlertBodyHidden(d.percent, d.daysLeft) : l10n.budgetAlertBody(money(d.spent), money(d.limit), d.percent, d.daysLeft),
        payload: budgetAlertPayload,
      );
    }
  }
}
