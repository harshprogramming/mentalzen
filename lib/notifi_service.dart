import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

class NotificationService {
  NotificationService._internal();

  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  /// Initialize notification
  Future<void> initNotification() async {
    // Setup timezone 
    tz_data.initializeTimeZones();
    
    tz.setLocalLocation(tz.getLocation('America/New_York'));

    const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosInit = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    const settings = InitializationSettings(
      android: androidInit,
      iOS: iosInit,
    );

    await _plugin.initialize(settings);
  }

  NotificationDetails _details() {
    return const NotificationDetails(
      android: AndroidNotificationDetails(
        'reminders_channel', 
        'Reminders',         
        channelDescription: 'Scheduled wellness reminders',
        importance: Importance.max,
        priority: Priority.high,
      ),
      iOS: DarwinNotificationDetails(),
    );
  }


  /// Scheduled notification
  Future<void> scheduleNotification({
    required int id,
    required String title,
    required String body,
    required DateTime scheduledDate,
  }) async {
    // Establish timezone datetime
    final tzLocation = tz.getLocation('America/New_York');
    final tz.TZDateTime tzDateTime =
        tz.TZDateTime.from(scheduledDate, tzLocation);

    final now = tz.TZDateTime.now(tzLocation);
    final effectiveTime =
        tzDateTime.isBefore(now) ? now.add(const Duration(seconds: 5)) : tzDateTime;

    await _plugin.zonedSchedule(
      id,
      title,
      body,
      effectiveTime,
      _details(),
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      matchDateTimeComponents: DateTimeComponents.dateAndTime,
      payload: 'reminder',
    );
  }
}
