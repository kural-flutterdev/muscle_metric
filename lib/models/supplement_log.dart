class SupplementLog {
  String id;
  String supplementId;
  String supplementName;
  DateTime date;
  String status; // 'taken', 'skipped', 'pending'
  DateTime? takenTime;
  String notes;

  SupplementLog({
    required this.id,
    required this.supplementId,
    required this.supplementName,
    required this.date,
    this.status = 'pending',
    this.takenTime,
    this.notes = '',
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'supplementId': supplementId,
      'supplementName': supplementName,
      'date': date.toIso8601String(),
      'status': status,
      'takenTime': takenTime?.toIso8601String(),
      'notes': notes,
    };
  }

  factory SupplementLog.fromMap(Map<dynamic, dynamic> map) {
    return SupplementLog(
      id: map['id'] ?? '',
      supplementId: map['supplementId'] ?? '',
      supplementName: map['supplementName'] ?? '',
      date: DateTime.tryParse(map['date'] ?? '') ?? DateTime.now(),
      status: map['status'] ?? 'pending',
      takenTime: map['takenTime'] != null ? DateTime.tryParse(map['takenTime']) : null,
      notes: map['notes'] ?? '',
    );
  }
}
