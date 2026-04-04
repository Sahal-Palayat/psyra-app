class JournalEntry {
  final String mood;
  final String note;
  final String date;

  JournalEntry({
    required this.mood,
    required this.note,
    required this.date,
  });

  factory JournalEntry.fromJson(Map<String, dynamic> json) {
    return JournalEntry(
      mood: json['mood'],
      note: json['note'],
      date: json['date'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "mood": mood,
      "notes": note,
      "date": date,
    };
  }
}