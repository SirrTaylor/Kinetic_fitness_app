class CustomWorkout {
  final String id;
  final String name;
  final List<CustomExercise> exercises;
  final List<int> scheduleDays;
  final DateTime createdAt;
  
  CustomWorkout({
    required this.id,
    required this.name,
    required this.exercises,
    this.scheduleDays = const [],
    required this.createdAt,
  });
  
  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'exercises': exercises.map((e) => e.toJson()).toList(),
    'scheduleDays': scheduleDays,
    'createdAt': createdAt.toIso8601String(),
  };
  
  factory CustomWorkout.fromJson(Map<String, dynamic> json) => CustomWorkout(
    id: json['id'],
    name: json['name'],
    exercises: (json['exercises'] as List)
        .map((e) => CustomExercise.fromJson(e))
        .toList(),
    scheduleDays: List<int>.from(json['scheduleDays']),
    createdAt: DateTime.parse(json['createdAt']),
  );
}

class CustomExercise {
  final String name;
  final int sets;
  final int reps;
  final int restSeconds;
  final String? notes;
  
  CustomExercise({
    required this.name,
    required this.sets,
    required this.reps,
    this.restSeconds = 60,
    this.notes,
  });
  
  Map<String, dynamic> toJson() => {
    'name': name,
    'sets': sets,
    'reps': reps,
    'restSeconds': restSeconds,
    'notes': notes,
  };
  
  factory CustomExercise.fromJson(Map<String, dynamic> json) => CustomExercise(
    name: json['name'],
    sets: json['sets'],
    reps: json['reps'],
    restSeconds: json['restSeconds'],
    notes: json['notes'],
  );
}