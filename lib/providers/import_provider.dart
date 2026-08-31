import 'package:flutter/material.dart';
import '../repositories/import_repository.dart';
import '../models/import_record.dart';

class ImportProvider extends ChangeNotifier {
  final ImportRepository _repository = ImportRepository();

  List<ImportRecord> _records = [];
  List<ImportRecord> get records => _records;

  ImportProvider() {
    loadRecords();
  }

  void loadRecords() {
    _records = _repository.getAllImportRecords();
    notifyListeners();
  }

  Future<void> saveImportRecord(ImportRecord record) async {
    await _repository.saveImportRecord(record);
    loadRecords();
  }

  Future<void> deleteImportRecord(String id) async {
    await _repository.deleteImportRecord(id);
    loadRecords();
  }
}
