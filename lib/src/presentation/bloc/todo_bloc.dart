import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../customization/todo_callbacks.dart';
import '../../domain/entities/todo_entity.dart';
import '../../domain/usecases/create_task.dart';
import '../../domain/usecases/delete_task.dart';
import '../../domain/usecases/get_tasks.dart';
import '../../domain/usecases/update_task.dart';

part 'todo_event.dart';
part 'todo_state.dart';

/// BLoC managing Todo list state and mutations.
class TodoBloc extends Bloc<TodoEvent, TodoState> {
  TodoBloc({
    required GetTasks getTasks,
    required CreateTask createTask,
    required UpdateTask updateTask,
    required DeleteTask deleteTask,
    TodoCallbacks? callbacks,
  })  : _getTasks = getTasks,
        _createTask = createTask,
        _updateTask = updateTask,
        _deleteTask = deleteTask,
        _callbacks = callbacks ?? const TodoCallbacks(),
        super(const TodoInitial()) {
    on<LoadTodos>(_onLoadTodos);
    on<RefreshTodos>(_onRefreshTodos);
    on<CreateTodo>(_onCreateTodo);
    on<UpdateTodo>(_onUpdateTodo);
    on<DeleteTodo>(_onDeleteTodo);
    on<ToggleTodoStatus>(_onToggleTodoStatus);
    on<SearchTodos>(_onSearchTodos);
    on<FilterTodos>(_onFilterTodos);
  }

  final GetTasks _getTasks;
  final CreateTask _createTask;
  final UpdateTask _updateTask;
  final DeleteTask _deleteTask;
  final TodoCallbacks _callbacks;

  List<TodoEntity> _allTodos = [];

  Future<void> _onLoadTodos(LoadTodos event, Emitter<TodoState> emit) async {
    emit(const TodoLoading());
    await _fetchAndEmit(emit);
  }

  Future<void> _onRefreshTodos(
    RefreshTodos event,
    Emitter<TodoState> emit,
  ) async {
    await _fetchAndEmit(emit);
  }

  Future<void> _fetchAndEmit(Emitter<TodoState> emit) async {
    try {
      _allTodos = await _getTasks();
      if (_allTodos.isEmpty) {
        emit(const TodoEmpty());
      } else {
        emit(TodoLoaded(todos: List.unmodifiable(_allTodos)));
      }
    } catch (e) {
      emit(TodoError(e.toString()));
    }
  }

  Future<void> _onCreateTodo(CreateTodo event, Emitter<TodoState> emit) async {
    final previous = _currentTodos();
    emit(TodoCreating(previousTodos: previous));
    try {
      final created = await _createTask(event.task);
      _allTodos = [..._allTodos, created];
      _callbacks.onTaskCreated?.call(created);
      _emitFilteredState(emit);
    } catch (e) {
      emit(TodoError(e.toString()));
      if (previous.isNotEmpty) {
        emit(TodoLoaded(todos: previous));
      }
    }
  }

  Future<void> _onUpdateTodo(UpdateTodo event, Emitter<TodoState> emit) async {
    final previous = _currentTodos();
    emit(TodoUpdating(taskId: event.task.id, previousTodos: previous));
    try {
      final updated = await _updateTask(event.task);
      _allTodos =
          _allTodos.map((t) => t.id == updated.id ? updated : t).toList();
      _callbacks.onTaskUpdated?.call(updated);
      _emitFilteredState(emit);
    } catch (e) {
      emit(TodoError(e.toString()));
      if (previous.isNotEmpty) {
        emit(TodoLoaded(todos: previous));
      }
    }
  }

  Future<void> _onDeleteTodo(DeleteTodo event, Emitter<TodoState> emit) async {
    final previous = _currentTodos();
    emit(TodoDeleting(taskId: event.id, previousTodos: previous));
    try {
      await _deleteTask(event.id);
      _allTodos = _allTodos.where((t) => t.id != event.id).toList();
      _callbacks.onTaskDeleted?.call(event.id);
      if (_allTodos.isEmpty) {
        emit(const TodoEmpty());
      } else {
        _emitFilteredState(emit);
      }
    } catch (e) {
      emit(TodoError(e.toString()));
      if (previous.isNotEmpty) {
        emit(TodoLoaded(todos: previous));
      }
    }
  }

