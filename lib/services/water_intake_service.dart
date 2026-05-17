import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class WaterIntakeService extends ChangeNotifier {
  double _currentIntake = 0; // in ml
  double _dailyGoal = 2500; // default 2.5L
  
  WaterIntakeService() {
    _loadData();
    _loadTodayIntake();
  }
  
  double get currentIntake => _currentIntake;
  double get dailyGoal => _dailyGoal;
  double get progress => (_currentIntake / _dailyGoal).clamp(0.0, 1.0);
  double get remaining => (_dailyGoal - _currentIntake).clamp(0.0, _dailyGoal);
  
  Future<void> _loadData() async {
    final prefs = await SharedPreferences.getInstance();
    _dailyGoal = prefs.getDouble('water_daily_goal') ?? 2500;
    notifyListeners();
  }
  
  Future<void> _loadTodayIntake() async {
    final user = Supabase.instance.client.auth.currentUser;
    if (user == null) return;
    
    final today = DateTime.now().toIso8601String().split('T')[0];
    
    try {
      final response = await Supabase.instance.client
          .from('water_intake')
          .select('amount_ml, recorded_at')
          .eq('user_id', user.id)
          .gte('recorded_at', '${today}T00:00:00')
          .lte('recorded_at', '${today}T23:59:59');
      
      double total = 0;
      for (var record in response) {
        total += (record['amount_ml'] ?? 0).toDouble();
      }
      _currentIntake = total;
      notifyListeners();
    } catch (e) {
      debugPrint('Error loading water intake: $e');
    }
  }
  
  Future<void> addWater(double ml) async {
    final user = Supabase.instance.client.auth.currentUser;
    if (user == null) return;
    
    try {
      await Supabase.instance.client.from('water_intake').insert({
        'user_id': user.id,
        'amount_ml': ml,
        'recorded_at': DateTime.now().toIso8601String(),
      });
      
      _currentIntake += ml;
      notifyListeners();
    } catch (e) {
      debugPrint('Error adding water: $e');
    }
  }
  
  Future<void> setDailyGoal(double goal) async {
    _dailyGoal = goal;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble('water_daily_goal', goal);
    notifyListeners();
  }
  
  Future<void> resetToday() async {
    final user = Supabase.instance.client.auth.currentUser;
    if (user == null) return;
    
    final today = DateTime.now().toIso8601String().split('T')[0];
    
    try {
      await Supabase.instance.client
          .from('water_intake')
          .delete()
          .eq('user_id', user.id)
          .gte('recorded_at', '${today}T00:00:00')
          .lte('recorded_at', '${today}T23:59:59');
      
      _currentIntake = 0;
      notifyListeners();
    } catch (e) {
      debugPrint('Error resetting water: $e');
    }
  }
}