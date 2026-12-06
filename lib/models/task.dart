enum TaskPriority { low, medium, high }

enum TaskType { assignment, exam, revision, project, other }

class Task {
  final String id, subjectId, title, description;
  final DateTime dueDate;
  final TaskPriority priority;
  final TaskType type;
  final bool isCompleted;
  const Task({
    required this.id,
    required this.subjectId,
    required this.title,
    required this.dueDate,
    this.description = '',
    this.priority = TaskPriority.medium,
    this.type = TaskType.assignment,
    this.isCompleted = false,
  });
  Task copyWith({
    String? subjectId,
    String? title,
    String? description,
    DateTime? dueDate,
    TaskPriority? priority,
    TaskType? type,
    bool? isCompleted,
  }) => Task(
    id: id,
    subjectId: subjectId ?? this.subjectId,
    title: title ?? this.title,
    description: description ?? this.description,
    dueDate: dueDate ?? this.dueDate,
    priority: priority ?? this.priority,
    type: type ?? this.type,
    isCompleted: isCompleted ?? this.isCompleted,
  );
  Map<String, dynamic> toJson() => {
    'id': id,
    'subjectId': subjectId,
    'title': title,
    'description': description,
    'dueDate': dueDate.toIso8601String(),
    'priority': priority.name,
    'type': type.name,
    'isCompleted': isCompleted,
  };
  factory Task.fromJson(Map<String, dynamic> json) => Task(
    id: json['id'] as String,
    subjectId: json['subjectId'] as String,
    title: json['title'] as String,
    description: json['description'] as String,
    dueDate: DateTime.parse(json['dueDate'] as String),
    priority: TaskPriority.values.byName(json['priority'] as String),
    type: TaskType.values.byName(json['type'] as String),
    isCompleted: json['isCompleted'] as bool,
  );
}
