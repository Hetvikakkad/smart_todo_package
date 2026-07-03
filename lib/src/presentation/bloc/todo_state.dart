part of 'todo_bloc.dart';

sealed class TodoState extends Equatable {
  const TodoState();

  @override
  List<Object?> get props => [];
}

/// Initial state before any data is loaded.
final class TodoInitial extends TodoState {
  const TodoInitial();
}

/// Loading todos from repository.
final class TodoLoading extends TodoState {
  const TodoLoading();
}

/// Todos loaded successfully.
final class TodoLoaded extends TodoState {
  const TodoLoaded({
    required this.todos,
    this.searchQuery = '',
    this.filterCompleted,
    this.filterPriority,
    this.filterTaskType,
  });

  final List<TodoEntity> todos;
  final String searchQuery;
  final bool? filterCompleted;
  final String? filterPriority;
  final String? filterTaskType;

  TodoLoaded copyWith({
    List<TodoEntity>? todos,
    String? searchQuery,
    bool? filterCompleted,
    String? filterPriority,
    String? filterTaskType,
    bool clearFilterCompleted = false,
    bool clearFilterPriority = false,
    bool clearFilterTaskType = false,
  }) {
    return TodoLoaded(
      todos: todos ?? this.todos,
      searchQuery: searchQuery ?? this.searchQuery,
      filterCompleted: clearFilterCompleted
          ? null
          : (filterCompleted ?? this.filterCompleted),
      filterPriority:
          clearFilterPriority ? null : (filterPriority ?? this.filterPriority),
      filterTaskType: clearFilterTaskType
          ? null
          : (filterTaskType ?? this.filterTaskType),
    );
  }

  @override
  List<Object?> get props =>
      [todos, searchQuery, filterCompleted, filterPriority, filterTaskType];
}

/// No todos available.
final class TodoEmpty extends TodoState {
  const TodoEmpty();
}

/// An error occurred.
final class TodoError extends TodoState {
  const TodoError(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}

/// Creating a new todo.
final class TodoCreating extends TodoState {
  const TodoCreating({this.previousTodos = const []});

  final List<TodoEntity> previousTodos;

  @override
  List<Object?> get props => [previousTodos];
}

/// Updating an existing todo.
final class TodoUpdating extends TodoState {
  const TodoUpdating({
    required this.taskId,
    this.previousTodos = const [],
  });

  final String taskId;
  final List<TodoEntity> previousTodos;

  @override
  List<Object?> get props => [taskId, previousTodos];
}

/// Deleting a todo.
final class TodoDeleting extends TodoState {
  const TodoDeleting({
    required this.taskId,
    this.previousTodos = const [],
  });

  final String taskId;
  final List<TodoEntity> previousTodos;

  @override
  List<Object?> get props => [taskId, previousTodos];
}
