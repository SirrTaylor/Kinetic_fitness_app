import 'package:flutter/material.dart';
import 'package:confetti/confetti.dart';
import '../models/workout_model.dart'; // Fixed: changed from workout_model.dart
import '../services/custom_workout_service.dart';
import '../utilities/themes.dart';

class WorkoutDetailScreen extends StatefulWidget {
  final CustomWorkout workout;
  
  const WorkoutDetailScreen({super.key, required this.workout});
  
  @override
  State<WorkoutDetailScreen> createState() => _WorkoutDetailScreenState();
}

class _WorkoutDetailScreenState extends State<WorkoutDetailScreen> {
  late CustomWorkoutService _workoutService;
  late ConfettiController _confettiController;
  bool _isCompleted = false;
  
  @override
  void initState() {
    super.initState();
    _workoutService = CustomWorkoutService();
    _confettiController = ConfettiController(duration: const Duration(seconds: 3));
  }
  
  @override
  void dispose() {
    _confettiController.dispose();
    super.dispose();
  }
  
  Future<void> _completeWorkout() async {
    if (_isCompleted) return;
    
    setState(() => _isCompleted = true);
    _confettiController.play();
    
    // Calculate duration (rough estimate: 30 seconds per exercise set)
    final durationSeconds = widget.workout.exercises.fold(0, (sum, e) => sum + (e.sets * 30));
    
    await _workoutService.completeWorkout(widget.workout.id, durationSeconds);
    
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('🎉 Great job! Workout completed!')),
      );
    }
    
    await Future.delayed(const Duration(seconds: 3));
    if (mounted) Navigator.pop(context);
  }
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.offWhite,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(widget.workout.name, style: const TextStyle(color: Colors.black, fontWeight: FontWeight.w900)),
      ),
      body: Stack(
        children: [
          SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                // Workout info
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _buildInfoTile('EXERCISES', '${widget.workout.exercises.length}'),
                      _buildInfoTile('TOTAL SETS', '${widget.workout.exercises.fold(0, (sum, e) => sum + e.sets)}'),
                      _buildInfoTile('EST. TIME', '${widget.workout.exercises.fold(0, (sum, e) => sum + (e.sets * e.reps ~/ 10)).ceil()} min'),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                
                // Exercises list
                const Text('EXERCISES', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                const SizedBox(height: 12),
                ...widget.workout.exercises.asMap().entries.map((entry) {
                  final index = entry.key + 1;
                  final exercise = entry.value;
                  return Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: ExpansionTile(
                      leading: CircleAvatar(
                        backgroundColor: AppColors.teal.withAlpha(25),
                        child: Text('$index', style: const TextStyle(fontWeight: FontWeight.bold)),
                      ),
                      title: Text(exercise.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                      subtitle: Text('${exercise.sets} sets × ${exercise.reps} reps • ${exercise.restSeconds}s rest'),
                      children: [
                        Padding(
                          padding: const EdgeInsets.all(16),
                          child: Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: AppColors.offWhite,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text('📋 FORM TIPS', style: TextStyle(fontWeight: FontWeight.bold)),
                                const SizedBox(height: 4),
                                Text(exercise.notes ?? 'Keep proper form throughout the movement.'),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                }),
                const SizedBox(height: 80),
              ],
            ),
          ),
          
          // Complete button
          Positioned(
            bottom: 20,
            left: 20,
            right: 20,
            child: ElevatedButton(
              onPressed: _isCompleted ? null : _completeWorkout,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.darkGreen,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
              ),
              child: Text(
                _isCompleted ? 'COMPLETED! 🎉' : 'COMPLETE WORKOUT',
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ),
          ),
          
          // Confetti widget
          ConfettiWidget(
            confettiController: _confettiController,
            blastDirectionality: BlastDirectionality.explosive,
            shouldLoop: false,
            colors: const [Colors.green, Colors.blue, Colors.orange, Colors.purple],
          ),
        ],
      ),
    );
  }
  
  Widget _buildInfoTile(String label, String value) {
    return Column(
      children: [
        Text(label, style: const TextStyle(color: Colors.grey, fontSize: 10, fontWeight: FontWeight.bold)),
        const SizedBox(height: 4),
        Text(value, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900)),
      ],
    );
  }
}