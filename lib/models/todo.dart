import 'dart:math';

class Todo {
  final String id;
  final String title;
  final DateTime dueDate;
  bool isDone;

  Todo({
    required this.id,
    required this.title,
    required this.dueDate,
    this.isDone = false,
  });

  static DateTime generateDueDate() {
    final random = Random();
    final daysOffset = 8 + random.nextInt(5); // 8–12 days later
    final hours = [7, 13, 20][random.nextInt(3)];
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day + daysOffset, hours, 0, 0);
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'dueDate': dueDate.toIso8601String(),
        'isDone': isDone,
      };

  factory Todo.fromJson(Map<String, dynamic> json) => Todo(
        id: json['id'] as String,
        title: json['title'] as String,
        dueDate: DateTime.parse(json['dueDate'] as String),
        isDone: json['isDone'] as bool,
      );
}
