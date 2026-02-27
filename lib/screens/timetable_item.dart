class TimetableItem {
  final String id;
  final String title; // e.g. Class 10A / Personal
  final String timetableText;
  final DateTime createdAt;

  TimetableItem({
    required this.id,
    required this.title,
    required this.timetableText,
    required this.createdAt,
  });

  factory TimetableItem.fromMap(String id, Map<String, dynamic> data) {
    final created = data['createdAt'];
    return TimetableItem(
      id: id,
      title: (data['title'] ?? 'Timetable').toString(),
      timetableText: (data['timetableText'] ?? '').toString(),
      createdAt: created is DateTime
          ? created
          : (created?.toDate?.call() ?? DateTime.now()),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'timetableText': timetableText,
      'createdAt': createdAt,
    };
  }
}
