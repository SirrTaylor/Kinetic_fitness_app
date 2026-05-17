import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter/material.dart';
import '../utilities/themes.dart';
import 'log_meal.dart';

class NutritionScreen extends StatefulWidget {
  const NutritionScreen({super.key});

  @override
  State<NutritionScreen> createState() => _NutritionScreenState();
}

class _NutritionScreenState extends State<NutritionScreen> {
  Future<Map<String, dynamic>> _getDailyStats() async {
    final user = Supabase.instance.client.auth.currentUser;
    final today = DateTime.now().toIso8601String().split('T')[0];

    // Fetch calorie goal from user profile, fallback to 2400
    double calorieTarget = 2400;
    try {
      final profile = await Supabase.instance.client
          .from('profiles')
          .select('calorie_goal')
          .eq('id', user!.id)
          .maybeSingle();
      if (profile != null && profile['calorie_goal'] != null) {
        calorieTarget = (profile['calorie_goal'] as num).toDouble();
      }
    } catch (_) {}

    final response = await Supabase.instance.client
        .from('nutrition_records')
        .select()
        .eq('user_id', user!.id)
        .gte('recorded_at', '${today}T00:00:00')
        .lte('recorded_at', '${today}T23:59:59')
        .order('recorded_at', ascending: true);

    final List meals = response as List;

    double totalKcal = 0;
    double totalProtein = 0;
    double totalCarbs = 0;
    double totalFat = 0;
    double totalFiber = 0;
    for (var meal in meals) {
      totalKcal += (meal['calories'] ?? 0);
      totalProtein += (meal['protein_g'] ?? 0);
      totalCarbs += (meal['carbs_g'] ?? 0);
      totalFat += (meal['fat_g'] ?? 0);
      totalFiber += (meal['fiber_g'] ?? 0);
    }

    return {
      'kcal': totalKcal,
      'protein': totalProtein,
      'carbs': totalCarbs,
      'fat': totalFat,
      'fiber': totalFiber,
      'meals': meals,
      'calorieTarget': calorieTarget,
    };
  }

