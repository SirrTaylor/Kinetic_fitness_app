import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/workout_model.dart';

class CustomWorkoutService extends ChangeNotifier {
  List<CustomWorkout> _workouts = [];
  int _totalWorkoutsCompleted = 0;
  
  List<CustomWorkout> get workouts => _workouts;
  int get totalWorkoutsCompleted => _totalWorkoutsCompleted;
  
  CustomWorkoutService() {
    _loadWorkouts();
    _loadTotalWorkouts();
  }
  
  Future<void> _loadWorkouts() async {
    final prefs = await SharedPreferences.getInstance();
    final workoutsJson = prefs.getStringList('custom_workouts') ?? [];
    _workouts = workoutsJson
        .map((jsonString) => CustomWorkout.fromJson(jsonDecode(jsonString)))
        .toList();
    notifyListeners();
  }
  
  Future<void> _loadTotalWorkouts() async {
    final prefs = await SharedPreferences.getInstance();
    _totalWorkoutsCompleted = prefs.getInt('total_workouts_completed') ?? 0;
    notifyListeners();
  }
  
  Future<void> addWorkout(CustomWorkout workout) async {
    _workouts.add(workout);
    await _saveWorkouts();
    notifyListeners();
  }
  
  Future<void> updateWorkout(CustomWorkout workout) async {
    final index = _workouts.indexWhere((w) => w.id == workout.id);
    if (index != -1) {
      _workouts[index] = workout;
      await _saveWorkouts();
      notifyListeners();
    }
  }
  
  Future<void> deleteWorkout(String id) async {
    _workouts.removeWhere((w) => w.id == id);
    await _saveWorkouts();
    notifyListeners();
  }
  
  Future<void> _saveWorkouts() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonList = _workouts.map((w) => jsonEncode(w.toJson())).toList();
    await prefs.setStringList('custom_workouts', jsonList);
  }
  
  List<CustomWorkout> getTodaysWorkouts() {
    final today = DateTime.now().weekday - 1;
    return _workouts.where((w) => w.scheduleDays.contains(today)).toList();
  }

  Future<void> completeWorkout(String workoutId, int durationSeconds) async {
    _totalWorkoutsCompleted++;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('total_workouts_completed', _totalWorkoutsCompleted);
    notifyListeners();
  }
}