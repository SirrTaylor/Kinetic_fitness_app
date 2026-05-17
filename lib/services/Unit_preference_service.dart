import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum UnitSystem { metric, imperial }

class UnitPreferenceService extends ChangeNotifier {
  UnitSystem _unitSystem = UnitSystem.metric;

  UnitPreferenceService() {
    _load();
  }

  UnitSystem get unitSystem => _unitSystem;
  bool get isImperial => _unitSystem == UnitSystem.imperial;
  bool get isMetric => _unitSystem == UnitSystem.metric;

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString('unit_system') ?? 'metric';
    _unitSystem = saved == 'imperial' ? UnitSystem.imperial : UnitSystem.metric;
    notifyListeners();
  }

  Future<void> setUnitSystem(UnitSystem system) async {
    _unitSystem = system;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('unit_system', system == UnitSystem.imperial ? 'imperial' : 'metric');
    notifyListeners();
  }

  // ── Display formatters ────────────────────────────────────

  // cm → "5ft 11in" or "180 cm"
  String formatHeight(double? heightCm) {
    if (heightCm == null) return 'N/A';
    if (isImperial) {
      final totalInches = heightCm / 2.54;
      final feet = totalInches ~/ 12;
      final inches = (totalInches % 12).round();
      return '${feet}ft ${inches}in';
    }
    return '${heightCm.toStringAsFixed(0)} cm';
  }

  // kg → "180.8 lbs" or "82.0 kg"
  String formatWeight(double? weightKg) {
    if (weightKg == null) return 'N/A';
    if (isImperial) {
      final lbs = weightKg * 2.20462;
      return '${lbs.toStringAsFixed(1)} lbs';
    }
    return '${weightKg.toStringAsFixed(1)} kg';
  }

  // ── Input → Supabase converters ───────────────────────────

  // Imperial height: user enters feet and inches separately
  // Pass feet and inches as ints → returns cm
  double feetInchesToCm(int feet, int inches) {
    return (feet * 12 + inches) * 2.54;
  }

  // Metric height: just pass cm through
  double heightToCm(double cm) => cm;

  // lbs → kg
  double lbsToKg(double lbs) => lbs / 2.20462;

  // kg → kg (passthrough)
  double kgToKg(double kg) => kg;
}