import 'package:flutter/material.dart';
import '../repositories/measurement_repository.dart';
import '../models/body_measurement.dart';

class MeasurementProvider extends ChangeNotifier {
  final MeasurementRepository _repository = MeasurementRepository();

  List<BodyMeasurement> _measurements = [];
  List<BodyMeasurement> get measurements => _measurements;

  BodyMeasurement? get latestMeasurement => _repository.getLatestMeasurement();

  MeasurementProvider() {
    loadMeasurements();
  }

  void loadMeasurements() {
    _measurements = _repository.getAllMeasurements();
    notifyListeners();
  }

  Future<void> saveMeasurement(BodyMeasurement entry) async {
    await _repository.saveMeasurement(entry);
    loadMeasurements();
  }

  Future<void> deleteMeasurement(String id) async {
    await _repository.deleteMeasurement(id);
    loadMeasurements();
  }
}
