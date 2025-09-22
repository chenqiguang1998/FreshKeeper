import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;

class NotificationService {
  final FlutterLocalNotificationsPlugin _plugin = FlutterLocalNotificationsPlugin();

  Future<void> init() async {
    final android = AndroidInitializationSettings('@mipmap/ic_launcher');
    final ios = DarwinInitializationSettings();
    await _plugin.initialize(InitializationSettings(android: android, iOS: ios));
  }

  Future<void> showNow(String id, String title, String body) async {
    final details = NotificationDetails(
      android: AndroidNotificationDetails(
        'expiry_channel',
        'Expiry',
        channelDescription: '保质期提醒',
        importance: Importance.max,
      ),
      iOS: DarwinNotificationDetails()  // Use DarwinNotificationDetails for iOS notification details
    );
    await _plugin.show(id.hashCode, title, body, details);
  }

  Future<void> schedule(String id, String title, String body, DateTime at) async {
    final details = NotificationDetails(
      android: AndroidNotificationDetails(
        'expiry_channel',
        'Expiry',
        channelDescription: '保质期提醒',
        importance: Importance.max,
      ),
      iOS: DarwinNotificationDetails()  // Use DarwinNotificationDetails for iOS notification details
    );
    await _plugin.zonedSchedule(
      id.hashCode,
      title,
      body,
      tz.TZDateTime.from(at, tz.local),
      details,
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
    );
  }
}