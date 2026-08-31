class ImportRecord {
  String id;
  DateTime date;
  String sourceType; // 'image' or 'pdf'
  String sourceFileName;
  int extractedFieldsCount;
  String rawText;
  Map<String, dynamic> parsedData;
  String status; // 'confirmed', 'pending', 'rejected'

  ImportRecord({
    required this.id,
    required this.date,
    required this.sourceType,
    required this.sourceFileName,
    required this.extractedFieldsCount,
    required this.rawText,
    required this.parsedData,
    this.status = 'confirmed',
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'date': date.toIso8601String(),
      'sourceType': sourceType,
      'sourceFileName': sourceFileName,
      'extractedFieldsCount': extractedFieldsCount,
      'rawText': rawText,
      'parsedData': parsedData,
      'status': status,
    };
  }

  factory ImportRecord.fromMap(Map<dynamic, dynamic> map) {
    Map<String, dynamic> parsed = {};
    if (map['parsedData'] is Map) {
      (map['parsedData'] as Map).forEach((k, v) {
        parsed[k.toString()] = v;
      });
    }

    return ImportRecord(
      id: map['id'] ?? '',
      date: DateTime.tryParse(map['date'] ?? '') ?? DateTime.now(),
      sourceType: map['sourceType'] ?? 'image',
      sourceFileName: map['sourceFileName'] ?? 'file',
      extractedFieldsCount: (map['extractedFieldsCount'] as num?)?.toInt() ?? 0,
      rawText: map['rawText'] ?? '',
      parsedData: parsed,
      status: map['status'] ?? 'confirmed',
    );
  }
}
