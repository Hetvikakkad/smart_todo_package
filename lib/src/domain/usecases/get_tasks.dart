import '../entities/todo_entity.dart';
import '../repositories/todo_repository.dart';

/// Use case: fetch all tasks.
class GetTasks {
  const GetTasks(this._repository);

  final TodoRepository _repository;

  Future<List<TodoEntity>> call() => _repository.getTasks();
}
