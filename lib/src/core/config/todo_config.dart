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
    this.authToken,
    this.authTokenProvider,
    this.authHeaderName = 'Authorization',
    this.authScheme = 'Bearer',
    this.requireAuth = false,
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

  /// Optional static auth token (JWT, access token, etc.).
  ///
  /// Leave `null` when the host API does not require authentication.
  final String? authToken;

  /// Optional dynamic token provider, called on every request.
  ///
  /// Use this when the token can change (login / refresh).
  /// Takes priority over [authToken] when it returns a non-empty value.
  final String? Function()? authTokenProvider;

  /// Header name used for the auth token. Defaults to `Authorization`.
  final String authHeaderName;

  /// Scheme prefix for the token. Defaults to `Bearer`.
  ///
  /// Set to `''` to send the raw token with no prefix.
  final String authScheme;

  /// When `true`, every API request fails if no token is available.
  ///
  /// Use this for projects where authentication is compulsory.
  /// Defaults to `false` (token is optional).
  final bool requireAuth;
}
