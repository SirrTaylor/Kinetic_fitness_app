import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'notification_service.dart';

class NotificationPreferencesService extends ChangeNotifier {
  String? _userId;

  // ── Toggles ───────────────────────────────────────────────
  bool stepEnabled      = false;
  bool hydrationEnabled = false;
  bool workoutEnabled   = false;
  bool goalEnabled      = false;
  bool inactivityEnabled = false;

  // ── Times (hour + minute) ─────────────────────────────────
  TimeOfDay stepTime      = const TimeOfDay(hour: 9,  minute: 0);
  TimeOfDay hydrationTime = const TimeOfDay(hour: 8,  minute: 0);
  TimeOfDay workoutTime   = const TimeOfDay(hour: 7,  minute: 0);

  // ── Intervals ─────────────────────────────────────────────
  int hydrationIntervalHours = 2; // every 2 hours
  int inactivityHours        = 2; // nudge after 2 hours still

  final _notifService = NotificationService();

  NotificationPreferencesService() {
    _load();
  }

  String _key(String name) => '${_userId}__notif_$name';

  // ── Load from SharedPreferences then sync from Supabase ───
  Future<void> _load() async {
    _userId = Supabase.instance.client.auth.currentUser?.id;
    if (_userId == null) return;

    // Load local cache first so UI is instant
    final prefs = await SharedPreferences.getInstance();
    _readFromPrefs(prefs);
    notifyListeners();

    // Then fetch from Supabase and overwrite
    try {
      final data = await Supabase.instance.client
          .from('profiles')
          .select('notification_settings')
          .eq('id', _userId!)
          .maybeSingle();

      if (data != null && data['notification_settings'] != null) {
        final map = Map<String, dynamic>.from(data['notification_settings']);
        _applyMap(map);
        await _saveToPrefs(prefs); // keep local cache in sync
        notifyListeners();
      }
    } catch (e) {
      debugPrint('NotificationPreferencesService: Supabase load failed — $e');
    }
  }

  void _readFromPrefs(SharedPreferences prefs) {
    stepEnabled       = prefs.getBool(_key('step_on'))       ?? false;
    hydrationEnabled  = prefs.getBool(_key('hydration_on'))  ?? false;
    workoutEnabled    = prefs.getBool(_key('workout_on'))     ?? false;
    goalEnabled       = prefs.getBool(_key('goal_on'))        ?? false;
    inactivityEnabled = prefs.getBool(_key('inactivity_on')) ?? false;

    stepTime      = _parseTime(prefs.getString(_key('step_time')),      const TimeOfDay(hour: 9, minute: 0));
    hydrationTime = _parseTime(prefs.getString(_key('hydration_time')), const TimeOfDay(hour: 8, minute: 0));
    workoutTime   = _parseTime(prefs.getString(_key('workout_time')),   const TimeOfDay(hour: 7, minute: 0));

    hydrationIntervalHours = prefs.getInt(_key('hydration_interval')) ?? 2;
    inactivityHours        = prefs.getInt(_key('inactivity_hours'))   ?? 2;
  }

  void _applyMap(Map<String, dynamic> map) {
    stepEnabled       = map['step_on']       ?? stepEnabled;
    hydrationEnabled  = map['hydration_on']  ?? hydrationEnabled;
    workoutEnabled    = map['workout_on']     ?? workoutEnabled;
    goalEnabled       = map['goal_on']        ?? goalEnabled;
    inactivityEnabled = map['inactivity_on'] ?? inactivityEnabled;

    stepTime      = _parseTime(map['step_time'],      stepTime);
    hydrationTime = _parseTime(map['hydration_time'], hydrationTime);
    workoutTime   = _parseTime(map['workout_time'],   workoutTime);

    hydrationIntervalHours = map['hydration_interval'] ?? hydrationIntervalHours;
    inactivityHours        = map['inactivity_hours']   ?? inactivityHours;
  }

  Map<String, dynamic> _toMap() => {
    'step_on':            stepEnabled,
    'hydration_on':       hydrationEnabled,
    'workout_on':         workoutEnabled,
    'goal_on':            goalEnabled,
    'inactivity_on':      inactivityEnabled,
    'step_time':          _timeToString(stepTime),
    'hydration_time':     _timeToString(hydrationTime),
    'workout_time':       _timeToString(workoutTime),
    'hydration_interval': hydrationIntervalHours,
    'inactivity_hours':   inactivityHours,
  };

