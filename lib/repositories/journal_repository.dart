import '../services/hive_service.dart';
import '../models/journal_entry.dart';

class JournalRepository {
  final HiveService _hiveService = HiveService();

  List<JournalEntry> getAllJournalEntries() {
    final Map<dynamic, dynamic> rawMap = _hiveService.journalBox.toMap();
    final List<JournalEntry> list = [];
    rawMap.forEach((key, val) {
      if (val is Map) {
        list.add(JournalEntry.fromMap(val));
      }
    });
    list.sort((a, b) => b.date.compareTo(a.date));
    return list;
  }

  Future<void> saveJournalEntry(JournalEntry entry) async {
    await _hiveService.journalBox.put(entry.id, entry.toMap());
  }

  Future<void> deleteJournalEntry(String id) async {
    await _hiveService.journalBox.delete(id);
  }
}
