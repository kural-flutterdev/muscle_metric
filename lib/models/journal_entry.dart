class JournalEntry {
  String id;
  String title;
  String content;
  DateTime date;
  List<String> tags;

  JournalEntry({
    required this.id,
    required this.title,
    required this.content,
    required this.date,
    required this.tags,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'content': content,
      'date': date.toIso8601String(),
      'tags': tags,
    };
  }

  factory JournalEntry.fromMap(Map<dynamic, dynamic> map) {
    return JournalEntry(
      id: map['id'] ?? '',
      title: map['title'] ?? '',
      content: map['content'] ?? '',
      date: DateTime.tryParse(map['date'] ?? '') ?? DateTime.now(),
      tags: (map['tags'] as List?)?.map((e) => e.toString()).toList() ?? [],
    );
  }
}
