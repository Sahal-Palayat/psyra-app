class JournalEntry {
  final String mood;
  final String notes;
  final DateTime date;
  final DateTime? updatedAt;

  JournalEntry({
    required this.mood,
    required this.notes,
    required this.date,
    this.updatedAt,
  });

  factory JournalEntry.fromJson(Map<String, dynamic> json) {
    return JournalEntry(
      mood: json['mood'] ?? '',
      notes: json['notes'] ?? json['note'] ?? '', 
      date: json['date'] is String ? DateTime.parse(json['date']) : DateTime.now(),
      updatedAt: json['updatedAt'] is String 
          ? DateTime.parse(json['updatedAt']) 
          : (json['date'] is String ? DateTime.parse(json['date']) : DateTime.now()),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'mood': mood,
      'notes': notes,
      'date': date.toIso8601String().split('T')[0], // Sends YYYY-MM-DD to backend
    };
  }
}