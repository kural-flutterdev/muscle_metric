class ExerciseDefinition {
  String id;
  String name;
  String muscleGroup;
  String equipment;
  String instructions;
  String userNotes;
  bool isCustom;

  ExerciseDefinition({
    required this.id,
    required this.name,
    required this.muscleGroup,
    required this.equipment,
    this.instructions = '',
    this.userNotes = '',
    this.isCustom = false,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'muscleGroup': muscleGroup,
      'equipment': equipment,
      'instructions': instructions,
      'userNotes': userNotes,
      'isCustom': isCustom,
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
    );
  }
}
