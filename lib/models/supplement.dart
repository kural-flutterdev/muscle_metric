class Supplement {
  String id;
  String name;
  String category;
  String brand;
  double servingAmount;
  String servingUnit;
  String frequency; // 'daily', 'workout_days', 'custom'
  String preferredTime; // 'morning', 'pre_workout', 'post_workout', 'evening', etc.
  String notes;
  DateTime startDate;
  DateTime? endDate;
  String photoPath;

  Supplement({
    required this.id,
    required this.name,
    this.category = 'General Health',
    this.brand = '',
    required this.servingAmount,
    required this.servingUnit,
    this.frequency = 'daily',
    this.preferredTime = 'morning',
    this.notes = '',
    required this.startDate,
    this.endDate,
    this.photoPath = '',
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'category': category,
      'brand': brand,
      'servingAmount': servingAmount,
      'servingUnit': servingUnit,
      'frequency': frequency,
      'preferredTime': preferredTime,
      'notes': notes,
      'startDate': startDate.toIso8601String(),
      'endDate': endDate?.toIso8601String(),
      'photoPath': photoPath,
    };
  }

  factory Supplement.fromMap(Map<dynamic, dynamic> map) {
    return Supplement(
      id: map['id'] ?? '',
      name: map['name'] ?? '',
      category: map['category'] ?? 'General Health',
      brand: map['brand'] ?? '',
      servingAmount: (map['servingAmount'] as num?)?.toDouble() ?? 1.0,
      servingUnit: map['servingUnit'] ?? 'scoop',
      frequency: map['frequency'] ?? 'daily',
      preferredTime: map['preferredTime'] ?? 'morning',
      notes: map['notes'] ?? '',
      startDate: DateTime.tryParse(map['startDate'] ?? '') ?? DateTime.now(),
      endDate: map['endDate'] != null ? DateTime.tryParse(map['endDate']) : null,
      photoPath: map['photoPath'] ?? '',
    );
  }
}
