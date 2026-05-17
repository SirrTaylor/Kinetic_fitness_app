import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../utilities/themes.dart';
import '../models/workout_model.dart';
import '../services/custom_workout_service.dart';
import 'workout_builder_screen.dart';
import 'workout_detail.dart';

class WorkoutScreen extends StatefulWidget {
  const WorkoutScreen({super.key});

  @override
  State<WorkoutScreen> createState() => _WorkoutScreenState();
}

class _WorkoutScreenState extends State<WorkoutScreen> {
  String _selectedLevel = 'Beginner';

  final Map<String, List<Map<String, String>>> _workoutData = {
    'Beginner': [
      {'name': 'Calf Raises', 'reps': '3 sets x 12 reps', 'rest': '60s rest', 'guide': 'Slow and controlled movements.'},
      {'name': 'Push Ups', 'reps': '3 sets x 8 reps', 'rest': '60s rest', 'guide': 'Keep your back flat. Drop to knees if needed.'},
      {'name': 'Sit Ups', 'reps': '3 sets x 15 reps', 'rest': '45s rest', 'guide': 'Don\'t pull on your neck.'},
      {'name': 'Squats', 'reps': '3 sets x 12 reps', 'rest': '60s rest', 'guide': 'Keep weight on your heels.'},
      {'name': 'Plank', 'reps': '3 sets x 30s', 'rest': '60s rest', 'guide': 'Maintain a straight line from head to heels.'},
      {'name': 'Lunges', 'reps': '3 sets x 10/leg', 'rest': '60s rest', 'guide': 'Don\'t let your front knee pass your toes.'},
      {'name': 'Mountain Climbers', 'reps': '3 sets x 20s', 'rest': '45s rest', 'guide': 'Keep your hips low and back flat.'},
      {'name': 'Pull Ups', 'reps': '3 sets x 3-5 reps', 'rest': '90s rest', 'guide': 'Use a resistance band if needed.'},
    ],
    'Intermediate': [
      {'name': 'Calf Raises', 'reps': '4 sets x 20 reps', 'rest': '45s rest', 'guide': 'Pause at the top for 1 second.'},
      {'name': 'Push Ups', 'reps': '4 sets x 20 reps', 'rest': '45s rest', 'guide': 'Chest all the way to the floor.'},
      {'name': 'Sit Ups', 'reps': '4 sets x 30 reps', 'rest': '30s rest', 'guide': 'Touch your toes at the top.'},
      {'name': 'Squats', 'reps': '4 sets x 20 reps', 'rest': '45s rest', 'guide': 'Go deeper into the squat.'},
      {'name': 'Plank', 'reps': '4 sets x 60s', 'rest': '45s rest', 'guide': 'Engage your core and glutes tightly.'},
      {'name': 'Lunges', 'reps': '4 sets x 15/leg', 'rest': '45s rest', 'guide': 'Keep your chest upright.'},
      {'name': 'Mountain Climbers', 'reps': '4 sets x 45s', 'rest': '30s rest', 'guide': 'Increase the pace steadily.'},
      {'name': 'Pull Ups', 'reps': '4 sets x 8-10 reps', 'rest': '60s rest', 'guide': 'Focus on a full range of motion.'},
    ],
    'Advanced': [
      {'name': 'Calf Raises', 'reps': '5 sets x 30 reps', 'rest': '30s rest', 'guide': 'Explosive up, slow down.'},
      {'name': 'Push Ups', 'reps': '5 sets x 40 reps', 'rest': '30s rest', 'guide': 'Diamond pushups for extra challenge.'},
      {'name': 'Sit Ups', 'reps': '5 sets x 50 reps', 'rest': '20s rest', 'guide': 'Keep core engaged throughout.'},
      {'name': 'Squats', 'reps': '5 sets x 40 reps', 'rest': '30s rest', 'guide': 'Jump squats for intensity.'},
      {'name': 'Plank', 'reps': '5 sets x 2 mins', 'rest': '30s rest', 'guide': 'Try lifting one leg or arm for stability challenge.'},
      {'name': 'Lunges', 'reps': '5 sets x 25/leg', 'rest': '30s rest', 'guide': 'Add jumping lunges for power.'},
      {'name': 'Mountain Climbers', 'reps': '5 sets x 60s', 'rest': '20s rest', 'guide': 'Sprint as fast as possible.'},
      {'name': 'Pull Ups', 'reps': '5 sets x 15+ reps', 'rest': '45s rest', 'guide': 'Slow the negative (descent) for strength.'},
    ],
  };

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => CustomWorkoutService(),
      child: Consumer<CustomWorkoutService>(
        builder: (context, workoutService, _) {
          return SingleChildScrollView(
            padding: const EdgeInsets.only(left: 25, right: 25, top: 10, bottom: 130),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [

                // ── Custom Workouts Section ──────────────────────────
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('MY WORKOUTS', style: TextStyle(color: AppColors.teal, fontWeight: FontWeight.bold, fontSize: 12)),
                    TextButton.icon(
                      onPressed: () => _openBuilder(context, workoutService),
                      icon: const Icon(Icons.add, size: 16, color: AppColors.teal),
                      label: const Text('Create', style: TextStyle(color: AppColors.teal, fontSize: 12)),
                    ),
                  ],
                ),
                const SizedBox(height: 8),

                if (workoutService.workouts.isEmpty)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Column(
                      children: [
                        Icon(Icons.fitness_center, size: 36, color: Colors.grey),
                        SizedBox(height: 8),
                        Text('No custom workouts yet', style: TextStyle(color: Colors.grey)),
                        Text('Tap Create to build your own', style: TextStyle(color: Colors.grey, fontSize: 12)),
                      ],
                    ),
                  )
                else
                  ...workoutService.workouts.map((workout) =>
                    _buildCustomWorkoutCard(context, workout, workoutService)),

                const SizedBox(height: 30),

                // ── Preset Workouts Section ──────────────────────────
                const Text('INTENSITY LEVEL', style: TextStyle(color: AppColors.teal, fontWeight: FontWeight.bold, fontSize: 12)),
                const SizedBox(height: 15),

                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: ['Beginner', 'Intermediate', 'Advanced'].map((level) {
                    bool isSelected = _selectedLevel == level;
                    return GestureDetector(
                      onTap: () => setState(() => _selectedLevel = level),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                        decoration: BoxDecoration(
                          color: isSelected ? Colors.black : Colors.white,
                          borderRadius: BorderRadius.circular(15),
                          border: isSelected ? null : Border.all(color: Colors.grey.shade300),
                        ),
                        child: Text(
                          level,
                          style: TextStyle(color: isSelected ? Colors.white : Colors.black, fontWeight: FontWeight.bold, fontSize: 12),
                        ),
                      ),
                    );
                  }).toList(),
                ),

                const SizedBox(height: 30),
                const Text('WORKOUT LIST', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900)),
                const SizedBox(height: 15),

                ..._workoutData[_selectedLevel]!.map((workout) => _buildWorkoutCard(workout)),
              ],
            ),
          );
        },
      ),
    );
  }

  // ── Custom workout card ──────────────────────────────────────
  Widget _buildCustomWorkoutCard(BuildContext context, CustomWorkout workout, CustomWorkoutService service) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.teal.withValues(alpha: 0.3)),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: CircleAvatar(
          backgroundColor: AppColors.teal.withValues(alpha: 0.1),
          child: const Icon(Icons.fitness_center, color: AppColors.teal, size: 20),
        ),
        title: Text(workout.name, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text('${workout.exercises.length} exercises', style: const TextStyle(fontSize: 12, color: Colors.grey)),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: const Icon(Icons.edit_outlined, size: 20, color: Colors.grey),
              onPressed: () => _openBuilder(context, service, existing: workout),
            ),
            IconButton(
              icon: const Icon(Icons.delete_outline, size: 20, color: Colors.red),
              onPressed: () => service.deleteWorkout(workout.id),
            ),
          ],
        ),
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => WorkoutDetailScreen(workout: workout)),
        ),
      ),
    );
  }

  // ── Open builder for create or edit ─────────────────────────
  Future<void> _openBuilder(BuildContext context, CustomWorkoutService service, {CustomWorkout? existing}) async {
    final result = await Navigator.push<CustomWorkout>(
      context,
      MaterialPageRoute(builder: (_) => WorkoutBuilderScreen(existingWorkout: existing)),
    );
    if (result != null) {
      if (existing != null) {
        await service.updateWorkout(result);
      } else {
        await service.addWorkout(result);
      }
    }
  }

  // ── Preset workout card ──────────────────────────────────────
  Widget _buildWorkoutCard(Map<String, String> workout) {
    return Theme(
      data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
      child: Container(
        margin: const EdgeInsets.only(bottom: 15),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(25),
        ),
        child: ExpansionTile(
          leading: const Icon(Icons.play_circle_fill, color: AppColors.teal, size: 30),
          title: Text(workout['name']!, style: const TextStyle(fontWeight: FontWeight.bold)),
          subtitle: Text('${workout['reps']} • ${workout['rest']}', style: const TextStyle(fontSize: 12, color: Colors.grey)),
          children: [
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  _getWorkoutImages(workout['name']!),
                  const SizedBox(height: 15),
                  Text(
                    workout['guide']!,
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontStyle: FontStyle.italic, color: Colors.black87),
                  ),
                  const SizedBox(height: 10),
                  LinearProgressIndicator(
                    value: 0.0,
                    backgroundColor: Colors.grey.shade200,
                    valueColor: const AlwaysStoppedAnimation<Color>(AppColors.lightGreen),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _getWorkoutImages(String name) {
    switch (name) {
      case 'Calf Raises':
        return Row(
          children: [
            Expanded(child: Image.asset('assets/workouts/calves/calf raises start.png')),
            const Icon(Icons.arrow_forward, color: Colors.grey),
            Expanded(child: Image.asset('assets/workouts/calves/calf raises up.png')),
          ],
        );
      case 'Push Ups':
        return Column(
          children: [
            Row(
              children: [
                Expanded(child: Image.asset('assets/workouts/pushups/push up start.png')),
                const Icon(Icons.arrow_forward, color: Colors.grey),
                Expanded(child: Image.asset('assets/workouts/pushups/push up going down.png')),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(child: Image.asset('assets/workouts/pushups/push up position at lowered state.png')),
                const Icon(Icons.arrow_forward, color: Colors.grey),
                Expanded(child: Image.asset('assets/workouts/pushups/push up going up.png')),
              ],
            ),
          ],
        );
      case 'Sit Ups':
        return Row(
          children: [
            Expanded(child: Image.asset('assets/workouts/situps/situp start.png')),
            const Icon(Icons.arrow_forward, color: Colors.grey),
            Expanded(child: Image.asset('assets/workouts/situps/situp going up.png')),
            const Icon(Icons.arrow_forward, color: Colors.grey),
            Expanded(child: Image.asset('assets/workouts/situps/situp final.png')),
          ],
        );
      case 'Squats':
        return Row(
          children: [
            Expanded(child: Image.asset('assets/workouts/squats/squat starting.png')),
            const Icon(Icons.arrow_forward, color: Colors.grey),
            Expanded(child: Image.asset('assets/workouts/squats/squat lowering.png')),
            const Icon(Icons.arrow_forward, color: Colors.grey),
            Expanded(child: Image.asset('assets/workouts/squats/squat final position.png')),
          ],
        );
      case 'Plank':
        return Row(
          children: [
            Expanded(child: Image.asset('assets/workouts/plank/Plank start.png')),
            const Icon(Icons.arrow_forward, color: Colors.grey),
            Expanded(child: Image.asset('assets/workouts/plank/Plank middle.png')),
            const Icon(Icons.arrow_forward, color: Colors.grey),
            Expanded(child: Image.asset('assets/workouts/plank/Plank final.png')),
          ],
        );
      case 'Lunges':
        return Row(
          children: [
            Expanded(child: Image.asset('assets/workouts/lunges/Lunge start.png')),
            const Icon(Icons.arrow_forward, color: Colors.grey),
            Expanded(child: Image.asset('assets/workouts/lunges/Lunge middle.png')),
            const Icon(Icons.arrow_forward, color: Colors.grey),
            Expanded(child: Image.asset('assets/workouts/lunges/Lunge final.png')),
          ],
        );
      case 'Mountain Climbers':
        return Row(
          children: [
            Expanded(child: Image.asset('assets/workouts/mountain_climber/mountain_climber_start.png')),
            const Icon(Icons.arrow_forward, color: Colors.grey),
            Expanded(child: Image.asset('assets/workouts/mountain_climber/mountain_climber_leg_up.png')),
          ],
        );
      case 'Pull Ups':
        return Row(
          children: [
            Expanded(child: Image.asset('assets/workouts/pull ups/pull up start.png')),
            const Icon(Icons.arrow_forward, color: Colors.grey),
            Expanded(child: Image.asset('assets/workouts/pull ups/pull up halfway.png')),
            const Icon(Icons.arrow_forward, color: Colors.grey),
            Expanded(child: Image.asset('assets/workouts/pull ups/pull up final.png')),
          ],
        );
      default:
        return const SizedBox.shrink();
    }
  }
}