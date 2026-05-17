import 'package:flutter/material.dart';
import '../models/workout_model.dart';
import '../utilities/themes.dart';

class WorkoutBuilderScreen extends StatefulWidget {
  final CustomWorkout? existingWorkout;
  
  const WorkoutBuilderScreen({super.key, this.existingWorkout});
  
  @override
  State<WorkoutBuilderScreen> createState() => _WorkoutBuilderScreenState();
}

class _WorkoutBuilderScreenState extends State<WorkoutBuilderScreen> {
  final _nameController = TextEditingController();
  final List<CustomExercise> _exercises = [];
  List<int> _selectedDays = [];
  
  final List<String> _dayLabels = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
  
  @override
  void initState() {
    super.initState();
    if (widget.existingWorkout != null) {
      _nameController.text = widget.existingWorkout!.name;
      _exercises.addAll(widget.existingWorkout!.exercises);
      _selectedDays = List.from(widget.existingWorkout!.scheduleDays);
    }
  }
  
  void _addExercise() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => _ExerciseModal(onAdd: (exercise) {
        setState(() => _exercises.add(exercise));
      }),
    );
  }
  
  void _saveWorkout() {
    if (_nameController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a workout name')),
      );
      return;
    }
    
    if (_exercises.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please add at least one exercise')),
      );
      return;
    }
    
    final workout = CustomWorkout(
      id: widget.existingWorkout?.id ?? DateTime.now().millisecondsSinceEpoch.toString(),
      name: _nameController.text,
      exercises: _exercises,
      scheduleDays: _selectedDays,
      createdAt: widget.existingWorkout?.createdAt ?? DateTime.now(),
    );
    
    Navigator.pop(context, workout);
  }
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.offWhite,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.close, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          widget.existingWorkout != null ? 'EDIT WORKOUT' : 'CREATE WORKOUT',
          style: const TextStyle(color: Colors.black, fontWeight: FontWeight.w900),
        ),
        actions: [
          TextButton(
            onPressed: _saveWorkout,
            child: const Text('SAVE', style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.teal)),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Workout Name',
                hintText: 'e.g., Morning Burn',
                border: OutlineInputBorder(),
              ),
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 24),
            
            const Text('SCHEDULE (Optional)', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: List.generate(7, (index) {
                final isSelected = _selectedDays.contains(index);
                return GestureDetector(
                  onTap: () {
                    setState(() {
                      if (isSelected) {
                        _selectedDays.remove(index);
                      } else {
                        _selectedDays.add(index);
                      }
                    });
                  },
                  child: Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: isSelected ? AppColors.teal : Colors.white,
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.grey.shade300),
                    ),
                    child: Center(
                      child: Text(
                        _dayLabels[index],
                        style: TextStyle(
                          color: isSelected ? Colors.white : Colors.black,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                );
              }),
            ),
            const SizedBox(height: 24),
            
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('EXERCISES', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                TextButton.icon(
                  onPressed: _addExercise,
                  icon: const Icon(Icons.add),
                  label: const Text('Add Exercise'),
                ),
              ],
            ),
            
            if (_exercises.isEmpty)
              Container(
                padding: const EdgeInsets.all(40),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Column(
                  children: [
                    Icon(Icons.fitness_center, size: 48, color: Colors.grey),
                    SizedBox(height: 12),
                    Text('Tap + to add exercises', style: TextStyle(color: Colors.grey)),
                  ],
                ),
              )
            else
              ..._exercises.asMap().entries.map((entry) {
                final index = entry.key;
                final exercise = entry.value;
                return Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: AppColors.teal.withValues(alpha: 0.1),
                      child: Text('${exercise.sets}', style: const TextStyle(fontWeight: FontWeight.bold)),
                    ),
                    title: Text(exercise.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: Text('${exercise.reps} reps • ${exercise.restSeconds}s rest'),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete_outline, color: Colors.red),
                      onPressed: () => setState(() => _exercises.removeAt(index)),
                    ),
                  ),
                );
              }),
          ],
        ),
      ),
    );
  }
}

class _ExerciseModal extends StatefulWidget {
  final Function(CustomExercise) onAdd;
  
  const _ExerciseModal({required this.onAdd});
  
  @override
  State<_ExerciseModal> createState() => _ExerciseModalState();
}

class _ExerciseModalState extends State<_ExerciseModal> {
  final _nameController = TextEditingController();
  final _setsController = TextEditingController(text: '3');
  final _repsController = TextEditingController(text: '12');
  final _restController = TextEditingController(text: '60');
  
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
        left: 20,
        right: 20,
        top: 20,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('ADD EXERCISE', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 18)),
          const SizedBox(height: 20),
          TextField(
            controller: _nameController,
            decoration: const InputDecoration(
              labelText: 'Exercise Name',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _setsController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Sets', border: OutlineInputBorder()),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextField(
                  controller: _repsController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Reps', border: OutlineInputBorder()),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _restController,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(labelText: 'Rest (seconds)', border: OutlineInputBorder()),
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton(
              onPressed: () {
                final exercise = CustomExercise(
                  name: _nameController.text,
                  sets: int.tryParse(_setsController.text) ?? 3,
                  reps: int.tryParse(_repsController.text) ?? 12,
                  restSeconds: int.tryParse(_restController.text) ?? 60,
                );
                widget.onAdd(exercise);
                Navigator.pop(context);
              },
              style: ElevatedButton.styleFrom(backgroundColor: AppColors.teal),
              child: const Text('ADD', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            ),
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }
}