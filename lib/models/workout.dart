class ExerciseSet {
  String id;
  int setNumber;
  double weight;
  int reps;
  int restSeconds;
  double rpe;
  bool isCompleted;

  ExerciseSet({
    required this.id,
    required this.setNumber,
    required this.weight,
    required this.reps,
    this.restSeconds = 60,
    this.rpe = 8.0,
    this.isCompleted = true,
  });

  double get volume => weight * reps;

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'setNumber': setNumber,
      'weight': weight,
      'reps': reps,
      'restSeconds': restSeconds,
      'rpe': rpe,
      'isCompleted': isCompleted,
    };
  }

  factory ExerciseSet.fromMap(Map<dynamic, dynamic> map) {
    return ExerciseSet(
      id: map['id'] ?? '',
      setNumber: (map['setNumber'] as num?)?.toInt() ?? 1,
      weight: (map['weight'] as num?)?.toDouble() ?? 0.0,
      reps: (map['reps'] as num?)?.toInt() ?? 0,
      restSeconds: (map['restSeconds'] as num?)?.toInt() ?? 60,
      rpe: (map['rpe'] as num?)?.toDouble() ?? 8.0,
      isCompleted: map['isCompleted'] ?? true,
    );
  }
}

class ExerciseLog {
  String id;
  String exerciseId;
  String name;
  String targetMuscle;
  List<ExerciseSet> sets;
  String notes;

  ExerciseLog({
    required this.id,
    required this.exerciseId,
    required this.name,
    required this.targetMuscle,
    required this.sets,
    this.notes = '',
  });

  double get totalVolume => sets.fold(0.0, (sum, set) => sum + set.volume);
  int get totalReps => sets.fold(0, (sum, set) => sum + set.reps);
  int get totalSets => sets.length;

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'exerciseId': exerciseId,
      'name': name,
      'targetMuscle': targetMuscle,
      'sets': sets.map((s) => s.toMap()).toList(),
      'notes': notes,
    };
  }

  factory ExerciseLog.fromMap(Map<dynamic, dynamic> map) {
    return ExerciseLog(
      id: map['id'] ?? '',
      exerciseId: map['exerciseId'] ?? '',
      name: map['name'] ?? '',
      targetMuscle: map['targetMuscle'] ?? 'Chest',
      sets: (map['sets'] as List?)
              ?.map((s) => ExerciseSet.fromMap(s as Map))
              .toList() ??
          [],
      notes: map['notes'] ?? '',
    );
  }
}

class Workout {
  String id;
  String name;
  DateTime date;
  DateTime startTime;
  DateTime endTime;
  int durationSeconds;
  String category;
  String notes;
  List<ExerciseLog> exercises;

  Workout({
    required this.id,
    required this.name,
    required this.date,
    required this.startTime,
    required this.endTime,
    required this.durationSeconds,
    required this.category,
    this.notes = '',
    required this.exercises,
  });

  double get totalVolume =>
      exercises.fold(0.0, (sum, ex) => sum + ex.totalVolume);

  int get totalSets =>
      exercises.fold(0, (sum, ex) => sum + ex.totalSets);

  int get totalReps =>
      exercises.fold(0, (sum, ex) => sum + ex.totalReps);

  Map<String, double> get muscleVolumeDistribution {
    final Map<String, double> map = {};
    for (final ex in exercises) {
      map[ex.targetMuscle] = (map[ex.targetMuscle] ?? 0.0) + ex.totalVolume;
    }
    return map;
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'date': date.toIso8601String(),
      'startTime': startTime.toIso8601String(),
      'endTime': endTime.toIso8601String(),
      'durationSeconds': durationSeconds,
      'category': category,
      'notes': notes,
      'exercises': exercises.map((e) => e.toMap()).toList(),
    };
  }

  factory Workout.fromMap(Map<dynamic, dynamic> map) {
    return Workout(
      id: map['id'] ?? '',
      name: map['name'] ?? 'Workout',
      date: DateTime.tryParse(map['date'] ?? '') ?? DateTime.now(),
      startTime: DateTime.tryParse(map['startTime'] ?? '') ?? DateTime.now(),
      endTime: DateTime.tryParse(map['endTime'] ?? '') ?? DateTime.now(),
      durationSeconds: (map['durationSeconds'] as num?)?.toInt() ?? 0,
      category: map['category'] ?? 'Full Body',
      notes: map['notes'] ?? '',
      exercises: (map['exercises'] as List?)
              ?.map((e) => ExerciseLog.fromMap(e as Map))
              .toList() ??
          [],
    );
  }
}
