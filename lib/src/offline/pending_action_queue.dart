import '../core/constants/app_constants.dart';
import '../core/helpers/logger.dart';
import '../core/storage/local_storage.dart';

/// Represents a pending offline action to sync later.
class PendingAction {
  const PendingAction({
    required this.id,
    required this.type,
    required this.payload,
    required this.createdAt,
  });

  final String id;
  final String type;
  final Map<String, dynamic> payload;
  final DateTime createdAt;

  factory PendingAction.fromJson(Map<String, dynamic> json) {
    return PendingAction(
      id: json['id'] as String,
      type: json['type'] as String,
      payload: Map<String, dynamic>.from(json['payload'] as Map),
      createdAt: DateTime.parse(json['createdAt'] as String),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'type': type,
        'payload': payload,
        'createdAt': createdAt.toIso8601String(),
      };
}

/// Queue for storing offline mutations until sync.
class PendingActionQueue {
  PendingActionQueue(this._localStorage);

  final LocalStorage _localStorage;

  Future<List<PendingAction>> getAll() async {
    final raw = _localStorage.getPendingActions();
    return raw.map(PendingAction.fromJson).toList();
  }

  Future<void> enqueue(PendingAction action) async {
    final actions = await getAll();
    actions.add(action);
    await _save(actions);
    Logger.info('Enqueued pending action: ${action.type}');
  }

  Future<void> remove(String actionId) async {
    final actions = await getAll();
    actions.removeWhere((a) => a.id == actionId);
    await _save(actions);
  }

  Future<void> clear() async {
    await _localStorage.clearPendingActions();
  }

  Future<void> _save(List<PendingAction> actions) async {
    await _localStorage.savePendingActions(
      actions.map((a) => a.toJson()).toList(),
    );
  }

  static PendingAction createAction({
    required String type,
    required Map<String, dynamic> payload,
  }) {
    return PendingAction(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      type: type,
      payload: payload,
      createdAt: DateTime.now(),
    );
  }

  static const create = AppConstants.actionCreate;
  static const update = AppConstants.actionUpdate;
  static const delete = AppConstants.actionDelete;
}
