class ExerciseDefinition {
  String id;
  String name;
  String muscleGroup;
  String equipment;
  String instructions;
  String userNotes;
  bool isCustom;
  String? animationPath;
  String? target;
  List<String> secondaryMuscles;
  String? description;
  String? difficulty;
  String? category;

  ExerciseDefinition({
    required this.id,
    required this.name,
    required this.muscleGroup,
    required this.equipment,
    this.instructions = '',
    this.userNotes = '',
    this.isCustom = false,
    this.animationPath,
    this.target,
    this.secondaryMuscles = const [],
    this.description,
    this.difficulty,
    this.category,
  });

  bool get hasAnimation => animationPath != null && animationPath!.trim().isNotEmpty;

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'muscleGroup': muscleGroup,
      'equipment': equipment,
      'instructions': instructions,
      'userNotes': userNotes,
      'isCustom': isCustom,
      if (animationPath != null) 'animationPath': animationPath,
      if (target != null) 'target': target,
      if (secondaryMuscles.isNotEmpty) 'secondaryMuscles': secondaryMuscles,
      if (description != null) 'description': description,
      if (difficulty != null) 'difficulty': difficulty,
      if (category != null) 'category': category,
    };
  }

  factory ExerciseDefinition.fromMap(Map<dynamic, dynamic> map) {
    return ExerciseDefinition(
      id: map['id'] ?? '',
      name: map['name'] ?? '',
      muscleGroup: map['muscleGroup'] ?? 'Chest',
      equipment: map['equipment'] ?? 'Barbell',
      instructions: map['instructions'] ?? '',
      userNotes: map['userNotes'] ?? '',
      isCustom: map['isCustom'] ?? false,
      animationPath: map['animationPath'] as String?,
      target: map['target'] as String?,
      secondaryMuscles: (map['secondaryMuscles'] as List?)?.map((e) => e.toString()).toList() ?? const [],
      description: map['description'] as String?,
      difficulty: map['difficulty'] as String?,
      category: map['category'] as String?,
    );
  }
}
