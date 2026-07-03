import '../entities/todo_entity.dart';
import '../repositories/todo_repository.dart';

/// Use case: create a new task.
class CreateTask {
  const CreateTask(this._repository);

  final TodoRepository _repository;

  Future<TodoEntity> call(TodoEntity task) => _repository.createTask(task);
}
