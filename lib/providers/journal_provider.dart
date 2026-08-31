import 'package:flutter/material.dart';
import '../repositories/journal_repository.dart';
import '../models/journal_entry.dart';

class JournalProvider extends ChangeNotifier {
  final JournalRepository _repository = JournalRepository();

  List<JournalEntry> _entries = [];
  List<JournalEntry> get entries => _entries;

  JournalProvider() {
    loadEntries();
  }

  void loadEntries() {
    _entries = _repository.getAllJournalEntries();
    notifyListeners();
  }

  Future<void> saveJournalEntry(JournalEntry entry) async {
    await _repository.saveJournalEntry(entry);
    loadEntries();
  }

  Future<void> deleteJournalEntry(String id) async {
    await _repository.deleteJournalEntry(id);
    loadEntries();
  }
}
