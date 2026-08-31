class PersonalRecord {
  String id;
  String exerciseName;
  String recordType; // 'heaviest_weight', 'highest_volume', 'most_reps', 'longest_workout', 'weekly_workouts'
  double value;
  double secondaryValue; // e.g. reps when recordType is weight
  DateTime date;
  double previousValue;
  String notes;

  PersonalRecord({
    required this.id,
    required this.exerciseName,
    required this.recordType,
    required this.value,
    this.secondaryValue = 0.0,
    required this.date,
    this.previousValue = 0.0,
    this.notes = '',
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'exerciseName': exerciseName,
      'recordType': recordType,
      'value': value,
      'secondaryValue': secondaryValue,
      'date': date.toIso8601String(),
      'previousValue': previousValue,
      'notes': notes,
    };
  }

  factory PersonalRecord.fromMap(Map<dynamic, dynamic> map) {
    return PersonalRecord(
      id: map['id'] ?? '',
      exerciseName: map['exerciseName'] ?? '',
      recordType: map['recordType'] ?? 'heaviest_weight',
      value: (map['value'] as num?)?.toDouble() ?? 0.0,
      secondaryValue: (map['secondaryValue'] as num?)?.toDouble() ?? 0.0,
      date: DateTime.tryParse(map['date'] ?? '') ?? DateTime.now(),
      previousValue: (map['previousValue'] as num?)?.toDouble() ?? 0.0,
      notes: map['notes'] ?? '',
    );
  }
}
