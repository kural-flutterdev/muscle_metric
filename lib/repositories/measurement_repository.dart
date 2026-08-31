import '../services/hive_service.dart';
import '../models/body_measurement.dart';

class MeasurementRepository {
  final HiveService _hiveService = HiveService();

  List<BodyMeasurement> getAllMeasurements() {
    final Map<dynamic, dynamic> rawMap = _hiveService.measurementsBox.toMap();
    final List<BodyMeasurement> list = [];
    rawMap.forEach((key, val) {
      if (val is Map) {
        list.add(BodyMeasurement.fromMap(val));
      }
    });
    list.sort((a, b) => b.date.compareTo(a.date));
    return list;
  }

  Future<void> saveMeasurement(BodyMeasurement entry) async {
    await _hiveService.measurementsBox.put(entry.id, entry.toMap());
  }

  Future<void> deleteMeasurement(String id) async {
    await _hiveService.measurementsBox.delete(id);
  }

  BodyMeasurement? getLatestMeasurement() {
    final list = getAllMeasurements();
    return list.isNotEmpty ? list.first : null;
  }
}
