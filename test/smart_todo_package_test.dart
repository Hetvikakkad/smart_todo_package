import 'package:flutter_test/flutter_test.dart';
import 'package:smart_todo_package/smart_todo_package.dart';

import 'package:smart_todo_package/src/domain/entities/todo_entity.dart';
import 'package:smart_todo_package/src/data/models/todo_model.dart';

void main() {
  group('TodoModel', () {
    test('fromJson and toJson roundtrip', () {
      final json = {
        'id': '1',
        'title': 'Test Task',
        'description': 'Description',
        'isCompleted': false,
        'createdAt': '2024-01-01T00:00:00.000Z',
        'dueDate': '2024-12-31T00:00:00.000Z',
        'priority': 'high',
        'taskType': 'assigned',
        'assignedTo': 'u2',
        'assignedToName': 'John',
      };

      final model = TodoModel.fromJson(json);
      expect(model.id, '1');
      expect(model.title, 'Test Task');
      expect(model.priority, 'high');
      expect(model.taskType, TaskType.assigned);

      final entity = model.toEntity();
      expect(entity, isA<TodoEntity>());
      expect(entity.title, 'Test Task');
    });
  });

  group('TodoVisibility', () {
    test('defaults all features to visible', () {
      const visibility = TodoVisibility();
      expect(visibility.showAddTask, isTrue);
      expect(visibility.showSearch, isTrue);
      expect(visibility.showTaskTypeTabs, isTrue);
    });
  });

  group('TodoConfig', () {
    test('can be constructed with required fields', () {
      const config = TodoConfig(
        baseUrl: 'https://api.example.com',
        currentUser: TodoUser(id: 'u1', name: 'Demo'),
        endpoints: TodoEndpoints(
          getTasks: '/tasks',
          createTask: '/tasks/create',
          updateTask: '/tasks/update',
          deleteTask: '/tasks/delete',
        ),
      );
      expect(config.baseUrl, 'https://api.example.com');
      expect(config.enableOfflineSync, isTrue);
      expect(config.authToken, isNull);
      expect(config.requireAuth, isFalse);
    });

    test('supports optional auth token configuration', () {
      const config = TodoConfig(
        baseUrl: 'https://api.example.com',
        currentUser: TodoUser(id: 'u1', name: 'Demo'),
        authToken: 'my-jwt-token',
        requireAuth: true,
        authHeaderName: 'Authorization',
        authScheme: 'Bearer',
        endpoints: TodoEndpoints(
          getTasks: '/tasks',
          createTask: '/tasks',
          updateTask: '/tasks/update',
          deleteTask: '/tasks/delete',
        ),
      );
      expect(config.authToken, 'my-jwt-token');
      expect(config.requireAuth, isTrue);
      expect(config.authScheme, 'Bearer');
    });
  });
}
