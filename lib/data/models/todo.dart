class Todo {
  const Todo({
    required this.id,
    required this.title,
    required this.description,
    required this.dueDate,
    required this.completed,
  });

  final int id;
  final String title;
  final String description;
  final DateTime? dueDate;
  final bool completed;

  factory Todo.fromJson(Map<String, dynamic> json) => Todo(
        id: (json['id'] as num).toInt(),
        title: json['title'] as String,
        description: (json['description'] as String?) ?? '',
        dueDate: json['due_date'] == null
            ? null
            : DateTime.parse(json['due_date'] as String),
        completed: json['completed'] as bool? ?? false,
      );

  Map<String, dynamic> toJson() => {
        'title': title,
        'description': description,
        'due_date': dueDate == null ? null : _dateString(dueDate!),
        'completed': completed,
      };

  static String _dateString(DateTime date) =>
      '${date.year.toString().padLeft(4, '0')}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
}
