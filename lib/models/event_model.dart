class Event {
  String title;
  String category;
  DateTime date;
  String time;
  String location;
  String notes;
  bool isDone;

  Event({
    required this.title,
    required this.category,
    required this.date,
    required this.time,
    required this.location,
    required this.notes,
    this.isDone = false,
  });

  factory Event.fromJson(Map<String, dynamic> json) {
    return Event(
      title: json['title'],
      category: json['category'],
      date: DateTime.parse(json['date']),
      time: json['time'],
      location: json['location'],
      notes: json['notes'],
      isDone: json['isDone'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'title': title,
      'category': category,
      'date': date.toIso8601String(),
      'time': time,
      'location': location,
      'notes': notes,
      'isDone': isDone,
    };
  }
}
