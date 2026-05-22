import 'package:flutter_bloc/flutter_bloc.dart';

import '../../task/data/models/task.dart';
import '../../task/data/repository/task_repository.dart';
import 'task_state.dart';

class TaskCubit extends Cubit<TaskState> {
  final TaskRepository repository;

  TaskCubit(this.repository)
      : super(
          const TaskState(
            tasks: [],
            selectedFilter: TaskFilter.all,
          ),
        );

  // load tasks
  void loadTasks() {
    final tasks = repository.getTasks();

    emit(
      state.copyWith(
        tasks: tasks,
      ),
    );
  }

  // add task
  void addTask(Task task) {
    repository.addTask(task);

    emit(
      state.copyWith(
        tasks: List.from(
          repository.getTasks(),
        ),
      ),
    );
  }

  // update task
  void updateTask(Task updatedTask) {
    repository.updateTask(updatedTask);

    emit(
      state.copyWith(
        tasks: List.from(
          repository.getTasks(),
        ),
      ),
    );
  }

  // delete task
  void deleteTask(Task task) {
    repository.deleteTask(task);
    emit(
      state.copyWith(
        tasks: List.from(
          repository.getTasks(),
        ),
      ),
    );
  }

  // toggle task
  void toggleTask(Task task) {
    final updatedTask = task.copyWith(
      isDone: !task.isDone,
    );
    repository.updateTask(updatedTask);
    emit(
      state.copyWith(
        tasks: List.from(
          repository.getTasks(),
        ),
      ),
    );
  }

  // change filter
  void changeFilter(TaskFilter filter) {
    emit(
      state.copyWith(
        selectedFilter: filter,
      ),
    );
  }
}
