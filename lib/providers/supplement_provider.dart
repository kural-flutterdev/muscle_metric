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

  SupplementProvider() {
    loadData();
  }

  void loadData() {
    _supplements = _repository.getAllSupplements();
    _logs = _repository.getAllLogs();
    notifyListeners();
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
