import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tz_data;

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FlutterLocalNotificationsPlugin _plugin = FlutterLocalNotificationsPlugin();

  Future<void> init() async {
    tz_data.initializeTimeZones();

    const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosSettings = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    await _plugin.initialize(
      settings: const InitializationSettings(android: androidSettings, iOS: iosSettings),
    );
  }

  Future<void> requestPermission() async {
    await _plugin
        .resolvePlatformSpecificImplementation<IOSFlutterLocalNotificationsPlugin>()
        ?.requestPermissions(alert: true, badge: true, sound: true);

    await _plugin
        .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
        ?.requestNotificationsPermission();
  }

  // ── Notification IDs ──────────────────────────────────────
  static const int _stepReminderId    = 1;
  static const int _workoutReminderId = 2;
  static const int _goalAchievedId    = 3;
  // Hydration uses IDs 100–123 (one per hour slot)
  // Inactivity uses ID 200

  // ── Cancel helpers ────────────────────────────────────────
  Future<void> cancelAll() => _plugin.cancelAll();

  Future<void> cancelStep()      => _plugin.cancel(id: _stepReminderId);
  Future<void> cancelWorkout()   => _plugin.cancel(id: _workoutReminderId);
  Future<void> cancelGoal()      => _plugin.cancel(id: _goalAchievedId);
  Future<void> cancelHydration() async {
    for (int i = 100; i < 124; i++) await _plugin.cancel(id: i);
  }
  Future<void> cancelInactivity() => _plugin.cancel(id: 200);

  // ── Step goal reminder ────────────────────────────────────
  Future<void> scheduleStepReminder(int hour, int minute) async {
    await cancelStep();
    await _plugin.zonedSchedule(
      id: _stepReminderId,
      title: '👟 Step Goal Reminder',
      body: "Don't forget your daily step goal — let's get moving!",
      scheduledDate: _nextInstanceOf(hour, minute),
      notificationDetails: _notifDetails('Steps', 'Daily step goal reminder'),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      matchDateTimeComponents: DateTimeComponents.time,
    );
  }

  // ── Workout reminder ──────────────────────────────────────
  Future<void> scheduleWorkoutReminder(int hour, int minute) async {
    await cancelWorkout();
    await _plugin.zonedSchedule(
      id: _workoutReminderId,
      title: '💪 Workout Time',
      body: "Your workout is scheduled — time to crush it!",
      scheduledDate: _nextInstanceOf(hour, minute),
      notificationDetails: _notifDetails('Workouts', 'Daily workout reminder'),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      matchDateTimeComponents: DateTimeComponents.time,
    );
  }

  // ── Goal achieved (fire once immediately) ─────────────────
  Future<void> fireGoalAchieved() async {
    await _plugin.show(
      id: _goalAchievedId,
      title: '🎉 Daily Goal Achieved!',
      body: 'Amazing work — you hit your step goal today!',
      notificationDetails: _notifDetails('Goals', 'Goal achievement celebration'),
    );
  }

  // ── Hydration reminders ───────────────────────────────────
  Future<void> scheduleHydrationReminders(
      int startHour, int startMinute, int intervalHours) async {
    await cancelHydration();
    int id = 100;
    int hour = startHour;
    while (hour < 24 && id < 124) {
      await _plugin.zonedSchedule(
        id: id++,
        title: '💧 Time to Hydrate',
        body: 'Keep it up — drink a glass of water now!',
        scheduledDate: _nextInstanceOf(hour, startMinute),
        notificationDetails: _notifDetails('Hydration', 'Hydration reminders'),
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        matchDateTimeComponents: DateTimeComponents.time,
      );
      hour += intervalHours;
    }
  }

  // ── Inactivity nudge ──────────────────────────────────────
  Future<void> scheduleInactivityNudge(int afterHours) async {
    await cancelInactivity();
    final trigger = tz.TZDateTime.now(tz.local).add(Duration(hours: afterHours));
    await _plugin.zonedSchedule(
      id: 200,
      title: '🪑 Still Going?',
      body: "You've been inactive for a while — a short walk does wonders!",
      scheduledDate: trigger,
      notificationDetails: _notifDetails('Activity', 'Inactivity nudge'),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
    );
  }

  // ── Helpers ───────────────────────────────────────────────
  tz.TZDateTime _nextInstanceOf(int hour, int minute) {
    final now = tz.TZDateTime.now(tz.local);
    var scheduled = tz.TZDateTime(tz.local, now.year, now.month, now.day, hour, minute);
    if (scheduled.isBefore(now)) {
      scheduled = scheduled.add(const Duration(days: 1));
    }
    return scheduled;
  }

  NotificationDetails _notifDetails(String channelId, String channelName) {
    return NotificationDetails(
      android: AndroidNotificationDetails(
        channelId,
        channelName,
        importance: Importance.high,
        priority: Priority.high,
      ),
      iOS: const DarwinNotificationDetails(),
    );
  }
}