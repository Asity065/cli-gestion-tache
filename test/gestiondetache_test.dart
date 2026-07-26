import 'dart:io';

import 'package:test/test.dart';

import 'package:gestiondetache/repositories/repository.dart';
import 'package:gestiondetache/models/task.dart';
import 'package:gestiondetache/exceptions/task_exception.dart';

void main() {
  late TaskRepository repository;

  setUp(() {
    repository = TaskRepository(filePath: 'test_tasks.json');
    final file = File('test_tasks.json');
    if (file.existsSync()) {
      file.deleteSync();
    }
  });

  tearDown(() {
    final file = File('test_tasks.json');
    if (file.existsSync()) {
      file.deleteSync();
    }
  });

  test('Ajout d\'une tâche', () {
    final task = StandardTask(
      id: '1',
      title: 'Faire les devoirs',
      priority: Priority.medium,
    );

    repository.add(task);

    expect(repository.getAll().length, 1);
  });

  test('Suppression d\'une tâche', () {
    final task = StandardTask(
      id: '1',
      title: 'Faire les devoirs',
      priority: Priority.low,
    );

    repository.add(task);
    repository.remove('1');

    expect(repository.getAll().isEmpty, true);
  });

  test('Marquer une tâche comme terminée', () {
    final task = StandardTask(
      id: '1',
      title: 'Réviser Dart',
      priority: Priority.high,
    );

    repository.add(task);
    repository.toggleComplete('1');

    expect(repository.getAll().first.isCompleted, true);
  });

  test('Exception si le titre est vide', () {
    expect(
      () => repository.add(
        StandardTask(
          id: '2',
          title: '',
          priority: Priority.low,
        ),
      ),
      throwsA(isA<TaskException>()),
    );
  });

  test('Sauvegarde et chargement JSON', () {
    repository.add(
      StandardTask(
        id: '1',
        title: 'Tester JSON',
        priority: Priority.medium,
      ),
    );

    final repo2 = TaskRepository(filePath: 'test_tasks.json');
    repo2.loadFromFile();

    expect(repo2.getAll().length, 1);
  });
}
