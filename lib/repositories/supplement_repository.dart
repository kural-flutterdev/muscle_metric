import '../services/hive_service.dart';
import '../models/supplement.dart';
import '../models/supplement_log.dart';

class SupplementRepository {
  final HiveService _hiveService = HiveService();

  List<Supplement> getAllSupplements() {
    final Map<dynamic, dynamic> rawMap = _hiveService.supplementsBox.toMap();
    final List<Supplement> list = [];
    rawMap.forEach((key, val) {
      if (val is Map) {
        list.add(Supplement.fromMap(val));
      }
    });
    return list;
  }

  Future<void> saveSupplement(Supplement supplement) async {
    await _hiveService.supplementsBox.put(supplement.id, supplement.toMap());
  }

  Future<void> deleteSupplement(String id) async {
    await _hiveService.supplementsBox.delete(id);
  }

  // Logs
  List<SupplementLog> getAllLogs() {
    final Map<dynamic, dynamic> rawMap = _hiveService.supplementLogsBox.toMap();
    final List<SupplementLog> list = [];
    rawMap.forEach((key, val) {
      if (val is Map) {
        list.add(SupplementLog.fromMap(val));
      }
    });
    list.sort((a, b) => b.date.compareTo(a.date));
    return list;
  }

  Future<void> saveLog(SupplementLog log) async {
    await _hiveService.supplementLogsBox.put(log.id, log.toMap());
  }

  Future<void> updateLogStatus(String supplementId, DateTime date, String status) async {
    final dateStr = "${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}";
    final logId = "${supplementId}_$dateStr";

    final existing = _hiveService.supplementLogsBox.get(logId);
    String name = 'Supplement';
    if (existing != null && existing is Map) {
      name = existing['supplementName'] ?? 'Supplement';
    } else {
      final suppMap = _hiveService.supplementsBox.get(supplementId);
      if (suppMap != null && suppMap is Map) {
        name = suppMap['name'] ?? 'Supplement';
      }
    }

    final log = SupplementLog(
      id: logId,
      supplementId: supplementId,
      supplementName: name,
      date: date,
      status: status,
      takenTime: status == 'taken' ? DateTime.now() : null,
    );

    await saveLog(log);
  }
}
