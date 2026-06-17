enum TaskPriority { low, medium, high }

enum TaskStatus { newTask, inProgress, done, overdue }

extension TaskPriorityLabel on TaskPriority {
  String get label {
    switch (this) {
      case TaskPriority.low:
        return 'Низкий';
      case TaskPriority.medium:
        return 'Средний';
      case TaskPriority.high:
        return 'Высокий';
    }
  }
}

extension TaskStatusLabel on TaskStatus {
  String get label {
    switch (this) {
      case TaskStatus.newTask:
        return 'Новое';
      case TaskStatus.inProgress:
        return 'В процессе';
      case TaskStatus.done:
        return 'Выполнено';
      case TaskStatus.overdue:
        return 'Просрочено';
    }
  }
}

class StudyTask {
  StudyTask({
    required this.id,
    required this.userId,
    required this.title,
    this.description = '',
    this.subjectId,
    required this.deadline,
    this.priority = TaskPriority.medium,
    this.status = TaskStatus.newTask,
    DateTime? createdAt,
    DateTime? updatedAt,
  })  : createdAt = createdAt ?? DateTime.now(),
        updatedAt = updatedAt ?? DateTime.now();

  final String id;
  final String userId;
  String title;
  String description;
  String? subjectId;
  DateTime deadline;
  TaskPriority priority;
  TaskStatus status;
  final DateTime createdAt;
  DateTime updatedAt;

  bool get isOverdue =>
      status != TaskStatus.done && deadline.isBefore(DateTime.now());

  TaskStatus get effectiveStatus =>
      isOverdue ? TaskStatus.overdue : status;

  Map<String, dynamic> toMap() => {
        'id': id,
        'userId': userId,
        'title': title,
        'description': description,
        'subjectId': subjectId,
        'deadline': deadline.toIso8601String(),
        'priority': priority.index,
        'status': status.index,
        'createdAt': createdAt.toIso8601String(),
        'updatedAt': updatedAt.toIso8601String(),
      };

  factory StudyTask.fromMap(Map<String, dynamic> map) => StudyTask(
        id: map['id'] as String,
        userId: map['userId'] as String,
        title: map['title'] as String,
        description: map['description'] as String? ?? '',
        subjectId: map['subjectId'] as String?,
        deadline: DateTime.parse(map['deadline'] as String),
        priority: TaskPriority.values[map['priority'] as int],
        status: TaskStatus.values[map['status'] as int],
        createdAt: DateTime.parse(map['createdAt'] as String),
        updatedAt: DateTime.parse(map['updatedAt'] as String),
      );
}
