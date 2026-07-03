import '../../core/storage/local_storage.dart';
import '../models/todo_model.dart';

/// Local data source backed by Hive storage.
class TodoLocalDataSource {
  const TodoLocalDataSource(this._localStorage);

  final LocalStorage _localStorage;

  Future<List<TodoModel>> getTasks() async {
    final cached = _localStorage.getTodos();
    return cached.map(TodoModel.fromJson).toList();
  }

  Future<void> saveTasks(List<TodoModel> tasks) async {
    final jsonList = tasks.map((t) => t.toJson()).toList();
    await _localStorage.saveTodos(jsonList);
  }

  Future<void> upsertTask(TodoModel task) async {
    final tasks = await getTasks();
    final index = tasks.indexWhere((t) => t.id == task.id);
    if (index >= 0) {
      tasks[index] = task;
    } else {
      tasks.add(task);
    }
    await saveTasks(tasks);
  }

  Future<void> removeTask(String id) async {
    final tasks = await getTasks();
    tasks.removeWhere((t) => t.id == id);
    await saveTasks(tasks);
  }
}
