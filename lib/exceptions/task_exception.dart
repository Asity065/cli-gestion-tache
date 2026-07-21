class TaskException implements Exception {
  final String message;
  TaskException(this.message);

  @override
  String toString() => 'Erreur TaskCLI : $message';
}
