import '../models/task.dart';

class TaskRepository {

  final List<Task> _tasks = [];

  List<Task> getTasks() {
    return _tasks;
  }

  void addTask(Task task) {
    _tasks.add(task);
  }

  void deleteTask(Task task) {
    _tasks.remove(task);
  }

  void updateTask(Task updatedTask) {

    final index = _tasks.indexWhere(
      (task) => task.id == updatedTask.id,
    );

    if (index != -1) {
      _tasks[index] = updatedTask;
    }
  }
}