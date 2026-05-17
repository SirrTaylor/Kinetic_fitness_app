import 'dart:async';
import 'package:flutter/material.dart';
import 'package:pedometer/pedometer.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class StepCounterService extends ChangeNotifier {
  int _todaySteps = 0;
  int _dailyGoal = 10000;
  String _status = 'stopped';
  double _strideLength = 0.762; // metres — fallback average
  bool _isAvailable = false;

  int? _baseline;
  bool _baselineSet = false;

  int _lastRawSteps = 0;
  DateTime _lastReadingTime = DateTime.now();
  double _stepsPerSecond = 0;

  Timer? _stopTimer;
  StreamSubscription<StepCount>? _subscription;
  String? _userId;

  StepCounterService() {
    _init();
  }

  int get todaySteps => _todaySteps;
  int get dailyGoal => _dailyGoal;
  double get progress => (_todaySteps / _dailyGoal).clamp(0.0, 1.0);
  String get status => _status;
  double get distanceKm => (_todaySteps * _strideLength) / 1000;
  bool get isAvailable => _isAvailable;

  String _key(String name) => '${_userId}__$name';

  /// Maps height in cm to an average stride length in metres.
  /// Ranges based on published biomechanics research (stride ≈ height × 0.413–0.415).
  static double _strideFromHeightCm(double heightCm) {
    if (heightCm <= 0) return 0.762; // unknown — use population average
    if (heightCm < 150) return 0.594; // under 4′11″
    if (heightCm < 158) return 0.630; // 4′11″ – 5′2″
    if (heightCm < 165) return 0.658; // 5′2″ – 5′5″
    if (heightCm < 172) return 0.686; // 5′5″ – 5′8″
    if (heightCm < 180) return 0.714; // 5′8″ – 5′11″
    if (heightCm < 188) return 0.744; // 5′11″ – 6′2″
    return 0.775;                     // 6′2″ and above
  }

  Future<void> _init() async {
    _userId = Supabase.instance.client.auth.currentUser?.id;

    if (_userId == null) {
      debugPrint('StepCounterService: no user logged in, skipping init.');
      return;
    }

    await _loadPrefs();
    await _loadStrideFromProfile();
    await _startListening();
  }

  Future<void> _loadPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    _dailyGoal = prefs.getInt(_key('step_goal')) ?? 10000;

    final today = _todayString();
    final savedDate = prefs.getString(_key('step_date')) ?? '';

    if (savedDate == today) {
      final saved = prefs.getInt(_key('step_baseline'));
      if (saved != null) {
        _baseline = saved;
        _baselineSet = true;
      }
      final savedSteps = prefs.getInt(_key('step_count'));
      if (savedSteps != null) {
        _todaySteps = savedSteps;
        notifyListeners();
      }
    }
  }

  /// Reads height_cm from the user's Supabase profile and derives stride length.
  Future<void> _loadStrideFromProfile() async {
    try {
      final data = await Supabase.instance.client
          .from('profiles')
          .select('height_cm')
          .eq('id', _userId!)
          .maybeSingle();

      if (data != null && data['height_cm'] != null) {
        final heightCm = (data['height_cm'] as num).toDouble();
        _strideLength = _strideFromHeightCm(heightCm);
        notifyListeners();
      }
    } catch (e) {
      debugPrint('StepCounterService: could not load height — $e');
      // Keep the fallback 0.762 m
    }
  }

  /// Call this from settings after the user saves a new height,
  /// so the distance updates immediately without needing a restart.
  void updateStrideFromHeight(double heightCm) {
    _strideLength = _strideFromHeightCm(heightCm);
    notifyListeners();
  }

  Future<void> _startListening() async {
    try {
      // Go straight to stepCountStream — pedestrianStatusStream fails on
      // many Samsung/Android devices even when the hardware works fine.
      _subscription = Pedometer.stepCountStream.listen(
        _onStepCount,
        onError: _onStepError,
        cancelOnError: false,
      );
      // Optimistically mark as available — _onStepError will flip it if needed
      _isAvailable = true;
      notifyListeners();
    } catch (e) {
      debugPrint('Pedometer not available: $e');
      _isAvailable = false;
      _status = 'unavailable';
      notifyListeners();
    }
  }

  Future<void> _onStepCount(StepCount event) async {
    if (_userId == null) return;

    final rawSteps = event.steps;
    final now = DateTime.now();
    final today = _todayString();
    final prefs = await SharedPreferences.getInstance();
    final savedDate = prefs.getString(_key('step_date')) ?? '';

    if (!_baselineSet || savedDate != today) {
      _baseline = rawSteps;
      _baselineSet = true;
      _lastRawSteps = rawSteps;
      _lastReadingTime = now;
      await prefs.setString(_key('step_date'), today);
      await prefs.setInt(_key('step_baseline'), rawSteps);
      await prefs.setInt(_key('step_count'), 0);
      notifyListeners();
      return;
    }

    final secondsElapsed = now.difference(_lastReadingTime).inMilliseconds / 1000.0;
    if (secondsElapsed > 0 && rawSteps > _lastRawSteps) {
      final stepDelta = rawSteps - _lastRawSteps;
      _stepsPerSecond = stepDelta / secondsElapsed;
      _updateStatus();
    }

    _lastRawSteps = rawSteps;
    _lastReadingTime = now;
    _todaySteps = (rawSteps - (_baseline ?? rawSteps)).clamp(0, 999999);

    await prefs.setInt(_key('step_count'), _todaySteps);
    await _syncToSupabase();

    _stopTimer?.cancel();
    _stopTimer = Timer(const Duration(seconds: 3), () {
      _stepsPerSecond = 0;
      _status = 'stopped';
      notifyListeners();
    });

    notifyListeners();
  }

  void _updateStatus() {
    if (_stepsPerSecond >= 2.8) {
      _status = 'running';
    } else if (_stepsPerSecond >= 1.5) {
      _status = 'walking';
    } else {
      _status = 'stopped';
    }
  }

  void _onStepError(error) {
    debugPrint('Step count error: $error');
    _isAvailable = false;
    _status = 'unavailable';
    notifyListeners();
  }

  /// Syncs today's step count to Supabase step_records table.
  Future<void> _syncToSupabase() async {
    if (_userId == null) return;

    final today = _todayString();

    try {
      await Supabase.instance.client.from('step_records').upsert({
        'user_id': _userId,
        'steps': _todaySteps,
        'date': today,
        'updated_at': DateTime.now().toIso8601String(),
      });
    } catch (e) {
      debugPrint('Supabase sync error: $e');
    }
  }

  Future<void> setDailyGoal(int goal) async {
    if (_userId == null) return;
    _dailyGoal = goal;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_key('step_goal'), goal);
    notifyListeners();
  }

  Future<void> reloadForCurrentUser() async {
    _stopTimer?.cancel();
    await _subscription?.cancel();
    _subscription = null;

    _todaySteps = 0;
    _dailyGoal = 10000;
    _status = 'stopped';
    _strideLength = 0.762;
    _baseline = null;
    _baselineSet = false;
    _stepsPerSecond = 0;
    _isAvailable = false;
    notifyListeners();

    await _init();
  }

  @override
  void dispose() {
    _stopTimer?.cancel();
    _subscription?.cancel();
    super.dispose();
  }

  String _todayString() {
    return DateTime.now().toIso8601String().split('T')[0];
  }
}