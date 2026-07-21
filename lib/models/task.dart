enum Priority { low, medium, high }

// Interface pour la conversion en JSON
abstract class Serializable {
  Map<String, dynamic> toJson();
}

// Classe abstraite principale
abstract class Task implements Serializable {
  final String id;
  String title;
  Priority priority;
  DateTime? dueDate;
  bool isCompleted;

  Task({
    required this.id,
    required this.title,
    required this.priority,
    this.dueDate,
    this.isCompleted = false,
  });

  String get taskType;
}

// Héritage : Tâche Standard
class StandardTask extends Task {
  StandardTask({
    required super.id,
    required super.title,
    super.priority = Priority.medium,
    super.dueDate,
    super.isCompleted,
  });

  @override
  String get taskType => 'Standard';

  @override
  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'priority': priority.name,
        'dueDate': dueDate?.toIso8601String(),
        'isCompleted': isCompleted,
        'type': taskType,
      };
}

// Héritage : Tâche Urgente
class UrgentTask extends Task {
  UrgentTask({
    required super.id,
    required super.title,
    super.dueDate,
    super.isCompleted,
  }) : super(priority: Priority.high);

  @override
  String get taskType => 'Urgente';

  @override
  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'priority': priority.name,
        'dueDate': dueDate?.toIso8601String(),
        'isCompleted': isCompleted,
        'type': taskType,
      };
}
