import 'package:fitness_app/screens/nutrition.dart';
import 'package:fitness_app/screens/workouts.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/water_intake_service.dart';
import '../services/nutrition_summary_service.dart';
import '../utilities/themes.dart';
import 'profile.dart';
import 'settings_screen.dart';
import '../widgets/step_counter_widget.dart';
import '../services/step_counter_service.dart';
import '../screens/notifications_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int _selectedIndex = 0;
  late final List<Widget> _pages;

  @override
  void initState() {
    super.initState();
    _pages = [
      _buildDashboardHome(),
      const WorkoutScreen(),
      const NutritionScreen(),
      const ProfileScreen(),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => WaterIntakeService()),
        ChangeNotifierProvider(create: (_) => NutritionSummaryService()),
      ],
      child: Scaffold(
        backgroundColor: AppColors.offWhite,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.settings_outlined, color: Colors.black),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const SettingsScreen()),
            ),
          ),
          title: const Text(
            'KINETIC',
            style: TextStyle(
              color: Colors.black,
              fontWeight: FontWeight.w900,
              letterSpacing: 2,
            ),
          ),
          centerTitle: true,
          actions: [
            IconButton(
              icon: const Icon(Icons.notifications_none_rounded, color: Colors.black),
              onPressed: () {
                Navigator.push(
                   context,
                   MaterialPageRoute(builder: (context) => const NotificationsScreen()),
                );
              },
            ),
          ],
        ),
        body: Stack(
          children: [
            IndexedStack(
              index: _selectedIndex,
              children: _pages,
            ),
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: _buildBottomNav(),
            ),
          ],
        ),
      ),
    );
  }

  // Calories burned estimate: ~0.04 kcal per step (avg 70kg person)
  int _estimateCalories(int steps) => (steps * 0.04).round();

  // Active time estimate: ~100 steps per minute of walking
  int _estimateActiveMinutes(int steps) => (steps / 100).round();

  Widget _buildDashboardHome() {
    return Consumer3<StepCounterService, WaterIntakeService, NutritionSummaryService>(
      builder: (context, stepService, waterService, nutritionService, child) {
        return SingleChildScrollView(
          padding: const EdgeInsets.only(left: 20, right: 20, top: 10, bottom: 130),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const StepCounterWidget(),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: StatsCard(
                      label: 'BURNED TODAY',
                      value: _estimateCalories(stepService.todaySteps).toString(),
                      unit: 'KCAL',
                      color: AppColors.darkGreen,
                      icon: Icons.local_fire_department,
                      isDark: true,
                    ),
                  ),
                  const SizedBox(width: 15),
                  Expanded(
                    child: StatsCard(
                      label: 'DISTANCE',
                      value: stepService.distanceKm.toStringAsFixed(1),
                      unit: 'KM',
                      color: Colors.white,
                      icon: Icons.timeline,
                      isDark: false,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              _buildSimpleStatsCard('ACTIVE TIME', _estimateActiveMinutes(stepService.todaySteps).toString(), 'MIN', Icons.timer_outlined),
              const SizedBox(height: 20),
              _buildHydrationCard(waterService),
              const SizedBox(height: 20),
              _buildDailyFuelCard(nutritionService),
            ],
          ),
        );
      },
    );
  }

 /* Widget _buildMovementCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        children: [
          const Text('DAILY MOVEMENT', style: TextStyle(color: AppColors.teal, fontWeight: FontWeight.bold, fontSize: 12)),
          const Text('8,432', style: TextStyle(fontSize: 48, fontWeight: FontWeight.w900)),
          const Text('Steps of 10,000 goal', style: TextStyle(color: Colors.grey)),
          const SizedBox(height: 25),
          Center(
            child: Stack(
              alignment: Alignment.center,
              children: [
                SizedBox(
                  height: 140,
                  width: 140,
                  child: CircularProgressIndicator(
                    value: 0.84,
                    strokeWidth: 10,
                    backgroundColor: Colors.grey.shade100,
                    valueColor: const AlwaysStoppedAnimation<Color>(AppColors.lightGreen),
                  ),
                ),
                const Icon(Icons.directions_run, size: 30),
              ],
            ),
          ),
        ],
      ),
    );
  }*/

  Widget _buildSimpleStatsCard(String label, String value, String unit, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: const TextStyle(color: Colors.grey, fontSize: 10, fontWeight: FontWeight.bold)),
              Row(
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Text(value, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                  const SizedBox(width: 5),
                  Text(unit, style: const TextStyle(color: Colors.grey, fontSize: 12)),
                ],
              ),
            ],
          ),
          CircleAvatar(
            backgroundColor: Colors.grey.shade50,
            child: Icon(icon, color: Colors.grey, size: 20),
          ),
        ],
      ),
    );
  }

  Widget _buildHydrationCard(WaterIntakeService service) {
  return Container(
    padding: const EdgeInsets.all(20),
    decoration: BoxDecoration(
      color: const Color(0xFFE3F2FD),
      borderRadius: BorderRadius.circular(24),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Row(
          children: [
            Icon(Icons.water_drop, color: AppColors.teal, size: 18),
            SizedBox(width: 8),
            Text('HYDRATION', style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.teal, fontSize: 12)),
          ],
        ),
        const SizedBox(height: 10),
        Text(
          '${(service.currentIntake / 1000).toStringAsFixed(1)} / ${(service.dailyGoal / 1000).toStringAsFixed(1)} L',
          style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w900),
        ),
        const SizedBox(height: 10),
        LinearProgressIndicator(
          value: service.progress,
          backgroundColor: Colors.white,
          valueColor: const AlwaysStoppedAnimation<Color>(AppColors.teal),
          minHeight: 8,
          borderRadius: BorderRadius.circular(10),
        ),
        const SizedBox(height: 20),
        // Fixed button layout
        Row(
          children: [
            // +250ML button
            Expanded(
              child: ElevatedButton(
                onPressed: () => service.addWater(250),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.darkGreen,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                ),
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.add, size: 18, color: Colors.white),
                    SizedBox(width: 4),
                    Text('250ML', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 12),
            // SET GOAL button
             Expanded(
              child: OutlinedButton(
                onPressed: () => _showWaterGoalDialog(service),
                // CHANGE THE STYLE HERE
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                  side: BorderSide(color: AppColors.blue), // ADD THIS LINE
                  foregroundColor: AppColors.blue, // ADD THIS LINE
                ),
                child: const Text('SET GOAL', style: TextStyle(fontWeight: FontWeight.bold)),
            ),
            ),
          ],
        ),
      ],
    ),
  );
}

  Widget _buildDailyFuelCard(NutritionSummaryService service) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'DAILY FUEL',
                  style: TextStyle(color: AppColors.teal, fontWeight: FontWeight.bold, fontSize: 12),
                ),
                SizedBox(height: 4),
                Text(
                  'Consistency is the bridge between goals and accomplishment.',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppColors.offWhite,
              borderRadius: const BorderRadius.vertical(bottom: Radius.circular(24)),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.teal.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Icon(Icons.restaurant, color: AppColors.teal, size: 28),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('CALORIES TODAY', style: TextStyle(fontSize: 12, color: Colors.grey)),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.baseline,
                        textBaseline: TextBaseline.alphabetic,
                        children: [
                          Text(
                            '${service.totalCalories.toInt()}',
                            style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w900),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '/ ${service.dailyGoal.toInt()} kcal',
                            style: const TextStyle(fontSize: 14, color: Colors.grey),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      LinearProgressIndicator(
                        value: service.progress,
                        backgroundColor: Colors.grey.shade200,
                        valueColor: const AlwaysStoppedAnimation<Color>(AppColors.lightGreen),
                        minHeight: 6,
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showWaterGoalDialog(WaterIntakeService service) {
  final controller = TextEditingController(text: service.dailyGoal.toString());
  
  showDialog(
    context: context,
    builder: (context) => AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: const Text('Set Daily Water Goal', style: TextStyle(fontWeight: FontWeight.bold)),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text('Enter your daily water intake goal in milliliters:'),
          const SizedBox(height: 16),
          TextField(
            controller: controller,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              labelText: 'Goal (ml)',
              suffixText: 'ml',
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('CANCEL'),
        ),
        ElevatedButton(
          onPressed: () {
            final goal = double.tryParse(controller.text);
            if (goal != null && goal > 0) {
              service.setDailyGoal(goal);
            }
            Navigator.pop(context);
          },
          style: ElevatedButton.styleFrom(backgroundColor: AppColors.teal),
          child: const Text('SAVE'),
        ),
      ],
    ),
  );
}

  Widget _buildBottomNav() {
    return Container(
      height: 95,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
        boxShadow: [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 10,
            offset: Offset(0, -2),
          ),
        ],
      ),
      child: Row(
        children: [
          _buildNavItem(0, Icons.grid_view_rounded, 'DASHBOARD'),
          _buildNavItem(1, Icons.fitness_center, 'WORKOUT'),
          _buildNavItem(2, Icons.restaurant, 'NUTRITION'),
          _buildNavItem(3, Icons.person, 'PROFILE'),
        ],
      ),
    );
  }

  Widget _buildNavItem(int index, IconData icon, String label) {
    bool isSelected = _selectedIndex == index;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _selectedIndex = index),
        child: Container(
          color: Colors.transparent,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: isSelected ? Colors.blue.withValues(alpha: 0.1) : Colors.transparent,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Icon(
                  icon,
                  color: isSelected ? Colors.black : Colors.grey,
                  size: 22,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                label,
                maxLines: 1,
                style: TextStyle(
                  color: isSelected ? Colors.black : Colors.grey,
                  fontSize: 9,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class StatsCard extends StatelessWidget {
  final String label, value, unit;
  final Color color;
  final IconData icon;
  final bool isDark;

  const StatsCard({
    super.key,
    required this.label,
    required this.value,
    required this.unit,
    required this.color,
    required this.icon,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(20),
        boxShadow: !isDark ? [
          BoxShadow(color: Colors.black.withValues(alpha: 0.03), blurRadius: 10, offset: const Offset(0, 5)),
        ] : [],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              color: isDark ? Colors.white.withValues(alpha: 0.7) : Colors.grey,
              fontSize: 10,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 5),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                value,
                style: TextStyle(
                  color: isDark ? Colors.white : Colors.black,
                  fontSize: 22,
                  fontWeight: FontWeight.w900,
                ),
              ),
              Icon(
                icon,
                color: isDark ? Colors.white.withValues(alpha: 0.3) : Colors.blue.withValues(alpha: 0.4),
                size: 18,
              ),
            ],
          ),
          Text(
            unit,
            style: TextStyle(
              color: isDark ? Colors.white.withValues(alpha: 0.6) : Colors.grey,
              fontSize: 10,
            ),
          ),
        ],
      ),
    );
  }
}