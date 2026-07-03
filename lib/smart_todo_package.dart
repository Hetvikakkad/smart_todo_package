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

  static Future<void> dispose() async {
    await resetDependencies();
    _initialized = false;
    Logger.info('TodoPackage disposed');
  }
}
