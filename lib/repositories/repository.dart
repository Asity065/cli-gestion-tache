import 'dart:convert';
import 'dart:io';
import '../models/task.dart';
import '../exceptions/task_exception.dart';

// Interface Générique
abstract class Repository<T> {
  void add(T item);
  List<T> getAll();
  void remove(String id);
  void saveToFile();
  void loadFromFile();
}

// Implémentation pour les tâches
class TaskRepository implements Repository<Task> {
  final String filePath;
  List<Task> _tasks = [];

  TaskRepository({this.filePath = 'tasks.json'});

  @override
  void add(Task task) {
    if (task.title.trim().isEmpty) {
      throw TaskException('Le titre de la tâche ne peut pas être vide.');
    }
    _tasks.add(task);
    saveToFile();
  }

  @override
  List<Task> getAll() => List.unmodifiable(_tasks);

  @override
  void remove(String id) {
    final initialLength = _tasks.length;
    _tasks.removeWhere((t) => t.id == id);
    if (_tasks.length == initialLength) {
      throw TaskException('Tâche introuvable avec l\'ID : $id');
    }
    saveToFile();
  }

  void toggleComplete(String id) {
    final task = _tasks.firstWhere(
      (t) => t.id == id,
      orElse: () => throw TaskException('Tâche introuvable pour modification.'),
    );
    task.isCompleted = !task.isCompleted;
    saveToFile();
  }

  @override
  void saveToFile() {
    try {
      final file = File(filePath);
      final jsonString = jsonEncode(_tasks.map((t) => t.toJson()).toList());
      file.writeAsStringSync(jsonString);
    } catch (e) {
      throw TaskException('Impossible de sauvegarder les données.');
    }
  }

  @override
  void loadFromFile() {
    try {
      final file = File(filePath);
      if (!file.existsSync()) return;

      final jsonString = file.readAsStringSync();
      final List<dynamic> jsonList = jsonDecode(jsonString);

      _tasks = jsonList.map((json) {
        final id = json['id'] as String;
        final title = json['title'] as String;
        final isCompleted = json['isCompleted'] as bool;
        final dueDate = json['dueDate'] != null ? DateTime.parse(json['dueDate']) : null;
        final type = json['type'] as String;

        if (type == 'Urgente') {
          return UrgentTask(id: id, title: title, dueDate: dueDate, isCompleted: isCompleted);
        } else {
          final priorityStr = json['priority'] as String;
          final priority = Priority.values.byName(priorityStr);
          return StandardTask(id: id, title: title, priority: priority, dueDate: dueDate, isCompleted: isCompleted);
        }
      }).toList();
    } catch (e) {
      throw TaskException('Erreur lors du chargement du fichier JSON.');
    }
  }
}
