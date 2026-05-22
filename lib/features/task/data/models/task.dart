class Task {

  final String id;
  final String title;
  final String note;
  final String category;
  final String priority;
  final bool isDone;

  const Task({
    required this.id,
    required this.title,
    this.note = '',
    required this.category,
    required this.priority,
    this.isDone = false,
  });

  Task copyWith({
    String? id,
    String? title,
    String? note,
    String? category,
    String? priority,
    bool? isDone,
  }) {

    return Task(
      id: id ?? this.id,
      title: title ?? this.title,
      note: note ?? this.note,
      category: category ?? this.category,
      priority: priority ?? this.priority,
      isDone: isDone ?? this.isDone,
    );
  }
}