class Task {
  final String id;
  String title;
  String note;
  String category;
  String priority;
  bool isDone;
  DateTime createdAt;

  Task({
    required this.id,
    required this.title,
    this.note = '',
    this.category = 'Personal',
    this.priority = 'medium',
    this.isDone = false,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();
}
