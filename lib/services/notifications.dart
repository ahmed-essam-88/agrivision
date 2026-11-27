import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tzl;

/// Local reminders only (no server, free). They are scheduled on this phone.
class Notifier {
  static final _p = FlutterLocalNotificationsPlugin();
  static bool ready = false;

  static Future<void> init() async {
    try {
      tz.initializeTimeZones();
      try { tzl.setLocalLocation(tzl.getLocation('Africa/Cairo')); } catch (_) {}
      const init = InitializationSettings(android: AndroidInitializationSettings('@mipmap/ic_launcher'));
      await _p.initialize(settings: init);
      ready = true;
    } catch (_) {
      ready = false;
    }
  }

  static Future<bool> requestPermission() async {
    if (!ready) return false;
    final a = _p.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
    final ok = await a?.requestNotificationsPermission();
    return ok ?? false;
  }

  static const _details = NotificationDetails(
      android: AndroidNotificationDetails('agrivision_reminders', 'AgriVision reminders',
          channelDescription: 'Irrigation, inspection and task reminders',
          importance: Importance.high, priority: Priority.high));

  /// Schedules a one-time reminder. [id] must be stable so it can be cancelled.
  static Future<bool> schedule(int id, String title, String body, DateTime when) async {
    if (!ready) return false;
    if (when.isBefore(DateTime.now())) return false;
    try {
      await _p.zonedSchedule(id: id, title: title, body: body,
          scheduledDate: tzl.TZDateTime.from(when, tzl.local),
          notificationDetails: _details,
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle);
      return true;
    } catch (_) {
      return false;
    }
  }

  static Future<void> cancel(int id) async { if (ready) { try { await _p.cancel(id: id); } catch (_) {} } }

  static Future<void> showNow(int id, String title, String body) async {
    if (!ready) return;
    try { await _p.show(id: id, title: title, body: body, notificationDetails: _details); } catch (_) {}
  }
}
