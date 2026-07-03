import '../../domain/entities/assignee_entity.dart';
import 'todo_endpoints.dart';

/// Logged-in user context for self vs assigned task filtering and chat.
class TodoUser {
  const TodoUser({
    required this.id,
    required this.name,
    this.email,
  });

  final String id;
  final String name;
  final String? email;
}

/// Central configuration object passed by the host application.
class TodoConfig {
  const TodoConfig({
    required this.baseUrl,
    required this.endpoints,
    required this.currentUser,
    this.headers = const {},
    this.connectTimeout = const Duration(seconds: 30),
    this.receiveTimeout = const Duration(seconds: 30),
    this.enableOfflineSync = true,
    this.hiveBoxName = 'smart_todo_box',
    this.pendingActionsBoxName = 'smart_todo_pending_actions',
    this.assignees,
  });

  final String baseUrl;
  final Map<String, String> headers;
  final TodoEndpoints endpoints;
  final Duration connectTimeout;
  final Duration receiveTimeout;
  final bool enableOfflineSync;
  final String hiveBoxName;
  final String pendingActionsBoxName;
  final List<Assignee>? assignees;

  /// Current logged-in user (creator / chat participant).
  final TodoUser currentUser;
}
