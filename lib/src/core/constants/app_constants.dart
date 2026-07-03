/// Application-wide constants for the Todo package.
class AppConstants {
  AppConstants._();

  static const String packageName = 'smart_todo_package';
  static const String todosCacheKey = 'cached_todos';
  static const String pendingActionsKey = 'pending_actions';

  static const String actionCreate = 'create';
  static const String actionUpdate = 'update';
  static const String actionDelete = 'delete';

  static const List<String> priorityLevels = ['low', 'medium', 'high'];
}