  Future<void> _saveToPrefs(SharedPreferences prefs) async {
    await prefs.setBool(_key('step_on'),       stepEnabled);
    await prefs.setBool(_key('hydration_on'),  hydrationEnabled);
    await prefs.setBool(_key('workout_on'),    workoutEnabled);
    await prefs.setBool(_key('goal_on'),       goalEnabled);
    await prefs.setBool(_key('inactivity_on'), inactivityEnabled);
    await prefs.setString(_key('step_time'),      _timeToString(stepTime));
    await prefs.setString(_key('hydration_time'), _timeToString(hydrationTime));
    await prefs.setString(_key('workout_time'),   _timeToString(workoutTime));
    await prefs.setInt(_key('hydration_interval'), hydrationIntervalHours);
    await prefs.setInt(_key('inactivity_hours'),   inactivityHours);
  }

  // ── Persist both locally and to Supabase, then reschedule ─
  Future<void> _persist() async {
    if (_userId == null) return;

    final prefs = await SharedPreferences.getInstance();
    await _saveToPrefs(prefs);

    try {
      await Supabase.instance.client
          .from('profiles')
          .update({'notification_settings': _toMap()})
          .eq('id', _userId!);
    } catch (e) {
      debugPrint('NotificationPreferencesService: Supabase save failed — $e');
    }

    await _rescheduleAll();
    notifyListeners();
  }

  // ── Public setters ────────────────────────────────────────
  Future<void> setStepEnabled(bool v)       async { stepEnabled = v;       await _persist(); }
  Future<void> setHydrationEnabled(bool v)  async { hydrationEnabled = v;  await _persist(); }
  Future<void> setWorkoutEnabled(bool v)    async { workoutEnabled = v;     await _persist(); }
  Future<void> setGoalEnabled(bool v)       async { goalEnabled = v;        await _persist(); }
  Future<void> setInactivityEnabled(bool v) async { inactivityEnabled = v;  await _persist(); }

  Future<void> setStepTime(TimeOfDay t)      async { stepTime = t;      await _persist(); }
  Future<void> setHydrationTime(TimeOfDay t) async { hydrationTime = t; await _persist(); }
  Future<void> setWorkoutTime(TimeOfDay t)   async { workoutTime = t;   await _persist(); }

  Future<void> setHydrationInterval(int h) async { hydrationIntervalHours = h; await _persist(); }
  Future<void> setInactivityHours(int h)   async { inactivityHours = h;        await _persist(); }

  // ── Reschedule everything based on current prefs ──────────
  Future<void> _rescheduleAll() async {
    if (stepEnabled) {
      await _notifService.scheduleStepReminder(stepTime.hour, stepTime.minute);
    } else {
      await _notifService.cancelStep();
    }

    if (hydrationEnabled) {
      await _notifService.scheduleHydrationReminders(
          hydrationTime.hour, hydrationTime.minute, hydrationIntervalHours);
    } else {
      await _notifService.cancelHydration();
    }

    if (workoutEnabled) {
      await _notifService.scheduleWorkoutReminder(workoutTime.hour, workoutTime.minute);
    } else {
      await _notifService.cancelWorkout();
    }

    if (!goalEnabled)       await _notifService.cancelGoal();
    if (!inactivityEnabled) await _notifService.cancelInactivity();
  }

  // ── Helpers ───────────────────────────────────────────────
  TimeOfDay _parseTime(dynamic raw, TimeOfDay fallback) {
    if (raw == null) return fallback;
    final parts = raw.toString().split(':');
    if (parts.length != 2) return fallback;
    return TimeOfDay(
      hour:   int.tryParse(parts[0]) ?? fallback.hour,
      minute: int.tryParse(parts[1]) ?? fallback.minute,
    );
  }

  String _timeToString(TimeOfDay t) =>
      '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';

  String formatTime(TimeOfDay t) {
    final h = t.hourOfPeriod == 0 ? 12 : t.hourOfPeriod;
    final m = t.minute.toString().padLeft(2, '0');
    final period = t.period == DayPeriod.am ? 'AM' : 'PM';
    return '$h:$m $period';
  }
}