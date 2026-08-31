class BodyMeasurement {
  String id;
  DateTime date;
  double? weight;
  double? height;
  double? neck;
  double? shoulder;
  double? chest;
  double? leftBicep;
  double? rightBicep;
  double? leftForearm;
  double? rightForearm;
  double? waist;
  double? abdomen;
  double? hips;
  double? leftThigh;
  double? rightThigh;
  double? leftCalf;
  double? rightCalf;
  Map<String, double> customFields;
  String notes;
  String unitWeight; // 'kg' or 'lbs'
  String unitLength; // 'cm' or 'inches'

  BodyMeasurement({
    required this.id,
    required this.date,
    this.weight,
    this.height,
    this.neck,
    this.shoulder,
    this.chest,
    this.leftBicep,
    this.rightBicep,
    this.leftForearm,
    this.rightForearm,
    this.waist,
    this.abdomen,
    this.hips,
    this.leftThigh,
    this.rightThigh,
    this.leftCalf,
    this.rightCalf,
    required this.customFields,
    this.notes = '',
    this.unitWeight = 'kg',
    this.unitLength = 'cm',
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'date': date.toIso8601String(),
      'weight': weight,
      'height': height,
      'neck': neck,
      'shoulder': shoulder,
      'chest': chest,
      'leftBicep': leftBicep,
      'rightBicep': rightBicep,
      'leftForearm': leftForearm,
      'rightForearm': rightForearm,
      'waist': waist,
      'abdomen': abdomen,
      'hips': hips,
      'leftThigh': leftThigh,
      'rightThigh': rightThigh,
      'leftCalf': leftCalf,
      'rightCalf': rightCalf,
      'customFields': customFields,
      'notes': notes,
      'unitWeight': unitWeight,
      'unitLength': unitLength,
    };
  }

  factory BodyMeasurement.fromMap(Map<dynamic, dynamic> map) {
    Map<String, double> parsedCustom = {};
    if (map['customFields'] is Map) {
      (map['customFields'] as Map).forEach((key, val) {
        if (val is num) {
          parsedCustom[key.toString()] = val.toDouble();
        }
      });
    }

    return BodyMeasurement(
      id: map['id'] ?? '',
      date: DateTime.tryParse(map['date'] ?? '') ?? DateTime.now(),
      weight: (map['weight'] as num?)?.toDouble(),
      height: (map['height'] as num?)?.toDouble(),
      neck: (map['neck'] as num?)?.toDouble(),
      shoulder: (map['shoulder'] as num?)?.toDouble(),
      chest: (map['chest'] as num?)?.toDouble(),
      leftBicep: (map['leftBicep'] as num?)?.toDouble(),
      rightBicep: (map['rightBicep'] as num?)?.toDouble(),
      leftForearm: (map['leftForearm'] as num?)?.toDouble(),
      rightForearm: (map['rightForearm'] as num?)?.toDouble(),
      waist: (map['waist'] as num?)?.toDouble(),
      abdomen: (map['abdomen'] as num?)?.toDouble(),
      hips: (map['hips'] as num?)?.toDouble(),
      leftThigh: (map['leftThigh'] as num?)?.toDouble(),
      rightThigh: (map['rightThigh'] as num?)?.toDouble(),
      leftCalf: (map['leftCalf'] as num?)?.toDouble(),
      rightCalf: (map['rightCalf'] as num?)?.toDouble(),
      customFields: parsedCustom,
      notes: map['notes'] ?? '',
      unitWeight: map['unitWeight'] ?? 'kg',
      unitLength: map['unitLength'] ?? 'cm',
    );
  }
}
