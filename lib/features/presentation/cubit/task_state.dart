import '../../task/data/models/task.dart';

enum TaskFilter {
  all,
  pending,
  done,
}

class TaskState {

  final List<Task> tasks;

  final TaskFilter selectedFilter;

  const TaskState({
    required this.tasks,
    required this.selectedFilter,
  });

  List<Task> get filteredTasks {

    switch (selectedFilter) {

      case TaskFilter.pending:
        return tasks
            .where((task) => !task.isDone)
            .toList();

      case TaskFilter.done:
        return tasks
            .where((task) => task.isDone)
            .toList();

      case TaskFilter.all:
        return tasks;
    }
  }

  int get pendingCount =>
      tasks
          .where((task) => !task.isDone)
          .length;

  int get doneCount =>
      tasks
          .where((task) => task.isDone)
          .length;

  int get totalCount => tasks.length;

  TaskState copyWith({
    List<Task>? tasks,
    TaskFilter? selectedFilter,
  }) {

    return TaskState(
      tasks: tasks ?? this.tasks,

      selectedFilter:
          selectedFilter ?? this.selectedFilter,
    );
  }
}