import 'package:flutter/foundation.dart';
import 'package:nutriverse/core/l10n.dart' show tr;
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

/// A time of day, read from text like "08:30 AM", "8:30pm", "20:15" or "6 PM".
class ClockTime {
  const ClockTime(this.hour, this.minute);
  final int hour;
  final int minute;
}

ClockTime? parseClockTime(String text) {
  final m = RegExp(r'^\s*(\d{1,2})(?::(\d{2}))?\s*([AaPp][Mm])?\s*$').firstMatch(text);
  if (m == null) return null;
  var h = int.parse(m.group(1)!);
  final min = int.parse(m.group(2) ?? '0');
  final ap = m.group(3)?.toLowerCase();
  if (min > 59) return null;
  if (ap != null) {
    if (h < 1 || h > 12) return null;
    if (ap == 'pm' && h < 12) h += 12;
    if (ap == 'am' && h == 12) h = 0;
  } else if (h > 23) {
    return null;
  }
  return ClockTime(h, min);
}

/// "08:30 AM"
String formatClockTime(int hour, int minute) {
  final h12 = hour % 12 == 0 ? 12 : hour % 12;
  final ap = hour < 12 ? 'AM' : 'PM';
  return '${h12.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')} $ap';
}

/// One reminder that repeats every day at [hour]:[minute].
class ReminderItem {
  const ReminderItem({
    required this.id,
    required this.title,
    required this.body,
    required this.hour,
    required this.minute,
  });
  final int id;
  final String title;
  final String body;
  final int hour;
  final int minute;
}

/// Daily reminders shown by the phone, even when the app is closed.
class NotificationService {
  NotificationService._();
  static final NotificationService instance = NotificationService._();

  final FlutterLocalNotificationsPlugin _plugin = FlutterLocalNotificationsPlugin();
  bool _ready = false;

  static const NotificationDetails _details = NotificationDetails(
    android: AndroidNotificationDetails(
      'reminders',
      'Reminders',
      channelDescription: 'Meal, medication and habit reminders',
      importance: Importance.high,
      priority: Priority.high,
    ),
    iOS: DarwinNotificationDetails(),
  );

  Future<void> init() async {
    if (_ready) return;
    tzdata.initializeTimeZones();
    try {
      final name = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(name));
    } catch (e) {
      debugPrint('Timezone lookup failed, using Cairo: $e');
      tz.setLocalLocation(tz.getLocation('Africa/Cairo'));
    }
    const android = AndroidInitializationSettings('@mipmap/ic_launcher');
    const ios = DarwinInitializationSettings(
      requestAlertPermission: false,
      requestBadgePermission: false,
      requestSoundPermission: false,
    );
    await _plugin.initialize(
      const InitializationSettings(android: android, iOS: ios),
    );
    _ready = true;
  }

  /// Asks for the "show notifications" permission (Android 13+).
  /// Returns false if the user said no.
  Future<bool> requestPermission() async {
    await init();
    final android = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    final granted = await android?.requestNotificationsPermission();
    final ios = _plugin.resolvePlatformSpecificImplementation<
        IOSFlutterLocalNotificationsPlugin>();
    final iosGranted =
        await ios?.requestPermissions(alert: true, badge: true, sound: true);
    return (granted ?? true) && (iosGranted ?? true);
  }

  tz.TZDateTime _next(int hour, int minute) {
    final now = tz.TZDateTime.now(tz.local);
    var at = tz.TZDateTime(tz.local, now.year, now.month, now.day, hour, minute);
    if (!at.isAfter(now)) at = at.add(const Duration(days: 1));
    return at;
  }

  /// Replaces every scheduled reminder with [items].
  Future<void> schedule(List<ReminderItem> items) async {
    await init();
    await _plugin.cancelAll();
    for (final r in items) {
      await _plugin.zonedSchedule(
        r.id,
        r.title,
        r.body,
        _next(r.hour, r.minute),
        _details,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        matchDateTimeComponents: DateTimeComponents.time,
      );
    }
  }

  Future<void> cancelAll() async {
    await init();
    await _plugin.cancelAll();
  }

  Future<void> showTest() async {
    await init();
    await _plugin.show(
      9999,
      tr('NutriVerse'),
      tr('Reminders are working.'),
      _details,
    );
  }
}
