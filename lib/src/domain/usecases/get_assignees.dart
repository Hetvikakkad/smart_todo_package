import '../entities/assignee_entity.dart';
import '../repositories/todo_repository.dart';

/// Use case for fetching people who can be assigned to tasks.
class GetAssignees {
  const GetAssignees(this._repository);

  final TodoRepository _repository;

  Future<List<Assignee>> call() => _repository.getAssignees();
}
