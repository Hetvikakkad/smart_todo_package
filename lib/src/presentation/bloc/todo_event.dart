part of 'todo_bloc.dart';

sealed class TodoEvent extends Equatable {
  const TodoEvent();

  @override
  List<Object?> get props => [];
}

/// Load todos on initial screen open.
final class LoadTodos extends TodoEvent {
  const LoadTodos();
}

/// Pull-to-refresh todos from remote/cache.
final class RefreshTodos extends TodoEvent {
  const RefreshTodos();
}

/// Create a new todo task.
final class CreateTodo extends TodoEvent {
  const CreateTodo(this.task);

  final TodoEntity task;

  @override
  List<Object?> get props => [task];
}

/// Update an existing todo task.
final class UpdateTodo extends TodoEvent {
  const UpdateTodo(this.task);

  final TodoEntity task;

  @override
  List<Object?> get props => [task];
}

/// Delete a todo by id.
final class DeleteTodo extends TodoEvent {
  const DeleteTodo(this.id);

  final String id;

  @override
  List<Object?> get props => [id];
}

/// Toggle completion status of a todo.
final class ToggleTodoStatus extends TodoEvent {
  const ToggleTodoStatus(this.task);

  final TodoEntity task;

  @override
  List<Object?> get props => [task];
}

/// Search todos by query string.
final class SearchTodos extends TodoEvent {
  const SearchTodos(this.query);

  final String query;

  @override
  List<Object?> get props => [query];
}

/// Filter todos by completion, priority, and/or task type.
final class FilterTodos extends TodoEvent {
  const FilterTodos({
    this.isCompleted,
    this.priority,
    this.taskType,
  });

  final bool? isCompleted;
  final String? priority;
  final String? taskType;

  @override
  List<Object?> get props => [isCompleted, priority, taskType];
}
