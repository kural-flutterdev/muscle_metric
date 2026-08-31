class FitnessGoal {
  String id;
  String title;
  String goalType;
  double targetValue;
  double currentValue;
  String unit;
  DateTime targetDate;
  bool isCompleted;

  FitnessGoal({
    required this.id,
    required this.title,
    required this.goalType,
    required this.targetValue,
    required this.currentValue,
    required this.unit,
    required this.targetDate,
    this.isCompleted = false,
  });

  double get progressPercentage {
    if (targetValue == 0) return 0.0;
    if (goalType == 'targetWeight' && currentValue > targetValue) {
      // Weight loss case or weight gain case handled cleanly
      return ((currentValue / targetValue) * 100).clamp(0.0, 100.0);
    }
    return ((currentValue / targetValue) * 100).clamp(0.0, 100.0);
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'goalType': goalType,
      'targetValue': targetValue,
      'currentValue': currentValue,
      'unit': unit,
      'targetDate': targetDate.toIso8601String(),
      'isCompleted': isCompleted,
    };
  }

  factory FitnessGoal.fromMap(Map<dynamic, dynamic> map) {
    return FitnessGoal(
      id: map['id'] ?? '',
      title: map['title'] ?? '',
      goalType: map['goalType'] ?? 'custom',
      targetValue: (map['targetValue'] as num?)?.toDouble() ?? 0.0,
      currentValue: (map['currentValue'] as num?)?.toDouble() ?? 0.0,
      unit: map['unit'] ?? 'kg',
      targetDate: DateTime.tryParse(map['targetDate'] ?? '') ?? DateTime.now(),
      isCompleted: map['isCompleted'] ?? false,
    );
  }
}
