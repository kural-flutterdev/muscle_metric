import 'package:flutter/material.dart';
import '../repositories/supplement_repository.dart';
import '../models/supplement.dart';
import '../models/supplement_log.dart';

class SupplementProvider extends ChangeNotifier {
  final SupplementRepository _repository = SupplementRepository();

  List<Supplement> _supplements = [];
  List<SupplementLog> _logs = [];

  List<Supplement> get supplements => _supplements;
  List<SupplementLog> get logs => _logs;
  List<Supplement> get catalogPresets => _repository.getCatalogSupplements();
  List<Supplement> get basicSupplementPresets => catalogPresets;

  SupplementProvider() {
    loadData();
  }

  void loadData() {
    _supplements = _repository.getAllSupplements();
    _logs = _repository.getAllLogs();
    notifyListeners();
  }

  bool isSupplementChosen(Supplement preset) {
    return _supplements.any((s) =>
        s.id == preset.id || s.name.trim().toLowerCase() == preset.name.trim().toLowerCase());
  }

  Future<void> toggleCatalogSupplement(Supplement preset) async {
    final existingIndex = _supplements.indexWhere((s) =>
        s.id == preset.id || s.name.trim().toLowerCase() == preset.name.trim().toLowerCase());
    if (existingIndex != -1) {
      await _repository.deleteSupplement(_supplements[existingIndex].id);
    } else {
      final copy = Supplement(
        id: preset.id,
        name: preset.name,
        category: preset.category,
        brand: preset.brand,
        servingAmount: preset.servingAmount,
        servingUnit: preset.servingUnit,
        scoopLevel: preset.scoopLevel,
        dosageMg: preset.dosageMg,
        frequency: preset.frequency,
        preferredTime: preset.preferredTime,
        notes: preset.notes,
        startDate: DateTime.now(),
        photoPath: preset.photoPath,
      );
      await _repository.saveSupplement(copy);
    }
    loadData();
  }

  Future<void> loadAllBasicSupplements() async {
    await _repository.seedDefaultSupplements();
    loadData();
  }

  Future<void> saveSupplement(Supplement supplement) async {
    await _repository.saveSupplement(supplement);
    loadData();
  }

  Future<void> deleteSupplement(String id) async {
    await _repository.deleteSupplement(id);
    loadData();
  }

  Future<void> toggleLogStatus(String supplementId, DateTime date, String currentStatus) async {
    String newStatus = 'taken';
    if (currentStatus == 'taken') {
      newStatus = 'skipped';
    } else if (currentStatus == 'skipped') {
      newStatus = 'pending';
    }
    await _repository.updateLogStatus(supplementId, date, newStatus);
    loadData();
  }

  String getLogStatusForSupplement(String supplementId, DateTime date) {
    final dateStr = "${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}";
    final match = _logs.firstWhere(
      (l) => l.supplementId == supplementId && "${l.date.year}-${l.date.month.toString().padLeft(2, '0')}-${l.date.day.toString().padLeft(2, '0')}" == dateStr,
      orElse: () => SupplementLog(id: '', supplementId: supplementId, supplementName: '', date: date, status: 'pending'),
    );
    return match.status;
  }

  double getTodayCompletionPercentage() {
    if (_supplements.isEmpty) return 0.0;
    final now = DateTime.now();
    int takenCount = 0;
    for (final s in _supplements) {
      if (getLogStatusForSupplement(s.id, now) == 'taken') {
        takenCount++;
      }
    }
    return ((takenCount / _supplements.length) * 100).clamp(0.0, 100.0);
  }
}
