class JournalEntry {
  final String mood;
  final String date;
  final String notes;
  final int timestamp;

  JournalEntry({
    required this.mood,
    required this.date,
    required this.notes,
    required this.timestamp,
  });

  factory JournalEntry.fromJson(Map<String,dynamic> json){
    return JournalEntry(
      mood:json['mood'] ?? '',
      date:json['date'] ?? '',
      notes:json['notes'] ?? '',
      timestamp: json['timestamp'] ?? '',

    );
  }
}