class ProgressPhoto {
  String id;
  String photoPath;
  DateTime date;
  double? weight;
  String poseCategory;
  String notes;
  Map<String, double> optionalMeasurements;

  ProgressPhoto({
    required this.id,
    required this.photoPath,
    required this.date,
    this.weight,
    this.poseCategory = 'Front',
    this.notes = '',
    required this.optionalMeasurements,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'photoPath': photoPath,
      'date': date.toIso8601String(),
      'weight': weight,
      'poseCategory': poseCategory,
      'notes': notes,
      'optionalMeasurements': optionalMeasurements,
    };
  }

  factory ProgressPhoto.fromMap(Map<dynamic, dynamic> map) {
    Map<String, double> parsedMeas = {};
    if (map['optionalMeasurements'] is Map) {
      (map['optionalMeasurements'] as Map).forEach((k, v) {
        if (v is num) parsedMeas[k.toString()] = v.toDouble();
      });
    }

    return ProgressPhoto(
      id: map['id'] ?? '',
      photoPath: map['photoPath'] ?? '',
      date: DateTime.tryParse(map['date'] ?? '') ?? DateTime.now(),
      weight: (map['weight'] as num?)?.toDouble(),
      poseCategory: map['poseCategory'] ?? 'Front',
      notes: map['notes'] ?? '',
      optionalMeasurements: parsedMeas,
    );
  }
}
