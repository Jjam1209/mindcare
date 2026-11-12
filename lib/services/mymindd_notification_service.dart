import 'dart:io';

import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

import 'mymindd_plan_store.dart';
import '../utils/test_state.dart';

/// Phone reminders that ring even when MINDCARE is closed.
///
/// The meal reminder uses the sentence and clock time the person saved.
/// The tracking reminder uses the feature-note line and rings at 8:00 PM,
/// because the note does not give a clock time for a missed day.
class MyMinddNotificationService {
  static const int _mealId = 7101;
  static const int trackHour = 20;
  static const int trackMinute = 0;
  static const String missedDayLine = 'You have not tracked your food today.';

  static final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  static Future<void>? _preparing;
  static bool _ready = false;

  static Future<void> prepare() {
    return _preparing ??= _prepare();
  }

  static Future<void> _prepare() async {
    if (!Platform.isAndroid) return;
    tz.initializeTimeZones();
    try {
      final name = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(name));
    } catch (_) {
      tz.setLocalLocation(tz.getLocation('Asia/Kuala_Lumpur'));
    }
    const android = AndroidInitializationSettings('@mipmap/ic_launcher');
    await _plugin.initialize(const InitializationSettings(android: android));
    _ready = true;
  }

  /// Asks for notification permission, then schedules both reminders.
  /// Returns whether the phone is allowed to show notifications.
  static Future<bool> sync({bool askExactAlarm = false}) async {
    await prepare();
    if (!Platform.isAndroid || !_ready) return false;
    if (ProgressState.icNumber == null) return false;
    final allowed = await _requestPermission(askExactAlarm: askExactAlarm);
    await _scheduleMeal();
    await _scheduleTracking();
    return allowed;
  }

  /// Drops today's 8:00 PM reminder after food has been tracked.
  static Future<void> onFoodTracked() => sync();

  static Future<bool> _requestPermission({required bool askExactAlarm}) async {
    final android = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    final granted = await android?.requestNotificationsPermission() ?? false;
    if (!askExactAlarm || android == null) return granted;
    final canExact = await android.canScheduleExactNotifications();
    if (canExact == false) {
      final prefs = await SharedPreferences.getInstance();
      if (prefs.getBool('mymindd_exact_alarm_asked') != true) {
        await prefs.setBool('mymindd_exact_alarm_asked', true);
        await android.requestExactAlarmsPermission();
      }
    }
    return granted;
  }

  static Future<AndroidScheduleMode> _mode() async {
    final android = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    final canExact = await android?.canScheduleExactNotifications();
    if (canExact == false) return AndroidScheduleMode.inexactAllowWhileIdle;
    return AndroidScheduleMode.exactAllowWhileIdle;
  }

  static Future<void> _scheduleMeal() async {
    final reminder = await MyMinddPlanStore.loadReminder();
    final next = reminder?.nextOccurrence(DateTime.now());
    if (reminder == null || next == null) {
      await _plugin.cancel(_mealId);
      return;
    }
    await _schedule(
      id: _mealId,
      title: 'Reminder',
      body: reminder.sentence,
      when: tz.TZDateTime(
        tz.local,
        next.year,
        next.month,
        next.day,
        next.hour,
        next.minute,
      ),
      mode: await _mode(),
      repeat: reminder.day == 'Every day'
          ? DateTimeComponents.time
          : DateTimeComponents.dayOfWeekAndTime,
    );
  }

  static int _trackId(DateTime day) =>
      800000 + (day.year * 400) + (day.month * 32) + day.day;

  static Future<void> _scheduleTracking() async {
    final prefs = await SharedPreferences.getInstance();
    final ic = ProgressState.icNumber ?? 'device';
    final today = DateTime.now();
    final mode = await _mode();
    final now = tz.TZDateTime.now(tz.local);
    for (var offset = 0; offset < 21; offset++) {
      final day = DateTime(today.year, today.month, today.day)
          .add(Duration(days: offset));
      final id = _trackId(day);
      final month = day.month.toString().padLeft(2, '0');
      final date = day.day.toString().padLeft(2, '0');
      final tracked =
          prefs.getString('mymindd_track_${ic}_${day.year}-$month-$date') !=
              null;
      final when = tz.TZDateTime(
        tz.local,
        day.year,
        day.month,
        day.day,
        trackHour,
        trackMinute,
      );
      if (tracked || !when.isAfter(now)) {
        await _plugin.cancel(id);
        continue;
      }
      await _schedule(
        id: id,
        title: 'Reminder',
        body: missedDayLine,
        when: when,
        mode: mode,
      );
    }
  }

  static Future<void> _schedule({
    required int id,
    required String title,
    required String body,
    required tz.TZDateTime when,
    required AndroidScheduleMode mode,
    DateTimeComponents? repeat,
  }) async {
    final details = NotificationDetails(
      android: AndroidNotificationDetails(
        'mymindd_reminders',
        'Reminders',
        channelDescription: 'Meal and food tracking reminders',
        importance: Importance.high,
        priority: Priority.high,
        styleInformation: BigTextStyleInformation(body),
      ),
    );
    try {
      await _plugin.zonedSchedule(
        id,
        title,
        body,
        when,
        details,
        androidScheduleMode: mode,
        matchDateTimeComponents: repeat,
      );
    } catch (_) {
      if (mode == AndroidScheduleMode.inexactAllowWhileIdle) return;
      try {
        await _plugin.zonedSchedule(
          id,
          title,
          body,
          when,
          details,
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
          matchDateTimeComponents: repeat,
        );
      } catch (_) {
        // The phone could not schedule this reminder.
      }
    }
  }
}
