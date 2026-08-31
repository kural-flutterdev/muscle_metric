import '../services/hive_service.dart';
import '../models/import_record.dart';

class ImportRepository {
  final HiveService _hiveService = HiveService();

  List<ImportRecord> getAllImportRecords() {
    final Map<dynamic, dynamic> rawMap = _hiveService.importsBox.toMap();
    final List<ImportRecord> list = [];
    rawMap.forEach((key, val) {
      if (val is Map) {
        list.add(ImportRecord.fromMap(val));
      }
    });
    list.sort((a, b) => b.date.compareTo(a.date));
    return list;
  }

  Future<void> saveImportRecord(ImportRecord record) async {
    await _hiveService.importsBox.put(record.id, record.toMap());
  }

  Future<void> deleteImportRecord(String id) async {
    await _hiveService.importsBox.delete(id);
  }
}
