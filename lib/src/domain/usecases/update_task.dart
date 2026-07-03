import '../entities/todo_entity.dart';
import '../repositories/todo_repository.dart';

/// Use case: update an existing task.
class UpdateTask {
  const UpdateTask(this._repository);

  final TodoRepository _repository;

  Future<TodoEntity> call(TodoEntity task) => _repository.updateTask(task);
}
