import 'dart:io';
import 'package:gestiondetache/models/task.dart';
import 'package:gestiondetache/repositories/repository.dart';
import 'package:gestiondetache/exceptions/task_exception.dart';

void main() {
  final repo = TaskRepository();
  
  try {
    repo.loadFromFile();
  } catch (e) {
    print(e);
  }

  while (true) {
    print('\n=== GESTIONNAIRE DE TÂCHES CLI ===');
    print('1. Ajouter une tâche');
    print('2. Lister les tâches');
    print('3. Marquer une tâche comme terminée/en cours');
    print('4. Supprimer une tâche');
    print('5. Quitter');
    stdout.write('Choisissez une option : ');
    
    final choice = stdin.readLineSync();

    try {
      switch (choice) {
        case '1':
          stdout.write('Titre de la tâche : ');
          final title = stdin.readLineSync() ?? '';

          print('Type de tâche : 1. Standard  2. Urgente (Priorité Haute d\'office)');
          final typeChoice = stdin.readLineSync();

          stdout.write('Date limite (AAAA-MM-JJ, optionnel) : ');
          final dateInput = stdin.readLineSync();
          DateTime? dueDate = dateInput != null && dateInput.isNotEmpty ? DateTime.tryParse(dateInput) : null;

          final id = DateTime.now().millisecondsSinceEpoch.toString();

          if (typeChoice == '2') {
            repo.add(UrgentTask(id: id, title: title, dueDate: dueDate));
          } else {
            print('Priorité : 1. Low  2. Medium  3. High');
            final pChoice = stdin.readLineSync();
            var priority = Priority.medium;
            if (pChoice == '1') priority = Priority.low;
            if (pChoice == '3') priority = Priority.high;

            repo.add(StandardTask(id: id, title: title, priority: priority, dueDate: dueDate));
          }
          print('Tâche ajoutée avec succès !');
          break;

        case '2':
          final tasks = repo.getAll();
          if (tasks.isEmpty) {
            print('Aucune tâche enregistrée.');
            break;
          }

          print('Trier par : 1. Aucun  2. Priorité  3. Date limite');
          final sortChoice = stdin.readLineSync();

          List<Task> sortedTasks = List.from(tasks);
          if (sortChoice == '2') {
            sortedTasks.sort((a, b) => b.priority.index.compareTo(a.priority.index));
          } else if (sortChoice == '3') {
            sortedTasks.sort((a, b) {
              if (a.dueDate == null) return 1;
              if (b.dueDate == null) return -1;
              return a.dueDate!.compareTo(b.dueDate!);
            });
          }

          print('\n--- LISTE DES TÂCHES ---');
          for (var t in sortedTasks) {
            final status = t.isCompleted ? '[X]' : '[ ]';
            final dateStr = t.dueDate != null ? ' (Échéance: ${t.dueDate!.toIso8601String().split('T')[0]})' : '';
            print('$status ID: ${t.id} | ${t.title} [${t.priority.name.toUpperCase()}] (${t.taskType})$dateStr');
          }
          break;

        case '3':
          stdout.write('Entrez l\'ID de la tâche à modifier : ');
          final idToggle = stdin.readLineSync() ?? '';
          repo.toggleComplete(idToggle);
          print('Statut de la tâche mis à jour !');
          break;

        case '4':
          stdout.write('Entrez l\'ID de la tâche à supprimer : ');
          final idDelete = stdin.readLineSync() ?? '';
          repo.remove(idDelete);
          print('Tâche supprimée avec succès !');
          break;

        case '5':
          print('Au revoir !');
          exit(0);

        default:
          print('Option invalide.');
      }
    } on TaskException catch (e) {
      print('\n[ERREUR] ${e.message}');
    } catch (e) {
      print('\n[ERREUR INATTENDUE] $e');
    }
  }
}