  // Group meals by meal_type
  List _getMealsOfType(List meals, String type) {
    return meals.where((m) => m['meal_type'] == type).toList();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Map<String, dynamic>>(
      future: _getDailyStats(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return Center(child: Text('Error: ${snapshot.error}'));
        }

        final stats = snapshot.data!;
        final double kcal = stats['kcal'];
        final double protein = stats['protein'];
        final double carbs = stats['carbs'];
        final double fat = stats['fat'];
        final double fiber = stats['fiber'];
        final List meals = stats['meals'];
        final double calorieTarget = stats['calorieTarget'];
        final double remaining = (calorieTarget - kcal).clamp(0, calorieTarget);
        final double progress = (kcal / calorieTarget).clamp(0.0, 1.0);

        return RefreshIndicator(
          onRefresh: () async => setState(() {}),
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.only(left: 20, right: 20, top: 10, bottom: 130),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildCalorieProgressCard(kcal, remaining, progress, calorieTarget),
                const SizedBox(height: 20),

                _buildMacroCard(protein, carbs, fat, fiber),
                const SizedBox(height: 30),

                const Text('DAILY LOG', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900)),
                const SizedBox(height: 15),

                // Breakfast
                ..._buildMealSection(context, 'breakfast', meals),
                // Lunch
                ..._buildMealSection(context, 'lunch', meals),
                // Dinner
                ..._buildMealSection(context, 'dinner', meals),
                // Snacks
                ..._buildMealSection(context, 'snacks', meals),

                const SizedBox(height: 25),
              ],
            ),
          ),
        );
      },
    );
  }

  List<Widget> _buildMealSection(BuildContext context, String mealType, List meals) {
    final typeMeals = _getMealsOfType(meals, mealType);

    if (typeMeals.isEmpty) {
      return [
        GestureDetector(
          onTap: () async {
            await Navigator.push(context, MaterialPageRoute(
              builder: (context) => LogMealScreen(mealType: mealType),
            ));
            setState(() {}); // Refresh after logging
          },
          child: _buildEmptyMealCard(mealType[0].toUpperCase() + mealType.substring(1),'NOT LOGGED YET'),
        ),
        const SizedBox(height: 10),
      ];
    }

    return typeMeals.map<Widget>((meal) {
      final double kcal = (meal['calories'] ?? 0).toDouble();
      return _buildMealCard(
        mealType[0].toUpperCase() + mealType.substring(1),
        meal['food_name'] ?? 'Unknown',
        '${kcal.toStringAsFixed(0)} kcal',
        _formatTime(meal['recorded_at']),
      );
    }).toList();
  }

  String _formatTime(String? isoString) {
    if (isoString == null) return '';
    // Supabase returns UTC timestamps — append Z if missing so Dart parses correctly
    final normalized = isoString.endsWith('Z') ? isoString : '${isoString}Z';
    final dt = DateTime.tryParse(normalized)?.toLocal();
    if (dt == null) return '';
    final h = dt.hour % 12 == 0 ? 12 : dt.hour % 12;
    final m = dt.minute.toString().padLeft(2, '0');
    final period = dt.hour >= 12 ? 'PM' : 'AM';
    return '$h:$m $period';
  }

  Widget _buildCalorieProgressCard(double kcal, double remaining, double progress, double calorieTarget) {
    return Container(
      padding: const EdgeInsets.all(25),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(30),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 15)],
      ),
      child: Column(
        children: [
          Stack(
            alignment: Alignment.center,
            children: [
              SizedBox(
                height: 160,
                width: 160,
                child: CircularProgressIndicator(
                  value: progress,
                  strokeWidth: 12,
                  backgroundColor: Colors.grey.shade100,
                  valueColor: const AlwaysStoppedAnimation<Color>(AppColors.teal),
                ),
              ),
              Column(
                children: [
                  Text(remaining.toStringAsFixed(0), style: const TextStyle(fontSize: 32, fontWeight: FontWeight.w900)),
                  const Text('REMAINING', style: TextStyle(color: Colors.grey, fontSize: 10, fontWeight: FontWeight.bold)),
                ],
              ),
            ],
          ),
          const SizedBox(height: 30),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              Column(
                children: [
                  const Text('TARGET BASE', style: TextStyle(color: Colors.grey, fontSize: 9, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 5),
                  Text('${calorieTarget.toStringAsFixed(0)} kcal', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900)),
                ],
              ),
              Column(
                children: [
                  const Text('FOOD CONSUMED', style: TextStyle(color: Colors.grey, fontSize: 9, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 5),
                  Text('${kcal.toStringAsFixed(0)} kcal', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: AppColors.teal)),
                ],
              ),
            ],
          ),
          const SizedBox(height: 25),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
            decoration: BoxDecoration(color: AppColors.offWhite, borderRadius: BorderRadius.circular(20)),
            child: const Row(
              children: [
                Icon(Icons.local_fire_department, color: Colors.blue, size: 20),
                SizedBox(width: 10),
                Text('ACTIVE BURN', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                Spacer(),
                Text('+ 380 kcal', style: TextStyle(color: Colors.blue, fontWeight: FontWeight.w900)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMacroCard(double protein, double carbs, double fat, double fiber) {
    // Targets — adjust or pull from profile later
    const double proteinTarget = 160;
    const double carbsTarget = 240;
    const double fatTarget = 65;
    const double fiberTarget = 30;

    return Container(
      padding: const EdgeInsets.all(25),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1C19),
        borderRadius: BorderRadius.circular(30),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('MACRO BALANCE', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 18)),
          const SizedBox(height: 25),
          _buildMacroRow('PROTEIN', '${protein.toStringAsFixed(0)}g / ${proteinTarget.toStringAsFixed(0)}g', (protein / proteinTarget).clamp(0.0, 1.0), Colors.blue),
          _buildMacroRow('CARBS', '${carbs.toStringAsFixed(0)}g / ${carbsTarget.toStringAsFixed(0)}g', (carbs / carbsTarget).clamp(0.0, 1.0), Colors.white),
          _buildMacroRow('FATS', '${fat.toStringAsFixed(0)}g / ${fatTarget.toStringAsFixed(0)}g', (fat / fatTarget).clamp(0.0, 1.0), AppColors.lightGreen),
          _buildMacroRow('FIBER', '${fiber.toStringAsFixed(0)}g / ${fiberTarget.toStringAsFixed(0)}g', (fiber / fiberTarget).clamp(0.0, 1.0), Colors.orange),
        ],
      ),
    );
  }

  Widget _buildMacroRow(String title, String value, double progress, Color color) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(title, style: const TextStyle(color: Colors.grey, fontSize: 10, fontWeight: FontWeight.bold)),
              Text(value, style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(height: 8),
          LinearProgressIndicator(
            value: progress,
            backgroundColor: Colors.white.withValues(alpha: 0.1),
            valueColor: AlwaysStoppedAnimation<Color>(color),
            minHeight: 6,
            borderRadius: BorderRadius.circular(10),
          ),
        ],
      ),
    );
  }

  Widget _buildMealCard(String title, String menu, String kcal, String time) {
    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(24)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 18)),
                Text('$menu • $kcal', style: const TextStyle(color: Colors.grey, fontSize: 13)),
                Text(time, style: const TextStyle(color: Colors.grey, fontSize: 11)),
              ],
            ),
            const Spacer(),
            const CircleAvatar(
              radius: 15,
              backgroundColor: AppColors.offWhite,
              child: Icon(Icons.chevron_right, size: 16, color: Colors.black),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyMealCard(String title, String subtitle) {
    return Container(
      padding: const EdgeInsets.all(25),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.grey.withValues(alpha: 0.2)),
      ),
      child: Row(
        children: [
          const Icon(Icons.restaurant, color: Colors.grey),
          const SizedBox(width: 15),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 18, color: Colors.grey)),
              Text(subtitle, style: const TextStyle(color: Colors.grey, fontSize: 12)),
            ],
          ),
          const Spacer(),
          const Icon(Icons.add_circle_outline, color: Colors.grey),
        ],
      ),
    );
  }

}