import '../core/helpers/logger.dart';
import '../data/datasource/todo_remote_datasource.dart';
import '../data/models/todo_model.dart';
import 'network_listener.dart';
import 'pending_action_queue.dart';

/// Manages automatic sync of pending offline actions when online.
class SyncManager {
  SyncManager({
    required PendingActionQueue queue,
    required TodoRemoteDataSource remoteDataSource,
    required NetworkListener networkListener,
  })  : _queue = queue,
        _remoteDataSource = remoteDataSource,
        _networkListener = networkListener;

  final PendingActionQueue _queue;
  final TodoRemoteDataSource _remoteDataSource;
  final NetworkListener _networkListener;

  bool _isSyncing = false;

  /// Starts listening for connectivity and auto-syncs when online.
  void startAutoSync() {
    _networkListener.onConnectivityChanged.listen((isConnected) async {
      if (isConnected) {
        await sync();
      }
    });
    Logger.info('Auto sync listener started');
  }

  /// Processes all pending actions against the remote API.
  Future<void> sync() async {
    if (_isSyncing) return;

    final isConnected = await _networkListener.isConnected;
    if (!isConnected) {
      Logger.debug('Sync skipped: offline');
      return;
    }

    _isSyncing = true;
    try {
      final actions = await _queue.getAll();
      if (actions.isEmpty) return;

      Logger.info('Syncing ${actions.length} pending actions');

      for (final action in actions) {
        try {
          await _processAction(action);
          await _queue.remove(action.id);
        } catch (e) {
          Logger.error('Failed to sync action ${action.id}', e);
        }
      }
    } finally {
      _isSyncing = false;
    }
  }

  Future<void> _processAction(PendingAction action) async {
    switch (action.type) {
      case PendingActionQueue.create:
        await _remoteDataSource.createTask(
          TodoModel.fromJson(action.payload),
        );
      case PendingActionQueue.update:
        await _remoteDataSource.updateTask(
          TodoModel.fromJson(action.payload),
        );
      case PendingActionQueue.delete:
        final id = action.payload['id'] as String?;
        if (id != null) {
          await _remoteDataSource.deleteTask(id);
        }
      default:
        Logger.error('Unknown action type: ${action.type}');
    }
  }
}
