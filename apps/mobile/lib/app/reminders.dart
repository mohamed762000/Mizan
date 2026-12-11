import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:mizan_core/mizan_core.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import '../data/repositories/planning_repository.dart';

/// One local reminder. Texts never include amounts, because notifications
/// can show on the lock screen.
@immutable
class Reminder {
  const Reminder({required this.id, required this.at, required this.title, required this.body});
  final int id;
  final DateTime at;
  final String title;
  final String body;
}

/// Texts the reminder builder needs, already localized.
class ReminderTexts {
  const ReminderTexts({
    required this.title,
    required this.billDue,
    required this.installmentDue,
    required this.recurring,
    required this.formatDate,
  });
  final String title;
  final String Function(String name, String date) billDue;
  final String Function(String name, String date) installmentDue;
  final String Function(String name, String date) recurring;
  final String Function(DateTime date) formatDate;
}

/// Hour of day reminders fire at (local time).
const reminderHour = 10;

/// Builds upcoming reminders (PRD §7, §8, §9): bills the day before and on
/// the day, installments 7/3/1 days before and on the day, recurring items
/// [Recurrence.remindDaysBefore] days before. Keeps the [max] nearest
/// (iOS allows 64 pending notifications).
List<Reminder> buildReminders({
  required DateTime now,
  required List<Bill> bills,
  required List<BillDue> dues,
  required List<Debt> debts,
  required List<Recurrence> recurrences,
  required ReminderTexts texts,
  int max = 60,
}) {
  final out = <Reminder>[];
  DateTime at(DateTime day, int daysBefore) => DateTime(day.year, day.month, day.day - daysBefore, reminderHour);
  void add(String key, DateTime when, String body) {
    if (when.isAfter(now)) {
      out.add(Reminder(id: key.hashCode & 0x7fffffff, at: when, title: texts.title, body: body));
    }
  }

  final active = {for (final b in bills) if (b.active) b.id: b};
  for (final due in dues) {
    final bill = active[due.billId];
    if (bill == null || due.status != 'due') continue;
    final body = texts.billDue(bill.name, texts.formatDate(due.dueDate));
    for (final before in const [1, 0]) {
      add('bill:${due.id}:$before', at(due.dueDate, before), body);
    }
  }
  for (final debt in debts) {
    if (debt.closed) continue;
    for (final i in debt.installments) {
      if (i.settled || i.dueDate == null) continue;
      final body = texts.installmentDue(debt.counterparty, texts.formatDate(i.dueDate!));
      for (final before in [...debtReminderDays, 0]) {
        add('inst:${i.id}:$before', at(i.dueDate!, before), body);
      }
    }
  }
  for (final r in recurrences) {
    if (r.paused || r.remindDaysBefore <= 0) continue;
    add('rec:${r.id}:${r.nextDate.toIso8601String()}', at(r.nextDate, r.remindDaysBefore),
        texts.recurring(r.description ?? '', texts.formatDate(r.nextDate)));
  }
  out.sort((a, b) => a.at.compareTo(b.at));
  return out.take(max).toList();
}

/// Schedules local notifications. Tests use [NoReminders].
abstract class Reminders {
  Future<void> init();
  Future<bool> requestPermission();
  Future<void> replaceAll(List<Reminder> items, {required String channelName});
  Future<void> showNow(int id, String title, String body, {required String channelName});
}

class NoReminders implements Reminders {
  @override
  Future<void> init() async {}
  @override
  Future<bool> requestPermission() async => false;
  @override
  Future<void> replaceAll(List<Reminder> items, {required String channelName}) async {}
  @override
  Future<void> showNow(int id, String title, String body, {required String channelName}) async {}
}

/// flutter_local_notifications with inexact scheduling: Android 14 limits
/// exact alarms, so reminders may arrive a few minutes late (Phase 0 §2).
class LocalReminders implements Reminders {
  final _plugin = FlutterLocalNotificationsPlugin();
  bool _ready = false;

  @override
  Future<void> init() async {
    if (_ready) return;
    tzdata.initializeTimeZones();
    try {
      final info = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(info.identifier));
    } catch (_) {
      // Unknown zone name: keep UTC rather than fail.
    }
    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
        iOS: DarwinInitializationSettings(
          requestAlertPermission: false,
          requestBadgePermission: false,
          requestSoundPermission: false,
        ),
      ),
    );
    _ready = true;
  }

  @override
  Future<bool> requestPermission() async {
    await init();
    final android = _plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
    if (android != null) return await android.requestNotificationsPermission() ?? false;
    final ios = _plugin.resolvePlatformSpecificImplementation<IOSFlutterLocalNotificationsPlugin>();
    if (ios != null) return await ios.requestPermissions(alert: true, badge: false, sound: true) ?? false;
    return false;
  }

  NotificationDetails _details(String channelName) => NotificationDetails(
        android: AndroidNotificationDetails(
          'mizan_reminders',
          channelName,
          importance: Importance.defaultImportance,
          priority: Priority.defaultPriority,
          // Hide the text on a secure lock screen.
          visibility: NotificationVisibility.private,
        ),
        iOS: const DarwinNotificationDetails(),
      );

  @override
  Future<void> replaceAll(List<Reminder> items, {required String channelName}) async {
    await init();
    await _plugin.cancelAllPendingNotifications();
    for (final r in items) {
      await _plugin.zonedSchedule(
        id: r.id,
        scheduledDate: tz.TZDateTime.from(r.at, tz.local),
        notificationDetails: _details(channelName),
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        title: r.title,
        body: r.body,
      );
    }
  }

  @override
  Future<void> showNow(int id, String title, String body, {required String channelName}) async {
    await init();
    await _plugin.show(id: id, title: title, body: body, notificationDetails: _details(channelName));
  }
}

/// Overridden in `main` with [LocalReminders].
final remindersProvider = Provider<Reminders>((ref) => NoReminders());
