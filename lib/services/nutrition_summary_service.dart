import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class NutritionSummaryService extends ChangeNotifier {
  double _totalCalories = 0;
  double _dailyGoal = 2400;
  
  NutritionSummaryService() {
    _loadTodayCalories();
  }
  
  double get totalCalories => _totalCalories;
  double get dailyGoal => _dailyGoal;
  double get remaining => (_dailyGoal - _totalCalories).clamp(0, _dailyGoal);
  double get progress => (_totalCalories / _dailyGoal).clamp(0.0, 1.0);
  
  Future<void> _loadTodayCalories() async {
    final user = Supabase.instance.client.auth.currentUser;
    if (user == null) return;
    
    final today = DateTime.now().toIso8601String().split('T')[0];
    
    try {
      final response = await Supabase.instance.client
          .from('nutrition_records')
          .select('calories')
          .eq('user_id', user.id)
          .gte('recorded_at', '${today}T00:00:00')
          .lte('recorded_at', '${today}T23:59:59');
      
      double total = 0;
      for (var record in response) {
        total += (record['calories'] ?? 0).toDouble();
      }
      _totalCalories = total;
      notifyListeners();
    } catch (e) {
      debugPrint('Error loading calories: $e');
    }
  }
  
  Future<void> refresh() async {
    await _loadTodayCalories();
  }
}