  Future<void> _onToggleTodoStatus(
    ToggleTodoStatus event,
    Emitter<TodoState> emit,
  ) async {
    final updated = event.task.copyWith(isCompleted: !event.task.isCompleted);
    add(UpdateTodo(updated));
    if (updated.isCompleted) {
      _callbacks.onTaskCompleted?.call(updated);
    }
  }

  Future<void> _onSearchTodos(
    SearchTodos event,
    Emitter<TodoState> emit,
  ) async {
    final current = state;
    if (current is TodoLoaded) {
      final filtered = _applyFilters(
        isCompleted: current.filterCompleted,
        priority: current.filterPriority,
        taskType: current.filterTaskType,
        searchQuery: event.query,
      );
      emit(
        current.copyWith(
          todos: filtered,
          searchQuery: event.query,
        ),
      );
    }
  }

  Future<void> _onFilterTodos(
    FilterTodos event,
    Emitter<TodoState> emit,
  ) async {
    final filtered = _applyFilters(
      isCompleted: event.isCompleted,
      priority: event.priority,
      taskType: event.taskType,
      searchQuery: state is TodoLoaded ? (state as TodoLoaded).searchQuery : '',
    );

    final current = state;
    if (filtered.isEmpty) {
      emit(const TodoEmpty());
      return;
    }

    if (current is TodoLoaded) {
      emit(
        current.copyWith(
          todos: filtered,
          filterCompleted: event.isCompleted,
          filterPriority: event.priority,
          filterTaskType: event.taskType,
          clearFilterCompleted: event.isCompleted == null,
          clearFilterPriority: event.priority == null,
          clearFilterTaskType: event.taskType == null,
        ),
      );
    } else {
      emit(
        TodoLoaded(
          todos: filtered,
          filterCompleted: event.isCompleted,
          filterPriority: event.priority,
          filterTaskType: event.taskType,
        ),
      );
    }
  }

  List<TodoEntity> _applyFilters({
    bool? isCompleted,
    String? priority,
    String? taskType,
    String searchQuery = '',
  }) {
    var filtered = List<TodoEntity>.from(_allTodos);

    if (searchQuery.isNotEmpty) {
      final query = searchQuery.toLowerCase();
      filtered = filtered
          .where(
            (t) =>
                t.title.toLowerCase().contains(query) ||
                (t.description?.toLowerCase().contains(query) ?? false) ||
                (t.assignedToName?.toLowerCase().contains(query) ?? false),
          )
          .toList();
    }
    if (isCompleted != null) {
      filtered =
          filtered.where((t) => t.isCompleted == isCompleted).toList();
    }
    if (priority != null && priority.isNotEmpty) {
      final target = priority.toLowerCase();
      filtered = filtered
          .where((t) => (t.priority ?? '').toLowerCase() == target)
          .toList();
    }
    if (taskType != null && taskType.isNotEmpty) {
      filtered =
          filtered.where((t) => t.taskType.value == taskType).toList();
    }
    return filtered;
  }

  List<TodoEntity> _currentTodos() {
    final current = state;
    if (current is TodoLoaded) return current.todos;
    if (current is TodoCreating) return current.previousTodos;
    if (current is TodoUpdating) return current.previousTodos;
    if (current is TodoDeleting) return current.previousTodos;
    return _allTodos;
  }

  void _emitFilteredState(Emitter<TodoState> emit) {
    final current = state;
    if (current is TodoLoaded) {
      final filtered = _applyFilters(
        isCompleted: current.filterCompleted,
        priority: current.filterPriority,
        taskType: current.filterTaskType,
        searchQuery: current.searchQuery,
      );
      if (filtered.isEmpty) {
        emit(const TodoEmpty());
      } else {
        emit(current.copyWith(todos: filtered));
      }
    } else if (_allTodos.isEmpty) {
      emit(const TodoEmpty());
    } else {
      emit(TodoLoaded(todos: List.unmodifiable(_allTodos)));
    }
  }
}
