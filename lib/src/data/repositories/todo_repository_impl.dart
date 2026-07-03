import '../../core/config/todo_config.dart';
import '../../core/helpers/logger.dart';
import '../../domain/entities/assignee_entity.dart';
import '../../domain/entities/task_message.dart';
import '../../domain/entities/todo_entity.dart';
import '../../domain/repositories/todo_repository.dart';
import '../../offline/network_listener.dart';
import '../../offline/pending_action_queue.dart';
import '../../offline/sync_manager.dart';
import '../datasource/todo_local_datasource.dart';
import '../datasource/todo_remote_datasource.dart';
import '../models/todo_model.dart';

/// Implementation of [TodoRepository] with offline-first support.
class TodoRepositoryImpl implements TodoRepository {
  TodoRepositoryImpl({
    required TodoConfig config,
    required TodoRemoteDataSource remoteDataSource,
    required TodoLocalDataSource localDataSource,
    required NetworkListener networkListener,
    required PendingActionQueue pendingActionQueue,
    required SyncManager syncManager,
    required bool enableOfflineSync,
  })  : _config = config,
        _remote = remoteDataSource,
        _local = localDataSource,
        _networkListener = networkListener,
        _queue = pendingActionQueue,
        _syncManager = syncManager,
        _enableOfflineSync = enableOfflineSync;

  final TodoConfig _config;

  final TodoRemoteDataSource _remote;
  final TodoLocalDataSource _local;
  final NetworkListener _networkListener;
  final PendingActionQueue _queue;
  final SyncManager _syncManager;
  final bool _enableOfflineSync;

  @override
  Future<List<TodoEntity>> getTasks() async {
    final isOnline = await _networkListener.isConnected;

    if (isOnline) {
      try {
        final remoteTasks = await _remote.getTasks();
        await _local.saveTasks(remoteTasks);
        return remoteTasks.map((t) => t.toEntity()).toList();
      } catch (e) {
        Logger.error('Remote fetch failed, falling back to cache', e);
        final cached = await _local.getTasks();
        if (cached.isNotEmpty) {
          return cached.map((t) => t.toEntity()).toList();
        }
        rethrow;
      }
    }

    final cached = await _local.getTasks();
    return cached.map((t) => t.toEntity()).toList();
  }

  @override
  Future<TodoEntity> createTask(TodoEntity task) async {
    final model = TodoModel.fromEntity(task);
    final isOnline = await _networkListener.isConnected;

    if (isOnline) {
      try {
        final created = await _remote.createTask(model);
        await _local.upsertTask(created);
        return created.toEntity();
      } catch (e) {
        if (!_enableOfflineSync) rethrow;
        Logger.error('Create failed, queuing offline', e);
      }
    }

    await _local.upsertTask(model);
    if (_enableOfflineSync) {
      await _queue.enqueue(
        PendingActionQueue.createAction(
          type: PendingActionQueue.create,
          payload: model.toJson(),
        ),
      );
    }
    return model.toEntity();
  }

  @override
  Future<TodoEntity> updateTask(TodoEntity task) async {
    final model = TodoModel.fromEntity(task);
    final isOnline = await _networkListener.isConnected;

    if (isOnline) {
      try {
        final updated = await _remote.updateTask(model);
        await _local.upsertTask(updated);
        return updated.toEntity();
      } catch (e) {
        if (!_enableOfflineSync) rethrow;
        Logger.error('Update failed, queuing offline', e);
      }
    }

    await _local.upsertTask(model);
    if (_enableOfflineSync) {
      await _queue.enqueue(
        PendingActionQueue.createAction(
          type: PendingActionQueue.update,
          payload: model.toJson(),
        ),
      );
    }
    return model.toEntity();
  }

  @override
  Future<void> deleteTask(String id) async {
    final isOnline = await _networkListener.isConnected;

    if (isOnline) {
      try {
        await _remote.deleteTask(id);
        await _local.removeTask(id);
        return;
      } catch (e) {
        if (!_enableOfflineSync) rethrow;
        Logger.error('Delete failed, queuing offline', e);
      }
    }

    await _local.removeTask(id);
    if (_enableOfflineSync) {
      await _queue.enqueue(
        PendingActionQueue.createAction(
          type: PendingActionQueue.delete,
          payload: {'id': id},
        ),
      );
    }
  }

  @override
  Future<List<TodoEntity>> searchTasks(String query) async {
    final tasks = await getTasks();
    final lowerQuery = query.toLowerCase();
    return tasks
        .where(
          (t) =>
              t.title.toLowerCase().contains(lowerQuery) ||
              (t.description?.toLowerCase().contains(lowerQuery) ?? false) ||
              (t.assignedToName?.toLowerCase().contains(lowerQuery) ?? false),
        )
        .toList();
  }

  @override
  Future<List<TodoEntity>> filterTasks({
    bool? isCompleted,
    String? priority,
    String? assignedTo,
    String? taskType,
  }) async {
    final tasks = await getTasks();
    return tasks.where((t) {
      if (isCompleted != null && t.isCompleted != isCompleted) {
        return false;
      }
      if (priority != null && t.priority != priority) {
        return false;
      }
      if (assignedTo != null && t.assignedTo != assignedTo) {
        return false;
      }
      if (taskType != null && t.taskType.value != taskType) {
        return false;
      }
      return true;
    }).toList();
  }

  @override
  Future<List<Assignee>> getAssignees() async {
    final isOnline = await _networkListener.isConnected;
    if (isOnline) {
      try {
        return await _remote.getAssignees();
      } catch (e) {
        Logger.error('Failed to fetch assignees from API', e);
      }
    }
    return _config.assignees ?? [];
  }

  @override
  Future<List<TaskMessage>> getTaskMessages(String taskId) async {
    final isOnline = await _networkListener.isConnected;
    if (!isOnline) {
      throw Exception('Chat requires an internet connection');
    }
    return _remote.getTaskMessages(taskId);
  }

  @override
  Future<TaskMessage> sendTaskMessage({
    required String taskId,
    required String message,
  }) async {
    final isOnline = await _networkListener.isConnected;
    if (!isOnline) {
      throw Exception('Chat requires an internet connection');
    }
    return _remote.sendTaskMessage(
      taskId: taskId,
      senderId: _config.currentUser.id,
      senderName: _config.currentUser.name,
      message: message,
    );
  }

  @override
  Future<void> syncPendingActions() => _syncManager.sync();
}
