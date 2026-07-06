// ignore_for_file: unnecessary_library_name
library smart_todo_package;

export 'src/core/config/todo_config.dart';
export 'src/core/config/todo_endpoints.dart';
export 'src/customization/todo_callbacks.dart';
export 'src/customization/todo_visibility.dart';
export 'src/customization/widget_builders.dart';
export 'src/domain/entities/assignee_entity.dart';
export 'src/domain/entities/task_message.dart';
export 'src/domain/entities/task_type.dart';
export 'src/presentation/screens/todo_module.dart';
export 'src/presentation/theme/todo_theme_data.dart';

import 'src/core/config/todo_config.dart';
import 'src/core/di/service_locator.dart';
import 'src/core/helpers/logger.dart';
import 'src/core/network/api_client.dart';

/// Main package entry point for initialization.
class TodoPackage {
  TodoPackage._();

  static bool _initialized = false;

  static bool get isInitialized => _initialized;

  static Future<void> initialize({
    required TodoConfig config,
  }) async {
    if (_initialized) {
      Logger.info('TodoPackage already initialized, resetting...');
      await resetDependencies();
    }

    await setupDependencies(config);
    _initialized = true;
    Logger.info('TodoPackage initialized');
  }

  /// Updates the auth token at runtime (after login or token refresh).
  ///
  /// Pass `null` to clear the token.
  /// Throws if [initialize] has not been called.
  static void updateAuthToken(String? token) {
    if (!_initialized || !sl.isRegistered<ApiClient>()) {
      throw StateError(
        'TodoPackage not initialized. Call TodoPackage.initialize() first.',
      );
    }
    sl<ApiClient>().updateAuthToken(token);
  }

  static Future<void> dispose() async {
    await resetDependencies();
    _initialized = false;
    Logger.info('TodoPackage disposed');
  }
}
