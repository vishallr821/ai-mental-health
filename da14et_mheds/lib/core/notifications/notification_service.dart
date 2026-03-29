import 'dart:io';

import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

import '../database/database_helper.dart';

class NotificationService {
  NotificationService._();

  static final NotificationService instance = NotificationService._();

  static const int dailyCheckinNotificationId = 1;
  static const int highRiskNotificationId = 2;
  static const int streakAtRiskNotificationId = 3;

  static const String _notifPermissionAskedKey =
      'notification_permission_asked';
  static const String _notifPermissionGrantedKey =
      'notification_permission_granted';
  static const String _notificationsEnabledKey = 'notifications_enabled';
  static const String _lastStreakAlertDateKey = 'last_streak_alert_date';

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  Future<void> initialize() async {
    tz.initializeTimeZones();

    const AndroidInitializationSettings androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');
    const DarwinInitializationSettings iOSSettings =
        DarwinInitializationSettings();

    const InitializationSettings settings = InitializationSettings(
      android: androidSettings,
      iOS: iOSSettings,
    );

    await _plugin.initialize(settings);

    if (Platform.isAndroid) {
      const AndroidNotificationChannel channel = AndroidNotificationChannel(
        'wellness_reminders',
        'Wellness Reminders',
        description: 'Notifications for mental health reminders',
        importance: Importance.high,
      );

      await _plugin
          .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>()
          ?.createNotificationChannel(channel);
    }

    if (await isNotificationsEnabled()) {
      await scheduleDailyCheckinReminder();
    }
  }

  Future<bool> isNotificationsEnabled() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_notificationsEnabledKey) ?? true;
  }

  Future<void> setNotificationsEnabled(bool enabled) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_notificationsEnabledKey, enabled);

    if (!enabled) {
      await _plugin.cancelAll();
      return;
    }

    await scheduleDailyCheckinReminder();
    await evaluateAndFireStreakAtRisk();
  }

  Future<bool> isPermissionGranted() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_notifPermissionGrantedKey) ?? false;
  }

  Future<bool> requestPermissionIfNeeded() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final bool asked = prefs.getBool(_notifPermissionAskedKey) ?? false;
    if (asked) {
      return prefs.getBool(_notifPermissionGrantedKey) ?? false;
    }

    bool granted = false;

    if (Platform.isAndroid) {
      final PermissionStatus status = await Permission.notification.request();
      granted = status.isGranted;
    }

    if (Platform.isIOS) {
      final bool? iosGranted = await _plugin
          .resolvePlatformSpecificImplementation<
              IOSFlutterLocalNotificationsPlugin>()
          ?.requestPermissions(alert: true, badge: true, sound: true);
      granted = iosGranted ?? false;
    }

    await prefs.setBool(_notifPermissionAskedKey, true);
    await prefs.setBool(_notifPermissionGrantedKey, granted);

    if (granted && await isNotificationsEnabled()) {
      await scheduleDailyCheckinReminder();
    }

    return granted;
  }

  Future<void> scheduleDailyCheckinReminder() async {
    if (!await isNotificationsEnabled()) {
      return;
    }

    await _plugin.cancel(dailyCheckinNotificationId);

    final tz.TZDateTime now = tz.TZDateTime.now(tz.local);
    tz.TZDateTime next8pm = tz.TZDateTime(
      tz.local,
      now.year,
      now.month,
      now.day,
      20,
    );

    if (next8pm.isBefore(now)) {
      next8pm = next8pm.add(const Duration(days: 1));
    }

    const NotificationDetails details = NotificationDetails(
      android: AndroidNotificationDetails(
        'wellness_reminders',
        'Wellness Reminders',
        channelDescription: 'Notifications for mental health reminders',
        importance: Importance.high,
        priority: Priority.high,
      ),
      iOS: DarwinNotificationDetails(),
    );

    await _plugin.zonedSchedule(
      dailyCheckinNotificationId,
      'Time for your daily check-in 🌙',
      'Take 2 minutes to log your mood and sleep',
      next8pm,
      details,
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      matchDateTimeComponents: DateTimeComponents.time,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
    );
  }

  Future<void> showHighRiskAlert(String alertMessage) async {
    if (!await isNotificationsEnabled()) {
      return;
    }

    const NotificationDetails details = NotificationDetails(
      android: AndroidNotificationDetails(
        'wellness_reminders',
        'Wellness Reminders',
        channelDescription: 'Notifications for mental health reminders',
        importance: Importance.high,
        priority: Priority.high,
      ),
      iOS: DarwinNotificationDetails(),
    );

    await _plugin.show(
      highRiskNotificationId,
      'Mental health alert',
      alertMessage,
      details,
    );
  }

  Future<void> evaluateAndFireStreakAtRisk() async {
    if (!await isNotificationsEnabled()) {
      return;
    }

    final int streak = await DatabaseHelper.instance.getCheckinStreak();
    final bool checkedInToday =
        (await DatabaseHelper.instance.getTodayDailyLog()) != null;

    final DateTime now = DateTime.now();
    if (streak < 3 || checkedInToday || now.hour < 21) {
      return;
    }

    final String todayKey = '${now.year}-${now.month}-${now.day}';
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final String lastFired = prefs.getString(_lastStreakAlertDateKey) ?? '';
    if (lastFired == todayKey) {
      return;
    }

    const NotificationDetails details = NotificationDetails(
      android: AndroidNotificationDetails(
        'wellness_reminders',
        'Wellness Reminders',
        channelDescription: 'Notifications for mental health reminders',
        importance: Importance.high,
        priority: Priority.high,
      ),
      iOS: DarwinNotificationDetails(),
    );

    await _plugin.show(
      streakAtRiskNotificationId,
      'Streak at risk',
      'You\'ve built a $streak-day streak. Check in before bed to keep it going.',
      details,
    );

    await prefs.setString(_lastStreakAlertDateKey, todayKey);
  }
}
